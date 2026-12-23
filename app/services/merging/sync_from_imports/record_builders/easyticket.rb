module Merging
  class SyncFromImports
    module RecordBuilders
      class Easyticket < Base
        private

        def projection
          @projection ||= Importing::Easyticket::PayloadProjection.new(
            dump_payload: payload,
            detail_payload: detail_payload
          )
        end

        def projected_attributes
          @projected_attributes ||= projection.to_attributes || {}
        end

        def external_event_id
          payload["id"].to_s.strip.presence ||
            projected_attributes[:external_event_id].to_s.strip.presence ||
            source_identifier.split(":").first.to_s.strip
        end

        def artist_name
          projected_attributes[:artist_name].to_s.strip.presence ||
            title
        end

        def title
          projected_attributes[:title].to_s.strip
        end

        def start_at
          # Keep the existing sort key for dates without a clock time. A fallback
          # must never count as evidence for one of the opening hours.
          event_time.start_at || parse_datetime(payload["date_time"]) ||
            parse_datetime(payload.dig("data", "event_date", "date_time")) ||
            combine_date_and_time(projected_attributes[:concert_date], nil)
        end

        def start_time_hidden?
          event_time.hidden?
        end

        def opening_hours_end_at
          event_time.opening_hours_end_at
        end

        def event_time
          @event_time ||= Importing::Easyticket::EventTime.new(
            timestamp: supplied_timestamp,
            payload: payload,
            booking_info: normalize_import_description(payload["booking_info"]),
            info: event_info
          )
        end

        def supplied_timestamp
          [ payload["date_time"], payload.dig("data", "event_date", "date_time") ].each do |value|
            next unless value.to_s.match?(/[T\s](?:[01]?\d|2[0-3]):[0-5]\d\b/)

            datetime = parse_datetime(value)
            return datetime if datetime
          end

          time = payload["time"].to_s.strip.presence || payload.dig("data", "event_date", "time")
          combine_date_and_time(projected_attributes[:concert_date], time, fallback_time: nil)
        end

        def doors_at
          date = start_at&.to_date
          combine_date_and_time(
            date,
            projected_attributes[:doors_time],
            fallback_time: nil
          )
        end

        def city
          projected_attributes[:city].to_s.strip.presence ||
            Importing::Easyticket::PayloadProjection.infer_city_from_location_name(
              payload["location_name"].to_s.strip.presence ||
                payload["loc_name"].to_s.strip.presence ||
                payload.dig("data", "location", "name").to_s.strip.presence
            )
        end

        def venue
          projected_attributes[:venue_name].to_s.strip.presence ||
            payload["location_name"].to_s.strip.presence ||
            payload.dig("data", "venue", "name").to_s.strip.presence ||
            payload.dig("data", "event", "venue").to_s.strip
        end

        def promoter_id
          projected_attributes[:organizer_id].to_s.strip
        end

        def badge_text
          first_value_for_keys(%w[badge badge_text label tag])
        end

        def youtube_url
          first_url_for_keys(%w[youtube youtube_url youtubeurl video videourl trailer]) ||
            first_url_for_hosts("youtube.com", "youtu.be")
        end

        def homepage_url
          first_url_for_keys(%w[homepage homepage_url homepageurl website website_url websiteurl])
        end

        def facebook_url
          first_url_for_keys(%w[facebook facebook_url facebookurl]) ||
            first_url_for_hosts("facebook.com", "fb.com")
        end

        def event_info
          return @event_info if defined?(@event_info)

          text =
            [
              payload["text"],
              payload["description"],
              payload["booking_info"],
              payload["additional_info"],
              payload.dig("data", "event", "description"),
              payload.dig("data", "event", "info"),
              payload.dig("data", "event", "additional_info")
            ].map(&:to_s).reject(&:blank?).join("\n\n")

          @event_info = normalize_import_description(text)
        end

        def min_price
          parse_decimal(payload["price_start"])
        end

        def max_price
          parse_decimal(payload["price_end"]) || min_price
        end

        def images
          import_images_from_candidates(projection.image_candidates)
        end

        def genre
          first_value_for_keys(%w[genre genres category subcategory])
        end

        def ticket_url
          direct = projected_attributes[:ticket_url].to_s.strip.presence
          return direct if direct.present? && direct.match?(URL_PATTERN)

          base = AppConfig.easyticket_ticket_link_event_base_url.to_s.strip
          ticket_event_id = ticket_link_event_id
          return nil if base.blank? || ticket_event_id.blank?

          build_ticket_url_from_base(base, ticket_event_id)
        end

        def ticket_link_event_id
          payload["id"].to_s.strip.presence || external_event_id
        end

        def build_ticket_url_from_base(base, ticket_event_id)
          return format(base, event_id: ticket_event_id) if base.include?("%{event_id}")
          return base.gsub("{event_id}", ticket_event_id) if base.include?("{event_id}")

          normalized_base = base.sub(%r{/+\z}, "")
          return normalized_base if normalized_base.end_with?("/#{ticket_event_id}")

          "#{normalized_base}/#{ticket_event_id}"
        end

        def ticket_price_text
          payload["price_text"].to_s.strip.presence || format_price_range(min_price, max_price)
        end

        def sold_out
          return true if ActiveModel::Type::Boolean.new.cast(payload["not_bookable"])

          availability = payload["structured_data_availability"].to_s.strip.downcase
          return false if availability.blank?

          availability.include?("soldout") ||
            availability.include?("sold_out") ||
            availability.include?("outofstock") ||
            availability.include?("out_of_stock")
        end

        def detail_payload
          raw_event_import.detail_payload.is_a?(Hash) ? raw_event_import.detail_payload.deep_stringify_keys : {}
        end
      end
    end
  end
end
