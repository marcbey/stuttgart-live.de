require "test_helper"

class DirectUploadsTest < ActionDispatch::IntegrationTest
  test "the upload limit matches the nginx request limit" do
    template = Rails.root.join("config/nginx.conf.template").read
    assert_equal [ DirectUploadLimit::MAX_MIB.to_s ], template.scan(/^\s*client_max_body_size (\d+)m;/).flatten
  end

  test "an upload at the proxy limit still returns a signed blob and disk URL" do
    assert_difference("ActiveStorage::Blob.count", 1) do
      request_upload(25.megabytes)
    end

    assert_response :success
    assert response.parsed_body.fetch("signed_id").present?
    assert_includes response.parsed_body.dig("direct_upload", "url"), "/rails/active_storage/disk/"
  end

  test "oversized images and videos are rejected before creating a blob" do
    [ [ 25.megabytes + 1, "image/jpeg" ], [ 80.megabytes.to_s, "video/mp4" ] ].each do |size, type|
      assert_no_difference("ActiveStorage::Blob.count") do
        request_upload(size, type)
      end

      assert_response 413
      assert_includes response.parsed_body.fetch("error"), "25 MiB"
      assert_not response.parsed_body.key?("direct_upload")
    end
  end

  test "invalid sizes cannot bypass the upload limit" do
    [ -1, "25 MiB", 1.5, nil ].each do |size|
      assert_no_difference("ActiveStorage::Blob.count") { request_upload(size) }
      assert_response :bad_request
    end
  end

  private
    def request_upload(size, type = "image/jpeg")
      post rails_direct_uploads_path, as: :json, params: {
        blob: { filename: "test.#{type.split("/").last}", byte_size: size, content_type: type,
                checksum: Digest::MD5.base64digest("test") }
      }
    end
end
