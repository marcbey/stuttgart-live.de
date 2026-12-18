require "test_helper"

class RussLiveEventsApiTest < ActionDispatch::IntegrationTest
  PATH = "/api/v1/russ-live/events"

  setup do
    travel_to Time.utc(2026, 12, 18, 10)
    AppSetting.find_or_initialize_by(key: AppSetting::SKS_PROMOTER_IDS_KEY).update!(value: [ "382", "10135" ])
    AppSetting.reset_cache!
    @event = create_event
  end

  teardown do
    AppSetting.reset_cache!
    travel_back
  end

  test "public JSON contract contains only explicit fields and an HTTPS URL" do
    @event.update!(artist_name: "A &amp; B", title: "<b>Tour</b> &quot;Live&quot; &#8211; &ouml;", editor_notes: "SECRET")
    fetch_events

    assert_response :ok
    assert_equal "application/json", response.media_type
    assert_includes response.headers["Cache-Control"], "no-store"
    assert_equal %w[events from generated_at schema_version timezone to total], payload.keys.sort
    assert_equal 1, payload["schema_version"]
    assert_equal "Europe/Berlin", payload["timezone"]
    assert_equal "2026-12-18T10:00:00.000000Z", payload["generated_at"]
    assert_equal 1, payload["total"]
    assert_equal({
      "id" => "termin-#{@event.id}", "event_id" => "veranstaltung-#{@event.id}",
      "title" => 'A & B – Tour "Live" – ö', "date" => "2027-03-12",
      "url" => "https://stuttgart-live.de/events/#{@event.slug}", "status" => "scheduled",
      "updated_at" => "2026-12-18T10:00:00.000000Z"
    }, payload["events"].sole)
    assert_not_includes response.body, "SECRET"
  end

  test "series expose actual dates only including multiple performances on one day" do
    series = EventSeries.create!(origin: "manual", name: "Konzerte", card_date_override: "12.–16.03.2027")
    @event.update!(event_series: series)
    second = create_event(start_at: Time.zone.local(2027, 3, 16, 20), event_series: series)
    third = create_event(start_at: Time.zone.local(2027, 3, 16, 15), event_series: series)
    fetch_events

    rows = payload["events"]
    assert_equal [ "2027-03-12", "2027-03-16", "2027-03-16" ], rows.pluck("date")
    assert_equal [ "reihe-#{series.id}" ], rows.pluck("event_id").uniq
    assert_equal [ @event, second, third ].map { |event| "termin-#{event.id}" }.sort, rows.pluck("id").sort
  end

  test "inclusive dates use Berlin midnight and both daylight saving transitions" do
    [ Date.new(2027, 3, 28), Date.new(2027, 10, 31) ].each do |date|
      start = Time.find_zone!("Europe/Berlin").local(date.year, date.month, date.day)
      finish = start.advance(days: 1)
      before = create_event(start_at: start - 1.second)
      first = create_event(start_at: start)
      last = create_event(start_at: finish - Rational(1, 1_000_000))
      after = create_event(start_at: finish)
      Time.use_zone("UTC") { fetch_events(from: date.iso8601, to: date.iso8601) }
      assert_equal [ first, last ].map { |event| "termin-#{event.id}" }.sort, payload["events"].pluck("id").sort
      assert_not_includes payload["events"].pluck("id"), "termin-#{before.id}"
      assert_not_includes payload["events"].pluck("id"), "termin-#{after.id}"
    end
    create_event(start_at: Time.zone.local(2027, 1, 1))
    create_event(start_at: Time.zone.local(2027, 12, 31, 23, 59, 59))
    fetch_events
    assert_includes payload["events"].pluck("date"), "2027-01-01"
    assert_includes payload["events"].pluck("date"), "2027-12-31"
  end

  test "title URL and date changes preserve identities and advance update time" do
    fetch_events
    original = payload["events"].sole
    travel 1.hour
    @event.update!(title: "Neue Tour", slug: "neue-url", start_at: Time.zone.local(2027, 4, 1, 20))
    fetch_events
    changed = payload["events"].sole
    assert_equal original.values_at("id", "event_id"), changed.values_at("id", "event_id")
    assert_equal "2027-04-01", changed["date"]
    assert_equal "https://stuttgart-live.de/events/neue-url", changed["url"]
    assert_operator changed["updated_at"], :>, original["updated_at"]
  end

  test "private notes do not change the API timestamp" do
    fetch_events
    stamp = payload["events"].sole["updated_at"]
    travel 1.hour
    @event.update!(editor_notes: "Interne Notiz")
    fetch_events
    assert_equal stamp, payload["events"].sole["updated_at"]
  end

  test "cancellation including offer removal follows the public ticket status" do
    offer = @event.event_offers.create!(source: "manual", source_event_id: "synthetic", metadata: { availability_status: "available" })
    travel 1.hour
    offer.update!(metadata: { availability_status: "canceled" })
    fetch_events
    assert_equal "cancelled", payload["events"].sole["status"]
    cancelled_at = payload["events"].sole["updated_at"]
    travel 1.hour
    offer.destroy!
    fetch_events
    assert_equal "scheduled", payload["events"].sole["status"]
    assert_operator payload["events"].sole["updated_at"], :>, cancelled_at
    @event.unpublish!
    fetch_events
    assert_empty payload["events"]
  end

  test "provider priority changes affect cancellation and timestamp" do
    @event.event_offers.create!(source: "easyticket", source_event_id: "one")
    @event.event_offers.create!(source: "eventim", source_event_id: "two", metadata: { availability_status: "canceled" })
    fetch_events
    assert_equal "scheduled", payload["events"].sole["status"]
    stamp = payload["events"].sole["updated_at"]
    travel 1.hour
    provider_priorities(:easyticket).update!(priority_rank: 50)
    fetch_events
    assert_equal "cancelled", payload["events"].sole["status"]
    assert_operator payload["events"].sole["updated_at"], :>, stamp
  end

  test "same organizer and publication rules as public lane without preview access" do
    create_event(promoter_id: "9999", publish_on_russ_live: true)
    create_event(promoter_id: nil, promoter_name: "RUSS Live")
    %w[imported needs_review ready_for_publish rejected].each { |status| create_event(status: status, published_at: nil) }
    future = create_event
    future.update_columns(status: "published", published_at: 1.day.from_now)
    by_name = create_event(promoter_id: nil, promoter_name: "10135", publish_on_russ_live: false, published_at: nil)
    sign_in_as users(:one)
    fetch_events
    assert_equal [ @event, by_name ].map { |event| "termin-#{event.id}" }.sort, payload["events"].pluck("id").sort
  end

  test "requested range includes past events and ignores website pagination" do
    past = create_event(start_at: Time.zone.local(2025, 1, 5, 20))
    fetch_events(from: "2025-01-01", to: "2025-12-31", page: "99", cursor: "invalid")
    assert_equal [ "termin-#{past.id}" ], payload["events"].pluck("id")
    80.times { create_event }
    @event.event_offers.create!(source: "manual", source_event_id: "one")
    @event.event_offers.create!(source: "eventim", source_event_id: "two")
    fetch_events
    assert_equal 81, payload["total"]
    rows = payload["events"]
    assert_equal rows.size, rows.pluck("id").uniq.size
    assert_equal rows.sort_by { |row| [ row["date"], row["id"] ] }, rows
  end

  test "empty range is a successful complete response" do
    fetch_events(from: "2035-01-01", to: "2035-12-31")
    assert_response :ok
    assert_equal 0, payload["total"]
    assert_equal [], payload["events"]
  end

  test "missing malformed and reversed dates are JSON errors" do
    [ {}, { from: "2027-01-01" }, { to: "2027-01-01" },
      { from: "2027-12-31", to: "2027-01-01" } ].each do |params|
      get PATH, params: params
      assert_json_error(:bad_request, "invalid_date_range")
    end
    [ "", "2027-1-01", "2027-02-29", "2027-04-31", "0000-01-01", "2027-01-01T00:00:00Z", " 2027-01-01", [ "2027-01-01" ], { value: "2027-01-01" } ].each do |value|
      fetch_events(from: value)
      assert_json_error(:bad_request, "invalid_date_range")
      fetch_events(to: value)
      assert_json_error(:bad_request, "invalid_date_range")
    end
  end

  test "technical errors never become successful empty lists or leak details" do
    query = Public::RussLiveEventsQuery
    original = query.instance_method(:call)
    query.define_method(:call) { raise ActiveRecord::ConnectionNotEstablished, "SECRET database host" }
    fetch_events
    assert_json_error(:service_unavailable, "temporarily_unavailable")
    assert_not_includes response.body, "SECRET"
  ensure
    query.define_method(:call, original) if original
  end

  test "rate limit returns JSON and Retry-After and expires" do
    store = Api::V1::RussLiveEventsController.cache_store
    original = store.method(:increment)
    memory = ActiveSupport::Cache::MemoryStore.new
    store.define_singleton_method(:increment) { |*args, **kwargs| memory.increment(*args, **kwargs) }
    60.times do
      fetch_events
      assert_response :ok
    end
    fetch_events
    assert_json_error(:too_many_requests, "rate_limit_exceeded")
    assert_equal "60", response.headers["Retry-After"]
    travel 61.seconds
    fetch_events
    assert_response :ok
  ensure
    store.define_singleton_method(:increment, original) if original
  end

  test "unexpected failures return generic JSON and never a partial list" do
    query = Public::RussLiveEventsQuery
    original = query.instance_method(:call)
    query.define_method(:call) { raise "SECRET internal path" }
    fetch_events
    assert_json_error(:internal_server_error, "internal_error")
    assert_not_includes response.body, "SECRET"
  ensure
    query.define_method(:call, original) if original
  end

  test "import rescheduling retains the canonical event and API identity" do
    series = EventSeries.create!(origin: "imported", source_type: "easyticket", source_key: "synthetic-reschedule")
    @event.update!(event_series: series, source_snapshot: { sources: [ { source: "easyticket", external_event_id: "synthetic-reschedule" } ] })
    fetch_events
    original = payload["events"].sole
    RawEventImport.create!(
      import_source: import_sources(:one), import_event_type: "easyticket",
      source_identifier: "synthetic-reschedule:2027-05-01",
      payload: { "event_id" => "synthetic-reschedule", "date_time" => "2027-05-01 20:00:00",
        "loc_city" => "Stuttgart", "loc_name" => "Testsaal", "title_1" => "Beispielband",
        "title_2" => "Beispieltour", "organizer_id" => "382" }
    )
    travel 1.hour
    Merging::SyncFromImports.new.call
    fetch_events
    changed = payload["events"].find { |row| row["id"] == original["id"] }
    assert_equal original["event_id"], changed["event_id"]
    assert_equal "2027-05-01", changed["date"]
    assert_operator changed["updated_at"], :>, original["updated_at"]
  end

  test "encoded HTML titles remain plain text and duplicate names are omitted" do
    @event.update!(artist_name: "&lt;b&gt;Band &amp; Gäste&lt;/b&gt;", title: "<b>Band &amp; Gäste</b>")
    fetch_events
    assert_equal "Band & Gäste", payload["events"].sole["title"]
  end

  test "removing a series preserves occurrence identity and updates its changed grouping" do
    series = EventSeries.create!(origin: "manual")
    @event.update!(event_series: series)
    fetch_events
    original = payload["events"].sole
    travel 1.hour
    series.destroy!
    fetch_events
    changed = payload["events"].sole
    assert_equal original["id"], changed["id"]
    assert_equal "veranstaltung-#{@event.id}", changed["event_id"]
    assert_operator changed["updated_at"], :>, original["updated_at"]
  end

  private

  def create_event(**attributes)
    Event.create!({ artist_name: "Beispielband", title: "Beispieltour", venue: "Testsaal",
      start_at: Time.zone.local(2027, 3, 12, 20), status: "published", published_at: 1.day.ago,
      promoter_id: "382" }.merge(attributes))
  end

  def fetch_events(**params)
    get PATH, params: { from: "2027-01-01", to: "2027-12-31" }.merge(params)
  end

  def payload
    response.parsed_body
  end

  def assert_json_error(status, code)
    assert_response status
    assert_equal "application/json", response.media_type
    assert_equal code, payload.dig("error", "code")
    assert payload.dig("error", "message").present?
    assert_not payload.key?("events")
  end
end
