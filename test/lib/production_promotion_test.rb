require "test_helper"
require "open3"

class ProductionPromotionTest < ActiveSupport::TestCase
  PROMOTION_SETUP = <<~'RUBY'
    require ARGV.shift

    class FakeDeployment
      attr_reader :repository, :project, :peer, :remote, :released, :deployed, :released_when_notified

      def initialize
        @repository, @project, @peer = 'marcbey/stuttgart-live.de', 'stuttgart_live_de', 'russ_live_de'
        @remote = Object.new
        @remote.define_singleton_method(:running) { |**| { 'image' => 'peer', 'commit' => 'peer', 'digest' => 'peer' } }
      end

      def with_lock
        yield
        @released = true
      end

      def deploy!(**)
        @deployed = true
      end

      def notify_sentry!; end
    end

    approval = Object.new
    approval.define_singleton_method(:validate_environment!) { true }
    approval.define_singleton_method(:validate_current!) { |**| true }
    evidence = Object.new
    evidence.define_singleton_method(:validate) { |**| true }
    manifest = { 'commit' => 'a' * 40, 'digest' => 'sha256:' + 'b' * 64 }
    fingerprint = Digest::SHA256.hexdigest(JSON.generate(Ops::ImageFingerprint.canonical({ 'image' => 'peer', 'commit' => 'peer', 'digest' => 'peer' })))
    arguments = { manifest: manifest, mode: 'promote', production_fingerprint: fingerprint, approval: approval, evidence: evidence }
  RUBY

  test "a stale promotion releases the host lock without deployment while rollback still validates its peer" do
    code = <<~'RUBY'
      approval.define_singleton_method(:validate_current!) do |mode:, **|
        raise Ops::ProductionApproval::Superseded, 'newer staging' unless mode == 'rollback'
      end
      deployment = FakeDeployment.new
      begin
        Ops::ProductionPromotion.call(deployment: deployment, **arguments)
        abort 'stale source accepted'
      rescue Ops::ProductionApproval::Superseded
        abort 'stale refusal fenced host' unless deployment.released && !deployment.deployed
      end
      arguments[:mode] = 'rollback'
      rollback = FakeDeployment.new
      Ops::ProductionPromotion.call(deployment: rollback, **arguments)
      abort 'rollback did not deploy' unless rollback.deployed && rollback.released
      evidence.define_singleton_method(:validate) { |**| raise Ops::ReleaseManifest::Error, 'untested production peer' }
      refused = FakeDeployment.new
      begin
        Ops::ProductionPromotion.call(deployment: refused, **arguments)
        abort 'rollback skipped peer proof'
      rescue Ops::ReleaseManifest::Error
        abort 'peer refusal fenced host or deployed' unless refused.released && !refused.deployed
      end
      changed = FakeDeployment.new
      begin
        Ops::ProductionPromotion.call(deployment: changed, **arguments, production_fingerprint: 'outdated-base')
        abort 'changed production base accepted'
      rescue Ops::ReleaseSupport::Error
        abort 'changed base fenced host or deployed' unless changed.released && !changed.deployed
      end
    RUBY
    output, error, status = run_promotion(code)
    assert status.success?, output + error
  end

  test "Sentry failure warns after releasing the host lock for the successful deployment" do
    code = <<~'RUBY'
      deployment = FakeDeployment.new
      def deployment.notify_sentry!
        @released_when_notified = released
        raise Ops::ReleaseSupport::Error, 'private Sentry response'
      end

      result = Ops::ProductionPromotion.call(deployment: deployment, **arguments)
      abort 'promotion failed' unless result && deployment.deployed
      abort 'Sentry notification ran while the host was locked' unless deployment.released_when_notified
    RUBY
    output, error, status = run_promotion(code)

    assert status.success?, output + error
    assert_match(/::warning.*Sentry.*fehlgeschlagen/, output)
    assert_includes output, "a" * 40
    refute_includes output + error, "private Sentry response"
  end

  test "a failed deployment aborts before sending a Sentry notification" do
    code = <<~'RUBY'
      deployment = FakeDeployment.new
      def deployment.deploy!(**)
        raise Ops::ReleaseSupport::Error, 'Deploy failed'
      end
      def deployment.notify_sentry!
        abort 'Sentry notified despite a failed deploy'
      end

      begin
        Ops::ProductionPromotion.call(deployment: deployment, **arguments)
        abort 'failed deployment reported as successful'
      rescue Ops::ReleaseSupport::Error => error
        abort 'deployment failure was replaced' unless error.message == 'Deploy failed'
        abort 'failed deployment removed its host fence' if deployment.released
      end
    RUBY
    output, error, status = run_promotion(code)

    assert status.success?, output + error
    refute_includes output, "::warning"
  end

  private

  def run_promotion(code)
    script = Rails.root.join("script/ops/production_promotion.rb").to_s
    Open3.capture3("mise", "exec", "--", "ruby", "-e", PROMOTION_SETUP + code, script)
  end
end
