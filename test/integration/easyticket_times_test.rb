require "test_helper"

class EasyticketTimesTest < ActionDispatch::IntegrationTest
  setup do
    travel_to Time.zone.local(2026, 12, 15, 12)
    RawEventImport.delete_all
  end

  test "uses the opening time of each market day and keeps tickets available through the afternoon" do
    import("sat", "2026-12-19 20:00:00", "Öffnungszeiten: 14-20 Uhr")
    import("sun", "2026-12-20 18:00:00", "Öffnungszeiten: 10-18 Uhr")
    Merging::SyncFromImports.new.call

    saturday, sunday = dates
    assert_equal Time.zone.local(2026, 12, 19, 14), saturday.start_at
    assert_equal Time.zone.local(2026, 12, 20, 10), sunday.start_at
    assert_equal "2026-12-19 20:00:00", saturday.source_snapshot.dig("sources", 0, "raw_payload", "date_time")
    travel_to Time.zone.local(2026, 12, 19, 15)
    assert_not saturday.public_expired?
    get event_path(saturday.slug)
    assert_response :success
    assert_select ".design-detail-preview-fact-beginn dd", text: /Beginn: 14:00 Uhr/
    assert_select ".design-detail-preview-fact-beginn dd", text: /Ende: 20:00 Uhr/
    assert_equal "2026-12-19T14:00:00+01:00", schema.fetch("startDate")
    assert_equal "2026-12-19T20:00:00+01:00", schema.fetch("endDate")
    travel_to Time.zone.local(2026, 12, 19, 20, 1)
    assert_predicate saturday, :public_expired?
  end

  test "reconciles an existing occurrence in place when opening hours arrive as HTML" do
    import("lights", "2026-12-23 21:00:00", "", show: 1)
    Merging::SyncFromImports.new.call
    previous = dates.sole
    info = "<u>Öffnungszeiten</u><br />16:30 bis 21:00 Uhr<br />letzter Einlass: 20.30 Uhr"
    import("lights", "2026-12-23 21:00:00", info, show: "0")
    2.times { Merging::SyncFromImports.new.call }
    assert_equal previous.id, dates.sole.id
    assert_equal Time.zone.local(2026, 12, 23, 16, 30), previous.reload.start_at
    assert_equal previous.start_at.iso8601, previous.source_snapshot.dig("sources", 0, "start_at")
    assert_nil previous.doors_at
  end

  test "the occurrence booking info overrides a conflicting series paragraph even on an existing event" do
    saturday = "Öffnungszeiten: 14-20 Uhr"
    sunday = "Öffnungszeiten: 10-18 Uhr"
    legacy = "VA-Info:\n#{sunday}\n\nAnfahrt mit der Bahn\n\n#{saturday}"
    import("sun", "2026-12-20 18:00:00", "VA-Info:<br />#{sunday}", show: 1,
      series_info: "Anfahrt mit der Bahn<br /><br />#{saturday}")
    Merging::SyncFromImports.new.call
    assert_equal legacy, dates.sole.event_info

    import("sun", "2026-12-20 18:00:00", "VA-Info:<br />#{sunday}",
      series_info: "Anfahrt mit der Bahn<br /><br />#{saturday}")
    Merging::SyncFromImports.new.call
    event = dates.sole
    assert_equal Time.zone.local(2026, 12, 20, 10), event.start_at
    get event_path(event.slug)
    assert_includes response.body, sunday
    assert_not_includes response.body, saturday
    assert_includes response.body, "Anfahrt mit der Bahn"
    editorial = "Eigener Text der Redaktion\n\nÖffnungszeiten: 11-17 Uhr"
    event.update!(event_info: editorial)
    Merging::SyncFromImports.new.call
    assert_equal editorial, event.reload.event_info
    get event_path(event.slug)
    assert_includes response.body, "Öffnungszeiten: 11-17 Uhr"
  end

  test "hides unconfirmed times on details, in schema and in the series calendar" do
    import("first", "2027-04-10 22:00:00", "Spielplan folgt")
    import("second", "2027-04-11 22:01:00", "Buffet von 18 bis 22 Uhr", show: false)
    Merging::SyncFromImports.new.call
    get event_path(dates.first.slug)
    assert_response :success
    assert_select ".design-detail-preview-fact-beginn", count: 0
    assert_equal "2027-04-10", schema.fetch("startDate")
    assert_select "a[href*='2027-04-11']"
    assert_no_match(/22:01|22 Uhr/, css_select(".event-detail-series-terms").to_html)
  end

  test "an editor can correct a hidden time without a later import undoing the correction" do
    sign_in_as(users(:one))
    import("sport", "2027-04-10 22:00:00", "")
    Merging::SyncFromImports.new.call
    event = dates.sole
    patch backend_event_path(event), params: { event: { start_at: "2027-04-10T11:30" } }, as: :turbo_stream
    assert_response :success
    Merging::SyncFromImports.new.call
    assert_equal Time.zone.local(2027, 4, 10, 11, 30), event.reload.start_at
    get event_path(event.slug)
    assert_select ".design-detail-preview-fact-beginn dd", text: /11:30 Uhr/
  end

  test "a hidden time does not appear in newsletters or social drafts" do
    import("sport", "2027-04-10 22:01:00", "")
    Merging::SyncFromImports.new.call
    event = dates.sole
    issue = NewsletterIssue.create!(title: "April", subject: "Termine", created_by: users(:one))
    issue.newsletter_issue_items.create!(item: event, position: 1)
    newsletter = Newsletter::Renderer.call(issue)
    draft = Meta::EventSocialPostDraftBuilder.new(event: event, platform: "facebook").build
    [ newsletter.html, newsletter.text, draft.attributes[:caption] ].each do |text|
      assert_includes text, "10.04.20"
      assert_not_includes text, "22:01"
    end
  end

  test "an editor can confirm the same time and later release it for imports" do
    sign_in_as(users(:one))
    import("concert", "2027-03-13 20:00:00", "")
    Merging::SyncFromImports.new.call
    event = dates.sole
    get backend_event_path(event)
    assert_select "input[name=manual_start_time][type=checkbox]"
    update = { event: { start_at: "2027-03-13T20:00" } }
    patch backend_event_path(event), params: update, as: :turbo_stream
    assert_predicate event.reload, :start_time_hidden?
    patch backend_event_path(event), params: update.merge(manual_start_time: "1"), as: :turbo_stream
    Merging::SyncFromImports.new.call
    assert_predicate event.reload, :start_time_manual?
    assert_equal "13.03.2027 20:00 Uhr", event.public_start_label
    patch backend_event_path(event), params: update.merge(manual_start_time: "0"), as: :turbo_stream
    Merging::SyncFromImports.new.call
    assert_predicate event.reload, :start_time_hidden?
  end

  test "does not infer an opening from multiple windows or unrelated hours" do
    import("windows", "2027-02-01 20:00:00", "Öffnungszeiten: 10–14 Uhr und 16–20 Uhr")
    import("other", "2027-02-02 20:00:00", "Öffnungszeiten: 10–20 Uhr und 21–23 Uhr")
    import("overnight", "2027-02-03 02:00:00", "Öffnungszeiten: 19–02 Uhr")
    import("shop", "2027-02-04 20:00:00", "Kassenöffnungszeiten: 12-20 Uhr")
    import("ambiguous", "2027-02-05 20:00:00", "Öffnungszeiten: 9–18 Uhr")
    Merging::SyncFromImports.new.call
    assert_equal 5, dates.size
    dates.each do |event|
      assert_predicate event, :start_time_hidden?
      assert_nil event.opening_hours_end_at
    end
  end

  test "a hidden technical time does not expire tickets during the event day" do
    import("unknown", "2027-02-01 00:00:00", "")
    Merging::SyncFromImports.new.call
    event = dates.sole
    travel_to Time.zone.local(2027, 2, 1, 21)
    assert_not event.public_expired?
    travel_to Time.zone.local(2027, 2, 2)
    assert_predicate event, :public_expired?
  end

  test "a sorting fallback cannot confirm opening hours without a supplied time" do
    import("missing", nil, "Öffnungszeiten: 14–20 Uhr", date: "2027-02-01")
    import("invalid", nil, "Öffnungszeiten: 14–20 Uhr", date: "2027-02-02", time: "25:00")
    import("date-only", "2027-02-03", "Öffnungszeiten: 00–18 Uhr")
    import("valid", nil, "Öffnungszeiten: 14–20 Uhr", date: "2027-02-04", time: "20:00")
    Merging::SyncFromImports.new.call
    assert_equal 4, dates.size
    dates.first(3).each do |event|
      assert_predicate event, :start_time_hidden?
      assert_nil event.opening_hours_end_at
    end
    assert_equal Time.zone.local(2027, 2, 4, 14), dates.last.start_at
  end

  test "keeps regular concerts and accepts a later confirmed time" do
    import("concert", "2027-02-01 20:00:00", "Öffnungszeiten: 10-20 Uhr", show: 1)
    import("tba", "2027-02-02 22:00:00", "")
    Merging::SyncFromImports.new.call
    assert_equal Time.zone.local(2027, 2, 1, 20), dates.first.start_at
    assert_not dates.first.start_time_hidden?
    assert_predicate dates.last, :start_time_hidden?
    import("tba", "2027-02-02 12:00:00", "", show: 1)
    Merging::SyncFromImports.new.call
    assert_equal Time.zone.local(2027, 2, 2, 12), dates.last.start_at
    assert_not dates.last.start_time_hidden?
  end

  private

  def dates
    Event.where(artist_name: "Wintermarkt").order(:start_at)
  end

  def schema
    JSON.parse(css_select("script[type='application/ld+json']").first.content)
  end

  def import(id, time, info, show: 0, series_info: info, **extra)
    RawEventImport.create!(
      import_source: import_sources(:one), import_event_type: "easyticket", source_identifier: id,
      payload: {
        id: id, event_id: "winter", title_1: "Wintermarkt", date_time: time, **extra,
        loc_city: "Stuttgart", loc_name: "Halle", booking_info: info,
        ticket_url: "https://example.com/#{id}",
        data: { event: { show_event_time: show, info: series_info }, images: { winter: { large: "https://example.com/image.jpg" } } }
      }
    )
  end
end
