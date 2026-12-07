require "test_helper"
require "ostruct"
require "action_view/helpers/number_helper"

class Public::Events::ShowPresenterTest < ActiveSupport::TestCase
  FIXTURE_NOW = Time.zone.local(2026, 4, 15, 12, 0, 0)

  class FakeGenres
    def initialize(names)
      @names = names
    end

    def order(*)
      self
    end

    def pluck(*)
      @names
    end
  end

  class ViewContextStub
    include ActionView::Helpers::NumberHelper
    include Public::EventsHelper

    def event_image_source(image)
      image&.image_url || image&.source
    end

    def event_image_alt(image, event)
      image&.alt.presence || "#{event.artist_name} - #{event.title}"
    end

    def public_event_visibility_badges(_event)
      [ { label: "Published", css_class: "status-badge-published" } ]
    end

    def root_path
      "/"
    end

    def search_path(q:, **)
      "/search?q=#{q.tr(" ", "+")}"
    end

    def genre_lane_path(slug)
      "/#{slug}"
    end

    def event_source_label(source)
      source.to_s
    end

    def l(value, format:)
      value.strftime(format)
    end

    def rails_storage_proxy_url(file)
      "https://cdn.example.test/#{file}"
    end

    def optimized_event_image_url(image)
      "https://cdn.example.test/optimized/#{image.object_id}"
    end

    def presenter_logo_source(presenter, size: :detail)
      "/rails/active_storage/presenters/#{presenter.id}-#{size}"
    end

    def venue_logo_source(venue, size: :detail)
      "/rails/active_storage/venues/#{venue.id || 'new'}-#{size}"
    end

    def event_url(slug)
      "https://stuttgart-live.de/events/#{slug}"
    end
  end

  teardown do
    travel_back
    AppSetting.where(key: AppSetting::VENUE_DUPLICATE_MAPPINGS_KEY).delete_all
    AppSetting.reset_cache!
  end

  setup do
    travel_to FIXTURE_NOW
  end

  test "exposes hero, meta and navigation data" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      event_info: "A" * 200,
      start_at: Time.zone.local(2026, 6, 17, 20, 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      slug: "band-live",
      primary_source: "eventim"
    )

    presenter = build_presenter(event)

    assert_equal "Band – Live | 17.06.2026 | Im Wizemann, Stuttgart | STUTTGART LIVE", presenter.page_title
    assert_equal "Band – Live | 17.06.2026 | Im Wizemann, Stuttgart", presenter.meta_title
    assert_equal event.event_info.truncate(160), presenter.meta_description
    assert_equal "https://cdn.example.test/social.jpg", presenter.og_image_url
    assert_equal "https://stuttgart-live.de/events/band-live", presenter.canonical_url
    assert_equal "/", presenter.back_path
    assert_equal "eventim", presenter.primary_source_label
    assert_equal "event-detail-header event-detail-header-with-image", presenter.header_classes
    assert_equal "/hero-desktop.jpg", presenter.hero_desktop_image_source
    assert_equal "/hero-mobile.jpg", presenter.hero_mobile_image_source
    assert_equal "Band", presenter.hero_alt_text
    assert_equal "Bildquelle: Easy Ticket Service / Veranstalter", presenter.hero_image_credit
    assert_equal [ "Datum", "Beginn", "Ort" ], presenter.fact_items.map(&:label)
    assert_equal [ "Mittwoch, 17.06.2026", "20:00 Uhr", "Im Wizemann, Stuttgart" ], presenter.fact_items.map(&:value)
    assert_nil presenter.schedule_line
    assert_equal [ { label: "Published", css_class: "status-badge-published" } ], presenter.visibility_badges
  end

  test "meta descriptions use readable text from HTML without changing the event copy" do
    copy = "<div>Mia &amp; <strong>Band</strong></div><p>Live in Stuttgart.<br>Einlass&nbsp;ab 19 Uhr.</p><script>hidden()</script><style>.hidden{}</style>"
    event = build_event(artist_name: "Mia", title: "Live", event_info: copy)
    presenter = build_presenter(event)

    assert_equal "Mia & Band Live in Stuttgart. Einlass ab 19 Uhr.", presenter.meta_description
    assert_equal copy, event.event_info
  end

  test "meta descriptions truncate visible text after removing HTML" do
    event = build_event(event_info: "<div>#{'<strong>Musik</strong> ' * 40}</div>")

    assert_equal (("Musik " * 40).strip.truncate(160)), build_presenter(event).meta_description
  end

  test "meta descriptions separate text before block elements" do
    event = build_event(event_info: "Intro<div>Weitere Infos<p>Zum Konzert</p></div>")

    assert_equal "Intro Weitere Infos Zum Konzert", build_presenter(event).meta_description
  end

  test "empty HTML descriptions fall back to readable venue text" do
    event = build_event(event_info: "<div><br></div>", venue: "Test Venue")
    event.venue_record.description = "<p>Konzerte &amp; Kultur</p>"

    assert_equal "Konzerte & Kultur", build_presenter(event).meta_description
  end

  test "back path points to search results when the event was opened from search" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      slug: "band-live"
    )
    browse_state = Public::Events::BrowseState.new({ "q" => "Band Live" })

    presenter = build_presenter(event, browse_state: browse_state)

    assert_equal "/search?q=Band+Live", presenter.back_path
  end

  test "collects cta, links, genres and hero gallery items" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      start_at: Time.zone.local(2026, 6, 17, 20, 0),
      badge_text: "Fast ausverkauft",
      support: "Special Guest",
      homepage_url: "https://band.example",
      instagram_url: "https://instagram.example/band",
      facebook_url: "",
      youtube_url: "https://www.youtube.com/watch?v=demo",
      publish_slider_images_on_stuttgart_live: true
    )
    primary_offer = OpenStruct.new(
      resolved_ticket_url: "https://tickets.example/band",
      ticket_price_text: "39,00 €"
    )

    presenter = build_presenter(event, primary_offer: primary_offer)

    assert presenter.show_ticket_panel?
    assert presenter.show_ticket_link?
    assert_not presenter.show_sold_out_note?
    assert_not presenter.show_ticket_special_note?
    assert_equal "Fast ausverkauft", presenter.ticket_badge_text
    assert_equal "https://tickets.example/band", presenter.ticket_url
    assert_equal "39,00 €", presenter.ticket_price_text
    assert_equal [ "Pop", "Rock" ], presenter.genres
    assert_equal [ "Pop", "Rock" ], presenter.genre_tags
    assert_equal [ "Homepage", "Instagram" ], presenter.external_links.map(&:label)
    assert_equal [ "https://band.example", "https://instagram.example/band" ], presenter.external_links.map(&:url)
    assert_equal "https://www.youtube-nocookie.com/embed/demo", presenter.youtube_embed_url
    assert_equal "Special Guest", presenter.support_text
    assert presenter.has_media_block?
    assert presenter.has_secondary_content?
    assert_equal 1, presenter.slider_items.size
    assert_equal "/slide-1.jpg", presenter.slider_items.first.source
    assert_equal "Slide 1 Alt", presenter.slider_items.first.alt_text
    assert_equal "Live auf der Bühne", presenter.slider_items.first.caption
    assert_equal 1, presenter.hero_gallery_slides.size
    assert_not presenter.hero_gallery_rotates?
    assert_equal "/slide-1.jpg", presenter.hero_gallery_slides.first.desktop_source
    assert_nil presenter.hero_gallery_slides.first.mobile_source
    assert_equal "Slide 1 Alt", presenter.hero_gallery_slides.first.alt_text
    assert_nil presenter.hero_gallery_slides.first.caption
    assert_equal "© Live auf der Bühne", presenter.hero_gallery_slides.first.credit
  end

  test "uses the actual ticket host instead of the import source for provider label" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      start_at: Time.zone.local(2026, 6, 17, 20, 0)
    )
    primary_offer = OpenStruct.new(
      source: "eventim",
      resolved_ticket_url: "https://www.reservix.de/band",
      ticket_price_text: nil
    )

    presenter = build_presenter(event, primary_offer: primary_offer)

    assert_equal "Reservix", presenter.ticket_provider_label
  end

  test "recognizes ticket provider domains and their subdomains" do
    event = build_event(start_at: Time.zone.local(2026, 6, 17, 20, 0))

    {
      "https://easyticket.de/band" => "Easy Ticket",
      "https://partnershop.easyticket.de/band" => "Easy Ticket",
      "https://eventim.de/band" => "Eventim",
      "https://WWW.EVENTIM.DE/band" => "Eventim",
      "https://reservix.de/band" => "Reservix",
      "https://stuttgart.reservix.de/band" => "Reservix"
    }.each do |url, expected_provider|
      presenter = build_presenter(event, primary_offer: OpenStruct.new(source: "manual", resolved_ticket_url: url))

      assert_equal expected_provider, presenter.ticket_provider_label, url
      assert_equal url, presenter.ticket_url
    end
  end

  test "does not name a provider for unknown malformed or lookalike ticket targets" do
    event = build_event(start_at: Time.zone.local(2026, 6, 17, 20, 0))

    [
      "https://tickets.example/band",
      "https://easyticket.de.evil.test/band",
      "https://not-eventim.de/band",
      "https://reservix.de@tickets.example/band",
      "https://tickets.example/eventim.de",
      "not a valid easyticket.de URL",
      "/eventim.de/band",
      "https://",
      "mailto:info@eventim.de",
      "ftp://eventim.de/band"
    ].each do |url|
      presenter = build_presenter(event, primary_offer: OpenStruct.new(source: "eventim", resolved_ticket_url: url))

      assert_nil presenter.ticket_provider_label, url
      assert_equal url, presenter.ticket_url
    end
  end

  test "does not expose provider context without an available ticket link" do
    [ :past?, :public_canceled?, :public_sold_out? ].each do |unavailable_status|
      event = build_event(start_at: Time.zone.local(2026, 6, 17, 20, 0))
      event.define_singleton_method(unavailable_status) { true }
      presenter = build_presenter(event, primary_offer: OpenStruct.new(resolved_ticket_url: "https://eventim.de/band"))

      assert_nil presenter.ticket_provider_label, unavailable_status.to_s
      assert_nil presenter.ticket_url
    end

    assert_nil build_presenter(build_event).ticket_provider_label
  end

  test "detects provider label from manual ticket url" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      start_at: Time.zone.local(2026, 6, 17, 20, 0)
    )
    primary_offer = OpenStruct.new(
      source: "manual",
      resolved_ticket_url: "https://partnershop.easyticket.de/event/band-live",
      ticket_price_text: nil
    )

    presenter = build_presenter(event, primary_offer: primary_offer)

    assert_equal "Easy Ticket", presenter.ticket_provider_label
  end

  test "writes out price ranges in the ticket cta" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      start_at: Time.zone.local(2026, 6, 17, 20, 0),
      min_price: BigDecimal("35.96"),
      max_price: BigDecimal("59.90")
    )
    primary_offer = OpenStruct.new(
      resolved_ticket_url: "https://tickets.example/band",
      ticket_price_text: "ab 35,96€"
    )

    presenter = build_presenter(event, primary_offer: primary_offer)

    assert_equal "35,96 € bis 59,90 €", presenter.ticket_price_text
  end

  test "hides ticket cta for past events" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      start_at: 2.hours.ago
    )
    primary_offer = OpenStruct.new(
      resolved_ticket_url: "https://tickets.example/band",
      ticket_price_text: "39,00 €"
    )

    presenter = build_presenter(event, primary_offer: primary_offer)

    assert presenter.show_ticket_panel?
    assert presenter.show_expired_note?
    assert presenter.show_unavailable_note?
    assert_not presenter.show_ticket_link?
    assert_nil presenter.ticket_url
    assert_nil presenter.ticket_price_text
  end

  test "shows sold out badge and ticket special note without ticket link" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      start_at: Time.zone.local(2026, 6, 17, 20, 0),
      promoter_id: "99999",
      ticket_special_note: "Bitte beim Veranstalter nach Restkarten fragen"
    )
    event.define_singleton_method(:public_sold_out?) { true }
    event.define_singleton_method(:public_ticket_status_offer) { OpenStruct.new(sold_out?: true) }

    presenter = build_presenter(event, primary_offer: nil)

    assert presenter.show_ticket_panel?
    assert_not presenter.show_ticket_link?
    assert presenter.show_sold_out_note?
    assert presenter.show_ticket_special_note?
    assert_equal "Ausverkauft", presenter.sold_out_note_text
    assert_equal "Bitte beim Veranstalter nach Restkarten fragen", presenter.ticket_special_note_text
    assert_equal "Bitte beim Veranstalter nach Restkarten fragen", presenter.ticket_special_note
    assert_nil presenter.ticket_url
    assert_nil presenter.ticket_price_text
  end

  test "shows canceled note without ticket special note for canceled events without sold out status" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      start_at: Time.zone.local(2026, 6, 17, 20, 0),
      slug: "band-live-canceled"
    )
    event.define_singleton_method(:public_canceled?) { true }
    event.define_singleton_method(:public_sold_out?) { false }
    event.define_singleton_method(:public_ticket_status_label) { "Abgesagt" }
    event.define_singleton_method(:ticket_special_note) { "Bitte bei Tickets nachfragen" }

    presenter = build_presenter(event, primary_offer: nil)

    assert presenter.show_ticket_panel?
    assert presenter.show_canceled_note?
    assert presenter.show_unavailable_note?
    assert_not presenter.show_ticket_link?
    assert_not presenter.show_ticket_special_note?
    assert_equal "Abgesagt", presenter.sold_out_note_text
    schema = JSON.parse(presenter.schema_json_ld)
    assert_equal "https://stuttgart-live.de/events/band-live-canceled#event", schema["@id"]
    assert_equal "https://schema.org/EventCancelled", schema["eventStatus"]
    assert_equal "PerformingGroup", schema.dig("performer", "@type")
    assert_equal "Band", schema.dig("performer", "name")
  end

  test "shows canceled note with ticket special note for canceled sold out events" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      start_at: Time.zone.local(2026, 6, 17, 20, 0),
      slug: "band-live-canceled-sold-out",
      promoter_id: "99999",
      ticket_special_note: "Bitte bei Tickets nachfragen"
    )
    event.define_singleton_method(:public_canceled?) { true }
    event.define_singleton_method(:public_sold_out?) { false }
    event.define_singleton_method(:public_ticket_status_label) { "Abgesagt" }
    event.define_singleton_method(:public_ticket_status_offer) { OpenStruct.new(sold_out?: true) }

    presenter = build_presenter(event, primary_offer: nil)

    assert presenter.show_ticket_panel?
    assert presenter.show_canceled_note?
    assert presenter.show_unavailable_note?
    assert_not presenter.show_ticket_link?
    assert presenter.show_ticket_special_note?
    assert_equal "Abgesagt", presenter.sold_out_note_text
    assert_equal "Bitte bei Tickets nachfragen", presenter.ticket_special_note_text
  end

  test "exposes hero stage aspect ratio for editorial hero images" do
    event = build_event(artist_name: "Band", title: "Live")
    hero_image = EventImage.new(purpose: EventImage::PURPOSE_DETAIL_HERO)
    hero_image.define_singleton_method(:file) do
      OpenStruct.new(
        attached?: true,
        blob: OpenStruct.new(metadata: { "width" => 1200, "height" => 900 })
      )
    end

    event.define_singleton_method(:image_for) do |slot:, breakpoint:|
      case [ slot, breakpoint ]
      when [ :detail_hero, :desktop ]
        hero_image
      when [ :grid_default, :mobile ]
        OpenStruct.new(source: "easyticket", image_url: "/hero-mobile.jpg", alt: "Hero Mobile Alt")
      when [ :social_card, :desktop ]
        OpenStruct.new(image_url: "https://cdn.example.test/social.jpg")
      end
    end

    presenter = build_presenter(event)

    assert_equal "1200 / 900", presenter.hero_stage_aspect_ratio
    assert_equal "42.6667rem", presenter.hero_stage_max_width
  end

  test "exposes presenter logo source urls" do
    event = build_event(artist_name: "Band", title: "Live")
    presenter_record = Presenter.new(name: "SVG Presenter")
    presenter_record.id = 123
    presenter_record.logo.attach(create_svg_blob(filename: "presenter.svg"))
    event.define_singleton_method(:ordered_presenters) { [ presenter_record ] }

    presenter = build_presenter(event)

    assert_equal [ "/rails/active_storage/presenters/123-detail" ], presenter.presenters.map(&:logo_source)
  end

  test "uses llm enrichment as fallback for detail content" do
    event = build_event(
      artist_name: "Band",
      title: "",
      event_info: "",
      homepage_url: "",
      instagram_url: "",
      facebook_url: "",
      youtube_url: "",
      venue: "Im Wizemann"
    )

    event.build_llm_enrichment(
      event_description: "LLM Event- und Artist-Beschreibung",
      venue_description: "LLM Venue Beschreibung",
      homepage_link: "https://llm-homepage.example",
      instagram_link: "https://instagram.example/llm-band",
      facebook_link: "https://facebook.example/llm-band",
      youtube_link: "https://www.youtube.com/watch?v=fallback",
      model: "gpt-test",
      prompt_version: "v1",
      raw_response: {}
    )
    event.define_singleton_method(:sub_genres) { FakeGenres.new([ "Indie", "Rock" ]) }
    event.venue_record.description = "Venue Modell Beschreibung"

    presenter = build_presenter(event)

    assert_nil presenter.display_title
    assert_equal "Band", presenter.display_headline
    assert_equal "LLM Event- und Artist-Beschreibung", presenter.primary_description
    assert_equal "Venue Modell Beschreibung", presenter.venue_description
    assert_equal [ "Homepage", "Instagram", "Facebook", "YouTube" ], presenter.external_links.map(&:label)
    assert_equal [
      "https://llm-homepage.example",
      "https://instagram.example/llm-band",
      "https://facebook.example/llm-band",
      "https://www.youtube.com/watch?v=fallback"
    ], presenter.external_links.map(&:url)
    assert_equal "https://www.youtube-nocookie.com/embed/fallback", presenter.youtube_embed_url
    assert_equal [ "Pop", "Rock" ], presenter.genre_tags
    assert_equal [ "Indie", "Rock" ], presenter.sub_genre_tags
    assert_equal [ "Pop", "Rock", "Indie" ], presenter.detail_genres
    assert_equal "Im Wizemann", presenter.venue_info.name
    assert_not presenter.venue_vvs_ticket?
  end

  test "uses canonical venue for detail location and venue info" do
    canonical = Venue.create!(
      name: "Liederhalle Beethoven-Saal",
      address: "Berliner Platz 1, Stuttgart",
      external_url: "https://liederhalle.example"
    )
    alias_venue = Venue.create!(name: "Liederhalle Beethovensaal")
    configure_venue_duplicate_mapping(alias_name: alias_venue.name, canonical_name: canonical.name)
    event = build_event(
      artist_name: "Band",
      title: "Live",
      city: "Stuttgart",
      venue_record: alias_venue
    )

    presenter = build_presenter(event)

    assert_equal "Liederhalle Beethoven-Saal, Stuttgart", presenter.send(:venue_location)
    assert_equal "Liederhalle Beethoven-Saal", presenter.venue_info.name
    assert_equal "Berliner Platz 1, Stuttgart", presenter.venue_info.address
    assert_equal "https://liederhalle.example", presenter.venue_info.external_url
  end

  test "exposes VVS ticket flag from canonical venue" do
    canonical = Venue.create!(name: "Liederhalle Beethoven-Saal", vvs_ticket: true)
    alias_venue = Venue.create!(name: "KKL Beethoven-Saal Stuttgart")
    configure_venue_duplicate_mapping(alias_name: alias_venue.name, canonical_name: canonical.name)
    event = build_event(venue_record: alias_venue)

    presenter = build_presenter(event)

    assert presenter.venue_vvs_ticket?
    assert presenter.show_venue_section?
  end

  test "adds youtube fallback link when url is not embeddable" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      youtube_url: "https://www.youtube.com/@BandChannel"
    )
    event.define_singleton_method(:slider_images) { [] }

    presenter = build_presenter(event)

    assert_nil presenter.youtube_embed_url
    assert_equal [ "YouTube" ], presenter.external_links.map(&:label)
    assert_equal "https://www.youtube.com/@BandChannel", presenter.external_links.first.url
    assert_not presenter.has_media_block?
  end

  test "adds llm youtube link while embedding event youtube url" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      youtube_url: "https://www.youtube.com/watch?v=embedded"
    )
    event.build_llm_enrichment(
      youtube_link: "https://www.youtube.com/@BandChannel",
      model: "gpt-test",
      prompt_version: "v1",
      raw_response: {}
    )

    presenter = build_presenter(event)

    assert_equal "https://www.youtube-nocookie.com/embed/embedded", presenter.youtube_embed_url
    assert_equal [ "YouTube" ], presenter.external_links.map(&:label)
    assert_equal "https://www.youtube.com/@BandChannel", presenter.external_links.first.url
  end

  test "builds static hero gallery when no slider images exist" do
    event = build_event(artist_name: "Band", title: "Live")
    event.define_singleton_method(:slider_images) { [] }

    presenter = build_presenter(event)

    assert_equal 1, presenter.hero_gallery_slides.size
    assert_not presenter.hero_gallery_rotates?
    assert_equal "/hero-desktop.jpg", presenter.hero_gallery_slides.first.desktop_source
  end

  test "does not expose slider items when stuttgart live slider publishing is disabled" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      publish_slider_images_on_stuttgart_live: false
    )

    presenter = build_presenter(event)

    assert_empty presenter.slider_items
    assert_equal 1, presenter.hero_gallery_slides.size
    assert_not presenter.hero_gallery_rotates?
  end

  test "does not expose slider items when stuttgart live slider publishing is unset" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      publish_slider_images_on_stuttgart_live: nil
    )

    presenter = build_presenter(event)

    assert_empty presenter.slider_items
  end

  test "hides duplicate title lines and deduplicates repeated paragraphs" do
    event = build_event(
      artist_name: "Kuult",
      title: "Kuult",
      event_info: "Fallschirmvertrauen - Tour 2026\n\nFallschirmvertrauen - Tour 2026"
    )

    presenter = build_presenter(event)

    assert_equal "Kuult", presenter.display_headline
    assert_equal "Kuult", presenter.display_title
    assert_not presenter.show_distinct_title?
    assert_equal "Fallschirmvertrauen - Tour 2026", presenter.primary_description
  end

  test "does not duplicate city when venue already includes it" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      venue: "Im Wizemann (Halle) Stuttgart",
      city: "Stuttgart"
    )

    presenter = build_presenter(event)

    assert_equal "Im Wizemann (Halle) Stuttgart", presenter.send(:venue_location)
  end

  test "uses loaded genres without extra queries" do
    event = events(:published_one)
    loaded_event = Event.includes(:genres).find(event.id)
    presenter = Public::Events::ShowPresenter.new(
      loaded_event,
      primary_offer: nil,
      browse_state: Public::Events::BrowseState.new({}),
      view_context: ViewContextStub.new
    )

    queries = capture_sql_queries { assert_equal [ "Rock & Alternative" ], presenter.genres }

    assert_equal 0, queries
  end

  test "builds genre tag links from genre slugs" do
    event = events(:published_one)
    event.genres = [ genres(:pop), genres(:rock) ]
    presenter = Public::Events::ShowPresenter.new(
      Event.includes(:genres).find(event.id),
      primary_offer: nil,
      browse_state: Public::Events::BrowseState.new({}),
      view_context: ViewContextStub.new
    )

    assert_equal [
      Public::Events::ShowPresenter::GenreTag.new(label: "Pop, Indie & Singer-Songwriter", url: "/pop-indie-singer-songwriter"),
      Public::Events::ShowPresenter::GenreTag.new(label: "Rock & Alternative", url: "/rock-alternative")
    ], presenter.genre_tag_links
  end

  private

  def build_presenter(event, primary_offer: nil, browse_state: Public::Events::BrowseState.new({}))
    Public::Events::ShowPresenter.new(
      event,
      primary_offer: primary_offer,
      browse_state: browse_state,
      view_context: ViewContextStub.new
    )
  end

  test "uses editorial hero sub text as copyright credit" do
    event = build_event(
      artist_name: "Band",
      title: "Live",
      start_at: Time.zone.local(2026, 6, 17, 20, 0)
    )

    hero_image = EventImage.new(purpose: EventImage::PURPOSE_DETAIL_HERO, sub_text: "Foto Max Mustermann")
    event.define_singleton_method(:image_for) do |slot:, breakpoint:|
      case [ slot, breakpoint ]
      when [ :detail_hero, :desktop ], [ :grid_default, :mobile ]
        hero_image
      when [ :social_card, :desktop ]
        OpenStruct.new(image_url: "https://cdn.example.test/social.jpg")
      end
    end

    presenter = build_presenter(event)

    assert_equal "Band", presenter.hero_alt_text
    assert_equal "© Foto Max Mustermann", presenter.hero_image_credit
  end

  test "uses source-specific default credit for import images" do
    {
      "easyticket" => "Bildquelle: Easy Ticket Service / Veranstalter",
      "eventim" => "Bildquelle: Eventim / Veranstalter",
      "reservix" => "Bildquelle: Reservix / Veranstalter"
    }.each do |source, expected_credit|
      event = build_event(artist_name: "Band", title: "Live")

      event.define_singleton_method(:image_for) do |slot:, breakpoint:|
        case [ slot, breakpoint ]
        when [ :social_card, :desktop ]
          OpenStruct.new(image_url: "https://cdn.example.test/social.jpg")
        when [ :detail_hero, :desktop ], [ :grid_default, :mobile ]
          OpenStruct.new(source: source, image_url: "/hero.jpg", alt: "Hero Alt")
        end
      end

      presenter = build_presenter(event)

      assert_equal expected_credit, presenter.hero_image_credit
    end
  end

  def build_event(**attributes)
    event = Event.new(attributes)

    event.define_singleton_method(:image_for) do |slot:, breakpoint:|
      case [ slot, breakpoint ]
      when [ :social_card, :desktop ]
        OpenStruct.new(image_url: "https://cdn.example.test/social.jpg")
      when [ :detail_hero, :desktop ]
        OpenStruct.new(source: "easyticket", image_url: "/hero-desktop.jpg", alt: "Hero Alt")
      when [ :grid_default, :mobile ]
        OpenStruct.new(source: "easyticket", image_url: "/hero-mobile.jpg", alt: "Hero Mobile Alt")
      end
    end

    event.define_singleton_method(:slider_images) do
      [
        OpenStruct.new(source: "/slide-1.jpg", alt: "Slide 1 Alt", sub_text: "Live auf der Bühne"),
        OpenStruct.new(source: nil, alt: "Ohne Bild", sub_text: "Wird ignoriert")
      ]
    end

    event.define_singleton_method(:genres) do
      FakeGenres.new([ "Pop", "Rock" ])
    end

    event
  end

  def capture_sql_queries
    queries = 0
    callback = lambda do |_name, _start, _finish, _id, payload|
      sql = payload[:sql].to_s
      next if payload[:name] == "SCHEMA"
      next if payload[:cached]
      next if sql.match?(/\A(?:BEGIN|COMMIT|ROLLBACK|SAVEPOINT|RELEASE)/)

      queries += 1
    end

    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") do
      yield
    end

    queries
  end

  def create_svg_blob(filename:)
    ActiveStorage::Blob.create_and_upload!(
      io: StringIO.new(<<~SVG),
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16">
          <rect width="16" height="16" fill="#000"/>
        </svg>
      SVG
      filename:,
      content_type: "image/svg+xml"
    )
  end

  def configure_venue_duplicate_mapping(alias_name:, canonical_name:)
    AppSetting.create!(
      key: AppSetting::VENUE_DUPLICATE_MAPPINGS_KEY,
      value: [
        {
          "alias" => alias_name,
          "canonical" => canonical_name,
          "alias_key" => Venue.match_key(alias_name),
          "canonical_key" => Venue.match_key(canonical_name)
        }
      ]
    )
    AppSetting.reset_cache!
  end
end
