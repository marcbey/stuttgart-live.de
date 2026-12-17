require "test_helper"

class EventBanderoleTest < ActionDispatch::IntegrationTest
  setup do
    RawEventImport.delete_all
    @raw_import = RawEventImport.create!(
      import_source: import_sources(:one),
      import_event_type: "easyticket",
      source_identifier: "manual-banderole:2027-12-03",
      payload: {
        "event_id" => "manual-banderole",
        "date_time" => "2027-12-03 20:00:00",
        "loc_city" => "Stuttgart",
        "loc_name" => "Im Wizemann",
        "title_1" => "Banderole Test Artist",
        "title_2" => "Banderole Test Concert",
        "discount" => { "label" => "Rabatt-Text" }
      }
    )
    sign_in_as(users(:one))
  end

  test "new imported events do not use provider labels as banderoles" do
    Merging::SyncFromImports.new.call

    assert_nil imported_event.badge_text
  end

  test "even explicit provider badges are not editorial banderoles" do
    @raw_import.update!(payload: @raw_import.payload.merge("badge_text" => "Anbieteraktion"))

    Merging::SyncFromImports.new.call

    assert_nil imported_event.badge_text
  end

  test "manually saved banderoles survive repeated imports" do
    Merging::SyncFromImports.new.call
    event = imported_event

    patch backend_event_url(event), params: { event: { badge_text: "Tickets an der Abendkasse" } }
    assert_response :redirect
    assert_equal "Tickets an der Abendkasse", event.reload.badge_text

    2.times { Merging::SyncFromImports.new.call }

    assert_equal "Tickets an der Abendkasse", event.reload.badge_text
  end

  test "banderoles cleared in the backend stay empty after repeated imports" do
    Merging::SyncFromImports.new.call
    event = imported_event
    event.update!(badge_text: "Rabatt-Text")

    patch backend_event_url(event), params: { event: { badge_text: "" } }
    assert_response :redirect
    assert_nil event.reload.badge_text

    2.times { Merging::SyncFromImports.new.call }

    assert_nil event.reload.badge_text
  end

  private

  def imported_event
    Event.find_by!(artist_name: "Banderole Test Artist")
  end
end
