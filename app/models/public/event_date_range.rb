module Public
  class EventDateRange
    TIMEZONE = "Europe/Berlin".freeze
    Invalid = Class.new(ArgumentError)

    attr_reader :from, :to

    def initialize(from:, to:)
      @from = parse_date(from, "from")
      @to = parse_date(to, "to")
      raise Invalid, "from darf nicht nach to liegen." if @from > @to
    end

    def timestamps
      zone = Time.find_zone!(TIMEZONE)
      zone.local(from.year, from.month, from.day)...zone.local(to.year, to.month, to.day).advance(days: 1)
    end

    private

    def parse_date(value, name)
      unless value.is_a?(String) && value.match?(/\A[0-9]{4}-[0-9]{2}-[0-9]{2}\z/) && !value.start_with?("0000")
        raise Invalid, "#{name} ist erforderlich und muss ein gültiges Datum im Format YYYY-MM-DD sein."
      end

      Date.iso8601(value, Date::GREGORIAN)
    rescue Date::Error
      raise Invalid, "#{name} muss ein gültiges Datum im Format YYYY-MM-DD sein."
    end
  end
end
