class ApplicationMailer < ActionMailer::Base
  default from: -> { Rails.configuration.x.mailer_from || "no-reply@example.com" }
  default "X-Mailjet-TrackOpen" => "0", "X-Mailjet-TrackClick" => "0"
  helper BrandHelper
  layout "mailer"
end
