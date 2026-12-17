class NewsletterMailer < ApplicationMailer
  default from: -> { AppConfig.newsletter_from }

  def confirmation(subscriber)
    @subscriber = subscriber
    @confirmation_url = newsletter_confirmation_url(subscriber.confirmation_token)

    mail subject: Newsletter::ConsentText::CONFIRMATION_SUBJECT, to: subscriber.email
  end

  def preferences(subscriber)
    @preferences_url = newsletter_preferences_url(token: subscriber.preferences_token)
    mail subject: "Ihre Tracking-Einstellungen für den STUTTGART LIVE-Newsletter", to: subscriber.email
  end
end
