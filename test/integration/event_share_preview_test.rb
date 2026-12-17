require "test_helper"

class EventSharePreviewTest < ActionDispatch::IntegrationTest
  test "event links expose plain text in search and social preview metadata" do
    event = events(:published_one)
    event.update!(event_info: "<div>Live mit <strong>Mia &amp; Band</strong></div><p>Neue Tour<br>in Stuttgart.</p>")

    get event_url(event.slug)

    assert_response :success
    expected = "Live mit Mia & Band Neue Tour in Stuttgart."
    assert_select "meta[name='description'][content=?]", expected
    assert_select "meta[property='og:description'][content=?]", expected
    assert_select "meta[name='twitter:description'][content=?]", expected
    schema = css_select("script[type='application/ld+json']").map { |node| JSON.parse(node.text) }
    assert_equal expected, schema.find { |item| item["@type"] == "Event" }.fetch("description")
  end
end
