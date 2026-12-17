require "test_helper"

class EditorialImportOverridesTest < ActionDispatch::IntegrationTest
  setup do
    travel_to Time.zone.local(2026, 12, 1, 12)
    RawEventImport.delete_all
    sign_in_as(users(:one))
    @raw_import = RawEventImport.create!(
      import_source: import_sources(:two),
      import_event_type: "eventim",
      source_identifier: "editorial-overrides:2026-12-20",
      payload: {
        "eventid" => "editorial-overrides",
        "eventdate" => "2026-12-20",
        "eventtime" => "20:00",
        "eventplace" => "Stuttgart",
        "eventvenue" => "Im Wizemann",
        "eventname" => "Editorial Overrides Concert",
        "artistname" => "Editorial Overrides Band",
        "esid" => "editorial-overrides-series",
        "eventlink" => "https://tickets.example/imported",
        "pricecategory" => [ { "price" => "40", "inventory" => "buchbar" } ]
      }
    )
    Merging::SyncFromImports.new.call
    @event = Event.find_by!(artist_name: "Editorial Overrides Band")
  end

  test "keeps a series date and its appointments when later imports omit the series" do
    series = @event.event_series
    second_import = @raw_import.dup
    second_import.source_identifier = "editorial-overrides-second:2026-12-21"
    second_import.payload = @raw_import.payload.merge("eventid" => "editorial-overrides-second", "eventdate" => "2026-12-21")
    second_import.save!
    Merging::SyncFromImports.new.call
    second_event = series.events.where.not(id: @event.id).sole

    edit_event(series_card_date_override: "20.–21.12.26")
    @raw_import.update!(payload: @raw_import.payload.except("esid"))
    second_import.update!(payload: second_import.payload.except("esid"))
    2.times { Merging::SyncFromImports.new.call }

    [ @event, second_event ].each do |event|
      assert_equal "20.–21.12.26", event.reload.card_display_date
      assert_equal series.id, event.event_series_id
    end
    assert EventSeries.exists?(series.id)
  end

  test "keeps the edited series when its provider reference changes and still updates prices" do
    series = @event.event_series
    edit_event(series_card_date_override: "20.–21.12.26")
    @raw_import.update!(payload: @raw_import.payload.merge(
      "esid" => "replacement-series",
      "pricecategory" => [ { "price" => "45", "inventory" => "buchbar" } ]
    ))
    2.times { Merging::SyncFromImports.new.call }

    assert_equal "20.–21.12.26", @event.reload.card_display_date
    assert_equal series.id, @event.event_series_id
    assert_equal BigDecimal("45"), @event.min_price
    assert_equal "replacement-series", @event.source_snapshot.fetch("sources").sole.dig("event_series", "source_key")

    edit_event(series_card_date_override: " ")
    Merging::SyncFromImports.new.call

    assert_equal "replacement-series", @event.reload.event_series.source_key
    assert_equal "20.12.2026", @event.card_display_date
    assert_not EventSeries.exists?(series.id)
  end

  test "keeps an individual card date when a provider starts assigning a series" do
    @raw_import.update!(payload: @raw_import.payload.except("esid"))
    Merging::SyncFromImports.new.call
    assert_nil @event.reload.event_series_id
    edit_event(card_date_override: "20.–21.12.26")

    @raw_import.update!(payload: @raw_import.payload.merge("esid" => "new-series"))
    2.times { Merging::SyncFromImports.new.call }

    assert_equal "20.–21.12.26", @event.reload.card_display_date
    assert_nil @event.event_series_id

    edit_event(card_date_override: "")
    Merging::SyncFromImports.new.call
    assert_equal "new-series", @event.reload.event_series.source_key
  end

  test "unedited series still follow changed and missing provider references" do
    @raw_import.update!(payload: @raw_import.payload.merge("esid" => "replacement-series"))
    Merging::SyncFromImports.new.call
    assert_equal "replacement-series", @event.reload.event_series.source_key

    @raw_import.update!(payload: @raw_import.payload.except("esid"))
    Merging::SyncFromImports.new.call
    assert_nil @event.reload.event_series_id
  end

  test "keeps a corrected ticket link in the editor and public offer across repeated imports" do
    edit_event(ticket_url: "https://tickets.example/editorial-correction")
    @raw_import.update!(payload: @raw_import.payload.merge("eventlink" => "https://tickets.example/changed-import"))
    2.times { Merging::SyncFromImports.new.call }

    @event.reload
    assert_equal "https://tickets.example/editorial-correction", @event.public_ticket_offer.resolved_ticket_url
    assert_equal "https://tickets.example/changed-import", @event.imported_primary_ticket_offer.resolved_ticket_url
    assert_equal 1, @event.event_offers.where(source: "manual").count

    get backend_event_url(@event)
    assert_response :success
    assert_select "input[name='event[ticket_url]'][value='https://tickets.example/editorial-correction']"
  end

  private

  def edit_event(attributes)
    patch backend_event_url(@event), params: { event: attributes }
    assert_response :redirect
  end
end
