module Public
  class RussLiveEventsQuery
    def initialize(date_range:)
      @date_range = date_range
    end

    def call
      # The HTTP request owns this transaction. Existing callers (including test
      # transactions) own their isolation level. All data is read before rendering.
      isolation = Event.connection.transaction_open? ? nil : :repeatable_read
      Event.transaction(isolation: isolation) do
        events = Event.published_live.sks_promoters
          .where(start_at: date_range.timestamps)
          .preload(:event_offers)
          .map { |event| serialize(event) }
          .sort_by { |event| [ event[:date], event[:id] ] }

        {
          schema_version: 1,
          generated_at: Time.current.utc.iso8601(6),
          timezone: EventDateRange::TIMEZONE,
          from: date_range.from.iso8601,
          to: date_range.to.iso8601,
          total: events.size,
          events: events
        }
      end
    end

    private

    attr_reader :date_range

    def serialize(event)
      {
        id: "termin-#{event.id}",
        event_id: event.event_series_id ? "reihe-#{event.event_series_id}" : "veranstaltung-#{event.id}",
        title: [ plain_text(event.artist_name), plain_text(event.title) ].reject(&:blank?).uniq.join(" – "),
        date: event.start_at.in_time_zone(EventDateRange::TIMEZONE).to_date.iso8601,
        url: Rails.application.routes.url_helpers.event_url(event.slug, host: public_host, protocol: "https"),
        status: event.public_canceled? ? "cancelled" : "scheduled",
        updated_at: (event.public_api_updated_at || event.updated_at).utc.iso8601(6)
      }
    end

    def plain_text(value)
      sanitized = Rails::HTML5::FullSanitizer.new.sanitize(CGI.unescapeHTML(value.to_s))
      Nokogiri::HTML5.fragment(sanitized).text.squish
    end

    def public_host
      ENV["APP_HOST"].presence || "stuttgart-live.de"
    end
  end
end
