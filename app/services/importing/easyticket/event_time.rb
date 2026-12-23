module Importing
  module Easyticket
    class EventTime
      # For day tickets Easy Ticket can use the closing time as the technical timestamp.
      CLOCK = /([01]?\d|2[0-3])(?:[:.]([0-5]\d))?/
      RANGE = /\b#{CLOCK}\s*(?:Uhr\s*)?(?:bis|[-–—])\s*#{CLOCK}\s*Uhr\b/i
      LABEL = /\b(?:Ö|Oe)ffnungszeit(?:en)?\b/i
      HOURS = /#{LABEL}\s*:?\s*(?:von\s+)?#{RANGE}/i

      # Older descriptions can contain the series' hours as a separate paragraph
      # in addition to the correct hours for this occurrence.
      def self.description_for(text, event:)
        from = event.start_at
        to = event.opening_hours_end_at
        return text unless from && to

        imported = Array(event.source_snapshot&.dig("sources")).flat_map do |source|
          next [] unless source["source"] == "easyticket"

          source["event_info"].to_s.split(/\n{2,}/).map(&:strip)
        end
        text.to_s.split(/\n{2,}/).reject do |paragraph|
          match = /\A#{HOURS}\.?\z/.match(paragraph.strip)
          match && imported.include?(paragraph.strip) && match.captures.map(&:to_i) != [ from.hour, from.min, to.hour, to.min ]
        end.join("\n\n")
      end

      def initialize(timestamp:, payload:, booking_info:, info:)
        @timestamp = timestamp
        flag = payload.fetch("show_event_time") { payload.dig("data", "event", "show_event_time") }
        @suppressed = ActiveModel::Type::Boolean.new.cast(flag) == false
        # booking_info belongs to this date, data.event.info to the whole series.
        if @suppressed && timestamp
          @hours = opening_hours(booking_info.to_s.match?(LABEL) ? booking_info : info)
        end
      end

      def start_at
        @hours ? @hours.first : @timestamp
      end

      def opening_hours_end_at
        @hours&.last
      end

      def hidden?
        @suppressed && @hours.nil?
      end

      private

      def opening_hours(info)
        text = info.to_s.gsub(/&nbsp;|&#160;/i, " ")
        ranges = text.scan(HOURS).uniq
        return unless ranges.one? && text.scan(RANGE).uniq == ranges

        from, to = ranges.first.each_slice(2).map do |hour, minute|
          @timestamp.change(hour: hour.to_i, min: minute.to_i)
        end
        return unless from < to && [ from, to ].include?(@timestamp)

        [ from, to ]
      end
    end
  end
end
