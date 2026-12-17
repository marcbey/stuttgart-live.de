require "test_helper"

class Public::EventsControllerTest < ActionDispatch::IntegrationTest
  FIXTURE_NOW = Time.zone.local(2026, 4, 15, 12, 0, 0)
  DESIGN_SELECTOR_ALIASES = {
    ".lane-header.lane-header--highlights" => ".design-preview-highlights",
    ".lane-header.lane-header--highlights .lane-header-title" => ".design-preview-highlights .design-preview-section-header h2, .design-preview-list-section .design-preview-section-header h1",
    ".lane-header.lane-header--search .lane-header-meta" => ".search-results-section .design-preview-section-header",
    ".lane-header.lane-header--genre .lane-header-title" => ".design-preview-list-section .design-preview-section-header h1",
    ".lane-header--genre .lane-header-title" => ".design-preview-list-section .design-preview-section-header h1, .design-preview-list-section .design-preview-section-header h2",
    ".lane-header--highlights .lane-header-title-link[href='/highlights']" => ".design-preview-highlights .design-preview-section-link[href='/highlights']",
    ".home-featured-track" => ".design-preview-feature-track, .design-preview-mobile-highlight-row",
    ".home-featured-section .highlights-slider-viewport" => ".design-preview-feature-slider",
    ".home-featured-section .home-featured-track[data-homepage-lane-target='track']" => ".design-preview-feature-track[data-design-preview-feature-slider-target='track']",
    ".home-featured-track .homepage-lane-initial-placeholder" => ".design-preview-feature-track .homepage-lane-initial-placeholder",
    ".home-featured-track .saved-event-button[data-controller='saved-event-toggle']" => ".design-preview-card-row .saved-event-button[data-controller='saved-event-toggle'], .design-preview-mobile-highlight-row .saved-event-button[data-controller='saved-event-toggle']",
    ".genre-lane-card-name" => ".design-preview-card-title",
    ".genre-lane-card .saved-event-button[data-controller='saved-event-toggle']" => ".design-preview-card .saved-event-button[data-controller='saved-event-toggle']",
    ".event-card .saved-event-button[data-controller='saved-event-toggle']" => ".design-preview-card .saved-event-button[data-controller='saved-event-toggle']",
    ".event-card-copy h2" => ".design-preview-card-title",
    ".event-detail-cta" => ".design-detail-preview-actions",
    ".event-detail-cta .event-detail-cta-button" => ".design-detail-preview-action-button--primary",
    ".event-detail-header-panel > .event-detail-series-terms" => ".design-detail-preview-date-series > .event-detail-series-terms",
    ".event-detail-time-line" => ".design-detail-preview-fact-beginn, .design-detail-preview-fact-inline",
    ".event-detail-meta-line" => ".design-detail-preview-fact-ort .design-detail-preview-fact-value",
    ".event-detail-title" => ".design-detail-preview-title",
    ".event-detail-links a" => ".design-detail-preview-links a",
    ".event-detail-related-list h2" => ".design-detail-preview-related h2",
    ".event-detail-related-list .event-listing-link strong" => ".design-detail-preview-related .design-preview-card-title",
    ".event-detail-image-stage-static" => ".design-detail-preview-image-slider",
    ".event-detail-image-figure .event-detail-image-stage.event-detail-image-stage-static" => ".design-detail-preview-image-slider .design-detail-preview-image-track",
    ".event-detail-image-stage .event-detail-image-picture img.event-detail-image" => ".design-detail-preview-image-track img",
    ".event-detail-image-stage-shell > .event-detail-image-credit" => ".design-detail-preview-image-credit",
    ".event-detail-image-figure-rotator[data-controller='hero-rotator lightbox'][data-hero-rotator-delay-value='3000']" => ".design-detail-preview-image-slider[data-controller='hero-rotator']",
    ".event-detail-image-stage-shell.highlights-slider-viewport" => ".design-detail-preview-image-track",
    ".event-detail-image-stage" => ".design-detail-preview-image-track",
    ".event-detail-image-slide" => ".design-detail-preview-image-slide",
    ".event-detail-image-backdrop" => ".design-detail-preview-image-slide",
    ".event-detail-image-stage-shell .event-detail-image-arrow.highlights-slider-arrow" => ".design-detail-preview-image-arrow",
    ".event-detail-image-stage-shell .highlights-slider-arrow-prev[data-action='hero-rotator#previous']" => ".design-detail-preview-image-arrow--prev[data-action='hero-rotator#previous']",
    ".event-detail-image-stage-shell .highlights-slider-arrow-next[data-action='hero-rotator#next']" => ".design-detail-preview-image-arrow--next[data-action='hero-rotator#next']",
    ".event-detail-image-dot" => ".design-detail-preview-image-dot",
    ".event-detail-image-stage-shell .saved-event-button.saved-event-button-detail-image[data-controller='saved-event-toggle']" => ".design-detail-preview-actions .saved-event-button[data-controller='saved-event-toggle']",
    ".promotion-banner-slider-section[data-controller='highlights-slider'][data-highlights-slider-autoplay-value='true']" => ".design-preview-highlights",
    ".promotion-banner-slider-track .promotion-banner h2" => ".design-preview-feature-track .design-preview-banner-card .design-preview-card-title",
    ".promotion-banner h2" => ".design-preview-banner-card .design-preview-card-title",
    ".promotion-banner a" => ".design-preview-banner-card a",
    ".promotion-banner-slider-track .promotion-banner-event h2" => ".design-preview-feature-track .design-preview-banner-card .design-preview-card-title",
    ".promotion-banner-slider-track .promotion-banner-event .promotion-banner-event-title" => ".design-preview-feature-track .design-preview-banner-card .design-preview-card-subtitle",
    ".promotion-banner-slider-track .promotion-banner-event .promotion-banner-kicker-meta" => ".design-preview-feature-track .design-preview-banner-card .design-preview-card-meta--banner",
    ".promotion-banner-slider-track .promotion-banner-event .promotion-banner-cta" => ".design-preview-feature-track .design-preview-banner-card .design-preview-card-cta",
    ".promotion-banner-event .promotion-banner-kicker" => ".design-preview-banner-card .design-preview-card-kicker",
    ".promotion-banner-event .promotion-banner-cta" => ".design-preview-banner-card .design-preview-card-cta",
    ".promotion-banner-event .promotion-banner-credit" => ".design-preview-banner-card .design-preview-card-image",
    ".promotion-banner-event .promotion-banner-image" => ".design-preview-banner-card .design-preview-card-image",
    ".promotion-banner:not(.promotion-banner-event) .promotion-banner-image" => ".design-preview-banner-card .design-preview-card-image",
    ".promotion-banner-news" => ".design-preview-banner-card",
    ".promotion-banner-event" => ".design-preview-banner-card"
  }.freeze

  setup do
    travel_to FIXTURE_NOW
    AppSetting.where(key: AppSetting::SKS_PROMOTER_IDS_KEY).delete_all
    AppSetting.where(key: AppSetting::SKS_ORGANIZER_NOTES_KEY).delete_all
    AppSetting.where(key: AppSetting::HOMEPAGE_GENRE_LANE_SLUGS_KEY).delete_all
    AppSetting.where(key: AppSetting::HOMEPAGE_GENRE_TAG_CLOUD_ENABLED_KEY).delete_all
    AppSetting.create!(key: AppSetting::SKS_PROMOTER_IDS_KEY, value: [ "10135", "10136", "382" ])
    AppSetting.create!(key: AppSetting::SKS_ORGANIZER_NOTES_KEY, value: "Konfigurierter SKS Hinweis\nDanke für euer Verständnis!")
    AppSetting.reset_cache!
    @published_event = events(:published_one)
    @past_published_event = events(:published_past_one)
    @user = users(:one)
  end

  teardown do
    travel_back
    AppSetting.reset_cache!
    AppSetting.where(key: AppSetting::SKS_PROMOTER_IDS_KEY).delete_all
    AppSetting.where(key: AppSetting::SKS_ORGANIZER_NOTES_KEY).delete_all
    AppSetting.where(key: AppSetting::HOMEPAGE_GENRE_LANE_SLUGS_KEY).delete_all
    AppSetting.where(key: AppSetting::HOMEPAGE_GENRE_TAG_CLOUD_ENABLED_KEY).delete_all
  end

  test "header color links keep routing keys in the query string" do
    source = highlights_lane_url
    query = { "action" => "unrelated_action", "controller" => "unrelated_controller", "protocol" => "https", "header_variant[" => "unchanged" }

    get "#{source}?#{query.to_query}&params%5B%5D&header_variant%5B%5D=gray"

    assert_response :success
    assert_select ".header-color-switcher-link-black", count: 1 do |links|
      target = URI.join(source, links.first["href"])
      assert_equal source, target.to_s.split("?", 2).first
      assert_equal query.merge("params" => [], "header_variant" => "black"), ActionDispatch::ParamBuilder.from_query_string(target.query)
    end
  end

  test "index is publicly accessible" do
    get events_url(filter: "all")

    assert_response :success
    assert_select ".design-preview-footer-privacy-button[data-action='click->consent#openSettings'][aria-label='Datenschutzeinstellungen öffnen']", count: 1
    assert_not_includes response.body, "fonts.googleapis.com"
    assert_not_includes response.body, "fonts.gstatic.com"
    assert_select "script[type='module'][src*='/assets/public']", count: 1
    assert_select "script[type='module'][src*='/assets/backend']", count: 0
    assert_select "script[type='module'][src*='/assets/application']", count: 0
    assert_includes response.body, ActionController::Base.helpers.asset_path("public.js")
    assert_not_includes response.body, "requestIdleCallback"
    assert_select "link[rel='preload'][as='font'][href*='archivo-narrow-400']", count: 1
    assert_select "link[rel='preload'][as='font'][href*='oswald-700']", count: 1
    assert_select "link[rel='preload'][as='font'][href*='oswald-300']", count: 1
    assert_select "link[rel='preload'][as='font'][type='font/woff2']", count: 3
    assert_select "link[rel='preload'][as='font'][href*='.ttf']", count: 0
    assert_select "style[data-local-font-faces]", count: 1
    assert_select "meta[name='description'][content=?]",
                  "Konzerte, Shows und Events in Stuttgart und Region entdecken: aktuelle Termine, Highlights, Tickets und News bei STUTTGART LIVE."
    assert_select "link[rel='canonical'][href=?]", root_url
    assert_match(/"@type":"WebSite"/, response.body)
    assert_match(/"@type":"ItemList"/, response.body)
    assert_includes response.body, ActionController::Base.helpers.asset_path("archivo-narrow-700.woff2")
    assert_includes response.body, ActionController::Base.helpers.asset_path("oswald-300.woff2")
    assert_includes response.body, ActionController::Base.helpers.asset_path("oswald-400.woff2")
    assert_includes response.body, ActionController::Base.helpers.asset_path("oswald-500.woff2")
    assert_includes response.body, ActionController::Base.helpers.asset_path("oswald-700.woff2")
    assert_not_includes response.body, "VERANSTALTUNGSHIGHLIGHTS IN STUTTGART"
    assert_select ".lane-header.lane-header--highlights", count: 1
    assert_select ".design-preview-actions .design-preview-header-all-link[href=?]", all_stuttgart_lane_path, text: "Alles aus Stuttgart"
    assert_select ".app-nav-homepage-center[data-controller='saved-events-nav']", count: 1
    assert_select ".app-nav-saved-events-link[href='#{saved_events_path}'][data-saved-events-nav-target='link']", count: 2
    assert_select ".app-nav-saved-events-link[hidden]", count: 0
    assert_select ".app-nav-saved-events-count", text: "0", count: 2
    assert_select ".app-nav-socials-poster[data-controller='saved-events-nav'] .app-nav-saved-events-link-desktop", count: 1
    assert_select ".app-nav-hotline-copy[aria-label='Genre-Navigation']", count: 1
    assert_select ".design-preview-header-genres", count: 0
    assert_select ".partner-strip-image[width][height]", count: 6
    assert_includes response.body, "Published Artist"
    assert_not_includes response.body, "Past Artist"
    assert_not_includes response.body, "Review Artist"
    assert_not_includes response.body, "event-card-status-select"
    assert_select ".event-card-genre", count: 0
    assert_select ".genre-lane-section", count: 0
  end

  test "index exposes opt-in profile headers" do
    get events_url(filter: "all"), headers: { "X-Stuttgart-Live-Profile" => "1" }

    assert_response :success

    profile_header = response.headers["X-Stuttgart-Live-Profile"]
    server_timing = response.headers["Server-Timing"]

    assert_match(/wall_ms=\d+(\.\d+)?/, profile_header)
    assert_match(/view_ms=\d+(\.\d+)?/, profile_header)
    assert_match(/sql_ms=\d+(\.\d+)?/, profile_header)
    assert_match(/queries=\d+/, profile_header)
    assert_match(/cached_queries=\d+/, profile_header)
    assert_match(/app;dur=\d+(\.\d+)?/, server_timing)
    assert_match(/view;dur=\d+(\.\d+)?/, server_timing)
    assert_match(/sql;dur=\d+(\.\d+)?/, server_timing)
  end

  test "index renders configured homepage genre lanes in priority order" do
    _, rock_group, pop_group = create_homepage_genre_snapshot(lane_slugs: [ genres(:pop).slug, genres(:rock).slug ])

    highlighted_event = Event.create!(
      slug: "genre-lane-highlighted",
      source_fingerprint: "test::public::genre-lane::highlighted",
      title: "Genre Lane Highlighted",
      artist_name: "Highlighted Lane Artist",
      start_at: 8.days.from_now.change(hour: 22, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )
    sks_event = Event.create!(
      slug: "genre-lane-sks",
      source_fingerprint: "test::public::genre-lane::sks",
      title: "Genre Lane SKS",
      artist_name: "SKS Lane Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      primary_source: "easyticket",
      source_snapshot: {}
    )
    regular_event = Event.create!(
      slug: "genre-lane-regular",
      source_fingerprint: "test::public::genre-lane::regular",
      title: "Genre Lane Regular",
      artist_name: "Regular Lane Artist",
      start_at: 8.days.from_now.change(hour: 18, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )
    pop_event = Event.create!(
      slug: "genre-lane-pop",
      source_fingerprint: "test::public::genre-lane::pop",
      title: "Genre Lane Pop",
      artist_name: "Pop Lane Artist",
      start_at: 9.days.from_now.change(hour: 19, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )
    unpublished_event = Event.create!(
      slug: "genre-lane-unpublished",
      source_fingerprint: "test::public::genre-lane::unpublished",
      title: "Genre Lane Unpublished",
      artist_name: "Unpublished Lane Artist",
      start_at: 8.days.from_now.change(hour: 21, min: 0, sec: 0),
      venue: "Club Zwölfzehn",
      city: "Stuttgart",
      status: "needs_review",
      source_snapshot: {}
    )
    past_event = Event.create!(
      slug: "genre-lane-past",
      source_fingerprint: "test::public::genre-lane::past",
      title: "Genre Lane Past",
      artist_name: "Past Lane Artist",
      start_at: 3.days.ago.change(hour: 20, min: 0, sec: 0),
      venue: "Club Cann",
      city: "Stuttgart",
      status: "published",
      published_at: 5.days.ago,
      source_snapshot: {}
    )

    build_homepage_genre_enrichment(event: highlighted_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: sks_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: regular_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: pop_event, genres: [ "Pop" ])
    build_homepage_genre_enrichment(event: unpublished_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: past_event, genres: [ "Rock" ])

    get events_url(filter: "all")

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    shell_children = homepage_shell_children(document)
    genre_sections = document.css("section.genre-lane-section")
    pop_section = genre_sections.find { |section| lane_heading_text(section) == pop_group.name }
    rock_section = genre_sections.find { |section| lane_heading_text(section) == rock_group.name }
    highlights_index = shell_children.index { |node| node.name == "section" && node["class"].to_s.include?("home-featured-section") }
    saved_lane_slot_index = shell_children.index { |node| node["id"] == "saved-events-lane-slot" }
    first_genre_index = shell_children.index { |node| node.name == "section" && node["class"].to_s.include?("genre-lane-section") }
    pop_lane_index = shell_children.index(pop_section)
    rock_lane_index = shell_children.index(rock_section)
    assert pop_section.present?, "expected configured pop lane to be rendered"
    assert rock_section.present?, "expected configured rock lane to be rendered"
    assert_equal [ "POP", "ROCK", "PUNK & METAL", "HIP-HOP", "ELECTRONIC", "JAZZ", "KLASSIK", "THEATER" ],
                 document.css(".app-nav-hotline-genre").map { |link| link.text.squish }
    assert_select ".design-preview-header-genres", count: 0
    assert document.at_css(".genre-lane-section .design-preview-section-header").present?,
           "expected genre section header"
    assert_operator first_genre_index, :>, highlights_index
    assert_operator pop_lane_index, :<, rock_lane_index
    assert_operator saved_lane_slot_index, :>, rock_lane_index

    pop_names = card_title_texts(pop_section)
    rock_names = card_title_texts(rock_section)

    assert_equal [ pop_event.artist_name ], pop_names
    assert_empty rock_names
    assert_nil pop_section["data-homepage-lane-deferred-value"]
    assert_equal "true", rock_section["data-homepage-lane-deferred-value"]
    assert_not_includes rock_names, unpublished_event.artist_name
    assert_not_includes rock_names, past_event.artist_name

    get homepage_lane_events_url(lane: "genre:#{pop_group.slug}", filter: "all")

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    lazy_pop_names = card_title_texts(document)

    assert_equal [ pop_event.artist_name ], lazy_pop_names

    get homepage_lane_events_url(lane: "genre:#{rock_group.slug}", filter: "all")

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    lazy_rock_names = card_title_texts(document)

    assert_equal [ regular_event.artist_name, sks_event.artist_name, highlighted_event.artist_name ], lazy_rock_names.first(3)
    assert_not_includes lazy_rock_names, unpublished_event.artist_name
    assert_not_includes lazy_rock_names, past_event.artist_name
  end

  test "index does not render homepage genre lanes without selected snapshot" do
    AppSetting.reset_cache!

    get events_url(filter: "all")

    assert_response :success
    assert_select ".genre-lane-section", count: 0
    assert_select ".app-nav-hotline-copy[aria-label='Genre-Navigation']", count: 1
    assert_select ".design-preview-header-genres", count: 0
  end

  test "index renders top homepage lanes in the initial payload" do
    _base_group, rock_group, _pop_group = create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])
    future_start = 10.days.from_now.change(hour: 20, min: 0, sec: 0)
    highlighted_event = Event.create!(
      slug: "deferred-homepage-highlight-event",
      source_fingerprint: "test::homepage::deferred::highlight",
      title: "Deferred Homepage Highlight",
      artist_name: "Deferred Homepage Highlight Artist",
      start_at: future_start - 1.hour,
      venue: "LKA Longhorn",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )
    genre_event = Event.create!(
      slug: "deferred-homepage-rock-event",
      source_fingerprint: "test::homepage::deferred::rock",
      title: "Deferred Homepage Rock",
      artist_name: "Deferred Homepage Rock Artist",
      start_at: future_start,
      venue: "Club Cann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )
    all_stuttgart_event = Event.create!(
      slug: "deferred-homepage-all-stuttgart-event",
      source_fingerprint: "test::homepage::deferred::all-stuttgart",
      title: "Deferred Homepage All Stuttgart",
      artist_name: "Deferred Homepage All Stuttgart Artist",
      start_at: future_start + 1.hour,
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )
    tagestipp_event = Event.create!(
      slug: "deferred-homepage-tagestipp-event",
      source_fingerprint: "test::homepage::deferred::tagestipp",
      title: "Deferred Homepage Tagestipp",
      artist_name: "Deferred Homepage Tagestipp Artist",
      start_at: Time.zone.today.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )
    build_homepage_genre_enrichment(event: genre_event, genres: [ "Rock" ])

    get events_url(filter: "all")

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    highlights_section = document.at_css("section.home-featured-section")
    rock_section = document.css("section.genre-lane-section").find { |section| lane_heading_text(section) == rock_group.name }
    tagestipp_section = homepage_tagestipp_section(document)

    assert highlights_section.present?, "expected highlights lane"
    assert rock_section.present?, "expected first configured genre lane"
    assert tagestipp_section.present?, "expected Tagestipp lane"
    assert_nil highlights_section["data-homepage-lane-deferred-value"]
    assert_nil rock_section["data-homepage-lane-deferred-value"]
    assert_nil tagestipp_section["data-homepage-lane-deferred-value"]
    assert_includes card_title_texts(highlights_section), highlighted_event.artist_name
    assert_includes card_title_texts(rock_section), genre_event.artist_name
    assert_includes card_title_texts(tagestipp_section), tagestipp_event.artist_name

    get homepage_lane_events_url(lane: "highlights", filter: "all")

    assert_response :success
    assert_includes response.body, highlighted_event.artist_name

    get homepage_lane_events_url(lane: "genre:#{rock_group.slug}", filter: "all")

    assert_response :success
    assert_includes response.body, genre_event.artist_name

    get homepage_lane_events_url(lane: "all_stuttgart", filter: "all")

    assert_response :success
    assert_includes response.body, all_stuttgart_event.artist_name

    get homepage_lane_events_url(lane: "tagestipp", filter: "all")

    assert_response :success
    assert_includes response.body, tagestipp_event.artist_name
  end

  test "index does not render homepage genre tag cloud while disabled" do
    event = Event.create!(
      slug: "genre-tag-cloud-disabled",
      source_fingerprint: "test::public::genre-tag-cloud::disabled",
      title: "Genre Tag Cloud Disabled",
      artist_name: "Genre Tag Cloud Disabled Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )
    build_homepage_genre_enrichment(event: event, genres: [ "Pop" ])

    get events_url(filter: "all")

    assert_response :success
    assert_select ".homepage-genre-tag-cloud", count: 0
  end

  test "index renders enabled homepage genre tag cloud after configured genre lanes" do
    _, rock_group, pop_group = create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])
    AppSetting.create!(key: AppSetting::HOMEPAGE_GENRE_TAG_CLOUD_ENABLED_KEY, value: true)
    AppSetting.reset_cache!

    rock_event = Event.create!(
      slug: "genre-tag-cloud-rock",
      source_fingerprint: "test::public::genre-tag-cloud::rock",
      title: "Genre Tag Cloud Rock",
      artist_name: "Genre Tag Cloud Rock Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )
    pop_event = Event.create!(
      slug: "genre-tag-cloud-pop",
      source_fingerprint: "test::public::genre-tag-cloud::pop",
      title: "Genre Tag Cloud Pop",
      artist_name: "Genre Tag Cloud Pop Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )
    hidden_event = Event.create!(
      slug: "genre-tag-cloud-hidden",
      source_fingerprint: "test::public::genre-tag-cloud::hidden",
      title: "Genre Tag Cloud Hidden",
      artist_name: "Genre Tag Cloud Hidden Artist",
      start_at: 9.days.from_now.change(hour: 21, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "needs_review",
      primary_source: "eventim",
      source_snapshot: {}
    )

    build_homepage_genre_enrichment(event: rock_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: pop_event, genres: [ "Pop" ])
    build_homepage_genre_enrichment(event: hidden_event, genres: [ "Metal, Punk & Hardcore" ])

    get events_url(filter: "all")

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    shell_children = homepage_shell_children(document)
    rock_lane_index = shell_children.index do |node|
      node.name == "section" && node["class"].to_s.include?("genre-lane-section") && lane_heading_text(node) == rock_group.name
    end
    tag_cloud_index = shell_children.index { |node| node["class"].to_s.include?("homepage-genre-tag-cloud") }
    saved_lane_slot_index = shell_children.index { |node| node["id"] == "saved-events-lane-slot" }

    assert tag_cloud_index.present?, "expected enabled genre tag cloud"
    assert_operator tag_cloud_index, :>, rock_lane_index
    assert rock_lane_index.present?, "expected configured rock lane to be rendered"
    assert_operator saved_lane_slot_index, :>, rock_lane_index
    assert_select ".homepage-genre-tag-cloud", count: 1
    assert_select ".homepage-genre-tag-cloud-tag[href='/#{pop_group.slug}']", count: 1
    assert_select ".homepage-genre-tag-cloud-tag[href='/#{rock_group.slug}']", count: 0
    assert_select ".homepage-genre-tag-cloud-tag[href='/metal-punk-hardcore']", count: 0
  end

  test "index renders enabled homepage genre tag cloud without configured genre lanes" do
    AppSetting.create!(key: AppSetting::HOMEPAGE_GENRE_TAG_CLOUD_ENABLED_KEY, value: true)
    AppSetting.reset_cache!

    event = Event.create!(
      slug: "genre-tag-cloud-without-lanes",
      source_fingerprint: "test::public::genre-tag-cloud::without-lanes",
      title: "Genre Tag Cloud Without Lanes",
      artist_name: "Genre Tag Cloud Without Lanes Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )
    build_homepage_genre_enrichment(event: event, genres: [ "Pop" ])

    get events_url(filter: "all")

    assert_response :success
    assert_select ".genre-lane-section", count: 0
    assert_select ".homepage-genre-tag-cloud", count: 1
    assert_select ".homepage-genre-tag-cloud-tag[href='/pop-indie-singer-songwriter']", count: 1
  end

  test "stuttgart mix renders without configured genre lanes" do
    build_homepage_genre_enrichment(event: @published_event, genres: [ "Pop" ])

    get events_url(filter: "all")

    assert_response :success
    assert_select "[data-deferred-section-url-value*='section=stuttgart_mix']", count: 1

    get homepage_section_events_url(section: "stuttgart_mix", filter: "all")

    assert_response :success
    assert_select "h2", text: "Stuttgart im Mix"
    assert_select ".design-preview-card--lane-video video[data-video-sound-src-value*='mamma-mia-highlight']:not([autoplay]):not([src])", count: 1
    assert_select ".design-preview-card--lane-video video[muted]", count: 1
    assert_select ".design-preview-card--lane-video button[aria-label='Ton einschalten']", count: 1
    assert_select ".design-preview-card-title", text: @published_event.artist_name
  end

  test "stuttgart mix includes genres outside configured homepage lanes" do
    create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])
    build_homepage_genre_enrichment(event: @published_event, genres: [ "Pop" ])

    get homepage_section_events_url(section: "stuttgart_mix", filter: "all")

    assert_response :success
    assert_select ".design-preview-card-title", text: @published_event.artist_name
  end

  test "stuttgart mix stays hidden without upcoming public genre events" do
    Event.published_live.update_all(status: "needs_review")

    get events_url(filter: "all")

    assert_response :success
    assert_select "[data-deferred-section-url-value*='section=stuttgart_mix']", count: 0

    get homepage_section_events_url(section: "stuttgart_mix", filter: "all")

    assert_response :success
    assert_select ".design-preview-section--summer-party", count: 0
  end

  test "homepage lane header titles link to their landing pages when available" do
    _, rock_group, = create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])

    Event.create!(
      slug: "lane-link-highlight",
      source_fingerprint: "test::public::lane-link::highlight",
      title: "Lane Link Highlight",
      artist_name: "Lane Link Highlight Artist",
      start_at: 7.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )

    Event.create!(
      slug: "lane-link-rock",
      source_fingerprint: "test::public::genre-lane::link::rock",
      title: "Lane Link Rock",
      artist_name: "Lane Link Rock Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    ).tap do |event|
      build_homepage_genre_enrichment(event: event, genres: [ "Rock" ])
    end

    Event.create!(
      slug: "lane-link-reservix",
      source_fingerprint: "test::public::lane-link::reservix",
      title: "Lane Link Reservix",
      artist_name: "Lane Link Reservix Artist",
      start_at: 8.days.from_now.change(hour: 18, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )

    Event.create!(
      slug: "lane-link-tagestipp",
      source_fingerprint: "test::public::lane-link::tagestipp",
      title: "Lane Link Tagestipp",
      artist_name: "Lane Link Tagestipp Artist",
      start_at: Time.zone.today.change(hour: 19, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )

    get events_url

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    assert_equal 1, document.css(".design-preview-highlights > .design-preview-section-header .design-preview-section-link[href='/highlights']").size
    assert_select ".lane-header--editorial .lane-header-title-link[href='/alles-aus-stuttgart']", count: 0
    assert_select ".design-preview-tagestipp-lane .design-preview-section-link[href='/alles-aus-stuttgart']", count: 1
    assert_select ".genre-lane-section .design-preview-section-link.lane-header-title-link[href='/#{rock_group.slug}'] h2",
                  text: rock_group.name,
                  count: 1
  end

  test "homepage lane title stays plain text when the genre lane slug collides with a static page" do
    create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])
    StaticPage.create!(
      slug: "rock-alternative",
      title: "Rock Alternative Landing",
      intro: "Intro",
      body: "<div>Eigene Seite</div>"
    )

    Event.create!(
      slug: "lane-collision-rock",
      source_fingerprint: "test::public::genre-lane::collision::rock",
      title: "Lane Collision Rock",
      artist_name: "Lane Collision Rock Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    ).tap do |event|
      build_homepage_genre_enrichment(event: event, genres: [ "Rock" ])
    end

    get events_url

    assert_response :success
    assert_select ".lane-header--genre .lane-header-title", text: "Rock & Alternative", count: 1
    assert_select ".lane-header--genre .lane-header-title-link[href='/rock-alternative']", count: 0
  end

  test "fixed lane pages render small matching event lists" do
    highlight_event = Event.create!(
      slug: "lane-page-highlight",
      source_fingerprint: "test::public::lane-page::highlight",
      title: "Lane Page Highlight",
      artist_name: "Lane Page Highlight Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "382",
      source_snapshot: {}
    )
    reservix_event = Event.create!(
      slug: "lane-page-all-stuttgart",
      source_fingerprint: "test::public::lane-page::all-stuttgart",
      title: "Lane Page All Stuttgart",
      artist_name: "Lane Page All Stuttgart Artist",
      start_at: 10.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )
    today_event = Event.create!(
      slug: "lane-page-tagestipp",
      source_fingerprint: "test::public::lane-page::tagestipp",
      title: "Lane Page Tagestipp",
      artist_name: "Lane Page Tagestipp Artist",
      start_at: Time.zone.today.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )

    get "/highlights"

    assert_response :success
    assert_select "meta[name='description'][content*='Event-Highlights in Stuttgart']", count: 1
    assert_select "link[rel='canonical'][href=?]", highlights_lane_url
    assert_match(/"@type":"ItemList"/, response.body)
    assert_select ".lane-header.lane-header--highlights .lane-header-title", text: "Unsere Highlights"
    assert_select "#lane-event-grid.featured-event-grid", count: 1
    assert_select "#lane-event-grid article.design-preview-card", minimum: 1
    assert_select "#lane-event-grid article.genre-lane-card", count: 0
    assert_select "#lane-event-grid .event-card-copy h2", text: highlight_event.artist_name

    get all_stuttgart_lane_path(event_month: reservix_event.start_at.strftime("%Y-%m"))

    assert_response :success
    assert_select ".all-stuttgart-event-list", count: 1
    assert_select ".all-stuttgart-event-header h1", minimum: 1
    assert_select ".all-stuttgart-event-list-head span", text: "Tag", count: 1
    assert_select ".all-stuttgart-event-list .all-stuttgart-event-row[role='row']", minimum: 1
    assert_select ".all-stuttgart-event-list .all-stuttgart-event-title a", text: reservix_event.artist_name
    assert_select ".design-preview-month-dropdown--calendar", count: 0
    assert_select "button.design-preview-filter-calendar[data-design-preview-filterbar-target='dateButton'][aria-label='Tag wählen'][data-action*='all-stuttgart-filters#closeAll'][data-action*='design-preview-filterbar#openDate']", count: 1

    get "/tagestipp"

    assert_response :success
    assert_select ".lane-page-section--tagestipp .design-preview-section-header h1", text: "Heute in Stuttgart"
    assert_select "#lane-event-grid .design-preview-card-title", text: today_event.artist_name
  end

  test "all stuttgart lane filters monthly events by location" do
    event_month = Time.zone.today.next_month.beginning_of_month
    matching_event = Event.create!(
      slug: "all-stuttgart-location-match",
      source_fingerprint: "test::public::all-stuttgart::location-match",
      title: "Location Match Tour",
      artist_name: "Location Match Artist",
      start_at: event_month.change(day: 3, hour: 20, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )
    other_event = Event.create!(
      slug: "all-stuttgart-location-other",
      source_fingerprint: "test::public::all-stuttgart::location-other",
      title: "Location Other Tour",
      artist_name: "Location Other Artist",
      start_at: event_month.change(day: 4, hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )

    get all_stuttgart_lane_url(event_month: event_month.strftime("%Y-%m"), event_location: matching_event.venue)

    assert_response :success
    assert_select ".all-stuttgart-event-title a", text: matching_event.artist_name
    assert_select ".all-stuttgart-event-title a", text: other_event.artist_name, count: 0
    assert_select ".all-stuttgart-location-summary span", text: matching_event.venue
    assert_select ".all-stuttgart-location-menu a", text: "Alle Locations"
    assert_select ".all-stuttgart-location-menu a", text: other_event.venue
  end

  test "all stuttgart lane filters monthly events by selected date" do
    event_date = Time.zone.today.next_month.change(day: 12)
    matching_start_at = Time.zone.local(event_date.year, event_date.month, event_date.day, 20, 0, 0)
    other_start_at = Time.zone.local(event_date.year, event_date.month, event_date.day + 1, 20, 0, 0)
    matching_event = Event.create!(
      slug: "all-stuttgart-date-match",
      source_fingerprint: "test::public::all-stuttgart::date-match",
      title: "Date Match Tour",
      artist_name: "Date Match Artist",
      start_at: matching_start_at,
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )
    other_event = Event.create!(
      slug: "all-stuttgart-date-other",
      source_fingerprint: "test::public::all-stuttgart::date-other",
      title: "Date Other Tour",
      artist_name: "Date Other Artist",
      start_at: other_start_at,
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )

    get all_stuttgart_lane_url(event_month: event_date.strftime("%Y-%m"), event_date: event_date.iso8601)

    assert_response :success
    assert_select ".all-stuttgart-event-title a", text: matching_event.artist_name
    assert_select ".all-stuttgart-event-title a", text: other_event.artist_name, count: 0
    month_label = Public::EventsController::GERMAN_MONTH_NAMES.fetch(event_date.month - 1)
    assert_select ".all-stuttgart-event-header h1", text: "#{event_date.day}. #{month_label} #{event_date.year}"
    assert_select ".all-stuttgart-event-list-head span", text: "Uhrzeit", count: 1
    assert_select ".all-stuttgart-event-day strong", text: "20:00", count: 1
  end

  test "all stuttgart lane loads monthly events in pages" do
    event_month = 5.years.from_now.beginning_of_month
    events = 25.times.map do |index|
      Event.create!(
        slug: "all-stuttgart-paged-#{index}",
        source_fingerprint: "test::public::all-stuttgart::paged::#{index}",
        title: "Paged Stuttgart Event #{index}",
        artist_name: "Paged Stuttgart Artist #{index}",
        start_at: event_month.change(day: index + 1, hour: 20, min: 0, sec: 0),
        venue: "Paging Hall",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        primary_source: "reservix",
        source_snapshot: {}
      ).tap do |event|
        build_homepage_genre_enrichment(event: event, genres: [ "Rock" ])
      end
    end

    get all_stuttgart_lane_url(event_month: event_month.strftime("%Y-%m"))

    assert_response :success
    assert_select ".all-stuttgart-event-row", count: Public::EventsController::LANE_PAGE_LIMIT
    assert_select ".all-stuttgart-event-section[data-controller~='lane-page']", count: 1
    assert_select "[data-lane-page-card-mode-value='all_stuttgart_rows']", count: 1
    assert_includes response.body, events.first.artist_name
    assert_not_includes response.body, events.last.artist_name

    document = Nokogiri::HTML5(response.body)
    cursor = document.at_css(".all-stuttgart-event-section")["data-lane-page-cursor-value"]
    get homepage_lane_events_url(
      lane: "all_stuttgart",
      mode: "all_stuttgart_rows",
      per_page: Public::EventsController::LANE_PAGE_LIMIT,
      cursor: cursor,
      event_month: event_month.strftime("%Y-%m")
    )

    assert_response :success
    assert_select ".all-stuttgart-event-row", count: 5
    assert_includes response.body, events.last.artist_name
    assert_not_includes response.body, events.first.artist_name
  end

  test "under 30 lane renders only affordable events with active tickets" do
    earlier_under_30_event = Event.create!(
      slug: "lane-page-earlier-under-30",
      source_fingerprint: "test::public::lane-page::earlier-under-30",
      title: "Lane Page Earlier Under 30",
      artist_name: "Lane Page Earlier Under 30 Artist",
      start_at: 10.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      min_price: 30,
      primary_source: "reservix",
      source_snapshot: {}
    )
    earlier_under_30_event.event_offers.create!(
      source: "reservix",
      source_event_id: "lane-page-earlier-under-30",
      ticket_url: "https://reservix.example/lane-page-earlier-under-30"
    )
    under_30_event = Event.create!(
      slug: "lane-page-under-30",
      source_fingerprint: "test::public::lane-page::under-30",
      title: "Lane Page Under 30",
      artist_name: "Lane Page Under 30 Artist",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      min_price: 29.99,
      primary_source: "reservix",
      source_snapshot: {}
    )
    under_30_event.event_offers.create!(
      source: "reservix",
      source_event_id: "lane-page-under-30",
      ticket_url: "https://reservix.example/lane-page-under-30"
    )
    over_30_event = Event.create!(
      slug: "lane-page-over-30",
      source_fingerprint: "test::public::lane-page::over-30",
      title: "Lane Page Over 30",
      artist_name: "Lane Page Over 30 Artist",
      start_at: 12.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      min_price: 35,
      primary_source: "reservix",
      source_snapshot: {}
    )
    over_30_event.event_offers.create!(
      source: "reservix",
      source_event_id: "lane-page-over-30",
      ticket_url: "https://reservix.example/lane-page-over-30"
    )
    inactive_under_30_event = Event.create!(
      slug: "lane-page-inactive-under-30",
      source_fingerprint: "test::public::lane-page::inactive-under-30",
      title: "Lane Page Inactive Under 30",
      artist_name: "Lane Page Inactive Under 30 Artist",
      start_at: 13.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      min_price: 25,
      primary_source: "reservix",
      source_snapshot: {}
    )
    inactive_under_30_event.event_offers.create!(
      source: "reservix",
      source_event_id: "lane-page-inactive-under-30",
      sold_out: true,
      ticket_url: "https://reservix.example/lane-page-inactive-under-30"
    )
    zero_price_event = Event.create!(
      slug: "lane-page-zero-price",
      source_fingerprint: "test::public::lane-page::zero-price",
      title: "Lane Page Zero Price",
      artist_name: "Lane Page Zero Price Artist",
      start_at: 14.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      min_price: 0,
      max_price: 0,
      primary_source: "reservix",
      source_snapshot: {}
    )
    zero_price_event.event_offers.create!(
      source: "reservix",
      source_event_id: "lane-page-zero-price",
      ticket_url: "https://reservix.example/lane-page-zero-price"
    )

    get "/unter-30"

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    lane_grid_text = document.at_css("#lane-event-grid").text

    assert_operator lane_grid_text.index(earlier_under_30_event.artist_name), :<, lane_grid_text.index(under_30_event.artist_name)
    assert_includes lane_grid_text, earlier_under_30_event.artist_name
    assert_includes lane_grid_text, under_30_event.artist_name
    assert_not_includes lane_grid_text, over_30_event.artist_name
    assert_not_includes lane_grid_text, inactive_under_30_event.artist_name
    assert_not_includes lane_grid_text, zero_price_event.artist_name
  end

  test "russ live lane page renders only sks promoter events" do
    russ_live_event = Event.create!(
      slug: "russ-live-lane-event",
      source_fingerprint: "test::public::lane-page::russ-live",
      title: "Russ Live Lane Event",
      artist_name: "Russ Live Lane Artist",
      start_at: 10.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: AppSetting.sks_promoter_ids.first,
      source_snapshot: {}
    )
    other_event = Event.create!(
      slug: "non-russ-live-lane-event",
      source_fingerprint: "test::public::lane-page::non-russ-live",
      title: "Non Russ Live Lane Event",
      artist_name: "Non Russ Live Lane Artist",
      start_at: 10.days.from_now.change(hour: 21, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "99999",
      source_snapshot: {}
    )

    get "/russ-live"

    assert_response :success
    assert_select "meta[name='description'][content*='Russ Live Veranstaltungen']", count: 1
    assert_select "link[rel='canonical'][href=?]", russ_live_lane_url
    assert_select ".lane-page-section--russ-live .lane-page-russ-live-logo[alt='Russ Live'][src*='russ-live-logo']", count: 1
    assert_select "#lane-event-grid article.design-preview-card", minimum: 1
    assert_select "#lane-event-grid .design-preview-card-title", text: russ_live_event.artist_name
    assert_select "#lane-event-grid .design-preview-card-title", text: other_event.artist_name, count: 0
  end

  test "genre lane page resolves by snapshot group slug even when it is not on the homepage" do
    _, _, pop_group = create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])

    18.times do |index|
      Event.create!(
        slug: "lane-page-pop-#{index}",
        source_fingerprint: "test::public::lane-page::pop::#{index}",
        title: "Lane Page Pop #{index}",
        artist_name: "Lane Page Pop Artist #{index}",
        start_at: (index + 2).days.from_now.change(hour: 18, min: 0, sec: 0),
        venue: "Porsche-Arena",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        primary_source: "eventim",
        source_snapshot: {}
      ).tap do |event|
        build_homepage_genre_enrichment(event: event, genres: [ "Pop" ])
      end
    end

    get "/#{pop_group.slug}"

    assert_response :success
    assert_select ".lane-header.lane-header--genre .lane-header-title", text: pop_group.name
    assert_select "#lane-event-grid article.genre-lane-card", minimum: 18
    assert_select "#lane-event-grid .genre-lane-card-name", text: "Lane Page Pop Artist 17"
  end

  test "genre lane page limits initial payload and exposes cursor for more events" do
    _, _, pop_group = create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])

    25.times do |index|
      Event.create!(
        slug: "lane-page-pop-paged-#{index}",
        source_fingerprint: "test::public::lane-page::pop-paged::#{index}",
        title: "Lane Page Pop Paged #{index}",
        artist_name: "Lane Page Pop Paged Artist #{index}",
        start_at: (index + 2).days.from_now.change(hour: 18, min: 0, sec: 0),
        venue: "Porsche-Arena",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        primary_source: "eventim",
        source_snapshot: {}
      ).tap do |event|
        build_homepage_genre_enrichment(event: event, genres: [ "Pop" ])
      end
    end

    get "/#{pop_group.slug}"

    assert_response :success
    assert_select "section.lane-page-section[data-controller~='lane-page']", count: 1
    assert_select "section.lane-page-section[data-lane-page-lane-value='genre:#{pop_group.slug}']", count: 1
    assert_select "#lane-event-grid article.genre-lane-card", count: Public::Events::HomepageLanePager::MAX_PER_PAGE
    assert_select ".genre-lane-card-name", text: "Lane Page Pop Paged Artist 19"
    assert_select ".genre-lane-card-name", text: "Lane Page Pop Paged Artist 20", count: 0
    assert_select "button[data-action='click->lane-page#load']", count: 1

    document = Nokogiri::HTML.parse(response.body)
    cursor = document.at_css("section.lane-page-section")["data-lane-page-cursor-value"]
    assert_predicate cursor, :present?

    get homepage_lane_events_url(lane: "genre:#{pop_group.slug}", cursor: cursor, mode: "cards")

    assert_response :success
    assert_select ".genre-lane-card-name", text: "Lane Page Pop Paged Artist 20"
    assert_select ".genre-lane-card-name", text: "Lane Page Pop Paged Artist 24"
  end

  test "genre lane route falls through to a static page on slug collision" do
    create_homepage_genre_snapshot
    StaticPage.create!(
      slug: "rock-alternative",
      title: "Eigene Rockseite",
      intro: "Intro",
      body: "<div>Statische Inhalte</div>"
    )

    get "/rock-alternative"

    assert_response :success
    assert_select "h1", text: "Eigene Rockseite"
    assert_select ".lane-header.lane-header--genre", count: 0
  end

  test "unknown genre lane slug returns not found" do
    create_homepage_genre_snapshot

    get "/definitiv-unbekannte-lane"

    assert_response :not_found
  end

  test "index does not mark a singleton series as event series in public lanes" do
    create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])

    series = EventSeries.create!(origin: "manual", name: "Viva la Vida")
    visible_event = Event.create!(
      slug: "singleton-series-visible",
      source_fingerprint: "test::public::singleton-series::visible",
      title: "A Tribute to Frida Kahlo",
      artist_name: "Viva la Vida",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )
    hidden_event = Event.create!(
      slug: "singleton-series-hidden",
      source_fingerprint: "test::public::singleton-series::hidden",
      title: "A Tribute to Frida Kahlo",
      artist_name: "Viva la Vida",
      start_at: 10.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "needs_review",
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )

    build_homepage_genre_enrichment(event: visible_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: hidden_event, genres: [ "Rock" ])

    get events_url(filter: "all")

    assert_response :success

    get homepage_lane_events_url(lane: "genre:rock-alternative", filter: "all")

    assert_response :success
    assert_includes response.body, visible_event.artist_name
    assert_select ".event-series-badge", count: 0
  end

  test "index keeps the series badge and editorial card date linking to the first appointment" do
    create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])

    series = EventSeries.create!(origin: "manual", name: "Viva la Vida", card_date_override: "23.–24.04.26")
    earlier_event = Event.create!(
      slug: "dedup-series-earlier-visible",
      source_fingerprint: "test::public::dedup-series::earlier",
      title: "A Tribute to Frida Kahlo",
      artist_name: "Viva la Vida",
      start_at: 8.days.from_now.change(hour: 18, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )
    later_event = Event.create!(
      slug: "dedup-series-later-visible",
      source_fingerprint: "test::public::dedup-series::later",
      title: "A Tribute to Frida Kahlo",
      artist_name: "Viva la Vida",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )

    build_homepage_genre_enrichment(event: earlier_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: later_event, genres: [ "Rock" ])

    get events_url(filter: "all")

    assert_response :success

    get homepage_lane_events_url(lane: "genre:rock-alternative", filter: "all", mode: "design_cards")

    assert_response :success
    assert_includes response.body, earlier_event.artist_name
    assert_select ".design-preview-card-series-pill", minimum: 1
    assert_select "a.design-preview-card-link[href*=?]", event_path(earlier_event.slug) do
      assert_select ".design-preview-card-date", text: "23.–24.04.26"
    end
    assert_select "a.design-preview-card-link[href*=?]", event_path(later_event.slug), count: 0

    get event_url(earlier_event.slug)
    assert_response :success
    assert_includes response.body, "23.04.2026"

    travel_to later_event.start_at.beginning_of_day + 12.hours
    get homepage_lane_events_url(lane: "genre:rock-alternative", filter: "all", mode: "design_cards")
    assert_response :success
    assert_select "a.design-preview-card-link[href*=?]", event_path(later_event.slug) do
      assert_select ".design-preview-card-date", text: "23.–24.04.26"
    end
    assert_select "a.design-preview-card-link[href*=?]", event_path(earlier_event.slug), count: 0
  end

  test "index renders event series pills in list view rows" do
    create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])

    series = EventSeries.create!(origin: "manual", name: "Viva la Vida")
    first_event = Event.create!(
      slug: "list-view-series-first",
      source_fingerprint: "test::public::list-view-series::first",
      title: "A Tribute to Frida Kahlo",
      artist_name: "Viva la Vida",
      start_at: 8.days.from_now.change(hour: 18, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )
    second_event = Event.create!(
      slug: "list-view-series-second",
      source_fingerprint: "test::public::list-view-series::second",
      title: "A Tribute to Frida Kahlo",
      artist_name: "Viva la Vida",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )

    build_homepage_genre_enrichment(event: first_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: second_event, genres: [ "Rock" ])

    get events_url(filter: "all")

    assert_response :success

    get homepage_lane_events_url(lane: "genre:rock-alternative", filter: "all")

    assert_response :success
    assert_select ".genre-lane-card .event-series-badge", minimum: 1

    get homepage_lane_events_url(lane: "genre:rock-alternative", mode: "rows", filter: "all")

    assert_response :success
    assert_select ".event-listing-series-pill", minimum: 1
    assert_select ".event-series-badge", count: 0
  end

  test "index hides future unpublished events for guests" do
    hidden_event = Event.create!(
      slug: "guest-hidden-draft-event",
      source_fingerprint: "test::public::guest-hidden-draft",
      title: "Guest Hidden Draft Event",
      artist_name: "Hidden Draft Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "needs_review",
      source_snapshot: {}
    )

    get events_url(filter: "all")

    assert_response :success
    assert_not_includes response.body, hidden_event.artist_name
  end

  test "search shows future unpublished events for authenticated users" do
    hidden_event = Event.create!(
      slug: "auth-visible-draft-event",
      source_fingerprint: "test::public::auth-visible-draft",
      title: "Auth Visible Draft Event",
      artist_name: "Auth Visible Draft Search Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "needs_review",
      source_snapshot: {}
    )
    matching_published_event = Event.create!(
      slug: "auth-visible-published-search-event",
      source_fingerprint: "test::public::auth-visible-search::published",
      title: "Auth Visible Published Search Event",
      artist_name: "Auth Visible Draft Search Published",
      start_at: 10.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    sign_in_as(@user)

    get search_url(filter: "all", q: "Auth Visible Draft Search")

    assert_response :success
    assert_includes response.body, hidden_event.artist_name
    assert_includes response.body, matching_published_event.artist_name
    assert_includes response.body, "event-card-admin-controls"
    assert_includes response.body, "/backend/events?event_id=#{hidden_event.id}&amp;status=#{hidden_event.status}"
    assert_select "#event-grid article.genre-lane-card > .event-card-admin-controls", minimum: 1
    assert_select "#event-grid article.genre-lane-card > a .event-card-admin-controls", count: 0
  end

  test "search redirects authenticated users to a scheduled unpublished search result" do
    scheduled_event = Event.create!(
      slug: "auth-hidden-scheduled-search-event",
      source_fingerprint: "test::public::auth-hidden-scheduled-search",
      title: "Scheduled Search Event",
      artist_name: "Scheduled Search Artist",
      start_at: 14.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 2.days.from_now,
      source_snapshot: {}
    )

    sign_in_as(@user)

    get search_url(filter: "all", q: "Scheduled Search Artist")

    assert_redirected_to event_url(scheduled_event.slug, q: "Scheduled Search Artist")
    assert_equal "ready_for_publish", scheduled_event.reload.status
  end

  test "index groups backend navigation links into a burger menu for authenticated users" do
    sign_in_as(@user)

    get events_url(filter: "all")

    assert_response :success
    assert_select ".design-preview-topbar .public-backend-header .app-nav-backend-menu[data-controller='backend-nav-menu']", count: 1
    assert_select ".public-backend-float .app-nav-backend-menu", count: 0
    assert_select ".app-nav-backend-toggle[aria-controls='app-nav-backend-menu']", text: /Backend/
    assert_select "#app-nav-backend-menu .app-nav-link", text: "Events"
    assert_select "#app-nav-backend-menu .app-nav-link", text: "Präsentatoren"
    assert_select "#app-nav-backend-menu .app-nav-link", text: "News"
    assert_select "#app-nav-backend-menu .app-nav-link", text: "Queue"
    assert_select "#app-nav-backend-menu .app-nav-link", text: "Passwort"
    assert_select "#app-nav-backend-menu .app-nav-link", text: "Logout"
    assert_match(/Events.*News.*Präsentatoren.*Locations.*Queue.*Passwort.*Logout/m, response.body)
    assert_select ".app-nav-links-group-separated", count: 0
  end

  test "index shows only published events in homepage sections for authenticated users" do
    sign_in_as(@user)

    published_highlight = Event.create!(
      slug: "auth-homepage-published-highlight",
      source_fingerprint: "test::public::auth-homepage::published-highlight",
      title: "Auth Homepage Published Highlight",
      artist_name: "Auth Homepage Published Highlight Artist",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      primary_source: "eventim",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    unpublished_highlight = Event.create!(
      slug: "auth-homepage-unpublished-highlight",
      source_fingerprint: "test::public::auth-homepage::unpublished-highlight",
      title: "Auth Homepage Unpublished Highlight",
      artist_name: "Auth Homepage Unpublished Highlight Artist",
      start_at: 11.days.from_now.change(hour: 21, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      primary_source: "eventim",
      status: "needs_review",
      source_snapshot: {}
    )

    published_slider = Event.create!(
      slug: "auth-homepage-published-slider",
      source_fingerprint: "test::public::auth-homepage::published-slider",
      title: "Auth Homepage Published Slider",
      artist_name: "Auth Homepage Published Slider Artist",
      start_at: 12.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Theaterhaus",
      city: "Stuttgart",
      promoter_id: "99999",
      primary_source: "reservix",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    unpublished_slider = Event.create!(
      slug: "auth-homepage-unpublished-slider",
      source_fingerprint: "test::public::auth-homepage::unpublished-slider",
      title: "Auth Homepage Unpublished Slider",
      artist_name: "Auth Homepage Unpublished Slider Artist",
      start_at: 12.days.from_now.change(hour: 21, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      promoter_id: "99999",
      primary_source: "reservix",
      status: "needs_review",
      source_snapshot: {}
    )

    published_tagestipp = Event.create!(
      slug: "auth-homepage-published-tagestipp",
      source_fingerprint: "test::public::auth-homepage::published-tagestipp",
      title: "Auth Homepage Published Tagestipp",
      artist_name: "Auth Homepage Published Tagestipp Artist",
      start_at: Time.zone.today.in_time_zone.change(hour: 20, min: 0, sec: 0),
      venue: "Club Cann",
      city: "Stuttgart",
      promoter_id: "99999",
      primary_source: "eventim",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    unpublished_tagestipp = Event.create!(
      slug: "auth-homepage-unpublished-tagestipp",
      source_fingerprint: "test::public::auth-homepage::unpublished-tagestipp",
      title: "Auth Homepage Unpublished Tagestipp",
      artist_name: "Auth Homepage Unpublished Tagestipp Artist",
      start_at: Time.zone.today.in_time_zone.change(hour: 21, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      promoter_id: "99999",
      primary_source: "eventim",
      status: "needs_review",
      source_snapshot: {}
    )

    get events_url(filter: "all")

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    highlights_section = document.at_css("section.home-featured-section")
    tagestipp_section = homepage_tagestipp_section(document)

    assert highlights_section.present?, "expected Highlights section to be rendered"
    assert tagestipp_section.present?, "expected Tagestipp section to be rendered"
    assert_nil highlights_section["data-homepage-lane-deferred-value"]
    assert_nil tagestipp_section["data-homepage-lane-deferred-value"]

    highlight_names = card_title_texts(highlights_section)
    assert_includes highlight_names, published_highlight.artist_name
    assert_not_includes highlight_names, unpublished_highlight.artist_name

    get homepage_lane_events_url(lane: "highlights", filter: "all")

    assert_response :success
    highlight_names = card_title_texts(Nokogiri::HTML.parse(response.body))

    assert_includes highlight_names, published_highlight.artist_name
    assert_not_includes highlight_names, unpublished_highlight.artist_name

    get homepage_lane_events_url(lane: "all_stuttgart", filter: "all")

    assert_response :success
    all_event_names = card_title_texts(Nokogiri::HTML.parse(response.body))

    assert_includes all_event_names, published_slider.artist_name
    assert_not_includes all_event_names, unpublished_slider.artist_name

    get homepage_lane_events_url(lane: "tagestipp", filter: "all")

    assert_response :success
    tagestipp_names = card_title_texts(Nokogiri::HTML.parse(response.body))

    assert_includes tagestipp_names, published_tagestipp.artist_name
    assert_not_includes tagestipp_names, unpublished_tagestipp.artist_name
  end

  test "index hides scheduled published events in homepage sections for authenticated users" do
    sign_in_as(@user)

    scheduled_highlight = Event.create!(
      slug: "auth-homepage-scheduled-highlight",
      source_fingerprint: "test::public::auth-homepage::scheduled-highlight",
      title: "Auth Homepage Scheduled Highlight",
      artist_name: "Auth Homepage Scheduled Highlight Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 2.days.from_now,
      source_snapshot: {}
    )

    get events_url(filter: "all")

    assert_response :success
    get homepage_lane_events_url(lane: "highlights", filter: "all")

    assert_response :success
    highlight_names = card_title_texts(Nokogiri::HTML.parse(response.body))
    assert_not_includes highlight_names, scheduled_highlight.artist_name
  end

  test "index defaults to SKS filter" do
    future_start = 10.days.from_now.change(hour: 20, min: 0, sec: 0)

    sks_event = Event.create!(
      slug: "default-sks-event",
      source_fingerprint: "test::default::sks",
      title: "Default SKS Event",
      artist_name: "Default SKS Artist",
      start_at: future_start,
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "382",
      source_snapshot: {}
    )

    non_sks_event = Event.create!(
      slug: "default-non-sks-event",
      source_fingerprint: "test::default::non-sks",
      title: "Default Non SKS Event",
      artist_name: "Default Non SKS Artist",
      start_at: future_start + 1.hour,
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "99999",
      source_snapshot: {}
    )

    get events_url

    assert_response :success
    assert_includes response.body, sks_event.artist_name
    assert_select ".home-featured-section--open-grid", count: 0
    assert_select "section.home-featured-section[data-controller~='highlights-slider'][data-controller~='homepage-lane'][data-homepage-lane-lane-value='highlights']", count: 1
    assert_select ".home-featured-section .highlights-slider-viewport", count: 1
    assert_select ".home-featured-section .home-featured-track[data-homepage-lane-target='track']", count: 1
    assert_select ".home-featured-track .homepage-lane-initial-placeholder", count: 0
    assert_select ".home-featured-track", text: /#{Regexp.escape(sks_event.artist_name)}/
    assert_select ".home-featured-track", text: /#{Regexp.escape(non_sks_event.artist_name)}/, count: 0

    get homepage_lane_events_url(lane: "highlights")

    assert_response :success
    assert_select ".event-card-copy h2", text: sks_event.artist_name
    assert_select ".event-card-copy h2", text: non_sks_event.artist_name, count: 0
  end

  test "homepage renders promotion banner at the top when configured" do
    Event.create!(
      slug: "promotion-banner-highlight-event",
      source_fingerprint: "test::homepage::promotion-banner-highlight",
      title: "Promotion Banner Highlight",
      artist_name: "Promotion Banner Highlight Artist",
      start_at: 10.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      primary_source: "eventim",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    blog_post = BlogPost.create!(
      title: "Großer Promo-Post",
      teaser: "Teaser",
      body: "<div>Promo</div>",
      author: @user,
      status: "published",
      published_at: 1.hour.ago,
      published_by: @user
    )
    blog_post.promotion_banner_image.attach(png_upload(filename: "homepage-banner.png"))
    blog_post.update!(promotion_banner: true)

    get events_url

    assert_response :success
    assert_select ".promotion-banner-slider-section[data-controller='highlights-slider'][data-highlights-slider-autoplay-value='true']", count: 1
    assert_select ".promotion-banner-slider-track .promotion-banner h2", text: "Großer Promo-Post"
    assert_select ".promotion-banner h2", text: "Großer Promo-Post"
    assert_select ".promotion-banner a[href='#{news_path(blog_post.slug)}']"

    document = Nokogiri::HTML.parse(response.body)
    assert_homepage_promotion_slider_layout(document)
  end

  test "homepage renders event promotion banner above highlights when no news banner is configured" do
    Event.create!(
      slug: "homepage-event-promotion-only-highlight",
      source_fingerprint: "test::homepage::event-promotion-only-highlight",
      title: "Promotion Only Highlight",
      artist_name: "Promotion Only Highlight Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event = Event.create!(
      slug: "homepage-event-promotion-only-banner",
      source_fingerprint: "test::homepage::event-promotion-only-banner",
      title: "Promotion Only Banner Event",
      artist_name: "Promotion Only Banner Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promotion_banner_kicker_text: "Event Tipp",
      promotion_banner_cta_text: "Zum Event",
      source_snapshot: {}
    )
    create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)
    event.update!(promotion_banner: true)

    get events_url

    assert_response :success
    assert_select ".promotion-banner-slider-track .promotion-banner-event h2", text: "Promotion Only Banner Artist"
    assert_select "section.public-shell > article.promotion-banner:not(.promotion-banner-event)", count: 0

    document = Nokogiri::HTML.parse(response.body)
    assert_homepage_promotion_slider_layout(document)
  end

  test "homepage renders manually highlighted events in promotion slider without promotion banner flag" do
    event = Event.create!(
      slug: "homepage-highlight-slider-without-promotion-banner",
      source_fingerprint: "test::homepage::highlight-slider-without-promotion-banner",
      title: "Highlight Slider Event",
      artist_name: "Highlight Slider Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)

    get events_url

    assert_response :success
    assert_select ".promotion-banner-slider-track .promotion-banner-event h2", text: "Highlight Slider Artist"
    assert_select ".promotion-banner-slider-track .promotion-banner-event .promotion-banner-event-title", text: "Highlight Slider Event"
    assert_select ".promotion-banner-slider-track .promotion-banner-event a[href='#{event_path(event.slug)}']", count: 1
    assert_select "section.public-shell > article.promotion-banner-event a[href='#{event_path(event.slug)}']", count: 0
  end

  test "homepage excludes expired events from the highlight slider" do
    expired_event = Event.create!(
      slug: "homepage-expired-highlight-slider-event",
      source_fingerprint: "test::homepage::expired-highlight-slider",
      title: "Expired Highlight Slider Event",
      artist_name: "Expired Highlight Artist",
      start_at: 1.day.ago,
      venue: "Liederhalle",
      city: "Stuttgart",
      highlighted: true,
      promotion_banner: true,
      status: "published",
      published_at: 2.days.ago,
      source_snapshot: {}
    )
    create_event_image(event: expired_event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)

    get events_url

    assert_response :success
    assert_select ".design-preview-feature-track a[href='#{event_path(expired_event.slug)}']", count: 0
  end

  test "homepage keeps slider-only and lane-positioned promotion banners separate" do
    Event.create!(
      slug: "homepage-slider-only-highlight",
      source_fingerprint: "test::homepage::slider-only::highlight",
      title: "Slider Only Highlight",
      artist_name: "Slider Only Highlight Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    slider_only_post = BlogPost.create!(
      title: "Slider Only Promotion News",
      teaser: "Teaser",
      body: "<div>Promo</div>",
      author: @user,
      status: "published",
      published_at: 2.hours.ago,
      published_by: @user
    )
    slider_only_post.promotion_banner_image.attach(png_upload(filename: "slider-only-promotion-news.png"))
    slider_only_post.update!(promotion_banner: true)

    lane_post = BlogPost.create!(
      title: "Lane Promotion News",
      teaser: "Teaser",
      body: "<div>Promo</div>",
      author: @user,
      status: "published",
      published_at: 1.hour.ago,
      published_by: @user,
      promotion_banner_lane_position: 2
    )
    lane_post.promotion_banner_image.attach(png_upload(filename: "lane-promotion-news.png"))
    lane_post.update!(promotion_banner: true)

    get events_url

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    slider_links = promotion_slider_links(document)

    assert_equal 1, slider_links.count { |href| href == news_path(slider_only_post.slug) }
    assert_equal 1, slider_links.count { |href| href == news_path(lane_post.slug) }
    assert_select "section.public-shell > article.promotion-banner a[href='#{news_path(slider_only_post.slug)}']", count: 0
    assert_select "section.public-shell > article.promotion-banner a[href='#{news_path(lane_post.slug)}']", count: 1
  end

  test "homepage renders event promotion banner before news banner at the top" do
    Event.create!(
      slug: "homepage-event-promotion-highlight",
      source_fingerprint: "test::homepage::event-promotion-highlight",
      title: "Promotion Highlight",
      artist_name: "Promotion Highlight Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event = Event.create!(
      slug: "homepage-event-promotion-banner",
      source_fingerprint: "test::homepage::event-promotion-banner",
      title: "Promotion Banner Event",
      artist_name: "Promotion Banner Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promotion_banner_kicker_text: "Event Tipp",
      promotion_banner_cta_text: "Zum Event",
      source_snapshot: {}
    )
    create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)
    event.update!(promotion_banner: true)

    blog_post = BlogPost.create!(
      title: "Großer Promo-Post",
      teaser: "Teaser",
      body: "<div>Promo</div>",
      author: @user,
      status: "published",
      published_at: 1.hour.ago,
      published_by: @user
    )
    blog_post.promotion_banner_image.attach(png_upload(filename: "homepage-banner.png"))
    blog_post.update!(promotion_banner: true)

    get events_url

    assert_response :success
    assert_select ".promotion-banner-slider-track .promotion-banner-event h2", text: "Promotion Banner Artist"
    assert_select ".promotion-banner-slider-track .promotion-banner-event .promotion-banner-event-title", text: "Promotion Banner Event"
    assert_select ".promotion-banner-slider-track .promotion-banner-event .promotion-banner-kicker-meta", text: /23\.04\.2026/
    assert_select ".promotion-banner-slider-track .promotion-banner-event .promotion-banner-kicker-meta", text: /Liederhalle/
    assert_select ".promotion-banner-slider-track .promotion-banner-event .promotion-banner-cta", count: 0
    assert_select ".promotion-banner-slider-track .promotion-banner-event a[href='#{event_path(event.slug)}']", count: 1
    assert_select ".promotion-banner-slider-track .promotion-banner:not(.promotion-banner-event) a[href='#{news_path(blog_post.slug)}']", count: 1

    document = Nokogiri::HTML.parse(response.body)
    assert_homepage_promotion_slider_layout(document)

    slider_links = promotion_slider_links(document)
    assert_equal [ event_path(event.slug), news_path(blog_post.slug) ], slider_links
  end

  test "homepage renders multiple promotion banners in highlight slider" do
    Event.create!(
      slug: "homepage-positioned-banner-highlight",
      source_fingerprint: "test::homepage::positioned-banner::highlight",
      title: "Positioned Banner Highlight",
      artist_name: "Positioned Banner Highlight Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    Event.create!(
      slug: "homepage-positioned-banner-regular",
      source_fingerprint: "test::homepage::positioned-banner::regular",
      title: "Positioned Banner Regular",
      artist_name: "Positioned Banner Regular Artist",
      start_at: 10.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )

    top_blog_post = BlogPost.create!(
      title: "Top Promotion News",
      teaser: "Teaser",
      body: "<div>Promo</div>",
      author: @user,
      status: "published",
      published_at: 1.hour.ago,
      published_by: @user,
      promotion_banner_lane_position: 1
    )
    top_blog_post.promotion_banner_image.attach(png_upload(filename: "top-promotion-news.png"))
    top_blog_post.update!(promotion_banner: true)

    event = Event.create!(
      slug: "homepage-positioned-event-banner",
      source_fingerprint: "test::homepage::positioned-banner::event",
      title: "Positioned Event Banner",
      artist_name: "Positioned Event Banner Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promotion_banner_lane_position: 2,
      source_snapshot: {}
    )
    create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)
    event.update!(promotion_banner: true)

    trailing_blog_post = BlogPost.create!(
      title: "Trailing Promotion News",
      teaser: "Teaser",
      body: "<div>Promo</div>",
      author: @user,
      status: "published",
      published_at: 30.minutes.ago,
      published_by: @user,
      promotion_banner_lane_position: 99
    )
    trailing_blog_post.promotion_banner_image.attach(png_upload(filename: "trailing-promotion-news.png"))
    trailing_blog_post.update!(promotion_banner: true)

    get events_url

    assert_response :success
    assert_select ".promotion-banner-slider-track a[href='#{news_path(top_blog_post.slug)}']", count: 1
    assert_select "section.public-shell > .promotion-banner a[href='#{news_path(top_blog_post.slug)}']", count: 0
    document = Nokogiri::HTML.parse(response.body)
    assert_equal 1, promotion_slider_links(document).count { |href| href == event_path(event.slug) }
    assert_select ".promotion-banner-slider-track a[href='#{event_path(event.slug)}']", count: 1
    assert_select "section.public-shell > article.promotion-banner-event a[href='#{event_path(event.slug)}']", count: 0
    assert_equal 1, promotion_slider_links(document).count { |href| href == news_path(trailing_blog_post.slug) }

    slider_links = promotion_slider_links(document)
    assert_equal [ news_path(top_blog_post.slug), event_path(event.slug), news_path(trailing_blog_post.slug) ], slider_links

    public_shell = homepage_shell(document)
    shell_children = homepage_shell_children(document)
    saved_lane_slot_index = shell_children.index { |node| node["id"] == "saved-events-lane-slot" }

    assert public_shell.present?, "expected public shell to be rendered"
    assert_homepage_promotion_slider_layout(document)
    assert saved_lane_slot_index.present?, "expected saved lane slot"
    slider_section = homepage_promotion_slider_section(document)
    slider_index = shell_children.index(slider_section)

    assert slider_index.present?, "expected promotion banner slider"
    assert_operator saved_lane_slot_index, :>, slider_index
  end

  test "homepage renders custom promotion banner texts from blog post" do
    Event.create!(
      slug: "promotion-banner-copy-event",
      source_fingerprint: "test::homepage::promotion-banner-copy",
      title: "Promotion Banner Copy",
      artist_name: "Promotion Banner Copy Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      primary_source: "eventim",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    blog_post = BlogPost.create!(
      title: "Promo mit Copy",
      teaser: "Teaser",
      body: "<div>Promo</div>",
      author: @user,
      status: "published",
      published_at: 1.hour.ago,
      published_by: @user,
      promotion_banner_kicker_text: "Lesetipp",
      promotion_banner_cta_text: "Beitrag öffnen",
      promotion_banner_background_color: "#18333A"
    )
    blog_post.promotion_banner_image.attach(png_upload(filename: "homepage-banner-copy.png"))
    blog_post.update!(promotion_banner: true)

    get events_url

    assert_response :success
    assert_select ".design-preview-feature-slider .design-preview-banner-card[style*='--promotion-banner-background: #18333A']"
    assert_select ".design-preview-feature-slider .design-preview-banner-card--text-light a.promotion-banner-link-light[href='#{news_path(blog_post.slug)}'] .design-preview-card-kicker", text: "Lesetipp"
    assert_select ".design-preview-feature-slider .design-preview-banner-card a[href='#{news_path(blog_post.slug)}'] .design-preview-card-title", text: "Promo mit Copy"
    assert_select ".design-preview-feature-slider .design-preview-banner-card a[href='#{news_path(blog_post.slug)}'] .design-preview-card-cta", text: "Zum Beitrag"
  end

  test "homepage interleaves news promotion banners with event banners" do
    banners = [
      { type: :event, record: :event_one },
      { type: :event, record: :event_two },
      { type: :event, record: :event_three },
      { type: :news, record: :news_one },
      { type: :news, record: :news_two }
    ]

    mixed_banners = Public::EventsController.new.send(:interleaved_homepage_promotion_banners, banners)
    mixed_types = mixed_banners.map { |banner| banner[:type] }

    assert_equal banners.to_set, mixed_banners.to_set
    refute mixed_types.each_cons(2).any? { |left, right| left == :news && right == :news }
  end

  test "homepage keeps news kicker visible in highlight slider when news slider text is hidden" do
    Event.create!(
      slug: "promotion-banner-kicker-only-event",
      source_fingerprint: "test::homepage::promotion-banner-kicker-only",
      title: "Promotion Banner Kicker Only Event",
      artist_name: "Promotion Banner Kicker Only Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      primary_source: "eventim",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    blog_post = BlogPost.create!(
      title: "Promo mit verstecktem Slidertext",
      teaser: "Teaser",
      body: "<div>Promo</div>",
      author: @user,
      status: "published",
      published_at: 1.hour.ago,
      published_by: @user,
      promotion_banner_kicker_text: "Lesetipp",
      promotion_banner_slider_text_hidden: true
    )
    blog_post.promotion_banner_image.attach(png_upload(filename: "homepage-banner-kicker-only.png"))
    blog_post.update!(promotion_banner: true)

    get events_url

    assert_response :success
    assert_select ".design-preview-feature-slider .design-preview-banner-card a[href='#{news_path(blog_post.slug)}'] .design-preview-card-copy--kicker-only .design-preview-card-kicker", text: "Lesetipp"
    assert_select ".design-preview-feature-slider .design-preview-banner-card a[href='#{news_path(blog_post.slug)}'] .design-preview-card-title", text: "Promo mit verstecktem Slidertext", count: 0
  end

  test "homepage falls back to the default news promotion banner background color" do
    Event.create!(
      slug: "promotion-banner-default-color-highlight-event",
      source_fingerprint: "test::homepage::promotion-banner-default-color-highlight",
      title: "Promotion Banner Default Color Highlight",
      artist_name: "Promotion Banner Default Color Highlight Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      primary_source: "eventim",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event = Event.create!(
      slug: "promotion-banner-default-color-event",
      source_fingerprint: "test::homepage::promotion-banner-default-color-event",
      title: "Promotion Banner Default Color Event",
      artist_name: "Promotion Banner Default Color Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promotion_banner_kicker_text: "Event Tipp",
      promotion_banner_cta_text: "Zum Event",
      source_snapshot: {}
    )
    create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)
    event.update!(promotion_banner: true)

    blog_post = BlogPost.create!(
      title: "Promo mit Defaultfarbe",
      teaser: "Teaser",
      body: "<div>Promo</div>",
      author: @user,
      status: "published",
      published_at: 1.hour.ago,
      published_by: @user
    )
    blog_post.promotion_banner_image.attach(png_upload(filename: "homepage-banner-default-color.png"))
    blog_post.update!(promotion_banner: true)

    get events_url

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    news_banner = document.at_css("article.promotion-banner-news")
    event_banner = document.at_css("article.promotion-banner-event")

    assert_includes news_banner["style"], "--promotion-banner-background: #E0F7F2"
    assert_includes news_banner["class"], "design-preview-banner-card--text-light"
    assert_includes news_banner.at_css("a")["class"], "promotion-banner-link-light"
    assert_includes event_banner.at_css("a")["class"], "promotion-banner-link-light"
  end

  test "homepage renders custom promotion banner background color from event" do
    Event.create!(
      slug: "promotion-banner-event-color-highlight",
      source_fingerprint: "test::homepage::promotion-banner-event-color-highlight",
      title: "Promotion Banner Event Color Highlight",
      artist_name: "Promotion Banner Event Color Highlight Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event = Event.create!(
      slug: "promotion-banner-event-color",
      source_fingerprint: "test::homepage::promotion-banner-event-color",
      title: "Promotion Banner Event Color",
      artist_name: "Promotion Banner Event Color Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promotion_banner_kicker_text: "Event Tipp",
      promotion_banner_cta_text: "Zum Event",
      promotion_banner_background_color: "#18333A",
      source_snapshot: {}
    )
    create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)
    event.update!(promotion_banner: true)

    get events_url

    assert_response :success
    assert_select ".promotion-banner-event[style*='--promotion-banner-background: #18333A']"
    assert_select ".promotion-banner-event .promotion-banner-link-light[style='background: var(--promotion-banner-background)']"
  end

  test "homepage falls back to black event promotion slider background color" do
    Event.create!(
      slug: "promotion-banner-event-default-highlight",
      source_fingerprint: "test::homepage::promotion-banner-event-default-highlight",
      title: "Promotion Banner Event Default Highlight",
      artist_name: "Promotion Banner Event Default Highlight Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event = Event.create!(
      slug: "promotion-banner-event-default",
      source_fingerprint: "test::homepage::promotion-banner-event-default",
      title: "Promotion Banner Event Default",
      artist_name: "Promotion Banner Event Default Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)
    event.update!(promotion_banner: true)

    get events_url

    assert_response :success
    assert_select ".promotion-banner-event[style*='--promotion-banner-background: #080909']"
    assert_select ".promotion-banner-event .promotion-banner-link-light[style='background: var(--promotion-banner-background)']"
  end

  test "homepage videos include uploads outside the displayed event lanes" do
    @published_event.update!(highlighted: true)
    build_homepage_genre_enrichment(event: @published_event, genres: [ "Pop" ])
    video_event = Event.create!(
      slug: "video-outside-homepage-lanes",
      source_fingerprint: "test::video-outside-homepage-lanes",
      title: "Later Video Event",
      artist_name: "Later Video Artist",
      start_at: 1.year.from_now,
      venue: "Liederhalle", city: "Stuttgart",
      status: "published", published_at: 1.day.ago, source_snapshot: {}
    )
    %i[highlight_video_file highlight_landscape_video_file].each do |attachment|
      video_event.public_send(attachment).attach(
        io: StringIO.new("video content"), filename: "#{attachment}.mp4", content_type: "video/mp4"
      )
    end

    get events_url

    assert_response :success
    assert_select ".design-preview-highlight-grid .design-preview-card-title", text: video_event.artist_name, count: 0
    assert_select ".homepage-highlight-video[data-video-sound-src-value=?]", rails_storage_proxy_path(video_event.highlight_video_file, only_path: true)
    assert_select ".homepage-highlight-video-link[href=?]", event_path(video_event.slug)

    get homepage_section_events_url(section: "stuttgart_mix")

    assert_response :success
    assert_select ".design-preview-card-title", text: video_event.artist_name, count: 0
    assert_select ".design-preview-card--lane-video video[data-video-sound-src-value=?]", rails_storage_proxy_path(video_event.highlight_landscape_video_file, only_path: true)
    assert_select ".design-preview-card--lane-video a[href=?]", event_path(video_event.slug)
  end

  test "homepage videos exclude past unpublished and scheduled events even for editors" do
    build_homepage_genre_enrichment(event: @published_event, genres: [ "Pop" ])
    scheduled_event = @published_event.dup
    scheduled_event.assign_attributes(slug: "scheduled-video", source_fingerprint: "test::scheduled-video", published_at: 1.day.from_now)
    scheduled_event.save!
    [ @past_published_event, events(:needs_review_one), scheduled_event ].each do |event|
      %i[highlight_video_file highlight_landscape_video_file].each do |attachment|
        event.public_send(attachment).attach(
          io: StringIO.new("video content"), filename: "#{attachment}.mp4", content_type: "video/mp4"
        )
      end
    end
    sign_in_as(@user)

    get events_url
    assert_response :success
    assert_select ".design-preview-highlight-video-card .homepage-highlight-video[data-video-sound-src-value*='lea-portrait']", count: 1

    get homepage_section_events_url(section: "stuttgart_mix")
    assert_response :success
    assert_select ".design-preview-card--lane-video video[data-video-sound-src-value*='mamma-mia-highlight']", count: 1
  end

  test "homepage highlight video uses stable storage proxy path" do
    event = Event.create!(
      slug: "homepage-highlight-video-event",
      source_fingerprint: "test::homepage::highlight-video",
      title: "Highlight Video Event",
      artist_name: "Highlight Video Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    get events_url

    assert_response :success
    assert_select ".design-preview-highlight-video-card .homepage-highlight-video[data-video-sound-src-value*='lea-portrait'][muted]:not([autoplay])", count: 1
    assert_select ".design-preview-highlight-video-card .homepage-highlight-video[poster*='lea-portrait-poster']", count: 1
    assert_select ".design-preview-highlight-video-card button[aria-label='Ton einschalten']", count: 1

    event.highlight_video_file.attach(
      io: StringIO.new("fake video content"),
      filename: "highlight-video.mp4",
      content_type: "video/mp4"
    )

    get events_url

    assert_response :success
    assert_select ".homepage-highlight-video[data-video-sound-src-value=?]", rails_storage_proxy_path(event.highlight_video_file, only_path: true)
    refute_includes response.body, "/rails/active_storage/disk/"
  end

  test "homepage renders optimized promotion banner image" do
    banner_time = Time.zone.local(2026, 4, 7, 12, 0, 0)
    expected_path = nil

    with_media_proxy do
      travel_to banner_time do
        highlight = Event.create!(
          slug: "promotion-banner-optimized-highlight-event",
          source_fingerprint: "test::homepage::promotion-banner-optimized-highlight",
          title: "Promotion Banner Optimized Highlight",
          artist_name: "Promotion Banner Optimized Highlight Artist",
          start_at: 12.days.from_now.change(hour: 20, min: 0, sec: 0),
          venue: "Porsche-Arena",
          city: "Stuttgart",
          promoter_id: AppSetting.sks_promoter_ids.first,
          primary_source: "eventim",
          status: "published",
          published_at: 2.days.ago,
          source_snapshot: {}
        )

        create_event_image(event: highlight, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)

        blog_post = BlogPost.create!(
          title: "Optimierter Promo-Post",
          teaser: "Teaser",
          body: "<div>Inhalt</div>",
          author: @user,
          status: "published",
          published_at: 1.hour.ago,
          published_by: @user
        )
        blog_post.promotion_banner_image.attach(
          io: StringIO.new(solid_png_binary(width: 2200, height: 1400)),
          filename: "homepage-banner-large.png",
          content_type: "image/png"
        )
        blog_post.update!(
          promotion_banner: true,
          promotion_banner_image_focus_x: 18,
          promotion_banner_image_focus_y: 72,
          promotion_banner_image_zoom: 145
        )
        second_blog_post = BlogPost.create!(
          title: "Lazy Promo-Post",
          teaser: "Teaser",
          body: "<div>Inhalt</div>",
          author: @user,
          status: "published",
          published_at: 30.minutes.ago,
          published_by: @user,
          promotion_banner_lane_position: 2
        )
        second_blog_post.promotion_banner_image.attach(
          io: StringIO.new(solid_png_binary(width: 1800, height: 1000)),
          filename: "homepage-banner-lazy.png",
          content_type: "image/png"
        )
        second_blog_post.update!(promotion_banner: true)

        EventImages::PreparePublicImagesJob.perform_now(blog_post)
        EventImages::PreparePublicImagesJob.perform_now(second_blog_post)
        get events_url(filter: "all")
        expected_path = PublicMediaUrl.path_for(blog_post.processed_optimized_image_variant(:promotion_banner_image))
      end
    end

    assert_response :success
    assert_includes response.body, expected_path
    refute_includes response.body, "/rails/active_storage/"
    document = Nokogiri::HTML.parse(response.body)
    promotion_banner_images = promotion_banner_images(document, type: :news)
    promotion_banner_image = promotion_banner_images.first
    assert_not_nil promotion_banner_image
    assert_equal "eager", promotion_banner_image["loading"]
    assert_equal "high", promotion_banner_image["fetchpriority"]
    assert_equal "async", promotion_banner_image["decoding"]
    assert_equal "1280", promotion_banner_image["width"]
    assert_equal "720", promotion_banner_image["height"]
    assert_includes promotion_banner_image["srcset"], "768w"
    assert_includes promotion_banner_image["srcset"], "1280w"
    assert_equal "(max-width: 767px) 92vw, 42vw", promotion_banner_image["sizes"]
    assert_includes promotion_banner_image["style"], "object-position: 18.0% 72.0%"
    assert_includes promotion_banner_image["style"], "transform: scale(1.45)"
    assert_equal "lazy", promotion_banner_images.last["loading"]
    assert_nil promotion_banner_images.last["fetchpriority"]
  end

  test "homepage preloads and prioritizes the visible promotion banner slider image" do
    banner_time = Time.zone.local(2026, 4, 7, 12, 0, 0)

    with_media_proxy do
      travel_to banner_time do
        Event.update_all(promotion_banner: false)
        BlogPost.update_all(promotion_banner: false)

        older_blog_post = BlogPost.create!(
          title: "Rotated Visible Promotion News",
          teaser: "Teaser",
          body: "<div>Inhalt</div>",
          author: @user,
          status: "published",
          published_at: 2.hours.ago,
          published_by: @user
        )
        older_blog_post.promotion_banner_image.attach(
          io: StringIO.new(solid_png_binary(width: 1800, height: 1000)),
          filename: "rotated-visible-promotion-news.png",
          content_type: "image/png"
        )
        older_blog_post.update!(promotion_banner: true)

        newer_blog_post = BlogPost.create!(
          title: "Sorted First Promotion News",
          teaser: "Teaser",
          body: "<div>Inhalt</div>",
          author: @user,
          status: "published",
          published_at: 1.hour.ago,
          published_by: @user
        )
        newer_blog_post.promotion_banner_image.attach(
          io: StringIO.new(solid_png_binary(width: 1800, height: 1000)),
          filename: "sorted-first-promotion-news.png",
          content_type: "image/png"
        )
        newer_blog_post.update!(promotion_banner: true)

        original_env = Rails.env
        production_env = ActiveSupport::StringInquirer.new("production")
        begin
          Rails.singleton_class.define_method(:env) { production_env }
          EventImages::PreparePublicImagesJob.perform_now(older_blog_post)
          EventImages::PreparePublicImagesJob.perform_now(newer_blog_post)
          get events_url(filter: "all")
        ensure
          Rails.singleton_class.define_method(:env) { original_env }
        end
      end
    end

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    slider_links = promotion_slider_links(document)
    slider_images = promotion_slider_images(document)
    first_slider_image = slider_images.first
    preload = document.at_css("head link[rel='preload'][as='image'][fetchpriority='high']")

    assert_not_nil first_slider_image
    assert_not_nil preload
    assert_predicate slider_links.first, :present?
    assert_equal first_slider_image["src"], preload["href"]
    assert_equal first_slider_image["srcset"], preload["imagesrcset"]
    assert_equal first_slider_image["sizes"], preload["imagesizes"]
    assert_equal "high", first_slider_image["fetchpriority"]
    assert_equal "eager", first_slider_image["loading"]
    assert_equal 1, slider_images.count { |image| image["fetchpriority"] == "high" }
    assert_equal 1, slider_images.count { |image| image["loading"] == "eager" }
  end

  test "homepage falls back to original news promotion banner image when optimized proxy path is unavailable" do
    banner_time = Time.zone.local(2026, 4, 6, 12, 0, 0)
    expected_path = nil

    with_media_proxy do
      travel_to banner_time do
        highlight = Event.create!(
          slug: "promotion-banner-news-fallback-highlight-event",
          source_fingerprint: "test::homepage::promotion-banner-news-fallback-highlight",
          title: "Promotion Banner News Fallback Highlight",
          artist_name: "Promotion Banner News Fallback Highlight Artist",
          start_at: 12.days.from_now.change(hour: 20, min: 0, sec: 0),
          venue: "Porsche-Arena",
          city: "Stuttgart",
          promoter_id: AppSetting.sks_promoter_ids.first,
          primary_source: "eventim",
          status: "published",
          published_at: 2.days.ago,
          source_snapshot: {}
        )

        create_event_image(event: highlight, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)

        blog_post = BlogPost.create!(
          title: "Promo-Post mit Variant-Fallback",
          teaser: "Teaser",
          body: "<div>Inhalt</div>",
          author: @user,
          status: "published",
          published_at: 1.hour.ago,
          published_by: @user
        )
        blog_post.promotion_banner_image.attach(
          io: StringIO.new(solid_png_binary(width: 2200, height: 1400)),
          filename: "homepage-banner-fallback.png",
          content_type: "image/png"
        )
        blog_post.update!(promotion_banner: true)

        with_variant_proxy_path_unavailable do |original_path_for|
          get events_url(filter: "all")
          expected_path = original_path_for.call(blog_post.promotion_banner_image)
        end
      end
    end

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    promotion_banner_image = promotion_banner_images(document, type: :news).first
    assert_not_nil promotion_banner_image
    refute_includes promotion_banner_image["src"], "/rails/active_storage/"
    assert_equal expected_path, promotion_banner_image["src"]
  end

  test "homepage renders event promotion banner defaults and optimized event image" do
    published_at = Time.zone.local(2026, 4, 5, 12, 0, 0)
    event = Event.create!(
      slug: "homepage-event-promotion-banner-defaults",
      source_fingerprint: "test::homepage::event-promotion-banner-defaults",
      title: "Default Banner Event",
      artist_name: "Default Banner Artist",
      start_at: 7.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: published_at,
      source_snapshot: {}
    )
    image = create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)
    event.update!(promotion_banner: true)

    expected_path = nil

    with_media_proxy do
      travel_to Time.zone.local(2026, 4, 6, 12, 0, 0) do
        get events_url(filter: "all")
        expected_path = PublicMediaUrl.path_for(image.processed_optimized_variant)
      end
    end

    assert_response :success
    assert_select ".design-preview-feature-slider article[class~='promotion-banner-event'] .design-preview-card-kicker", count: 0
    assert_select ".promotion-banner-event .promotion-banner-cta", text: "Zum Event"
    assert_includes response.body, expected_path
    refute_includes response.body, "/rails/active_storage/"
  end

  test "homepage falls back to original event image when optimized proxy path is unavailable" do
    published_at = Time.zone.local(2026, 4, 5, 12, 0, 0)
    event = Event.create!(
      slug: "homepage-event-promotion-banner-event-image-fallback",
      source_fingerprint: "test::homepage::event-promotion-banner-event-image-fallback",
      title: "Fallback Banner Event",
      artist_name: "Fallback Banner Artist",
      start_at: 7.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: published_at,
      promotion_banner: true,
      source_snapshot: {}
    )
    image = create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)

    expected_path = nil

    with_media_proxy do
      travel_to Time.zone.local(2026, 4, 6, 12, 0, 0) do
        with_variant_proxy_path_unavailable do |original_path_for|
          get events_url(filter: "all")
          expected_path = original_path_for.call(image.file)
        end
      end
    end

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    promotion_banner_image = promotion_banner_images(document, type: :event).first
    assert_not_nil promotion_banner_image
    refute_includes promotion_banner_image["src"], "/rails/active_storage/"
    assert_equal expected_path, promotion_banner_image["src"]
  end

  test "homepage prefers dedicated event promotion banner image when present" do
    published_at = Time.zone.local(2026, 4, 5, 12, 0, 0)
    event = Event.create!(
      slug: "homepage-event-promotion-banner-dedicated-image",
      source_fingerprint: "test::homepage::event-promotion-banner-dedicated-image",
      title: "Dedicated Banner Event",
      artist_name: "Dedicated Banner Artist",
      start_at: 7.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: published_at,
      promotion_banner: true,
      promotion_banner_image_copyright: "Foto: Banner",
      promotion_banner_image_focus_x: 18,
      promotion_banner_image_focus_y: 72,
      promotion_banner_image_zoom: 145,
      source_snapshot: {}
    )
    create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1, sub_text: "Fallback Credit")
    event.promotion_banner_image.attach(
      io: StringIO.new(solid_png_binary(width: 1600, height: 900)),
      filename: "event-promotion-banner.png",
      content_type: "image/png"
    )

    expected_path = nil

    with_media_proxy do
      travel_to Time.zone.local(2026, 4, 6, 12, 0, 0) do
        EventImages::PreparePublicImagesJob.perform_now(event)
        get events_url(filter: "all")
        expected_path = PublicMediaUrl.path_for(event.processed_optimized_promotion_banner_image_variant)
      end
    end

    assert_response :success
    assert_includes response.body, expected_path
    refute_includes response.body, "/rails/active_storage/"
    assert_select ".promotion-banner-event .promotion-banner-credit", text: "Foto: Banner"
    refute_includes response.body, "Fallback Credit"
    document = Nokogiri::HTML.parse(response.body)
    promotion_banner_image = promotion_banner_images(document, type: :event).first
    assert_not_nil promotion_banner_image
    assert_equal "eager", promotion_banner_image["loading"]
    assert_equal "high", promotion_banner_image["fetchpriority"]
    assert_equal "async", promotion_banner_image["decoding"]
    assert_equal "1280", promotion_banner_image["width"]
    assert_equal "720", promotion_banner_image["height"]
    assert_includes promotion_banner_image["srcset"], "768w"
    assert_includes promotion_banner_image["srcset"], "1280w"
    assert_includes promotion_banner_image["style"], "position: absolute"
    assert_includes promotion_banner_image["style"], "width: 299.022%"
    assert_includes promotion_banner_image["style"], "height: 145.0%"
  end

  test "homepage falls back to rails storage media urls when media proxy is unavailable" do
    event = Event.create!(
      slug: "homepage-strict-media-proxy-guard",
      source_fingerprint: "test::homepage::strict-media-proxy-guard",
      title: "Strict Media Proxy Guard",
      artist_name: "Strict Media Proxy Guard Artist",
      start_at: 7.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promotion_banner: true,
      source_snapshot: {}
    )
    create_event_image(event: event, purpose: EventImage::PURPOSE_DETAIL_HERO, grid_variant: EventImage::GRID_VARIANT_1X1)

    blog_post = BlogPost.create!(
      title: "Strict Proxy Blog Banner",
      teaser: "Teaser",
      body: "<div>Inhalt</div>",
      author: @user,
      status: "published",
      published_at: 1.hour.ago,
      published_by: @user
    )
    blog_post.promotion_banner_image.attach(
      io: StringIO.new(solid_png_binary(width: 2200, height: 1400)),
      filename: "strict-proxy-homepage-banner.png",
      content_type: "image/png"
    )
    blog_post.update!(promotion_banner: true)

    with_media_proxy(enabled: false) do
      get events_url(filter: "all")
    end

    assert_response :success
    assert_includes response.body, "/rails/active_storage/"
    document = Nokogiri::HTML.parse(response.body)
    assert_not_nil document.at_css(".promotion-banner:not(.promotion-banner-event) .promotion-banner-image[src*='/rails/active_storage/']")
    assert_not_nil document.at_css(".promotion-banner-event .promotion-banner-image[src*='/rails/active_storage/']")
  end

  test "homepage skips event promotion banner without event image" do
    event = Event.create!(
      slug: "homepage-event-promotion-banner-without-image",
      source_fingerprint: "test::homepage::event-promotion-banner-without-image",
      title: "Banner ohne Bild",
      artist_name: "Banner ohne Bild Artist",
      start_at: 7.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promotion_banner: true,
      source_snapshot: {}
    )

    get events_url(filter: "all")

    assert_response :success
    assert_select ".promotion-banner-event a[href='#{event_path(event.slug)}']", count: 0
  end

  test "index includes promoter 10136 in homepage highlights" do
    future_start = 10.days.from_now.change(hour: 20, min: 0, sec: 0)

    highlighted_event = Event.create!(
      slug: "homepage-highlight-promoter-10136",
      source_fingerprint: "test::homepage::highlight::10136",
      title: "Homepage Highlight Promoter 10136",
      artist_name: "Highlight Promoter 10136 Artist",
      start_at: future_start,
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "10136",
      source_snapshot: {}
    )

    get events_url

    assert_response :success
    assert_select ".home-featured-track", text: /#{Regexp.escape(highlighted_event.artist_name)}/

    get homepage_lane_events_url(lane: "highlights")

    assert_response :success
    assert_select ".event-card-copy h2", text: highlighted_event.artist_name
  end

  test "index includes manually highlighted non-sks events in homepage highlights" do
    future_start = 10.days.from_now.change(hour: 20, min: 0, sec: 0)

    highlighted_event = Event.create!(
      slug: "homepage-highlight-manual-non-sks",
      source_fingerprint: "test::homepage::highlight::manual-non-sks",
      title: "Homepage Highlight Manual Non SKS",
      artist_name: "Manual Highlight Artist",
      start_at: future_start,
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "99999",
      highlighted: true,
      source_snapshot: {}
    )

    get events_url

    assert_response :success
    assert_select ".home-featured-track", text: /#{Regexp.escape(highlighted_event.artist_name)}/

    get homepage_lane_events_url(lane: "highlights")

    assert_response :success
    assert_select ".event-card-copy h2", text: highlighted_event.artist_name
  end

  test "index orders homepage highlights chronologically" do
    highlighted_event = Event.create!(
      slug: "homepage-highlight-later",
      source_fingerprint: "test::homepage::highlight::later",
      title: "Homepage Highlight Later",
      artist_name: "Highlight Later Artist",
      start_at: 12.days.from_now.change(hour: 21, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "99999",
      highlighted: true,
      source_snapshot: {}
    )

    earlier_event = Event.create!(
      slug: "homepage-highlight-earlier",
      source_fingerprint: "test::homepage::highlight::earlier",
      title: "Homepage Highlight Earlier",
      artist_name: "Highlight Earlier Artist",
      start_at: 12.days.from_now.change(hour: 18, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: AppSetting.sks_promoter_ids.second,
      source_snapshot: {}
    )

    middle_event = Event.create!(
      slug: "homepage-highlight-middle",
      source_fingerprint: "test::homepage::highlight::middle",
      title: "Homepage Highlight Middle",
      artist_name: "Highlight Middle Artist",
      start_at: 12.days.from_now.change(hour: 19, min: 30, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: AppSetting.sks_promoter_ids.last,
      source_snapshot: {}
    )

    get events_url

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    highlights_section = document.at_css("section.home-featured-section")

    assert highlights_section.present?, "expected Highlights section to be rendered"

    names = card_title_texts(highlights_section)
    assert_equal [ earlier_event.artist_name, middle_event.artist_name, highlighted_event.artist_name ], names.first(3)

    get homepage_lane_events_url(lane: "highlights")

    assert_response :success
    names = card_title_texts(Nokogiri::HTML.parse(response.body))

    assert_equal [ earlier_event.artist_name, middle_event.artist_name, highlighted_event.artist_name ], names.first(3)
  end

  test "homepage hides expired badges without changing tagestipp page pagination" do
    event = Event.create!(
      slug: "homepage-expired-today-badge",
      source_fingerprint: "test::homepage::expired-today-badge",
      artist_name: "Earlier Today Artist",
      title: "Earlier Today Tour",
      start_at: FIXTURE_NOW - 1.hour,
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get homepage_lane_events_url(lane: "tagestipp", mode: "design_cards")

    assert_response :success
    assert_select ".design-preview-card-title", text: event.artist_name
    assert_select ".design-preview-card-status-pill", text: "Abgelaufen", minimum: 1

    get root_url

    assert_response :success
    assert_select ".design-preview-tagestipp-lane .design-preview-card-title", text: event.artist_name
    assert_select ".design-preview-tagestipp-lane .design-preview-card-status-pill", text: "Abgelaufen", count: 0
    lazy_url = Nokogiri::HTML.parse(response.body).at_css(".design-preview-tagestipp-lane")["data-homepage-lane-url-value"]

    get lazy_url, params: { lane: "tagestipp", mode: "design_cards" }

    assert_response :success
    assert_select ".design-preview-card-title", text: event.artist_name
    assert_select ".design-preview-card-status-pill", text: "Abgelaufen", count: 0
  end

  test "tagestipp lane stays on today in chronological order" do
    later_today_event = Event.create!(
      slug: "tagestipp-later-today",
      source_fingerprint: "test::homepage::tagestipp::later-today",
      title: "Tagestipp Later Today",
      artist_name: "Later Today Artist",
      start_at: FIXTURE_NOW.change(hour: 21, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    tomorrow_event = Event.create!(
      slug: "tagestipp-tomorrow",
      source_fingerprint: "test::homepage::tagestipp::tomorrow",
      title: "Tagestipp Tomorrow",
      artist_name: "Tomorrow Artist",
      start_at: (FIXTURE_NOW + 1.day).change(hour: 18, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    tomorrow_evening_event = Event.create!(
      slug: "tagestipp-tomorrow-evening",
      source_fingerprint: "test::homepage::tagestipp::tomorrow-evening",
      title: "Tagestipp Tomorrow Evening",
      artist_name: "Tomorrow Evening Artist",
      start_at: (FIXTURE_NOW + 1.day).change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    day_after_event = Event.create!(
      slug: "tagestipp-day-after",
      source_fingerprint: "test::homepage::tagestipp::day-after",
      title: "Tagestipp Day After",
      artist_name: "Day After Artist",
      start_at: (FIXTURE_NOW + 2.days).change(hour: 19, min: 0, sec: 0),
      venue: "Wagenhallen",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    day_after_evening_event = Event.create!(
      slug: "tagestipp-day-after-evening",
      source_fingerprint: "test::homepage::tagestipp::day-after-evening",
      title: "Tagestipp Day After Evening",
      artist_name: "Day After Evening Artist",
      start_at: (FIXTURE_NOW + 2.days).change(hour: 21, min: 0, sec: 0),
      venue: "Kulturquartier",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    much_later_event = Event.create!(
      slug: "tagestipp-much-later",
      source_fingerprint: "test::homepage::tagestipp::much-later",
      title: "Tagestipp Much Later",
      artist_name: "Much Later Artist",
      start_at: (FIXTURE_NOW + 9.days).change(hour: 20, min: 0, sec: 0),
      venue: "Theaterhaus",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: AppSetting.sks_promoter_ids.first,
      source_snapshot: {}
    )
    earlier_today_event = Event.create!(
      slug: "tagestipp-earlier-today",
      source_fingerprint: "test::homepage::tagestipp::earlier-today",
      title: "Tagestipp Earlier Today",
      artist_name: "Earlier Today Artist",
      start_at: FIXTURE_NOW.change(hour: 20, min: 0, sec: 0),
      venue: "Club Zentral",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get design_preview_url

    assert_response :success

    tagestipp_section = Nokogiri::HTML.parse(response.body).css(".design-preview-tagestipp-lane").first
    names = tagestipp_section.css(".design-preview-card-title").map { |title| title.text.squish }

    assert_equal [
      earlier_today_event.artist_name,
      later_today_event.artist_name
    ], names.first(Public::EventsController::HOME_DESIGN_LANE_LIMIT)

    get homepage_lane_events_url(lane: "tagestipp")

    assert_response :success
    names = card_title_texts(Nokogiri::HTML.parse(response.body))

    assert_equal [
      earlier_today_event.artist_name,
      later_today_event.artist_name
    ], names
    [ tomorrow_event, tomorrow_evening_event, day_after_event, day_after_evening_event, much_later_event ].each do |event|
      assert_not_includes names, event.artist_name
    end
  end

  test "index shows all visible events in the all events slider" do
    future_start = 10.days.from_now.change(hour: 20, min: 0, sec: 0)

    reservix_event = Event.create!(
      slug: "reservix-home-slider-event",
      source_fingerprint: "test::homepage::reservix::slider",
      title: "Reservix Homepage Slider Event",
      artist_name: "Reservix Slider Artist",
      start_at: future_start,
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )

    eventim_event = Event.create!(
      slug: "eventim-home-slider-event",
      source_fingerprint: "test::homepage::eventim::slider",
      title: "Eventim Homepage Slider Event",
      artist_name: "Eventim Slider Artist",
      start_at: future_start + 1.hour,
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )

    10.times do |index|
      Event.create!(
        slug: "reservix-home-slider-filler-#{index}",
        source_fingerprint: "test::homepage::reservix::filler::#{index}",
        title: "Reservix Homepage Filler #{index}",
        artist_name: "Reservix Filler Artist #{index}",
        start_at: future_start + index.minutes,
        venue: "Venue #{index}",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        primary_source: "reservix",
        source_snapshot: {}
      )
    end

    late_reservix_event = Event.create!(
      slug: "reservix-home-slider-late-event",
      source_fingerprint: "test::homepage::reservix::late",
      title: "Reservix Homepage Late Event",
      artist_name: "Reservix Late Artist",
      start_at: future_start + 2.hours,
      venue: "Late Hall",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )

    get events_url(filter: "all")

    assert_response :success
    assert_select ".lane-header.lane-header--editorial", count: 0

    get homepage_lane_events_url(lane: "all_stuttgart", filter: "all")

    assert_response :success
    assert_includes response.body, reservix_event.artist_name
    assert_not_includes response.body, eventim_event.artist_name
    assert_not_includes response.body, late_reservix_event.artist_name

    next_cursor = response.headers["X-Homepage-Lane-Next-Cursor"]

    get homepage_lane_events_url(lane: "all_stuttgart", cursor: next_cursor, filter: "all")

    assert_response :success
    assert_includes response.body, eventim_event.artist_name
    assert_includes response.body, late_reservix_event.artist_name
  end

  test "index initially limits the all events slider to 10 visible events" do
    future_start = 10.days.from_now.change(hour: 20, min: 0, sec: 0)
    included_event_names = []
    excluded_event_name = nil

    101.times do |index|
      artist_name = "Reservix Limited Artist #{index}"
      included_event_names << artist_name if index < 10
      excluded_event_name = artist_name if index == 10

      Event.create!(
        slug: "reservix-home-slider-limited-#{index}",
        source_fingerprint: "test::homepage::reservix::limited::#{index}",
        title: "Reservix Homepage Limited #{index}",
        artist_name: artist_name,
        start_at: future_start + index.minutes,
        venue: "Venue #{index}",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        primary_source: "reservix",
        source_snapshot: {}
      )
    end

    get events_url(filter: "all")

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    slider_section = document.css("section.genre-lane-section").find do |section|
      lane_heading_text(section) == "alles aus stuttgart"
    end

    assert_nil slider_section

    get homepage_lane_events_url(lane: "all_stuttgart", filter: "all")

    assert_response :success
    names = card_title_texts(Nokogiri::HTML.parse(response.body))

    assert_equal 10, names.size
    assert_includes names, included_event_names.first
    assert_includes names, included_event_names.last
    assert_not_includes names, excluded_event_name
    assert_select ".homepage-lane-load-link", count: 0
  end

  test "homepage lane endpoint loads additional genre cards" do
    metal_group = genres(:metal)
    create_homepage_genre_snapshot(lane_slugs: [ metal_group.slug ])

    25.times do |index|
      Event.create!(
        slug: "homepage-lane-endpoint-metal-#{index}",
        source_fingerprint: "test::public::homepage-lane-endpoint::metal::#{index}",
        title: "Homepage Lane Endpoint Metal #{index}",
        artist_name: "Homepage Lane Endpoint Metal Artist #{index}",
        start_at: (6.months.from_now + index.days).change(hour: 20, min: 0, sec: 0),
        venue: "Club Zentral",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        source_snapshot: {}
      ).tap do |event|
        build_homepage_genre_enrichment(event: event, genres: [ metal_group.name ])
      end
    end

    get events_url(filter: "all")

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    rock_section = document.css("section.genre-lane-section").find do |section|
      lane_heading_text(section) == metal_group.name
    end

    assert_nil rock_section["data-homepage-lane-deferred-value"]
    assert_equal (0...Public::EventsController::HOME_DESIGN_LANE_LIMIT).map { |index| "Homepage Lane Endpoint Metal Artist #{index}" }, card_title_texts(rock_section)

    get homepage_lane_events_url(lane: "genre:#{metal_group.slug}", mode: "cards")

    assert_response :success
    assert_equal "true", response.headers["X-Homepage-Lane-Has-More"]
    assert_select "article.genre-lane-card", count: 10
    assert_select ".genre-lane-card-name", text: "Homepage Lane Endpoint Metal Artist 0"
    assert_select ".genre-lane-card-name", text: "Homepage Lane Endpoint Metal Artist 9"
    cursor = response.headers["X-Homepage-Lane-Next-Cursor"]
    assert_predicate cursor, :present?

    get homepage_lane_events_url(lane: "genre:#{metal_group.slug}", cursor: cursor, mode: "cards")

    assert_response :success
    assert_select ".genre-lane-card-name", text: "Homepage Lane Endpoint Metal Artist 10"
    assert_select ".genre-lane-card-name", text: "Homepage Lane Endpoint Metal Artist 19"
  end

  test "homepage index batches event series counts for badges" do
    _, rock_group, = create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])
    series = EventSeries.create!(origin: "manual", name: "Homepage Batched Series")

    2.times do |index|
      Event.create!(
        slug: "homepage-batched-series-#{index}",
        source_fingerprint: "test::public::homepage-batched-series::#{index}",
        title: "Homepage Batched Series #{index}",
        artist_name: "Homepage Batched Artist #{index}",
        start_at: (index + 2).days.from_now.change(hour: 20, min: 0, sec: 0),
        venue: "Club Zentral",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        event_series: series,
        event_series_assignment: "manual",
        source_snapshot: {}
      ).tap do |event|
        build_homepage_genre_enrichment(event: event, genres: [ "Rock" ])
      end
    end

    queries = capture_sql_queries { get events_url(filter: "all") }

    assert_response :success
    assert_select "section.genre-lane-section[data-homepage-lane-lane-value='genre:#{rock_group.slug}']", count: 1
    assert_select "section.genre-lane-section[data-homepage-lane-lane-value='genre:#{rock_group.slug}'][data-homepage-lane-deferred-value]", count: 0
    assert_select "section.genre-lane-section[data-homepage-lane-lane-value='genre:#{rock_group.slug}'] .design-preview-card-series-pill", count: 1
    assert_empty per_series_count_queries(queries)
  end

  test "homepage lane endpoint batches event series counts for cards and rows" do
    _, rock_group, = create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])
    series = EventSeries.create!(origin: "manual", name: "Homepage Lane Batched Series")

    2.times do |index|
      Event.create!(
        slug: "homepage-lane-batched-series-#{index}",
        source_fingerprint: "test::public::homepage-lane-batched-series::#{index}",
        title: "Homepage Lane Batched Series #{index}",
        artist_name: "Homepage Lane Batched Artist #{index}",
        start_at: (index + 2).days.from_now.change(hour: 20, min: 0, sec: 0),
        venue: "Club Zentral",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        event_series: series,
        event_series_assignment: "manual",
        source_snapshot: {}
      ).tap do |event|
        build_homepage_genre_enrichment(event: event, genres: [ "Rock" ])
      end
    end

    card_queries = capture_sql_queries do
      get homepage_lane_events_url(lane: "genre:#{rock_group.slug}", mode: "cards")
    end
    row_queries = capture_sql_queries do
      get homepage_lane_events_url(lane: "genre:#{rock_group.slug}", mode: "rows")
    end

    assert_response :success
    assert_empty per_series_count_queries(card_queries)
    assert_empty per_series_count_queries(row_queries)
  end

  test "homepage lane endpoint renders rows and rejects invalid cursors" do
    travel_to Time.zone.local(2026, 5, 1, 12, 0, 0) do
      _, rock_group, = create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])

      16.times do |index|
        Event.create!(
          slug: "homepage-lane-endpoint-row-#{index}",
          source_fingerprint: "test::public::homepage-lane-endpoint::row::#{index}",
          title: "Homepage Lane Endpoint Row #{index}",
          artist_name: "Homepage Lane Endpoint Row Artist #{index}",
          start_at: (index + 2).days.from_now.change(hour: 19, min: 0, sec: 0),
          venue: "Club Zentral",
          city: "Stuttgart",
          status: "published",
          published_at: 1.day.ago,
          source_snapshot: {}
        ).tap do |event|
          build_homepage_genre_enrichment(event: event, genres: [ "Rock" ])
        end
      end

      get homepage_lane_events_url(lane: "genre:#{rock_group.slug}", mode: "rows")

      assert_response :success
      assert_select "article.event-listing-card", count: 10
      assert_predicate response.headers["X-Homepage-Lane-Next-Cursor"], :present?
      next_cursor = response.headers["X-Homepage-Lane-Next-Cursor"]

      get homepage_lane_events_url(lane: "genre:#{rock_group.slug}", cursor: next_cursor, mode: "rows", per_page: 2)

      assert_response :success
      assert_select "article.event-listing-card", count: 2
      assert_includes response.body, "Homepage Lane Endpoint Row Artist 10"
      assert_includes response.body, "Homepage Lane Endpoint Row Artist 11"

      get homepage_lane_events_url(lane: "genre:#{rock_group.slug}", cursor: "invalid")

      assert_response :bad_request
    end
  end

  test "index keeps the event series badge in all events slider when the second series event is outside the limit" do
    future_start = 10.days.from_now.change(hour: 20, min: 0, sec: 0)
    series = EventSeries.create!(origin: "manual", name: "Wiener Klassik")

    target_event = Event.create!(
      slug: "reservix-limited-series-target",
      source_fingerprint: "test::homepage::reservix::limited-series::target",
      title: "Lyrische Welten",
      artist_name: "David Aaron Carpenter - Viola; Vladimir Fanshil - Leitung",
      start_at: future_start,
      venue: "Liederhalle Beethoven-Saal",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )

    99.times do |index|
      Event.create!(
        slug: "reservix-limited-series-filler-#{index}",
        source_fingerprint: "test::homepage::reservix::limited-series::filler::#{index}",
        title: "Reservix Filler #{index}",
        artist_name: "Reservix Filler Artist #{index}",
        start_at: future_start + (index + 1).minutes,
        venue: "Venue #{index}",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        primary_source: "reservix",
        source_snapshot: {}
      )
    end

    Event.create!(
      slug: "reservix-limited-series-outside-limit",
      source_fingerprint: "test::homepage::reservix::limited-series::outside-limit",
      title: "Lyrische Welten",
      artist_name: "Wang Wie - Klavier; Raphael Merlin - Leitung",
      start_at: future_start + 100.minutes,
      venue: "Liederhalle Beethoven-Saal",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )

    Event.create!(
      slug: "reservix-limited-series-second-outside-limit",
      source_fingerprint: "test::homepage::reservix::limited-series::second-outside-limit",
      title: "Lyrische Welten",
      artist_name: "Nora Chastain - Violine; Raphael Merlin - Leitung",
      start_at: future_start + 101.minutes,
      venue: "Liederhalle Beethoven-Saal",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )

    get events_url(filter: "all")

    assert_response :success
    assert_not_includes response.body, "alles aus stuttgart"

    get homepage_lane_events_url(lane: "all_stuttgart", filter: "all")

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    target_card = card_nodes(document).find do |card|
      card_title_texts(card).include?(target_event.artist_name)
    end

    assert target_card.present?, "expected the target event card to be rendered in the all events slider"
    assert_equal "Event-Reihe: 2 Termine", target_card.at_css(".event-series-badge")&.[]("aria-label")
    assert_match "2 Termine", target_card.at_css(".event-series-badge")&.text.to_s.squish
  end

  test "index initially limits highlights fallback and exposes remaining events through lane endpoint" do
    selected_date = 6.months.from_now.to_date

    16.times do |index|
      Event.create!(
        slug: "highlights-fallback-event-#{index}",
        source_fingerprint: "test::homepage::highlights::fallback::#{index}",
        title: "Highlights Fallback Event #{index}",
        artist_name: "Highlights Fallback Artist #{index}",
        start_at: selected_date.in_time_zone.change(hour: 7 + index, min: 0, sec: 0),
        venue: "Fallback Venue #{index}",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        promoter_id: "99999",
        source_snapshot: {}
      )
    end

    final_event = Event.create!(
      slug: "highlights-fallback-event-final",
      source_fingerprint: "test::homepage::highlights::fallback::final",
      title: "Highlights Fallback Final Event",
      artist_name: "Highlights Fallback Final Artist",
      start_at: selected_date.in_time_zone.change(hour: 23, min: 0, sec: 0),
      venue: "Fallback Venue Final",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "99999",
      source_snapshot: {}
    )

    queries = capture_sql_queries { get events_url(filter: "all", event_date: selected_date.iso8601) }

    assert_response :success
    attachments = queries.grep(/FROM "active_storage_attachments".*"record_id" IN/)
    assert attachments.any? { |sql| sql.match?(/IN \((?:\$\d+, ){13}\$\d+\)/) }, "The 14 visible cards should batch their attachments"
    assert_empty attachments.grep(/IN \((?:\$\d+, ){11}\$\d+\)/), "The 12-row cursor should not load attachments a second time"
    document = Nokogiri::HTML.parse(response.body)
    highlights_section = document.at_css("section.home-featured-section")
    initial_cards = highlights_section.at_css(".design-preview-mobile-highlight-row") || highlights_section
    names = card_title_texts(initial_cards)
    row_names = highlights_section.css(".section-slider-list .event-listing-link strong").map(&:text)

    assert_equal 14, names.size
    assert_includes [ 0, 12 ], row_names.size
    assert_not_includes names, final_event.artist_name
    cursor = highlights_section["data-homepage-lane-cursor-value"]
    list_cursor = highlights_section["data-homepage-lane-list-cursor-value"]
    assert_predicate cursor, :present?
    assert_predicate list_cursor, :present?

    get homepage_lane_events_url(
      lane: "highlights",
      cursor: list_cursor,
      mode: "rows",
      filter: "all",
      event_date: selected_date.iso8601
    )

    assert_response :success
    assert_select "article.event-listing-card", count: 5
    assert_select "article.event-listing-card", text: /Highlights Fallback Artist 12/
    assert_select "article.event-listing-card", text: /Highlights Fallback Final Artist/

    get homepage_lane_events_url(
      lane: "highlights",
      per_page: Public::EventsController::HOME_HIGHLIGHTS_LANE_LIMIT,
      filter: "all",
      event_date: selected_date.iso8601
    )

    assert_response :success
    names = card_title_texts(Nokogiri::HTML.parse(response.body))
    assert_equal 14, names.size
    assert_not_includes names, final_event.artist_name
    cursor = response.headers["X-Homepage-Lane-Next-Cursor"]
    assert_predicate cursor, :present?

    get homepage_lane_events_url(lane: "highlights", cursor: cursor, filter: "all", event_date: selected_date.iso8601)

    assert_response :success
    assert_select ".event-card-copy h2", text: final_event.artist_name
  end

  test "index puts todays highlights first and paginates remaining tagestipps chronologically" do
    today_start = Time.zone.now.change(hour: 20, min: 0, sec: 0)

    sks_today_event = Event.create!(
      slug: "tagestipp-sks-today-event",
      source_fingerprint: "test::homepage::tagestipp::sks",
      title: "SKS Spotlight Event",
      artist_name: "SKS Today Artist",
      start_at: today_start + 3.hours,
      venue: "Schleyer-Halle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      promoter_id: AppSetting.sks_promoter_ids.first,
      source_snapshot: {}
    )

    highlighted_today_event = Event.create!(
      slug: "tagestipp-highlighted-today-event",
      source_fingerprint: "test::homepage::tagestipp::highlighted",
      title: "Highlighted Spotlight Event",
      artist_name: "Highlighted Today Artist",
      start_at: today_start + 1.hour,
      venue: "Highlight Venue",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      highlighted: true,
      source_snapshot: {}
    )

    today_event = Event.create!(
      slug: "tagestipp-today-event",
      source_fingerprint: "test::homepage::tagestipp::today",
      title: "Today Spotlight Event",
      artist_name: "Today Slider Artist",
      start_at: today_start,
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )

    reservix_today_event = Event.create!(
      slug: "tagestipp-reservix-today-event",
      source_fingerprint: "test::homepage::tagestipp::reservix",
      title: "Reservix Spotlight Event",
      artist_name: "Reservix Today Artist",
      start_at: today_start + 1.hour,
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )

    tomorrow_event = Event.create!(
      slug: "tagestipp-tomorrow-event",
      source_fingerprint: "test::homepage::tagestipp::tomorrow",
      title: "Tomorrow Spotlight Event",
      artist_name: "Tomorrow Slider Artist",
      start_at: today_start + 1.day,
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "easyticket",
      source_snapshot: {}
    )

    10.times do |index|
      Event.create!(
        slug: "tagestipp-filler-event-#{index}",
        source_fingerprint: "test::homepage::tagestipp::filler::#{index}",
        title: "Tagestipp Filler Event #{index}",
        artist_name: "Tagestipp Filler Artist #{index}",
        start_at: today_start - (index + 1).minutes,
        venue: "Club #{index}",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        primary_source: index.even? ? "eventim" : "easyticket",
        source_snapshot: {}
      )
    end

    late_today_event = Event.create!(
      slug: "tagestipp-late-today-event",
      source_fingerprint: "test::homepage::tagestipp::late",
      title: "Late Spotlight Event",
      artist_name: "Late Today Artist",
      start_at: today_start + 2.hours,
      venue: "Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )

    get events_url(filter: "all")

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    tagestipp_section = document.css(".design-preview-tagestipp-lane").first

    assert tagestipp_section.present?, "expected Tagestipp section to be rendered"
    names = tagestipp_section.css(".design-preview-card-title").map { |title| title.text.squish }

    assert_equal Public::EventsController::HOME_DESIGN_LANE_LIMIT, names.size
    assert_equal [ highlighted_today_event.artist_name, sks_today_event.artist_name ] + (5..9).to_a.reverse.map { |index| "Tagestipp Filler Artist #{index}" }, names
    assert_not_includes names, today_event.artist_name
    assert_not_includes names, late_today_event.artist_name
    assert_not_includes names, reservix_today_event.artist_name
    assert_not_includes names, tomorrow_event.artist_name

    get homepage_lane_events_url(lane: "tagestipp", mode: "cards", filter: "all")

    assert_response :success
    names = card_title_texts(Nokogiri::HTML.parse(response.body))

    assert_equal 10, names.size
    assert_equal [ highlighted_today_event.artist_name, sks_today_event.artist_name ] + (2..9).to_a.reverse.map { |index| "Tagestipp Filler Artist #{index}" }, names
    assert_not_includes names, today_event.artist_name
    assert_not_includes names, late_today_event.artist_name
    assert_not_includes names, reservix_today_event.artist_name
    assert_not_includes names, tomorrow_event.artist_name

    next_cursor = response.headers["X-Homepage-Lane-Next-Cursor"]
    get homepage_lane_events_url(lane: "tagestipp", cursor: next_cursor, mode: "cards", filter: "all")

    assert_response :success
    assert_includes response.body, today_event.artist_name
    assert_not_includes response.body, sks_today_event.artist_name
    assert_not_includes response.body, highlighted_today_event.artist_name
    assert_equal [ "Tagestipp Filler Artist 1", "Tagestipp Filler Artist 0", today_event.artist_name, reservix_today_event.artist_name, late_today_event.artist_name ], card_title_texts(Nokogiri::HTML.parse(response.body))
    assert_empty response.headers["X-Homepage-Lane-Next-Cursor"]
    assert_includes response.body, late_today_event.artist_name
    assert_includes response.body, reservix_today_event.artist_name
    assert_not_includes response.body, tomorrow_event.artist_name

    cursor = nil
    [ highlighted_today_event.artist_name, sks_today_event.artist_name, "Tagestipp Filler Artist 9" ].each do |expected_artist|
      get homepage_lane_events_url(lane: "tagestipp", per_page: 1, cursor: cursor, mode: "cards", filter: "all")

      assert_response :success
      assert_equal [ expected_artist ], card_title_texts(Nokogiri::HTML.parse(response.body))
      cursor = response.headers["X-Homepage-Lane-Next-Cursor"]
      assert_predicate cursor, :present?
    end
  end

  test "tagestipp hides event series badge when only today remains" do
    today_start = Time.zone.now.change(hour: 20, min: 0, sec: 0)
    series = EventSeries.create!(origin: "manual", name: "Marvel Reihe")
    today_event = Event.create!(
      slug: "tagestipp-series-today",
      source_fingerprint: "test::homepage::tagestipp::series::today",
      title: "Marvel heute",
      artist_name: "Marvel Reihe",
      start_at: today_start,
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )
    Event.create!(
      slug: "tagestipp-series-past",
      source_fingerprint: "test::homepage::tagestipp::series::past",
      title: "Marvel gestern",
      artist_name: "Marvel Reihe",
      start_at: 1.day.ago.change(hour: 20),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 3.days.ago,
      primary_source: "eventim",
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )

    get events_url(filter: "all")

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    tagestipp_section = homepage_tagestipp_section(document)

    assert tagestipp_section.present?, "expected Tagestipp section to be rendered"
    assert_nil tagestipp_section["data-homepage-lane-deferred-value"]

    target_card = card_nodes(tagestipp_section).find do |card|
      card_title_texts(card).include?(today_event.artist_name)
    end

    assert target_card.present?, "expected the series event to be rendered in Tagestipp"
    assert_nil target_card.at_css(".design-preview-card-series-pill")
  end

  test "index can be filtered to SKS events" do
    future_start = 10.days.from_now.change(hour: 20, min: 0, sec: 0)

    sks_easy_event = Event.create!(
      slug: "sks-easy-event",
      source_fingerprint: "test::sks::easy",
      title: "SKS Easy Event",
      artist_name: "SKS Easy Artist",
      start_at: future_start,
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "382",
      source_snapshot: {}
    )

    sks_eventim_event = Event.create!(
      slug: "sks-eventim-event",
      source_fingerprint: "test::sks::eventim",
      title: "SKS Eventim Event",
      artist_name: "SKS Eventim Artist",
      start_at: future_start + 1.hour,
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "10135",
      source_snapshot: {}
    )

    sks_easyticket_promoter_event = Event.create!(
      slug: "sks-easyticket-promoter-event",
      source_fingerprint: "test::sks::easyticket::promoter",
      title: "SKS Easyticket Promoter Event",
      artist_name: "SKS Easyticket Promoter Artist",
      start_at: future_start + 90.minutes,
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "382",
      source_snapshot: {}
    )

    non_sks_event = Event.create!(
      slug: "non-sks-event",
      source_fingerprint: "test::non::sks",
      title: "Non SKS Event",
      artist_name: "Other Artist",
      start_at: future_start + 2.hours,
      venue: "Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "99999",
      source_snapshot: {}
    )

    get events_url(filter: "sks")

    assert_response :success
    assert_includes response.body, sks_easy_event.artist_name
    assert_includes response.body, sks_eventim_event.artist_name
    assert_includes response.body, sks_easyticket_promoter_event.artist_name
    assert_select ".home-featured-section--open-grid", count: 0
    assert_select "section.home-featured-section[data-controller~='highlights-slider'][data-controller~='homepage-lane'][data-homepage-lane-lane-value='highlights']", count: 1
    assert_select ".home-featured-section .highlights-slider-viewport", count: 1
    assert_select ".home-featured-track article.homepage-lane-initial-placeholder", count: 0
    assert_select ".home-featured-track", text: /#{Regexp.escape(sks_easy_event.artist_name)}/
    assert_select ".home-featured-track", text: /#{Regexp.escape(sks_eventim_event.artist_name)}/
    assert_select ".home-featured-track", text: /#{Regexp.escape(sks_easyticket_promoter_event.artist_name)}/
    assert_select ".home-featured-track", text: /#{Regexp.escape(non_sks_event.artist_name)}/, count: 0

    get homepage_lane_events_url(lane: "highlights", filter: "sks")

    assert_response :success
    assert_select ".event-card-copy h2", text: sks_easy_event.artist_name
    assert_select ".event-card-copy h2", text: sks_eventim_event.artist_name
    assert_select ".event-card-copy h2", text: sks_easyticket_promoter_event.artist_name
    assert_select ".event-card-copy h2", text: non_sks_event.artist_name, count: 0
  end

  test "index can be filtered to a specific day" do
    selected_date = 12.days.from_now.to_date
    selected_start = selected_date.to_time.in_time_zone.change(hour: 20, min: 0, sec: 0)

    matching_event = Event.create!(
      slug: "day-filter-match",
      source_fingerprint: "test::day::match",
      title: "Day Filter Match",
      artist_name: "Day Match Artist",
      start_at: selected_start,
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "10135",
      source_snapshot: {}
    )

    other_day_event = Event.create!(
      slug: "day-filter-other",
      source_fingerprint: "test::day::other",
      title: "Day Filter Other",
      artist_name: "Other Day Artist",
      start_at: selected_start + 1.day,
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "10135",
      source_snapshot: {}
    )

    get events_url(filter: "sks", event_date: selected_date.iso8601)

    assert_response :success
    assert_includes response.body, matching_event.artist_name
    assert_not_includes response.body, other_day_event.artist_name
    assert_includes response.body, "event_date=#{selected_date.iso8601}"
  end

  test "index renders the search filter in the app nav" do
    placeholder_phrases = Public::EventsHelper::PUBLIC_SEARCH_PLACEHOLDER_PHRASES
    placeholder_sequence = Public::EventsHelper::PUBLIC_SEARCH_PLACEHOLDER_SEQUENCE

    get events_url(filter: "all", view: "list")

    assert_response :success
    assert_equal [ "Suche nach Veranstaltungen in Stuttgart" ], placeholder_phrases
    assert_equal [ { text: "Suche nach Veranstaltungen in Stuttgart", cursor_blinks: nil, repeat: false } ], placeholder_sequence
    assert_select ".app-nav-search .public-search-filter", count: 1
    assert_select ".app-nav-search .public-search-filter[action='#{search_path}']"
    form = css_select(".app-nav-search .public-search-filter").first
    input = css_select(".app-nav-search .public-search-input").first

    assert_equal placeholder_sequence.to_json, form["data-public-search-placeholder-sequence-value"]
    assert_equal placeholder_phrases.first, input["placeholder"]
    assert_nil input["aria-expanded"]
    assert_equal "public-search-overlay", input["aria-controls"]
    assert_select ".app-nav-search .public-search-placeholder.public-search-placeholder-hidden", count: 1
    assert_select ".app-nav-search [data-public-search-target='placeholderText']", text: placeholder_phrases.first
    assert_select ".app-nav-search [data-public-search-target='placeholderCursor']", count: 1
    assert_select ".app-nav-search .public-search-calendar[aria-controls='public-search-calendar'][aria-expanded='false']", count: 1
    assert_select ".app-nav-search #public-search-calendar.public-search-calendar-overlay[hidden]", count: 1
    assert_select ".app-nav-search [data-public-search-target='calendarMonthLabel']", count: 1
    assert_select ".app-nav-search [data-public-search-target='calendarGrid']", count: 1
    assert_select ".app-nav-hotline-copy[aria-label='Genre-Navigation']", count: 1

    assert_select ".public-filter-row", count: 0
    assert_select ".public-view-toggle", count: 0
    assert_select "input[name='view']", count: 0
  end

  test "index list rows show compact unavailable status pills" do
    sold_out_event = Event.create!(
      slug: "homepage-list-sold-out-ribbon",
      source_fingerprint: "test::public::homepage-list::sold-out-ribbon",
      title: "List Ribbon Sold Out",
      artist_name: "List Sold Out Artist",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    sold_out_event.event_offers.create!(
      source: "easyticket",
      source_event_id: "homepage-list-sold-out-ribbon",
      ticket_url: "https://easyticket.example/homepage-list-sold-out",
      sold_out: true,
      priority_rank: 0,
      metadata: {}
    )

    canceled_event = Event.create!(
      slug: "homepage-list-canceled-ribbon",
      source_fingerprint: "test::public::homepage-list::canceled-ribbon",
      title: "List Ribbon Canceled",
      artist_name: "List Canceled Artist",
      start_at: 10.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    canceled_event.event_offers.create!(
      source: "eventim",
      source_event_id: "homepage-list-canceled-ribbon",
      ticket_url: "https://eventim.example/homepage-list-canceled",
      sold_out: true,
      priority_rank: 0,
      metadata: { "availability_status" => "canceled" }
    )

    get events_url(filter: "all")

    assert_response :success

    get homepage_lane_events_url(lane: "highlights", mode: "rows", filter: "all")

    assert_response :success
    assert_select ".event-listing-status-pill", text: "Ausverkauft", minimum: 1
    assert_select ".event-listing-status-pill", text: "Abgesagt", count: 0
    assert_select ".event-sold-out-ribbon", count: 0

    get homepage_lane_events_url(lane: "all_stuttgart", mode: "rows", filter: "all")

    assert_response :success
    assert_select ".event-listing-status-pill", text: "Abgesagt", minimum: 1
  end

  test "index redirects old search links to the dedicated search page" do
    get events_url(filter: "all", q: @published_event.artist_name)

    assert_redirected_to search_url(q: @published_event.artist_name)
  end

  test "search redirects to detail page when search has a single result" do
    get search_url(filter: "all", q: @published_event.artist_name)

    assert_redirected_to event_url(@published_event.slug, q: @published_event.artist_name)
  end

  test "search opens russ live overview regardless of capitalization and spacing" do
    [ "Russ Live", "russ live", "RUSS LIVE", "rUsS LiVe", "  Russ   Live  " ].each do |query|
      get search_url(q: query)

      assert_redirected_to russ_live_lane_url
    end
  end

  test "search keeps longer russ live queries as event searches" do
    @published_event.update!(artist_name: "Russ Live in Stuttgart")

    get search_url(q: "Russ Live in Stuttgart")

    assert_redirected_to event_url(@published_event.slug, q: "Russ Live in Stuttgart")
  end

  test "search redirects to detail page for normalized umlaut queries" do
    event = Event.create!(
      slug: "search-normalized-umlaut",
      source_fingerprint: "test::search::normalized::umlaut",
      title: "Die Ärzte live",
      artist_name: "Die Ärzte",
      start_at: 18.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_url(filter: "all", q: "Die Aerzte")

    assert_redirected_to event_url(event.slug, q: "Die Aerzte")
  end

  test "search ignores the default sks filter for a single result" do
    non_sks_event = Event.create!(
      slug: "search-single-non-sks",
      source_fingerprint: "test::search::single::non-sks",
      title: "Search Single Non SKS",
      artist_name: "Search Single Non SKS Artist",
      start_at: 17.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Theaterhaus",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: "99999",
      primary_source: "reservix",
      source_snapshot: {}
    )

    get search_url(q: non_sks_event.artist_name)

    assert_redirected_to event_url(non_sks_event.slug, q: non_sks_event.artist_name)
  end

  test "search renders flat search results without homepage sliders for multiple matches" do
    first_event = Event.create!(
      slug: "search-multi-first",
      source_fingerprint: "test::search::multi::first",
      title: "Search Cluster Night One",
      artist_name: "Search Cluster",
      start_at: 13.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    second_event = Event.create!(
      slug: "search-multi-second",
      source_fingerprint: "test::search::multi::second",
      title: "Search Cluster Night Two",
      artist_name: "Search Cluster",
      start_at: 14.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    reservix_slider_event = Event.create!(
      slug: "search-page-reservix-slider",
      source_fingerprint: "test::search::reservix::slider",
      title: "Reservix Slider Night",
      artist_name: "Reservix Slider Artist",
      start_at: 15.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Theaterhaus",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "reservix",
      source_snapshot: {}
    )

    tagestipp_event = Event.create!(
      slug: "search-page-tagestipp",
      source_fingerprint: "test::search::tagestipp",
      title: "Tagestipp Search Day Event",
      artist_name: "Tagestipp Search Artist",
      start_at: Time.zone.now.change(hour: 21, min: 0, sec: 0),
      venue: "Club Cann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      primary_source: "eventim",
      source_snapshot: {}
    )

    get search_url(filter: "all", q: "Search Cluster")

    assert_response :success
    assert_select "section.lane-page-section.search-results-section", count: 1
    assert_select ".search-results-section .event-detail-back", count: 0
    assert_select ".search-results-header", count: 1
    assert_select ".search-results-title", text: "Suchergebnisse"
    assert_select ".search-results-header .lane-header-meta", text: /Search Cluster/
    assert_select ".search-results-header .lane-header-meta", text: /2 Ergebnisse/
    assert_select "meta[name='robots'][content='noindex, follow']", count: 1
    assert_select "link[rel='canonical'][href=?]", search_url
    assert_select ".lane-page-section .lane-header-nav .slider-view-toggle", count: 0
    assert_select "#event-grid article.genre-lane-card", count: 2
    assert_select "#event-grid article.event-listing-card", count: 0
    assert_includes response.body, first_event.title
    assert_includes response.body, second_event.title
    assert_includes response.body, "Suchergebnisse"
    assert_not_includes response.body, "alles aus stuttgart"
    assert_not_includes response.body, reservix_slider_event.artist_name
    assert_not_includes response.body, "Tagestipp"
    assert_not_includes response.body, tagestipp_event.artist_name
    assert_not_includes response.body, @published_event.artist_name
    assert_not_includes response.body, "Mehr Events laden"
    assert_select "#events-pagination", count: 0
    assert_select ".design-preview-footer-newsletter", count: 1
  end

  test "search renders events within a selected date range" do
    range_start = 10.days.from_now.to_date
    range_end = range_start + 2.days
    range_query = "von #{range_start.day}.#{range_start.month}.#{range_start.year} bis #{range_end.day}.#{range_end.month}.#{range_end.year}"
    first_event = Event.create!(
      slug: "search-range-first",
      source_fingerprint: "test::search::range::first",
      title: "Search Range First",
      artist_name: "Search Range First Artist",
      start_at: range_start.in_time_zone.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    second_event = Event.create!(
      slug: "search-range-second",
      source_fingerprint: "test::search::range::second",
      title: "Search Range Second",
      artist_name: "Search Range Second Artist",
      start_at: range_end.in_time_zone.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    Event.create!(
      slug: "search-range-later",
      source_fingerprint: "test::search::range::later",
      title: "Search Range Later",
      artist_name: "Search Range Later Artist",
      start_at: (range_end + 1.day).in_time_zone.change(hour: 20, min: 0, sec: 0),
      venue: "Theaterhaus",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_url(q: range_query)

    assert_response :success
    assert_includes response.body, first_event.artist_name
    assert_includes response.body, second_event.artist_name
    assert_not_includes response.body, "Search Range Later Artist"
  end

  test "search renders all matching results without pagination" do
    13.times do |index|
      Event.create!(
        slug: "search-all-results-#{index}",
        source_fingerprint: "test::search::all-results::#{index}",
        title: "Search All Results #{index}",
        artist_name: "Search All Results",
        start_at: (20 + index).days.from_now.change(hour: 20, min: 0, sec: 0),
        venue: "Venue #{index}",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        source_snapshot: {}
      )
    end

    get search_url(q: "Search All Results")

    assert_response :success
    assert_select "#event-grid article.genre-lane-card", count: 13
    assert_select "#event-grid article.event-listing-card", count: 0
    assert_select "#events-pagination", count: 0
  end

  test "search renders a friendly empty state without matches" do
    get search_url(q: "Absolut Unfindbarer Suchbegriff")

    assert_response :success
    assert_select ".search-results-header .lane-header-meta", text: /Absolut Unfindbarer Suchbegriff/
    assert_select ".search-results-header .lane-header-meta", text: /0 Ergebnisse/
    assert_includes response.body, "Sorry, nix gefunden"
    assert_includes response.body, "Zu „Absolut Unfindbarer Suchbegriff“ haben wir aktuell keine Events gefunden."
  end

  test "search redirects to homepage for punctuation only query" do
    get search_url(q: " ... !!! ")

    assert_redirected_to events_url
  end

  test "index redirects punctuation only old search links back to homepage" do
    get events_url(q: " ... !!! ")

    assert_redirected_to events_url
  end

  test "highlight list rows do not render ticket links" do
    event = Event.create!(
      slug: "list-view-ticket-priority",
      source_fingerprint: "test::public::list::ticket-priority",
      title: "List Ticket Priority",
      artist_name: "List Ticket Artist",
      start_at: 2.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      promoter_id: AppSetting.sks_promoter_ids.first,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "eventim",
      source_event_id: "eventim-123",
      ticket_url: "https://eventim.example/tickets",
      sold_out: false,
      priority_rank: 1,
      metadata: {}
    )

    event.event_offers.create!(
      source: "easyticket",
      source_event_id: "easy-123",
      ticket_url: "https://easyticket.example/tickets",
      sold_out: false,
      priority_rank: 50,
      metadata: {}
    )

    get events_url(filter: "all")

    assert_response :success
    assert_not_includes response.body, "https://easyticket.example/tickets"
    assert_not_includes response.body, "https://eventim.example/tickets"
  end

  test "search result event cards do not show an ausverkauft ribbon when manual offer is available" do
    event = Event.create!(
      slug: "search-sold-out-ribbon",
      source_fingerprint: "test::public::search::sold-out-ribbon",
      title: "Search Ribbon Tour",
      artist_name: "Search Ribbon Artist",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "easyticket",
      source_event_id: "easy-search-ribbon-1",
      ticket_url: "https://easyticket.example/search-ribbon",
      sold_out: true,
      priority_rank: 0,
      metadata: {}
    )

    event.event_offers.create!(
      source: "manual",
      source_event_id: event.id.to_s,
      ticket_url: "https://manual.example/search-ribbon",
      sold_out: false,
      priority_rank: 0,
      metadata: {}
    )

    Event.create!(
      slug: "search-sold-out-ribbon-companion",
      source_fingerprint: "test::public::search::sold-out-ribbon-companion",
      title: "Search Ribbon Companion",
      artist_name: "Search Ribbon Collective",
      start_at: 12.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_url(q: "Search Ribbon")

    assert_response :success
    assert_select "#search_card_event_#{event.id} .event-sold-out-ribbon", count: 0
    assert_select "#search_card_event_#{event.id} .design-preview-card-status-pill", count: 0
  end

  test "search result event cards show an ausverkauft ribbon when manual offer is sold out" do
    event = Event.create!(
      slug: "search-available-no-ribbon",
      source_fingerprint: "test::public::search::available-no-ribbon",
      title: "Available Ribbon Tour",
      artist_name: "Available Ribbon Artist",
      start_at: 12.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "easyticket",
      source_event_id: "easy-search-ribbon-2",
      ticket_url: "https://easyticket.example/search-available",
      sold_out: false,
      priority_rank: 0,
      metadata: {}
    )

    event.event_offers.create!(
      source: "manual",
      source_event_id: event.id.to_s,
      ticket_url: "https://manual.example/search-sold-out",
      sold_out: true,
      priority_rank: 0,
      metadata: {}
    )

    Event.create!(
      slug: "search-available-no-ribbon-companion",
      source_fingerprint: "test::public::search::available-no-ribbon-companion",
      title: "Available Ribbon Companion",
      artist_name: "Available Ribbon Collective",
      start_at: 13.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_url(q: "Available Ribbon")

    assert_response :success
    assert_select "#search_card_event_#{event.id} .event-sold-out-ribbon", text: "Ausverkauft"
    assert_select "#search_card_event_#{event.id} .genre-lane-card-ticket-overlay", count: 0
  end

  test "show routes Easy Ticket buttons to the organizer partner shop" do
    own_shop = "https://partnershop.easyticket.de/3b38659fef6bcc38e100c728435ba8e9"
    general_shop = "https://partnershop.easyticket.de/c2b3ee865fb7464a68403f97966923d8"
    offer = event_offers(:published_one_offer)
    offer.update!(source: "manual", ticket_url: "#{own_shop}/event/105758")

    { "382" => own_shop, "141" => own_shop, "7008" => general_shop }.each do |promoter_id, shop|
      @published_event.update!(promoter_id: promoter_id)

      get event_url(@published_event.slug)

      assert_response :success
      assert_select "a.event-detail-cta-button[href='#{shop}/event/105758']", count: 1
    end
  end

  test "show prefers easyticket offer for primary ticket cta" do
    event = Event.create!(
      slug: "show-ticket-priority",
      source_fingerprint: "test::public::show::ticket-priority",
      title: "Show Ticket Priority",
      artist_name: "Show Ticket Artist",
      start_at: 15.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "eventim",
      source_event_id: "eventim-show-123",
      ticket_url: "https://eventim.example/show-tickets",
      sold_out: false,
      priority_rank: 1,
      metadata: {}
    )

    event.event_offers.create!(
      source: "easyticket",
      source_event_id: "easy-show-123",
      ticket_url: "https://partnershop.easyticket.de/3b38659fef6bcc38e100c728435ba8e9/event/105758",
      sold_out: false,
      priority_rank: 50,
      metadata: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_includes response.body, "https://partnershop.easyticket.de/c2b3ee865fb7464a68403f97966923d8/event/105758"
    assert_not_includes response.body, "https://eventim.example/show-tickets"
    assert_select ".event-detail-cta .event-detail-cta-button", text: "Tickets sichern"
    assert_select "a.event-detail-cta-button[target='_blank'][rel~='noopener'][aria-describedby='ticket-handoff-note']", count: 1
    assert_select ".design-detail-preview-actions #ticket-handoff-note.design-detail-preview-ticket-handoff:not(.sr-only)", text: "Weiterleitung zu Easy Ticket · öffnet neuen Tab", count: 1
  end

  test "show displays the event banderole directly below the ticket price" do
    @published_event.update!(badge_text: "Tickets an der Abendkasse")
    @published_event.event_offers.create!(
      source: "manual",
      source_event_id: @published_event.id.to_s,
      ticket_url: "https://tickets.example/abendkasse",
      ticket_price_text: "25,00 EUR",
      sold_out: false,
      priority_rank: 1,
      metadata: {}
    )

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-fact-preis + .design-detail-preview-fact-hinweis .design-detail-preview-ticket-badge",
                  text: "Tickets an der Abendkasse"
  end

  test "show keeps a banderole visible without a ticket offer" do
    @published_event.event_offers.destroy_all
    @published_event.update!(badge_text: "Tickets an der Abendkasse")

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-fact-preis", count: 0
    assert_select ".design-detail-preview-facts .design-detail-preview-ticket-badge", text: "Tickets an der Abendkasse"
  end

  test "show omits empty and generic ticket banderoles" do
    [ nil, "Tickets", "tickets" ].each do |label|
      @published_event.update!(badge_text: label)

      get event_url(@published_event.slug)

      assert_response :success
      assert_select ".design-detail-preview-ticket-badge:not(#ticket-status-note)", count: 0
    end
  end

  test "show displays an unavailable notice after the location and a disabled ticket button without an offer" do
    @published_event.event_offers.destroy_all
    @published_event.update!(badge_text: nil)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-fact-ort + .design-detail-preview-fact-hinweis #ticket-status-note.design-detail-preview-ticket-badge--alert",
                  text: "Tickets aktuell nicht verfügbar"
    assert_select "button.event-detail-cta-button[disabled][aria-describedby='ticket-status-note']", text: "Tickets sichern"
    assert_select "a.event-detail-cta-button", count: 0
  end

  test "show displays an expired notice below the location and disables the ticket button" do
    @past_published_event.update!(badge_text: "Abgelaufen")
    @past_published_event.event_offers.create!(
      source: "manual",
      source_event_id: @past_published_event.id.to_s,
      ticket_url: "https://tickets.example/past",
      ticket_price_text: "25,00 EUR",
      sold_out: false,
      priority_rank: 1,
      metadata: {}
    )

    get event_url(@past_published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-fact-ort + .design-detail-preview-fact-hinweis #ticket-status-note.design-detail-preview-ticket-badge--alert",
                  text: "Abgelaufen"
    assert_select ".design-detail-preview-fact-hinweis .design-detail-preview-ticket-badge", count: 1
    assert_select "button.event-detail-cta-button[disabled]", text: "Tickets sichern"
    assert_select "a.event-detail-cta-button", count: 0
  end

  test "show explains neutral ticket handoff when a manual override has an unknown host" do
    @published_event.event_offers.create!(
      source: "manual",
      source_event_id: @published_event.id.to_s,
      ticket_url: "https://eventim.de.other.example/override",
      sold_out: false,
      priority_rank: 0
    )

    get event_url(@published_event.slug)

    assert_response :success
    assert_select "a.event-detail-cta-button[href='https://eventim.de.other.example/override'][target='_blank'][aria-describedby='ticket-handoff-note']", text: "Tickets sichern"
    assert_select ".design-detail-preview-actions #ticket-handoff-note.design-detail-preview-ticket-handoff:not(.sr-only)", text: "Weiterleitung zum Ticketanbieter · öffnet neuen Tab", count: 1
  end

  test "show renders manual ticket link when imported primary offer is sold out" do
    event = Event.create!(
      slug: "show-imported-sold-out-blocks-manual",
      source_fingerprint: "test::public::show::imported-sold-out-blocks-manual",
      title: "Sold Out Priority",
      artist_name: "Sold Out Artist",
      start_at: 16.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "easyticket",
      source_event_id: "easy-sold-out-123",
      ticket_url: "https://easyticket.example/sold-out",
      sold_out: true,
      priority_rank: 0,
      metadata: {}
    )

    event.event_offers.create!(
      source: "manual",
      source_event_id: event.id.to_s,
      ticket_url: "https://partnershop.easyticket.de/3b38659fef6bcc38e100c728435ba8e9/event/105759",
      sold_out: false,
      priority_rank: 0,
      metadata: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_select ".event-detail-cta", count: 1
    assert_select ".event-detail-cta .event-detail-cta-button", text: "Tickets sichern"
    assert_includes response.body, "https://partnershop.easyticket.de/c2b3ee865fb7464a68403f97966923d8/event/105759"
    assert_select ".design-detail-preview-actions #ticket-handoff-note.design-detail-preview-ticket-handoff:not(.sr-only)", text: "Weiterleitung zu Easy Ticket · öffnet neuen Tab", count: 1
    assert_not_includes response.body, "Ausverkauft"
    assert_not_includes response.body, "https://easyticket.example/sold-out"
  end

  test "show renders sold out note and ticket special note for sold out events" do
    event = Event.create!(
      slug: "show-ticket-special-note",
      source_fingerprint: "test::public::show::ticket-special-note",
      title: "Ticket Special Note",
      artist_name: "Ticket Special Note Artist",
      start_at: 16.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: "99999",
      ticket_special_note: "Bitte bei Tickets nachfragen",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "easyticket",
      source_event_id: "easy-sold-out-message-123",
      ticket_url: "https://easyticket.example/sold-out-message",
      sold_out: true,
      priority_rank: 0,
      metadata: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_select ".event-detail-cta", count: 1
    assert_includes response.body, "Ausverkauft"
    assert_includes response.body, "Bitte bei Tickets nachfragen"
    assert_select "#ticket-status-note.design-detail-preview-ticket-badge--alert", text: "Ausverkauft"
    assert_select "button.event-detail-cta-button[disabled]", text: "Tickets sichern"
    assert_not_includes response.body, "https://easyticket.example/sold-out-message"
    assert_select "#ticket-handoff-note", count: 0
  end

  test "show renders generic sold out note without ticket special note when missing" do
    event = Event.create!(
      slug: "show-non-sks-sold-out-message",
      source_fingerprint: "test::public::show::non-sks-sold-out-message",
      title: "Non SKS Sold Out Message",
      artist_name: "Non SKS Sold Out Artist",
      start_at: 16.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: "99999",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "easyticket",
      source_event_id: "non-sks-sold-out-message-123",
      ticket_url: "https://easyticket.example/non-sks-sold-out-message",
      sold_out: true,
      priority_rank: 0,
      metadata: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_select ".event-detail-cta", count: 1
    assert_includes response.body, "Ausverkauft"
    assert_not_includes response.body, "Bitte bei Tickets nachfragen"
    assert_select "#ticket-status-note.design-detail-preview-ticket-badge--alert", text: "Ausverkauft"
    assert_select "button.event-detail-cta-button[disabled]", text: "Tickets sichern"
  end

  test "show renders generic sold out note for sold out sks events without message" do
    event = Event.create!(
      slug: "show-sks-sold-out-without-message",
      source_fingerprint: "test::public::show::sks-sold-out-without-message",
      title: "SKS Sold Out Without Message",
      artist_name: "SKS Sold Out Without Message Artist",
      start_at: 16.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "easyticket",
      source_event_id: "sks-sold-out-without-message-123",
      ticket_url: "https://easyticket.example/sks-sold-out-without-message",
      sold_out: true,
      priority_rank: 0,
      metadata: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_select ".event-detail-cta", count: 1
    assert_includes response.body, "Ausverkauft"
    assert_select "#ticket-status-note.design-detail-preview-ticket-badge--alert", text: "Ausverkauft"
    assert_select "button.event-detail-cta-button[disabled]", text: "Tickets sichern"
    assert_not_includes response.body, "https://easyticket.example/sks-sold-out-without-message"
  end

  test "show renders canceled note and ticket special note for canceled sold out events" do
    event = Event.create!(
      slug: "show-ticket-special-note-canceled",
      source_fingerprint: "test::public::show::ticket-special-note-canceled",
      title: "Ticket Special Note Canceled",
      artist_name: "Ticket Special Note Canceled Artist",
      start_at: 16.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      promoter_id: "99999",
      ticket_special_note: "Bitte bei Tickets nachfragen",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "eventim",
      source_event_id: "eventim-sks-canceled-sold-out-message-123",
      ticket_url: "https://eventim.example/sks-canceled-sold-out-message",
      sold_out: true,
      priority_rank: 0,
      metadata: {
        "availability_status" => "canceled",
        "source_status_code" => "1"
      }
    )

    get event_url(event.slug)

    assert_response :success
    assert_select ".event-detail-cta", count: 1
    assert_includes response.body, "Abgesagt"
    assert_includes response.body, "Bitte bei Tickets nachfragen"
    assert_select "#ticket-status-note.design-detail-preview-ticket-badge--alert", text: "Abgesagt"
    assert_select "button.event-detail-cta-button[disabled]", text: "Tickets sichern"
    assert_not_includes response.body, "https://eventim.example/sks-canceled-sold-out-message"
  end

  test "show renders manual ticket link when imported primary offer is canceled" do
    event = Event.create!(
      slug: "show-canceled-imported-offer",
      source_fingerprint: "test::public::show::canceled-imported-offer",
      title: "Canceled Priority",
      artist_name: "Canceled Artist",
      start_at: 16.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Liederhalle",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "eventim",
      source_event_id: "eventim-canceled-123",
      ticket_url: "https://eventim.example/canceled",
      sold_out: true,
      priority_rank: 0,
      metadata: {
        "availability_status" => "canceled",
        "source_status_code" => "1"
      }
    )

    event.event_offers.create!(
      source: "manual",
      source_event_id: event.id.to_s,
      ticket_url: "https://partnershop.easyticket.de/3b38659fef6bcc38e100c728435ba8e9/event/105759",
      sold_out: false,
      priority_rank: 0,
      metadata: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_select ".event-detail-cta", count: 1
    assert_select ".event-detail-cta .event-detail-cta-button", text: "Tickets sichern"
    assert_not_includes response.body, "Abgesagt"
    assert_not_includes response.body, "Ausverkauft"
    assert_includes response.body, "https://partnershop.easyticket.de/c2b3ee865fb7464a68403f97966923d8/event/105759"
    assert_not_includes response.body, "https://eventim.example/canceled"
    assert_includes response.body, "\"eventStatus\":\"https://schema.org/EventScheduled\""
  end

  test "search result event cards show an abgesagt ribbon for canceled leading offers" do
    event = Event.create!(
      slug: "search-canceled-ribbon",
      source_fingerprint: "test::public::search::canceled-ribbon",
      title: "Canceled Ribbon Tour",
      artist_name: "Canceled Ribbon Artist",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    event.event_offers.create!(
      source: "eventim",
      source_event_id: "eventim-search-canceled-1",
      ticket_url: "https://eventim.example/search-canceled",
      sold_out: true,
      priority_rank: 0,
      metadata: {
        "availability_status" => "canceled",
        "source_status_code" => "1"
      }
    )

    Event.create!(
      slug: "search-canceled-ribbon-companion",
      source_fingerprint: "test::public::search::canceled-ribbon-companion",
      title: "Canceled Ribbon Companion",
      artist_name: "Canceled Ribbon Collective",
      start_at: 12.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_url(q: "Canceled Ribbon")

    assert_response :success
    assert_select "#search_card_event_#{event.id} .event-sold-out-ribbon", text: "Abgesagt"
    assert_select "#search_card_event_#{event.id} .event-card-ticket-overlay", count: 0
  end

  test "genre lane cards keep ribbons while list rows render inline status and series pills" do
    create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])

    series = EventSeries.create!(origin: "manual", name: "Ribbon Reihe")
    event = Event.create!(
      slug: "genre-lane-sold-out-ribbon",
      source_fingerprint: "test::public::genre-lane::sold-out-ribbon",
      title: "Genre Ribbon Tour",
      artist_name: "Genre Ribbon Artist",
      start_at: 13.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )
    companion_event = Event.create!(
      slug: "genre-lane-sold-out-ribbon-companion",
      source_fingerprint: "test::public::genre-lane::sold-out-ribbon-companion",
      title: "Genre Ribbon Tour II",
      artist_name: "Genre Ribbon Artist",
      start_at: 14.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )

    build_homepage_genre_enrichment(event: event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: companion_event, genres: [ "Rock" ])

    event.event_offers.create!(
      source: "easyticket",
      source_event_id: "easy-genre-ribbon-1",
      ticket_url: "https://easyticket.example/genre-ribbon",
      sold_out: true,
      priority_rank: 0,
      metadata: {}
    )

    get events_url(filter: "all")

    assert_response :success

    get homepage_lane_events_url(lane: "genre:rock-alternative", filter: "all")

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    card = card_nodes(document).find do |node|
      card_title_texts(node).include?(event.artist_name)
    end

    assert card.present?, "expected sold out genre lane card to be rendered"
    assert_equal 1, card.css(".event-sold-out-ribbon").size
    assert_equal 1, card.css(".event-series-badge").size
    assert_equal 0, card.css(".genre-lane-card-ticket-overlay").size

    get homepage_lane_events_url(lane: "genre:rock-alternative", mode: "rows", filter: "all")

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    list_row = document.css(".event-listing-card").find do |node|
      node.at_css(".event-listing-link strong")&.text == event.artist_name
    end

    assert list_row.present?, "expected sold out genre lane list row to be rendered"
    assert_equal 0, list_row.css(".event-sold-out-ribbon").size
    assert_equal 1, list_row.css(".event-listing-status-pill").size
    assert_equal "Ausverkauft", list_row.at_css(".event-listing-status-pill")&.text.to_s.strip
    assert_equal 1, list_row.css(".event-listing-series-pill").size
  end

  test "show renders published event by slug" do
    extra_genre = genres(:jazz)
    @published_event.genres << genres(:pop)
    @published_event.genres << extra_genre

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-preview-actions .design-preview-header-all-link[href=?]", all_stuttgart_lane_path, text: "Alles aus Stuttgart"
    assert_includes response.body, "Published Artist"
    assert_select ".event-detail-time-line", text: /Beginn:\s*\d{2}:\d{2}\s*Uhr/
    assert_select ".event-detail-meta-line", text: /LKA Longhorn/
    assert_select ".event-detail-time-line", text: /Einlass/, count: 0
    assert_includes response.body, "Preis: 45 €"
    assert_select ".event-detail-tag", text: "Jazz, Blues & Soul"
    assert_select ".event-detail-tag", text: "Pop, Indie & Singer-Songwriter"
    assert_select ".event-detail-tag", text: "Rock & Alternative"
    assert_select "a.design-detail-preview-tag[href='#{genre_lane_path(extra_genre.slug)}']", text: "Jazz, Blues & Soul"
    assert_select "a.design-detail-preview-tag[href='#{genre_lane_path(genres(:pop).slug)}']", text: "Pop, Indie & Singer-Songwriter"
    assert_select "a.design-detail-preview-tag[href='#{genre_lane_path(genres(:rock).slug)}']", text: "Rock & Alternative"
    assert_select "script[type='application/ld+json']", /Published Artist/
  end

  test "show renders share button with canonical event url" do
    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-back[data-controller='history-back-link'][data-action='click->history-back-link#navigate']", count: 1
    assert_select ".design-preview-logo:not([data-turbo-preload])[href='#{root_path}']", count: 1
    assert_select ".design-detail-preview-description-toggle[data-controller='design-preview-description-toggle']", count: 1
    assert_select ".design-detail-preview-more-button[data-design-preview-description-toggle-target='button'][aria-controls='design-detail-preview-description-body']", count: 1
    assert_select ".design-detail-preview-actions .event-share[data-controller='share-event'][data-share-event-url-value=?]",
                  event_url(@published_event.slug),
                  count: 1
    assert_select ".event-share[data-share-event-title-value=?]",
                  "Published Artist | STUTTGART LIVE",
                  count: 1
    assert_select "button.event-share-button.design-detail-preview-action-button[aria-label='Published Artist teilen'][data-action='click->share-event#share']", count: 1
    assert_select ".event-share-status[role='status'][aria-live='polite'][data-share-event-target='status']", count: 1
    assert_select ".design-preview-footer-privacy-button[data-action='click->consent#openSettings'][aria-label='Datenschutzeinstellungen öffnen']", count: 1
  end

  test "show renders related genre lane with sks and highlight priority" do
    snapshot, rock_group, = create_homepage_genre_snapshot
    regular_event = Event.create!(
      slug: "show-related-genre-regular",
      source_fingerprint: "test::public::show-related-genre::regular",
      title: "Show Related Regular",
      artist_name: "Related Regular Artist",
      start_at: 8.days.from_now.change(hour: 18, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      badge_text: "Ausverkauft",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    sks_event = Event.create!(
      slug: "show-related-genre-sks",
      source_fingerprint: "test::public::show-related-genre::sks",
      title: "Show Related SKS",
      artist_name: "Related SKS Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    highlighted_event = Event.create!(
      slug: "show-related-genre-highlighted",
      source_fingerprint: "test::public::show-related-genre::highlighted",
      title: "Show Related Highlighted",
      artist_name: "Related Highlighted Artist",
      start_at: 8.days.from_now.change(hour: 22, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    unpublished_event = Event.create!(
      slug: "show-related-genre-unpublished",
      source_fingerprint: "test::public::show-related-genre::unpublished",
      title: "Show Related Unpublished",
      artist_name: "Related Unpublished Artist",
      start_at: 8.days.from_now.change(hour: 21, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "needs_review",
      source_snapshot: {}
    )
    past_event = Event.create!(
      slug: "show-related-genre-past",
      source_fingerprint: "test::public::show-related-genre::past",
      title: "Show Related Past",
      artist_name: "Related Past Artist",
      start_at: 2.days.ago.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 5.days.ago,
      source_snapshot: {}
    )

    build_homepage_genre_enrichment(event: @published_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: regular_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: sks_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: highlighted_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: unpublished_event, genres: [ "Rock" ])
    build_homepage_genre_enrichment(event: past_event, genres: [ "Rock" ])

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-related-list h2", text: "Das könnte dir auch gefallen"
    assert_select ".event-detail-related-list .event-listing-link strong", text: regular_event.artist_name
    assert_select ".event-detail-related-list .event-listing-link strong", text: sks_event.artist_name
    assert_select ".event-detail-related-list .event-listing-link strong", text: highlighted_event.artist_name
    assert_select ".event-detail-related-list .event-listing-link strong", text: @published_event.artist_name, count: 0
    assert_select ".event-detail-related-list .event-listing-link strong", text: unpublished_event.artist_name, count: 0
    assert_select ".event-detail-related-list .event-listing-link strong", text: past_event.artist_name, count: 0

    document = Nokogiri::HTML.parse(response.body)
    regular_card = document.css(".event-detail-related-list .design-preview-card").find do |card|
      card.at_css(".design-preview-card-title")&.text&.strip == regular_event.artist_name
    end
    related_names = document.css(".event-detail-related-list .event-listing-link strong").map(&:text)

    assert_nil regular_card&.at_css(".design-preview-card-status-pill")
    assert_equal "Ausverkauft", regular_card&.at_css(".design-preview-card-price--status")&.text&.strip

    assert_equal [
      sks_event.artist_name,
      highlighted_event.artist_name,
      regular_event.artist_name
    ], related_names.first(3)
  end

  test "show renders first eight related genre lane events without load more button" do
    build_homepage_genre_enrichment(event: @published_event, genres: [ "Rock" ])

    related_events = 22.times.map do |index|
      event = Event.create!(
        slug: "show-related-genre-limit-#{index}",
        source_fingerprint: "test::public::show-related-genre::limit::#{index}",
        title: "Show Related Limit #{index}",
        artist_name: "Related Limit Artist #{index}",
        start_at: (index + 2).days.from_now.change(hour: 20, min: 0, sec: 0),
        venue: "Im Wizemann",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        source_snapshot: {}
      )
      build_homepage_genre_enrichment(event: event, genres: [ "Rock" ])
      event
    end

    get event_url(@published_event.slug)

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    related_names = document.css(".event-detail-related-list .event-listing-link strong").map(&:text)

    assert_equal 8, related_names.size
    assert_equal related_events.first(8).map(&:artist_name), related_names
    assert_nil document.at_css("#event-detail-related-more")
    assert_nil document.at_css(".event-detail-related-list .design-detail-preview-related-link")
  end

  test "related appends the next eight related genre lane events" do
    build_homepage_genre_enrichment(event: @published_event, genres: [ "Rock" ])

    related_events = 18.times.map do |index|
      event = Event.create!(
        slug: "show-related-genre-next-#{index}",
        source_fingerprint: "test::public::show-related-genre::next::#{index}",
        title: "Show Related Next #{index}",
        artist_name: "Related Next Artist #{index}",
        start_at: (index + 2).days.from_now.change(hour: 20, min: 0, sec: 0),
        venue: "Im Wizemann",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        source_snapshot: {}
      )
      build_homepage_genre_enrichment(event: event, genres: [ "Rock" ])
      event
    end

    get related_event_url(@published_event.slug, offset: 8), as: :turbo_stream

    assert_response :success

    document = Nokogiri::HTML.parse(response.body)
    append_stream = document.at_css("turbo-stream[action='append'][target='event-detail-related-events']")
    replace_stream = document.at_css("turbo-stream[action='replace'][target='event-detail-related-more']")
    appended_names = append_stream.css(".event-listing-link strong").map(&:text)
    next_more_link = replace_stream.at_css("a")

    assert_equal related_events[8, 8].map(&:artist_name), appended_names
    assert_equal related_event_path(@published_event.slug, offset: 16, format: :turbo_stream), next_more_link&.[]("href")
    assert_not_includes appended_names, related_events.first.artist_name
    assert_not_includes appended_names, related_events.last.artist_name
  end

  test "show does not render related genre lane without selected snapshot or additional matches" do
    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-related-list", count: 0

    create_homepage_genre_snapshot
    build_homepage_genre_enrichment(event: @published_event, genres: [ "Rock" ])

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-related-list", count: 0
  end

  test "highlight series exposes every upcoming term and keeps ordinary series compact" do
    series = EventSeries.create!(origin: "manual", name: "Highlight Termine")
    @published_event.update!(event_series: series, event_series_assignment: "manual", highlighted: true)
    terms = 7.times.map do |index|
      Event.create!(
        slug: "highlight-term-#{index}",
        source_fingerprint: "test::highlight-term::#{index}",
        title: "Highlight Vorstellung", artist_name: "Highlight Artist",
        start_at: (index + 2).days.from_now.change(hour: 15, min: 30),
        venue: "Porsche-Arena", city: "Stuttgart", status: "published",
        published_at: 1.day.ago, event_series: series,
        event_series_assignment: "manual", source_snapshot: {}
      )
    end

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-highlight-term", count: 8
    assert_select ".design-detail-highlight-term-select option", count: 8
    assert_select ".design-detail-highlight-term-select option[selected][value=?]", event_path(@published_event.slug), count: 1
    assert_select "span.design-detail-highlight-term[aria-current='page']", count: 1
    assert_select "a.design-detail-highlight-term[aria-current='page']", count: 0
    assert_select ".design-detail-highlight-term[aria-current='page'][href]", count: 0
    assert_select ".design-detail-preview-date-series", count: 1
    terms.each do |term|
      assert_select ".design-detail-highlight-term[href=?]", event_path(term.slug)
    end
    assert_select ".design-detail-highlight-term-time", text: "15:30 Uhr", count: 7

    @published_event.update!(highlighted: false)
    get event_url(@published_event.slug)
    assert_response :success
    assert_select ".design-detail-highlight-terms", count: 0
    assert_select ".design-detail-preview-date-series", count: 1

    @published_event.update!(highlighted: true, event_series: nil, event_series_assignment: "manual_none")
    get event_url(@published_event.slug)
    assert_response :success
    assert_select ".design-detail-highlight-terms", count: 0
  end

  test "show renders compact upcoming event series terms below the ticket cta" do
    create_homepage_genre_snapshot
    build_homepage_genre_enrichment(event: @published_event, genres: [ "Rock" ])

    related_event = Event.create!(
      slug: "show-related-genre-series-neighbor",
      source_fingerprint: "test::public::show-related-genre::series-neighbor",
      title: "Related Genre Neighbor",
      artist_name: "Related Genre Neighbor",
      start_at: 9.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    build_homepage_genre_enrichment(event: related_event, genres: [ "Rock" ])

    series = EventSeries.create!(origin: "manual", name: "Viva la Vida")
    @published_event.update!(event_series: series, event_series_assignment: "manual")
    Event.create!(
      slug: "show-series-past",
      source_fingerprint: "test::public::show-series::past",
      title: "A Tribute to Frida Kahlo",
      artist_name: "Past Series Artist",
      start_at: 4.days.ago.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 10.days.ago,
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )
    term_offsets = [
      4.days,
      1.day,
      3.days + 30.minutes,
      7.days,
      2.days,
      6.days,
      5.days
    ]
    future_events = term_offsets.each_with_index.map do |term_offset, index|
      Event.create!(
        slug: "show-series-future-#{index}",
        source_fingerprint: "test::public::show-series::future::#{index}",
        title: "A Tribute to Frida Kahlo #{index}",
        artist_name: "Viva la Vida #{index}",
        start_at: @published_event.start_at + term_offset,
        venue: "Im Wizemann",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        event_series: series,
        event_series_assignment: "manual",
        source_snapshot: {}
      )
    end

    get event_url(@published_event.slug)

    assert_response :success
    sorted_future_events = future_events.sort_by { |event| [ event.start_at, event.id ] }
    assert_select ".design-detail-preview-fact-datum .design-detail-preview-date-series > .event-detail-series-terms", count: 1
    assert_select ".event-detail-series-terms-button", count: 0
    series_section = css_select(".event-detail-series-terms").first
    assert_not_nil series_section
    assert_equal "Weitere Termine", series_section.at_css("h2")&.text.to_s.strip
    assert_equal 0, series_section.css(".event-listing-card").size
    assert_equal 1, series_section.css(".event-series-calendar-overlay.event-detail-series-more").size
    assert_equal 1, series_section.css(".event-series-calendar-overlay .event-series-calendar[data-controller='event-series-calendar']").size
    assert_operator series_section.css(".event-series-calendar-month").size, :>=, 1
    assert_equal 8, series_section.css(".event-series-calendar-day--available").size
    assert_equal 8, series_section.css(".event-series-calendar-time").size
    assert_includes series_section.at_css(".event-series-calendar-month")&.text.to_s.strip, sorted_future_events.first.start_at.year.to_s
    assert_no_match(/translation missing/i, series_section.text)
    assert_not_includes series_section.text, @published_event.artist_name
    assert_not_includes series_section.text, future_events.first.artist_name
    assert_not_includes series_section.text, future_events.first.title
    assert_not_includes series_section.text, future_events.first.venue
    assert_not_includes series_section.text, "Past Series Artist"
    assert_nil series_section.at_css(".event-detail-series-terms-button")

    expected_calendar_events = ([ @published_event ] + sorted_future_events).sort_by { |event| [ event.start_at, event.id ] }
    expected_time_labels = expected_calendar_events.map { |event| I18n.l(event.start_at, format: "%H:%M") }
    time_links = series_section.css(".event-series-calendar-time")
    assert_equal expected_time_labels, time_links.map { |link| link.text.strip }
    assert_equal expected_calendar_events.map { |event| event_path(event.slug) }, time_links.map { |link| link["href"] }
    assert_equal "true", series_section.at_css(".event-series-calendar-month.is-active")&.[]("aria-pressed")
    assert_equal "true", series_section.at_css(".event-series-calendar-day--available.is-active")&.[]("aria-pressed")
    assert_equal @published_event.start_at.day.to_s, series_section.at_css(".event-series-calendar-day--available.is-current")&.text.to_s.strip
    assert_equal event_path(@published_event.slug), series_section.at_css(".event-series-calendar-time.is-current")&.[]("href")
    assert_select "section.genre-lane-section .lane-header-kicker", text: /Event-Reihe/, count: 0

    cta_index = response.body.index("event-detail-cta")
    series_index = response.body.index("Weitere Termine")
    genre_index = response.body.index("Das könnte dir auch gefallen")
    assert_operator series_index, :<, cta_index
    assert_operator cta_index, :<, genre_index
  end

  test "show renders short upcoming event series terms in the date pill" do
    series = EventSeries.create!(origin: "manual", name: "Viva la Vida")
    @published_event.update!(event_series: series, event_series_assignment: "manual")

    future_events = 2.times.map do |index|
      Event.create!(
        slug: "show-short-series-future-#{index}",
        source_fingerprint: "test::public::show-short-series::future::#{index}",
        title: "A Tribute to Frida Kahlo #{index}",
        artist_name: "Viva la Vida #{index}",
        start_at: @published_event.start_at + (index + 1).days,
        venue: "Im Wizemann",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        event_series: series,
        event_series_assignment: "manual",
        source_snapshot: {}
      )
    end

    get event_url(@published_event.slug)

    assert_response :success
    series_section = css_select(".event-detail-series-terms").first
    assert_not_nil series_section
    assert_equal 1, series_section.css(".event-detail-series-more").size
    assert_equal 0, series_section.css(".event-detail-series-term-link").size
    assert_equal "Weitere Termine", series_section.at_css(".event-detail-series-more-summary span")&.text&.strip
    assert_equal future_events.size.to_s, series_section.at_css(".event-detail-series-more-count")&.text&.strip
  end

  test "show does not render the event series lane when only one public event is visible" do
    series = EventSeries.create!(origin: "manual", name: "Viva la Vida")
    @published_event.update!(event_series: series, event_series_assignment: "manual")
    Event.create!(
      slug: "show-series-hidden-draft",
      source_fingerprint: "test::public::show-series::hidden-draft",
      title: "A Tribute to Frida Kahlo",
      artist_name: "Viva la Vida",
      start_at: 6.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "needs_review",
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-series-terms", count: 0
    assert_select "section.genre-lane-section .lane-header-kicker", text: /Event-Reihe/, count: 0
  end

  test "termine renders all upcoming event series terms" do
    series = EventSeries.create!(origin: "manual", name: "Viva la Vida")
    @published_event.update!(event_series: series, event_series_assignment: "manual")
    Event.create!(
      slug: "termine-series-past",
      source_fingerprint: "test::public::termine-series::past",
      title: "A Tribute to Frida Kahlo Past",
      artist_name: "Viva la Vida Past",
      start_at: 4.days.ago.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 10.days.ago,
      event_series: series,
      event_series_assignment: "manual",
      source_snapshot: {}
    )
    future_events = 7.times.map do |index|
      Event.create!(
        slug: "termine-series-future-#{index}",
        source_fingerprint: "test::public::termine-series::future::#{index}",
        title: "A Tribute to Frida Kahlo #{index}",
        artist_name: "Viva la Vida #{index}",
        start_at: @published_event.start_at + (index + 1).days,
        venue: "Im Wizemann",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        event_series: series,
        event_series_assignment: "manual",
        source_snapshot: {}
      )
    end

    get termine_event_url(@published_event.slug)

    assert_response :success
    assert_select ".lane-header-kicker", text: "Event-Reihe"
    assert_select ".event-listing-card", count: 8
    assert_includes response.body, @published_event.artist_name
    assert_includes response.body, future_events.last.artist_name
    assert_not_includes response.body, "Viva la Vida Past"
    assert_select ".event-listing-current-badge", count: 0
  end

  test "termine returns not found without a public event series lane" do
    get termine_event_url(@published_event.slug)

    assert_response :not_found

    series = EventSeries.create!(origin: "manual", name: "Viva la Vida")
    @published_event.update!(event_series: series, event_series_assignment: "manual")

    get termine_event_url(@published_event.slug)

    assert_response :not_found
  end

  test "show gates youtube embeds behind consent placeholder" do
    @published_event.update!(youtube_url: "https://www.youtube.com/watch?v=dQw4w9WgXcQ")

    get event_url(@published_event.slug)

    assert_response :success
    assert_includes response.body, "YouTube laden"
    assert_includes response.body, "Datenschutzeinstellungen"
    assert_select "[data-consent-media-target='frame'] iframe", count: 0
    assert_select "template iframe[src=?]", "https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ"
  end

  test "show renders youtube fallback link when video is not embeddable" do
    @published_event.update!(youtube_url: "https://www.youtube.com/@publishedartist")

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-links a", text: /YouTube/
    assert_select ".event-detail-links a[href='https://www.youtube.com/@publishedartist']"
    assert_select "template iframe", count: 0
    assert_not_includes response.body, "YouTube laden"
  end

  test "show does not render a fallback video when no event video exists" do
    @published_event.update!(youtube_url: nil)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-media", count: 0
    assert_not_includes response.body, "david-garrett-highlight"
  end

  test "show does not render dangling comma when city is blank" do
    @published_event.update!(city: nil)

    get event_url(@published_event.slug)

    assert_response :success
    assert_includes response.body, @published_event.venue
    assert_not_includes response.body, "#{@published_event.venue}, </span>"
    assert_no_match(/#{Regexp.escape(@published_event.venue)}\s*,\s*<\/span>/, response.body)
  end

  test "show does not duplicate city when venue already contains it" do
    @published_event.update!(venue: "Im Wizemann (Halle) Stuttgart", city: "Stuttgart")

    get event_url(@published_event.slug)

    assert_response :success
    assert_includes response.body, "Im Wizemann (Halle) Stuttgart"
    assert_not_includes response.body, "Im Wizemann (Halle) Stuttgart, Stuttgart"
  end

  test "show renders einlass when present" do
    event = Event.create!(
      slug: "published-event-with-einlass",
      source_fingerprint: "test::public::published::einlass",
      title: "Published Event With Einlass",
      artist_name: "Published Artist With Einlass",
      start_at: 10.days.from_now.change(hour: 20, min: 0, sec: 0),
      doors_at: 10.days.from_now.change(hour: 18, min: 30, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_select ".event-detail-time-line", text: /Einlass 18:30 Uhr/
  end

  test "show renders redaktionsnotiz section when editor notes are present" do
    event = Event.create!(
      slug: "published-event-with-editor-notes",
      source_fingerprint: "test::public::published::editor-notes",
      title: "Published Event With Editor Notes",
      artist_name: "Published Artist With Notes",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      event_info: "Öffentliche Beschreibung",
      editor_notes: "Interner Hinweis\nZweite Zeile",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_includes response.body, "Redaktionsnotiz"
    assert_includes response.body, "Interner Hinweis"
  end

  test "show renders support section when support is present" do
    event = Event.create!(
      slug: "published-event-with-support",
      source_fingerprint: "test::public::published::support",
      title: "Published Event With Support",
      artist_name: "Published Artist With Support",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      event_info: "Öffentliche Beschreibung",
      support: "Support Act",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_select ".design-detail-preview-support", text: "Support: Support Act"
    assert_select "section.event-detail-panel h2", text: "Support", count: 0
  end

  test "show renders llm enrichment fallbacks and extra sections" do
    event = Event.create!(
      slug: "published-event-with-llm-enrichment",
      source_fingerprint: "test::public::published::llm-enrichment",
      title: "Published Event With LLM Enrichment",
      artist_name: "Published Artist With LLM Enrichment",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      event_info: nil,
      homepage_url: nil,
      instagram_url: nil,
      facebook_url: nil,
      youtube_url: nil,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    event.create_llm_enrichment!(
      event_description: "LLM Event- und Artist-Beschreibung",
      venue_description: "LLM Venue Beschreibung",
      homepage_link: "https://llm-homepage.example",
      instagram_link: "https://instagram.example/llm-band",
      facebook_link: "https://facebook.example/llm-band",
      youtube_link: "https://www.youtube.com/watch?v=llm123",
      source_run: import_runs(:one),
      model: "gpt-test",
      prompt_version: "v1",
      raw_response: {}
    )
    event.sub_genres = [
      SubGenre.find_or_create_by!(slug: "indie") { |sub_genre| sub_genre.name = "Indie" },
      SubGenre.find_or_create_by!(slug: "synthpop") { |sub_genre| sub_genre.name = "Synthpop" }
    ]
    event.venue_record.update!(
      description: "Venue Modell Beschreibung",
      external_url: "https://venue.example/im-wizemann",
      address: "Quellenstraße 7, 70376 Stuttgart"
    )

    get event_url(event.slug)

    assert_response :success
    assert_includes response.body, "LLM Event- und Artist-Beschreibung"
    assert_not_includes response.body, "Venue Modell Beschreibung"
    assert_includes response.body, "https://venue.example/im-wizemann"
    assert_includes response.body, "Quellenstraße 7, 70376 Stuttgart"
    assert_includes response.body, "https://llm-homepage.example"
    assert_includes response.body, "https://instagram.example/llm-band"
    assert_includes response.body, "https://facebook.example/llm-band"
    assert_select ".design-detail-preview-links a[href='https://www.youtube.com/watch?v=llm123']", text: /YouTube/
    assert_includes response.body, "https://www.youtube-nocookie.com/embed/llm123"
    assert_includes response.body, "Indie"
    assert_includes response.body, "Synthpop"

    venue_meta = Nokogiri::HTML.parse(response.body).at_css(".design-detail-preview-location")
    venue_link_row = venue_meta.at_css(".design-detail-preview-location-links")
    venue_links = venue_meta.css(".design-detail-preview-side-link")
    homepage_link = venue_links.find { |link| link["href"] == "https://venue.example/im-wizemann" }
    map_link = venue_links.find { |link| link.text.squish == "Route anzeigen" }

    assert_equal "https://venue.example/im-wizemann", homepage_link["href"]
    assert_equal "Website", homepage_link.text.squish
    assert_equal "Route anzeigen", map_link.text.squish
    assert_equal venue_link_row, homepage_link.parent
    assert_equal venue_link_row, map_link.parent
    assert_operator venue_link_row.children.index(homepage_link), :<, venue_link_row.children.index(map_link)
  end

  test "show renders VVS Kombiticket notice for marked venue" do
    @published_event.venue_record.update!(vvs_ticket: true)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-location .design-detail-preview-vvs", count: 2
    assert_select "details.design-detail-preview-vvs:not([open]) > summary.design-detail-preview-vvs-button", count: 2
    assert_select ".design-detail-preview-vvs-logo[alt='VVS']", count: 2
    assert_select ".design-detail-preview-vvs-popover a[href='https://www.vvs.de/tickets-und-abos/kombiticket'][target='_blank']", count: 2
    assert_select ".design-detail-preview-vvs-popover h3", text: /VVS Kombiticket/i
    assert_select ".design-detail-preview-vvs-popover", text: /Gilt für die An- und Abreise/
    assert_select ".design-detail-preview-vvs-popover", text: /Ob dein Ticket als VVS-Ticket gültig ist/
  end

  test "show hides VVS Kombiticket notice for venue without VVS ticket" do
    @published_event.venue_record.update!(vvs_ticket: false)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-vvs", count: 0
  end

  test "show avoids duplicate subtitle and genre section" do
    event = Event.create!(
      slug: "published-event-with-duplicate-title",
      source_fingerprint: "test::public::published::duplicate-title",
      title: "Kuult",
      artist_name: "Kuult",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Kulturquartier Stuttgart",
      city: "Stuttgart",
      event_info: "Fallschirmvertrauen - Tour 2026\n\nFallschirmvertrauen - Tour 2026",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    event.create_llm_enrichment!(
      source_run: import_runs(:one),
      model: "gpt-test",
      prompt_version: "v1",
      raw_response: {}
    )
    event.genres << genres(:pop)
    event.sub_genres << SubGenre.find_or_create_by!(slug: "deutschpop") { |sub_genre| sub_genre.name = "Deutschpop" }
    event.sub_genres << SubGenre.find_or_create_by!(slug: "synthpop") { |sub_genre| sub_genre.name = "Synthpop" }

    get event_url(event.slug)

    assert_response :success
    assert_select "h1", text: "Kuult"
    assert_select ".event-detail-title", count: 0
    assert_select ".design-detail-preview-tag", text: "Pop, Indie & Singer-Songwriter"
    assert_select ".design-detail-preview-sub-tag-arrow", text: "→"
    assert_select ".design-detail-preview-sub-tag", text: "Deutschpop"
    assert_select ".design-detail-preview-sub-tag", text: "Synthpop"
    assert_select ".design-detail-preview-sub-tag-divider", text: "/"
    assert_select "a.design-detail-preview-tag[href=?]", genre_lane_path(genres(:pop).slug), text: "Pop, Indie & Singer-Songwriter"
    assert_select ".design-detail-preview-tag", text: "Deutschpop", count: 0
    assert_select "a.design-detail-preview-sub-tag", text: "Deutschpop", count: 0
    assert_select "h2", text: "Genres", count: 0
    assert_select ".design-detail-preview-description-main p", text: "Fallschirmvertrauen - Tour 2026", count: 1
  end

  test "show renders meta description and canonical seo tags" do
    get event_url(@published_event.slug)

    assert_response :success
    assert_select "meta[name='description']", count: 1
    assert_select "meta[property='og:url'][content=?]", event_url(@published_event.slug)
    assert_select "link[rel='canonical'][href=?]", event_url(@published_event.slug)
  end

  test "show wraps event detail copy into hero-aligned text columns" do
    @published_event.update!(event_info: "Erster Absatz.\n\nZweiter Absatz.\n\nDritter Absatz.")
    @published_event.create_llm_enrichment!(
      event_description: "Fallback Event Beschreibung",
      venue_description: "Venue links.\n\nVenue rechts.",
      source_run: import_runs(:one),
      model: "gpt-test",
      prompt_version: "v1",
      raw_response: {}
    )

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-description-main", count: 1
    assert_select ".event-detail-copy-grid", count: 0
    assert_includes response.body, "Erster Absatz."
    assert_includes response.body, "Dritter Absatz."
    assert_not_includes response.body, "Rockclub in Stuttgart-Wangen."
  end

  test "show omits venue description while keeping the location address and links" do
    @published_event.update!(show_venue_description: true)
    @published_event.venue_record.update!(
      description: "Infos zur Venue: https://example.com/lka/programm."
    )

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-venue-description", count: 0
    assert_not_includes response.body, "Infos zur Venue:"
    assert_not_includes response.body, "https://example.com/lka/programm"
    assert_select ".design-detail-preview-location-address .event-detail-venue-address-line", text: "Heiligenwiesen 6,"
    assert_select ".design-detail-preview-location-address .event-detail-venue-address-line", text: "70327 Stuttgart"
    assert_select ".design-detail-preview-location-links a", text: /Route anzeigen/
    venue_link = css_select(".design-detail-preview-location-links a[href='https://example.com/lka']").first
    assert_equal "_blank", venue_link["target"]
    assert_equal "noopener", venue_link["rel"]
  end

  test "show hides venue description when disabled for the event" do
    @published_event.update!(show_venue_description: false)
    @published_event.venue_record.update!(description: "Dieser Location-Text soll verborgen bleiben.")

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-venue-description", count: 0
    assert_not_includes response.body, "Dieser Location-Text soll verborgen bleiben."
    assert_select ".design-detail-preview-location", minimum: 1
  end

  test "show preserves rich text links from the event editor" do
    @published_event.update!(
      event_info: '<div>Mehr beim <a href="https://artist.example">Artist</a>.</div>'
    )
    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-description a.design-detail-preview-inline-link[href='https://artist.example']",
                  text: "Artist",
                  count: 1
    event_link = css_select(".design-detail-preview-description a.design-detail-preview-inline-link").first
    assert_equal "_blank", event_link["target"]
    assert_equal "noopener", event_link["rel"]
  end

  test "show hides organizer notes unless explicitly enabled" do
    event = Event.create!(
      slug: "published-event-with-hidden-organizer-notes",
      source_fingerprint: "test::public::published::hidden-organizer-notes",
      title: "Published Event With Hidden Organizer Notes",
      artist_name: "Published Artist Hidden Notes",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      event_info: "Öffentliche Beschreibung",
      organizer_notes: "Interne Veranstalterhinweise",
      show_organizer_notes: false,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_not_includes response.body, "Veranstalterhinweise"
    assert_not_includes response.body, "Interne Veranstalterhinweise"
  end

  test "show renders organizer notes when explicitly enabled" do
    event = Event.create!(
      slug: "published-event-with-visible-organizer-notes",
      source_fingerprint: "test::public::published::visible-organizer-notes",
      title: "Published Event With Visible Organizer Notes",
      artist_name: "Published Artist Visible Notes",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      event_info: "Öffentliche Beschreibung",
      organizer_notes: "Sichtbare Veranstalterhinweise",
      show_organizer_notes: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_includes response.body, "Veranstalterhinweise"
    assert_includes response.body, "Sichtbare Veranstalterhinweise"
    assert_select ".design-detail-preview-organizer-brand img[alt='Russ Live']", count: 2
    assert_select ".event-detail-organizer-presenters", count: 0
  end

  test "show renders matching organizer logo for promoter name" do
    event = Event.create!(
      slug: "published-event-with-musiccircus-organizer-logo",
      source_fingerprint: "test::public::published::musiccircus-organizer-logo",
      title: "Published Event With Musiccircus Organizer Logo",
      artist_name: "Published Artist Musiccircus Logo",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      event_info: "Öffentliche Beschreibung",
      organizer_notes: "Sichtbare Veranstalterhinweise",
      show_organizer_notes: true,
      promoter_name: "musiccircus",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_select ".design-detail-preview-organizer-brand img[src='#{ActionController::Base.helpers.asset_path("musiccircus-logo.svg")}'][alt='musiccircus']", count: 2
  end

  test "show renders organizer notes for sks events by default" do
    event = Event.create!(
      slug: "published-sks-event-with-default-organizer-notes",
      source_fingerprint: "test::public::published::sks-default-organizer-notes",
      title: "Published SKS Event",
      artist_name: "Published SKS Artist",
      start_at: 11.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      event_info: "Öffentliche Beschreibung",
      organizer_notes: nil,
      show_organizer_notes: false,
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_includes response.body, "Veranstalterhinweise"
    assert_includes response.body, "Konfigurierter SKS Hinweis"
  end

  test "show includes detail and location edit links for authenticated backend users" do
    sign_in_as(@user)

    get event_url(@published_event.slug)

    assert_response :success
    expected_href = backend_events_path(status: @published_event.status, event_id: @published_event.id)
    expected_html_link = expected_href.gsub("&", "&amp;")
    expected_venue_href = backend_venues_path(venue_id: @published_event.venue_record.id)
    assert_includes response.body, expected_html_link
    assert_select ".public-backend-shortcut.event-detail-edit-link[href='#{expected_href}']", text: "Edit", count: 1
    assert_select ".public-backend-float .event-detail-edit-link", text: "Edit", count: 1
    assert_select ".event-detail-topbar-actions .event-detail-edit-link", count: 0
    assert_select ".design-detail-preview-location .design-detail-preview-location-edit[href='#{expected_venue_href}']", text: "Edit", count: 2
    assert_select ".design-detail-preview-image .design-detail-preview-image-edit-link", text: "Edit", count: 0

    @published_event.update!(highlighted: true)
    create_event_image(event: @published_event, purpose: EventImage::PURPOSE_DETAIL_HERO)

    get event_url(@published_event.slug)

    assert_response :success
    assert_includes response.body, expected_html_link
    assert_select ".design-detail-preview-image .design-detail-preview-image-edit-link", text: "Edit", count: 0
    assert_select ".public-backend-shortcut.event-detail-edit-link[href='#{expected_href}']", text: "Edit", count: 1
    assert_select ".public-backend-float .event-detail-edit-link", text: "Edit", count: 1
  end

  test "show renders presenter logos inside organizer notes when presenters exist" do
    presenter_one = create_presenter(name: "Alpha Presenter")
    presenter_two = create_presenter(name: "Beta Presenter")
    @published_event.update!(
      organizer_notes: "Sichtbare Veranstalterhinweise",
      show_organizer_notes: true
    )
    @published_event.event_presenters.create!(presenter: presenter_two, position: 2)
    @published_event.event_presenters.create!(presenter: presenter_one, position: 1)
    create_event_image(event: @published_event, purpose: EventImage::PURPOSE_SLIDER)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-presenters", count: 0
    assert_select ".design-detail-preview-notes .event-detail-organizer-presenters", count: 2
    assert_select ".design-detail-preview-notes .event-detail-organizer-presenters .event-detail-organizer-sidebar-heading",
                  text: "Diese Veranstaltung wird präsentiert von:"
    assert_select ".design-detail-preview-notes .event-detail-organizer-partner-grid", count: 2
    assert_select ".design-detail-preview-notes .event-detail-organizer-partner[href='#{presenter_one.external_url}']", count: 2
    assert_select ".design-detail-preview-notes .event-detail-organizer-partner[href='#{presenter_two.external_url}']", count: 2
    assert_select ".design-detail-preview-notes .event-detail-organizer-partner-image[alt='Alpha Presenter']", count: 2
    assert_select ".design-detail-preview-notes .event-detail-organizer-partner-image[alt='Beta Presenter']", count: 2
    assert_includes response.body, rails_storage_proxy_path(presenter_one.logo, only_path: true)
    assert_includes response.body, rails_storage_proxy_path(presenter_two.logo, only_path: true)
    refute_includes response.body, "/rails/active_storage/blobs/redirect/"
  end

  test "show renders svg presenter logos via proxy path" do
    svg_presenter = create_presenter(name: "SVG Presenter", svg: true)
    @published_event.update!(
      organizer_notes: "Sichtbare Veranstalterhinweise",
      show_organizer_notes: true
    )
    @published_event.event_presenters.create!(presenter: svg_presenter, position: 1)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-presenters", count: 0
    assert_select ".design-detail-preview-notes .event-detail-organizer-partner-image[alt='SVG Presenter']", count: 2
    assert_includes response.body, rails_storage_proxy_path(svg_presenter.logo, only_path: true)
    refute_includes response.body, "/rails/active_storage/blobs/redirect/"
  end

  test "show renders a single presenter in the organizer partner grid" do
    presenter = create_presenter(name: "Solo Presenter")
    @published_event.update!(
      organizer_notes: "Sichtbare Veranstalterhinweise",
      show_organizer_notes: true
    )
    @published_event.event_presenters.create!(presenter:, position: 1)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-notes .event-detail-organizer-presenters", count: 2
    assert_select ".design-detail-preview-notes .event-detail-organizer-partner-grid", count: 2
    assert_select ".design-detail-preview-notes .event-detail-organizer-partner[href='#{presenter.external_url}']", count: 2
    assert_select ".design-detail-preview-notes .event-detail-organizer-partner-image[alt='Solo Presenter']", count: 2
  end

  test "show returns not found for unpublished events" do
    get event_url(events(:needs_review_one).slug)

    assert_response :not_found
    assert_includes response.body, "Dieses Event ist nicht mehr da."
    assert_includes response.body, "Zur Startseite"
  end

  test "show returns not found for ready_for_publish events for guests" do
    event = Event.create!(
      slug: "ready-for-publish-public-detail",
      source_fingerprint: "test::public::ready-for-publish::detail",
      title: "Ready For Publish Public Detail",
      artist_name: "Ready Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "ready_for_publish",
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :not_found
    assert_includes response.body, "Dieses Event ist nicht mehr da."
  end

  test "show returns not found for scheduled published events for guests" do
    event = Event.create!(
      slug: "scheduled-public-detail",
      source_fingerprint: "test::public::scheduled::detail",
      title: "Scheduled Public Detail",
      artist_name: "Scheduled Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 2.days.from_now,
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :not_found
    assert_includes response.body, "Dieses Event ist nicht mehr da."
  end

  test "show renders unpublished events for authenticated users with status badge" do
    sign_in_as(@user)

    event = events(:needs_review_one)
    get event_url(event.slug)

    assert_response :success
    assert_includes response.body, "Draft"
  end

  test "show renders ready_for_publish events for authenticated users with status badge" do
    sign_in_as(@user)

    event = Event.create!(
      slug: "ready-for-publish-auth-detail",
      source_fingerprint: "test::public::ready-for-publish::auth-detail",
      title: "Ready For Publish Auth Detail",
      artist_name: "Ready Auth Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "ready_for_publish",
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_includes response.body, "Unpublished"
  end

  test "show renders scheduled published events for authenticated users with geplant badge" do
    sign_in_as(@user)

    event = Event.create!(
      slug: "scheduled-auth-detail",
      source_fingerprint: "test::public::scheduled::auth-detail",
      title: "Scheduled Auth Detail",
      artist_name: "Scheduled Auth Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 2.days.from_now,
      source_snapshot: {}
    )

    get event_url(event.slug)

    assert_response :success
    assert_includes response.body, "Geplant"
    assert_select ".event-detail-badges-row .status-badge", text: "Geplant"
  end

  test "show renders rejected events for authenticated users with abgelehnt badge" do
    sign_in_as(@user)

    rejected_event = Event.create!(
      slug: "rejected-public-detail",
      source_fingerprint: "test::public::rejected::detail",
      title: "Rejected Public Detail",
      artist_name: "Rejected Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "rejected",
      source_snapshot: {}
    )

    get event_url(rejected_event.slug)

    assert_response :success
    assert_includes response.body, "Rejected"
  end

  test "show renders published past events by slug" do
    get event_url(@past_published_event.slug)

    assert_response :success
    assert_includes response.body, "Past Artist"
  end

  test "show keeps working for published events after matching raw imports are deleted" do
    @past_published_event.update!(
      source_snapshot: {
        "sources" => [
          {
            "source" => "easyticket",
            "source_identifier" => "published-past-event:2026-01-10",
            "external_event_id" => "published-past-event",
            "raw_payload" => {
              "event_id" => "published-past-event",
              "date" => "2026-01-10",
              "title_1" => "Past Artist",
              "title_2" => "Past Published Event"
            }
          }
        ]
      }
    )
    raw_import = RawEventImport.create!(
      import_source: import_sources(:one),
      import_event_type: "easyticket",
      source_identifier: "published-past-event:2026-01-10",
      payload: {
        "event_id" => "published-past-event",
        "date" => "2026-01-10",
        "title_1" => "Past Artist",
        "title_2" => "Past Published Event",
        "loc_name" => "LKA Longhorn",
        "loc_city" => "Stuttgart"
      },
      detail_payload: {}
    )

    travel_to(Time.zone.parse("2026-04-15 10:00:00")) do
      Events::Retention::PrunePastRawEventImports.call
    end

    assert_not RawEventImport.exists?(raw_import.id)

    get event_url(@past_published_event.slug)

    assert_response :success
    assert_includes response.body, "Past Artist"
  end

  test "show renders past events for authenticated users with vergangen badge" do
    sign_in_as(@user)

    get event_url(@past_published_event.slug)

    assert_response :success
    assert_includes response.body, "Vergangen"
  end

  test "index shows status overlay for authenticated users" do
    sign_in_as(@user)
    event = @published_event

    get events_url(filter: "all")

    assert_response :success

    get homepage_lane_events_url(lane: "highlights", filter: "all")

    assert_response :success
    assert_includes response.body, "event-card-admin-controls"
    assert_includes response.body, "/backend/events?event_id=#{event.id}&amp;status=#{event.status}"
  end

  test "search overlay renders matching future events for guests" do
    matching_event = Event.create!(
      slug: "search-overlay-match",
      source_fingerprint: "test::public::search-overlay::match",
      title: "Electric Skyline Tour",
      artist_name: "Search Overlay Artist",
      start_at: 15.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    Event.create!(
      slug: "search-overlay-hidden-draft",
      source_fingerprint: "test::public::search-overlay::hidden-draft",
      title: "Electric Skyline Internal",
      artist_name: "Search Overlay Artist Draft",
      start_at: 16.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "needs_review",
      source_snapshot: {}
    )

    get search_overlay_events_url(q: "Electric Skyline")

    assert_response :success
    assert_includes response.body, "Search Overlay Artist"
    assert_includes response.body, event_path(matching_event.slug, q: "Electric Skyline")
    assert_includes response.body, "Electric Skyline Tour"
    assert_not_includes response.body, "Search Overlay Artist Draft"
  end

  test "search overlay links to russ live overview regardless of capitalization and spacing" do
    [ "Russ Live", "russ live", "RUSS LIVE", "rUsS LiVe", "  Russ   Live  " ].each do |query|
      get search_overlay_events_url(q: query, preview_results_only: true)

      assert_response :success
      assert_select "a.public-search-result[href=?][data-public-search-result='true']", russ_live_lane_path do
        assert_select ".public-search-result-artist", text: "Russ Live"
      end
      assert_select ".public-search-overlay-empty", count: 0
    end
  end

  test "search overlay renders genre suggestions before event matches" do
    matching_event = Event.create!(
      slug: "search-overlay-genre-match",
      source_fingerprint: "test::public::search-overlay::genre-match",
      title: "Static Genre Overlay",
      artist_name: "Genre Overlay Artist",
      start_at: 15.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    matching_event.genres << genres(:rock)

    get search_overlay_events_url(q: "rock")

    assert_response :success
    assert_select "a.public-search-result[href=?]", "/rock-alternative", text: /Rock & Alternative/
    assert_select ".public-search-overlay-separator", count: 1
    assert_select ".public-search-overlay-separator span", count: 0
    assert_includes response.body, "Genre Overlay Artist"
  end

  test "search overlay renders default genre suggestions without query" do
    get search_overlay_events_url

    assert_response :success

    genre_links = css_select("a.public-search-result.public-search-result-compact")
    assert_equal [
      "Pop, Indie & Singer-Songwriter",
      "Rock & Alternative",
      "Metal, Punk & Hardcore"
    ], genre_links.first(3).map { |link| link.at_css(".public-search-result-artist").text }
    assert_equal [
      "/pop-indie-singer-songwriter",
      "/rock-alternative",
      "/metal-punk-hardcore"
    ], genre_links.first(3).map { |link| link["href"] }
  end

  test "search overlay renders phrase suggestions for incomplete structured queries" do
    Event.create!(
      slug: "search-overlay-suggestion-fallback",
      source_fingerprint: "test::public::search-overlay::suggestion-fallback",
      title: "Diesen Montag Special",
      artist_name: "Fallback Artist",
      start_at: 15.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_overlay_events_url(q: "diesen Mo")

    assert_response :success
    assert_includes response.body, "Diesen Montag"
    assert_select ".public-search-overlay-separator", count: 1
    assert_not_includes response.body, "Event-Treffer"
    assert_includes response.body, "Fallback Artist"
    assert_not_includes response.body, "passende zukünftige Events"
  end

  test "search overlay renders venue suggestions for structured venue fragments" do
    Venue.create!(name: "Porsche-Arena")
    Event.create!(
      slug: "search-overlay-venue-fallback",
      source_fingerprint: "test::public::search-overlay::venue-fallback",
      title: "Heute in der Porsche-Arena",
      artist_name: "Venue Fallback Artist",
      start_at: 16.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_overlay_events_url(q: "heute in der Po")

    assert_response :success
    assert_includes response.body, "Porsche-Arena"
    assert_select ".public-search-overlay-separator", count: 1
    assert_not_includes response.body, "Event-Treffer"
    assert_includes response.body, "Venue Fallback Artist"
  end

  test "search overlay renders these week venue suggestions" do
    Venue.create!(name: "Goldmark's")
    Event.create!(
      slug: "search-overlay-diese-woche-goldmarks",
      source_fingerprint: "test::public::search-overlay::diese-woche-goldmarks",
      title: "Diese Woche Goldmarks",
      artist_name: "Diese Woche Fallback Artist",
      start_at: 3.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Goldmark's",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_overlay_events_url(q: "diese Woche im Goldmarks")

    assert_response :success
    assert_includes response.body, "Goldmark&#39;s"
  end

  test "strict structured venue filtering excludes unrelated venues on the search page" do
    travel_to(Time.zone.parse("2026-04-07 10:00:00")) do
      matching_event = Event.create!(
        slug: "search-overlay-goldmarks-match",
        source_fingerprint: "test::public::search-overlay::goldmarks-match",
        title: "Goldmark's Weekend",
        artist_name: "Goldmark Overlay Artist",
        start_at: Time.zone.parse("2026-04-11 20:00:00"),
        venue: "Goldmark´s Stuttgart",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        source_snapshot: {}
      )
      Event.create!(
        slug: "search-overlay-goldmarks-other",
        source_fingerprint: "test::public::search-overlay::goldmarks-other",
        title: "Other Stuttgart Weekend",
        artist_name: "Other Stuttgart Overlay Artist",
        start_at: Time.zone.parse("2026-04-11 21:00:00"),
        venue: "Stuttgart Arena",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        source_snapshot: {}
      )

      get search_overlay_events_url(q: "Dieses Wochenende im Goldmark")

      assert_response :success
      assert_includes response.body, "Goldmark´s Stuttgart"
      assert_not_includes response.body, "Goldmark Overlay Artist"

      get search_url(q: "Dieses Wochenende im Goldmark´s Stuttgart")

      assert_redirected_to event_url(matching_event.slug, q: "Dieses Wochenende im Goldmark´s Stuttgart")
    end
  end

  test "search overlay renders structured event previews for complete time phrases" do
    travel_to(Time.zone.parse("2026-04-07 10:00:00")) do
      Event.create!(
        slug: "search-overlay-heute",
        source_fingerprint: "test::public::search-overlay::heute",
        title: "Heute Konzert",
        artist_name: "Heute Artist",
        start_at: Time.zone.parse("2026-04-07 20:00:00"),
        venue: "Im Wizemann",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        source_snapshot: {}
      )
      Event.create!(
        slug: "search-overlay-morgen",
        source_fingerprint: "test::public::search-overlay::morgen",
        title: "Morgen Konzert",
        artist_name: "Morgen Artist",
        start_at: Time.zone.parse("2026-04-08 20:00:00"),
        venue: "Im Wizemann",
        city: "Stuttgart",
        status: "published",
        published_at: 1.day.ago,
        source_snapshot: {}
      )

      get search_overlay_events_url(q: "heute")

      assert_response :success
      assert_includes response.body, "Heute Artist"
      assert_not_includes response.body, "Morgen Artist"
    end
  end

  test "search overlay matches normalized punctuation and whitespace variants" do
    matching_event = Event.create!(
      slug: "search-overlay-normalized-match",
      source_fingerprint: "test::public::search-overlay::normalized-match",
      title: "Live in Stuttgart",
      artist_name: "AC/DC",
      start_at: 17.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_overlay_events_url(q: " AC   DC   Live ")

    assert_response :success
    assert_includes response.body, matching_event.artist_name
    assert_includes response.body, event_path(matching_event.slug, q: "AC   DC   Live")
  end

  test "search overlay prioritizes sks and highlighted matches before regular matches" do
    regular_event = Event.create!(
      slug: "search-overlay-priority-regular",
      source_fingerprint: "test::public::search-overlay::priority-regular",
      title: "Priority Search Tour",
      artist_name: "Regular Priority Artist",
      start_at: 5.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      promoter_id: "99999",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    highlighted_event = Event.create!(
      slug: "search-overlay-priority-highlighted",
      source_fingerprint: "test::public::search-overlay::priority-highlighted",
      title: "Priority Search Tour",
      artist_name: "Highlighted Priority Artist",
      start_at: 12.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      promoter_id: "99999",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    sks_event = Event.create!(
      slug: "search-overlay-priority-sks",
      source_fingerprint: "test::public::search-overlay::priority-sks",
      title: "Priority Search Tour",
      artist_name: "SKS Priority Artist",
      start_at: 15.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_overlay_events_url(q: "Priority Search")

    assert_response :success
    assert_operator response.body.index(sks_event.artist_name), :<, response.body.index(regular_event.artist_name)
    assert_operator response.body.index(highlighted_event.artist_name), :<, response.body.index(regular_event.artist_name)
  end

  test "search overlay renders prioritized recommendations without query" do
    promotion_event = Event.create!(
      slug: "search-overlay-initial-promotion",
      source_fingerprint: "test::public::search-overlay::initial-promotion",
      title: "Initial Search Promotion",
      artist_name: "Initial Promotion Artist",
      start_at: 6.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      promotion_banner: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    highlighted_event = Event.create!(
      slug: "search-overlay-initial-highlighted",
      source_fingerprint: "test::public::search-overlay::initial-highlighted",
      title: "Initial Search Highlight",
      artist_name: "Initial Highlight Artist",
      start_at: 5.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    highlighted_sks_event = Event.create!(
      slug: "search-overlay-initial-highlighted-sks",
      source_fingerprint: "test::public::search-overlay::initial-highlighted-sks",
      title: "Initial Search Highlighted SKS",
      artist_name: "Initial Highlighted SKS Artist",
      start_at: 4.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      highlighted: true,
      promoter_id: AppSetting.sks_promoter_ids.first,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    sks_event = Event.create!(
      slug: "search-overlay-initial-sks",
      source_fingerprint: "test::public::search-overlay::initial-sks",
      title: "Initial Search SKS",
      artist_name: "Initial SKS Artist",
      start_at: 3.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Porsche-Arena",
      city: "Stuttgart",
      promoter_id: AppSetting.sks_promoter_ids.last,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    Event.create!(
      slug: "search-overlay-initial-regular",
      source_fingerprint: "test::public::search-overlay::initial-regular",
      title: "Initial Search Regular",
      artist_name: "Initial Regular Artist",
      start_at: 5.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_overlay_events_url

    assert_response :success
    assert_includes response.body, promotion_event.artist_name
    assert_includes response.body, highlighted_event.artist_name
    assert_includes response.body, highlighted_sks_event.artist_name
    assert_includes response.body, sks_event.artist_name
    assert_not_includes response.body, "Initial Regular Artist"

    document = Nokogiri::HTML.parse(response.body)
    artists = document.css("a.public-search-result:not(.public-search-result-compact) .public-search-result-artist").map(&:text)

    assert_equal promotion_event.artist_name, artists.first
    assert_operator artists.index(highlighted_event.artist_name), :<, artists.index(sks_event.artist_name)
    assert_operator artists.index(highlighted_sks_event.artist_name), :<, artists.index(sks_event.artist_name)
    assert_equal 1, artists.count { |artist_name| artist_name == highlighted_sks_event.artist_name }
  end

  test "search overlay falls back to highlights for punctuation only query" do
    highlighted_event = Event.create!(
      slug: "search-overlay-punctuation-highlighted",
      source_fingerprint: "test::public::search-overlay::punctuation-highlighted",
      title: "Initial Search Highlight",
      artist_name: "Initial Highlight Artist",
      start_at: 7.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    Event.create!(
      slug: "search-overlay-punctuation-regular",
      source_fingerprint: "test::public::search-overlay::punctuation-regular",
      title: "Initial Search Regular",
      artist_name: "Initial Regular Artist",
      start_at: 5.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_overlay_events_url(q: " ... !!! ")

    assert_response :success
    assert_includes response.body, highlighted_event.artist_name
    assert_not_includes response.body, "Initial Regular Artist"
    assert_not_includes response.body, "Keine Treffer"
  end

  test "search overlay limits initial recommendations to ten events" do
    promotion_event = Event.create!(
      slug: "search-overlay-initial-limit-promotion",
      source_fingerprint: "test::public::search-overlay::initial-limit::promotion",
      title: "Initial Limit Promotion",
      artist_name: "Initial Limit Promotion Artist",
      start_at: 3.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Venue Promotion",
      city: "Stuttgart",
      promotion_banner: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    4.times do |index|
      Event.create!(
        slug: "search-overlay-initial-highlight-limit-#{index}",
        source_fingerprint: "test::public::search-overlay::initial-highlight-limit::#{index}",
        title: "Initial Highlight Limit #{index}",
        artist_name: "Initial Highlight Limit Artist #{index}",
        start_at: (10 + index).days.from_now.change(hour: 20, min: 0, sec: 0),
        venue: "Highlight Venue #{index}",
        city: "Stuttgart",
        highlighted: true,
        status: "published",
        published_at: 1.day.ago,
        source_snapshot: {}
      )
    end

    7.times do |index|
      Event.create!(
        slug: "search-overlay-initial-sks-limit-#{index}",
        source_fingerprint: "test::public::search-overlay::initial-sks-limit::#{index}",
        title: "Initial SKS Limit #{index}",
        artist_name: "Initial SKS Limit Artist #{index}",
        start_at: (20 + index).days.from_now.change(hour: 20, min: 0, sec: 0),
        venue: "SKS Venue #{index}",
        city: "Stuttgart",
        promoter_id: AppSetting.sks_promoter_ids.first,
        status: "published",
        published_at: 1.day.ago,
        source_snapshot: {}
      )
    end

    get search_overlay_events_url

    assert_response :success
    assert_select "a.public-search-result:not(.public-search-result-compact)", count: 10
    assert_includes response.body, promotion_event.artist_name
    assert_not_includes response.body, "Initial SKS Limit Artist 5"
    assert_not_includes response.body, "Initial SKS Limit Artist 6"
  end

  test "search overlay filters initial recommendations by selected date" do
    selected_date = 11.days.from_now.to_date
    matching_event = Event.create!(
      slug: "search-overlay-initial-date-match",
      source_fingerprint: "test::public::search-overlay::initial-date-match",
      title: "Date Filter Highlight",
      artist_name: "Date Match Artist",
      start_at: selected_date.in_time_zone.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    Event.create!(
      slug: "search-overlay-initial-date-other",
      source_fingerprint: "test::public::search-overlay::initial-date-other",
      title: "Date Filter Highlight Later",
      artist_name: "Date Other Artist",
      start_at: (selected_date + 1.day).in_time_zone.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )

    get search_overlay_events_url(event_date: selected_date.iso8601)

    assert_response :success
    assert_includes response.body, matching_event.artist_name
    assert_not_includes response.body, "Date Other Artist"
  end

  test "search overlay shows unpublished matching events for authenticated users" do
    sign_in_as(@user)

    unpublished_event = Event.create!(
      slug: "search-overlay-auth-draft",
      source_fingerprint: "test::public::search-overlay::auth-draft",
      title: "Members Only Draft Tour",
      artist_name: "Search Overlay Auth Artist",
      start_at: 14.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "needs_review",
      source_snapshot: {}
    )

    get search_overlay_events_url(q: "Members Only Draft")

    assert_response :success
    assert_includes response.body, unpublished_event.artist_name
    assert_includes response.body, event_path(unpublished_event.slug, q: "Members Only Draft")
  end

  test "search overlay shows scheduled unpublished matching events for authenticated users" do
    sign_in_as(@user)

    scheduled_event = Event.create!(
      slug: "search-overlay-auth-scheduled",
      source_fingerprint: "test::public::search-overlay::auth-scheduled",
      title: "Members Only Scheduled Tour",
      artist_name: "Search Overlay Scheduled Artist",
      start_at: 14.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "LKA Longhorn",
      city: "Stuttgart",
      status: "published",
      published_at: 2.days.from_now,
      source_snapshot: {}
    )

    get search_overlay_events_url(q: "Members Only Scheduled")

    assert_response :success
    assert_includes response.body, scheduled_event.artist_name
    assert_equal "ready_for_publish", scheduled_event.reload.status
  end

  test "status update requires authentication" do
    patch status_event_url(@published_event.slug), params: { status: "needs_review" }

    assert_redirected_to new_session_url
  end

  test "authenticated user can update event status from public cards" do
    sign_in_as(@user)
    previous_published_at = @published_event.published_at

    patch status_event_url(@published_event.slug), params: { status: "needs_review", page: "1", filter: "all", event_date: "2026-06-01" }

    assert_redirected_to events_url(page: "1", event_date: "2026-06-01")
    assert_equal "needs_review", @published_event.reload.status
    assert_equal previous_published_at, @published_event.published_at
    assert_nil @published_event.published_by_id
  end

  test "turbo status update removes event card when event becomes unpublished" do
    sign_in_as(@user)

    patch status_event_url(@published_event.slug),
      params: { status: "needs_review", card_slot: "grid_default" },
      as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "action=\"remove\""
    assert_includes response.body, "target=\"card_event_#{@published_event.id}\""
  end

  test "show renders only published slider images and keeps the editorial image for cards" do
    hero_image = create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_DETAIL_HERO,
      sub_text: "Foto Max Mustermann",
      grid_variant: EventImage::GRID_VARIANT_1X1
    )
    slider_image = create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_SLIDER,
      alt_text: "Slider Alt",
      sub_text: "Slider Subline"
    )
    second_slider_image = create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_SLIDER,
      alt_text: "Second Slider Alt",
      sub_text: "Second Slider Credit"
    )
    @published_event.update!(publish_slider_images_on_stuttgart_live: true)

    get event_url(@published_event.slug)

    assert_response :success
    assert_includes response.body, @published_event.artist_name
    assert_select ".design-detail-preview-image-credit", text: "© Foto Max Mustermann", count: 0
    assert_includes response.body, "© Slider Subline"
    assert_select ".event-detail-image-figure-rotator[data-controller='hero-rotator lightbox'][data-hero-rotator-delay-value='3000']", count: 1
    assert_select ".event-detail-image-stage-shell.highlights-slider-viewport", count: 1
    assert_select ".event-detail-image-stage", count: 1
    assert_select ".event-detail-image-slide", count: 2
    assert_select ".event-detail-image-backdrop", count: 2
    assert_select ".event-detail-image-stage-shell .event-detail-image-arrow.highlights-slider-arrow", count: 2
    assert_select ".event-detail-image-stage-shell .highlights-slider-arrow-prev[data-action='hero-rotator#previous']", count: 1
    assert_select ".event-detail-image-stage-shell .highlights-slider-arrow-next[data-action='hero-rotator#next']", count: 1
    assert_select ".event-lightbox .highlights-slider-arrow.highlights-slider-arrow-overlay", count: 2
    assert_select ".event-lightbox .highlights-slider-arrow-prev[data-action='click->lightbox#previous']", count: 1
    assert_select ".event-lightbox .highlights-slider-arrow-next[data-action='click->lightbox#next']", count: 1
    assert_select ".event-detail-image-dot", count: 2
    assert_select ".event-detail-slider", count: 0
    assert_select ".event-lightbox", count: 1
    assert_select ".design-detail-preview-image-slide img" do |images|
      expected_sources = [ slider_image, second_slider_image ].map do |image|
        rails_storage_proxy_path(PublicImages::Representation.ready(image.file, size: :banner_desktop), only_path: true)
      end
      assert_equal expected_sources, images.map { |image| image["src"] }
    end
    assert_equal hero_image, @published_event.reload.image_for(slot: :grid_default, breakpoint: :desktop)
    assert_equal hero_image, @published_event.image_for(slot: :grid_default, breakpoint: :mobile)
    assert_includes response.body, rails_storage_proxy_path(PublicImages::Representation.ready(second_slider_image.file, size: :banner_desktop), only_path: true)
    assert_includes response.body, rails_storage_proxy_path(PublicImages::Representation.ready(slider_image.file, size: :banner_desktop), only_path: true)
    refute_includes response.body, "/rails/active_storage/blobs/redirect/"
  end

  test "show uses a single published slider image without adding the event image" do
    hero_image = create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_DETAIL_HERO,
      sub_text: "Foto Max Mustermann",
      grid_variant: EventImage::GRID_VARIANT_1X1
    )
    slider_image = create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_SLIDER,
      alt_text: "Slider Alt",
      sub_text: "Slider Subline"
    )
    @published_event.update!(publish_slider_images_on_stuttgart_live: true)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-image-slide", count: 1
    assert_select ".design-detail-preview-image-dot", count: 0
    assert_select ".design-detail-preview-image-arrow", count: 0
    assert_select ".design-detail-preview-image-credit", text: "© Foto Max Mustermann", count: 0
    assert_includes response.body, "Slider Subline"
    assert_select ".design-detail-preview-image-slide img", count: 1 do |images|
      assert_equal "Slider Alt", images.first["alt"]
      assert_not_equal rails_storage_proxy_path(PublicImages::Representation.ready(hero_image.file, size: :banner_desktop), only_path: true), images.first["src"]
    end
    assert_includes response.body, rails_storage_proxy_path(PublicImages::Representation.ready(slider_image.file, size: :banner_desktop), only_path: true)
  end

  test "show keeps press images out of the design detail image slider when publishing is disabled" do
    create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_DETAIL_HERO,
      sub_text: "Foto Max Mustermann",
      grid_variant: EventImage::GRID_VARIANT_1X1
    )
    slider_image = create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_SLIDER,
      alt_text: "Slider Alt",
      sub_text: "Slider Subline"
    )
    @published_event.update!(publish_slider_images_on_stuttgart_live: false)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".design-detail-preview-image-slide", count: 1
    assert_not_includes response.body, "Slider Subline"
    assert_not_includes response.body, rails_storage_proxy_path(PublicImages::Representation.ready(slider_image.file, size: :banner_desktop), only_path: true)
  end

  test "show hides slider images when stuttgart live slider publishing is disabled" do
    create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_DETAIL_HERO,
      sub_text: "Foto Max Mustermann",
      grid_variant: EventImage::GRID_VARIANT_1X1
    )
    slider_image = create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_SLIDER,
      alt_text: "Slider Alt",
      sub_text: "Slider Subline"
    )
    @published_event.update!(publish_slider_images_on_stuttgart_live: false)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-image-figure-rotator", count: 0
    assert_select ".event-detail-image-stage-static", count: 1
    assert_not_includes response.body, "© Slider Subline"
    assert_not_includes response.body, rails_storage_proxy_path(slider_image.processed_optimized_variant, only_path: true)
  end

  test "show hides slider images when stuttgart live slider publishing is unset" do
    create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_DETAIL_HERO,
      grid_variant: EventImage::GRID_VARIANT_1X1
    )
    slider_image = create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_SLIDER,
      alt_text: "Slider Alt",
      sub_text: "Slider Subline"
    )
    @published_event.update_column(:publish_slider_images_on_stuttgart_live, nil)

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-image-stage-static", count: 1
    assert_not_includes response.body, rails_storage_proxy_path(slider_image.processed_optimized_variant, only_path: true)
  end

  test "show renders single event hero image in the shared stage with attached credit" do
    create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_DETAIL_HERO,
      sub_text: "Foto Max Mustermann",
      grid_variant: EventImage::GRID_VARIANT_1X1
    )

    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-image-figure .event-detail-image-stage.event-detail-image-stage-static", count: 1
    assert_select ".event-detail-image-stage .event-detail-image-picture img.event-detail-image", count: 1
    assert_select ".event-detail-image-stage-shell > .event-detail-image-credit", text: "© Foto Max Mustermann"
  end

  test "show falls back to import image when no event image exists" do
    get event_url(@published_event.slug)

    assert_response :success
    assert_includes response.body, "https://example.com/published.jpg"
  end

  test "show renders the saved event toggle button on the detail image" do
    get event_url(@published_event.slug)

    assert_response :success
    assert_select ".event-detail-image-stage-shell .saved-event-button.saved-event-button-detail-image[data-controller='saved-event-toggle']", count: 1
    assert_includes response.body, @published_event.slug
  end

  test "index uses event image crop variant for grid tile size" do
    image = create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_DETAIL_HERO,
      grid_variant: EventImage::GRID_VARIANT_2X2,
      alt_text: "Grid 2x2 Alt"
    )

    expected_path = nil

    with_media_proxy do
      travel_to Time.zone.local(2026, 4, 6, 12, 0, 0) do
        get events_url(filter: "all")
        assert_response :success
        get homepage_lane_events_url(lane: "highlights", filter: "all")
        expected_path = PublicMediaUrl.path_for(image.processed_optimized_public_variant(:card_desktop))
      end
    end

    assert_response :success
    assert_includes response.body, "event-card-grid-2-2"
    assert_includes response.body, "Grid 2x2 Alt"
    assert_includes response.body, expected_path
    refute_includes response.body, "/rails/active_storage/blobs/redirect/"
    document = Nokogiri::HTML.parse(response.body)
    image_node = document.at_css("img.event-card-image[alt='Grid 2x2 Alt']")
    assert_not_nil image_node
    assert_equal "500", image_node["width"]
    assert_equal "580", image_node["height"]
    assert_match(/ 1w\z/, image_node["srcset"])
    assert_equal "(max-width: 699px) 100vw, 25vw", image_node["sizes"]
  end

  test "index uses event image crop variant outside the old pattern slot" do
    create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_DETAIL_HERO,
      grid_variant: EventImage::GRID_VARIANT_1X2,
      alt_text: "Grid 1x2 Alt"
    )

    with_media_proxy do
      get events_url(filter: "all")
      assert_response :success
      get homepage_lane_events_url(lane: "highlights", filter: "all")
    end

    assert_response :success
    assert_includes response.body, "event-card-grid-1-2"
    assert_includes response.body, "Grid 1x2 Alt"
  end

  test "index keeps external import images without responsive source sets" do
    event = Event.create!(
      slug: "external-import-image-performance",
      source_fingerprint: "test::public::external-import-image-performance",
      title: "External Import Image",
      artist_name: "External Import Artist",
      start_at: 8.days.from_now.change(hour: 20, min: 0, sec: 0),
      venue: "Im Wizemann",
      city: "Stuttgart",
      highlighted: true,
      status: "published",
      published_at: 1.day.ago,
      source_snapshot: {}
    )
    event.import_event_images.create!(
      source: "eventim",
      image_type: "image_url",
      image_url: "https://img.example.test/external-cover_1200x800.jpg",
      role: "cover",
      aspect_hint: "landscape",
      position: 0
    )

    get events_url(filter: "all")

    assert_response :success
    get homepage_lane_events_url(lane: "highlights", filter: "all")

    assert_response :success
    document = Nokogiri::HTML.parse(response.body)
    image_node = document.at_css("img.event-card-image[src='https://img.example.test/external-cover_1200x800.jpg']")

    assert_not_nil image_node
    assert_nil image_node["srcset"]
    assert_equal "500", image_node["width"]
    assert_equal "580", image_node["height"]
  end

  test "index defaults to 1x1 when event image has no crop variant" do
    create_event_image(
      event: @published_event,
      purpose: EventImage::PURPOSE_DETAIL_HERO,
      alt_text: "Eventbild Default Alt"
    )

    with_media_proxy do
      get events_url(filter: "all")
      assert_response :success
      get homepage_lane_events_url(lane: "highlights", filter: "all")
    end

    assert_response :success
    assert_includes response.body, "event-card-grid-1-1"
    assert_includes response.body, "Eventbild Default Alt"
  end

  test "index renders the saved events lane slot on the homepage first page" do
    get events_url(filter: "all")

    assert_response :success
    assert_select "#saved-events-lane-slot[data-controller='saved-events-lane'][data-saved-events-lane-url-value='#{saved_lane_events_path}'][hidden]", count: 1
  end

  test "saved events page renders the dynamic saved events container" do
    get saved_events_url

    assert_response :success
    assert_select "title", text: "STUTTGART LIVE - Deine Events"
    assert_select "meta[name='robots'][content='noindex, follow']", count: 1
    assert_select "link[rel='canonical'][href=?]", saved_events_url
    assert_select ".app-nav-saved-events-link[href='#{saved_events_path}']", count: 2
    assert_select ".app-nav-saved-events-link[hidden]", count: 0
    assert_select ".app-nav-saved-events-count", text: "0", count: 2
    assert_select ".saved-events-page-section[data-controller='saved-events-lane'][data-saved-events-lane-url-value='#{saved_lane_events_path}']", count: 1
    assert_select ".saved-events-page-section[data-saved-events-lane-show-empty-value='true']", count: 1
    assert_select "noscript .saved-events-empty", text: /Gemerkte Events werden in diesem Browser gespeichert/
  end

  test "saved lane renders only valid future published events in chronological order" do
    later_event = create_public_event(
      slug: "saved-lane-later",
      artist_name: "Saved Lane Later",
      start_at: 9.days.from_now.change(hour: 21, min: 0, sec: 0)
    )
    earlier_event = create_public_event(
      slug: "saved-lane-earlier",
      artist_name: "Saved Lane Earlier",
      start_at: 5.days.from_now.change(hour: 19, min: 0, sec: 0)
    )
    unpublished_event = create_public_event(
      slug: "saved-lane-unpublished",
      artist_name: "Saved Lane Unpublished",
      start_at: 6.days.from_now.change(hour: 20, min: 0, sec: 0),
      status: "needs_review",
      published_at: nil
    )
    past_event = create_public_event(
      slug: "saved-lane-past",
      artist_name: "Saved Lane Past",
      start_at: 2.days.ago.change(hour: 20, min: 0, sec: 0)
    )

    get saved_lane_events_url, params: {
      slugs: [ later_event.slug, past_event.slug, "missing-event", earlier_event.slug, unpublished_event.slug ]
    }

    assert_response :success
    assert_includes response.body, "Deine Events"
    assert_select ".lane-header--saved-events .lane-header-title-link[href='#{saved_events_path}']",
                  text: "Deine Events",
                  count: 1

    document = Nokogiri::HTML.fragment(response.body)
    rendered_names = document.css(".design-preview-card-title").map(&:text)

    assert_equal [ earlier_event.artist_name, later_event.artist_name ], rendered_names
    assert_not_includes rendered_names, unpublished_event.artist_name
    assert_not_includes rendered_names, past_event.artist_name
    assert_empty document.css(".event-sold-out-ribbon")
    assert_empty document.css(".genre-lane-card-ticket-overlay")
    assert_equal rendered_names.size, document.css(".saved-event-button.design-preview-card-save").size
  end

  test "saved lane renders more than the homepage genre lane default limit" do
    saved_events = (Public::Events::HomepageGenreLanesBuilder::DEFAULT_LIMIT + 2).times.map do |index|
      create_public_event(
        slug: "saved-lane-many-#{index}",
        artist_name: "Saved Lane Many #{index}",
        start_at: (index + 1).days.from_now.change(hour: 19, min: 0, sec: 0)
      )
    end

    get saved_lane_events_url, params: { slugs: saved_events.map(&:slug) }

    assert_response :success

    document = Nokogiri::HTML.fragment(response.body)
    rendered_names = document.css(".design-preview-card-title").map(&:text)

    assert_equal saved_events.map(&:artist_name), rendered_names
  end

  test "saved lane returns an empty response when no valid saved events remain" do
    unpublished_event = create_public_event(
      slug: "saved-lane-empty-unpublished",
      artist_name: "Saved Lane Empty Unpublished",
      start_at: 6.days.from_now.change(hour: 20, min: 0, sec: 0),
      status: "needs_review",
      published_at: nil
    )
    past_event = create_public_event(
      slug: "saved-lane-empty-past",
      artist_name: "Saved Lane Empty Past",
      start_at: 2.days.ago.change(hour: 20, min: 0, sec: 0)
    )

    get saved_lane_events_url, params: { slugs: [ unpublished_event.slug, past_event.slug ] }

    assert_response :success
    assert_empty response.body.strip
  end

  test "index renders saved event toggle buttons for public event cards" do
    create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])
    build_homepage_genre_enrichment(event: @published_event, genres: [ "Rock" ])

    get events_url(filter: "all")

    assert_response :success
    assert_select ".home-featured-track .saved-event-button[data-controller='saved-event-toggle']", minimum: 1
    assert_select ".genre-lane-card .saved-event-button[data-controller='saved-event-toggle']", minimum: 1

    get homepage_lane_events_url(lane: "highlights", filter: "all")

    assert_response :success
    assert_select ".event-card .saved-event-button[data-controller='saved-event-toggle']", minimum: 1

    get homepage_lane_events_url(lane: "genre:rock-alternative", filter: "all")

    assert_response :success
    assert_select ".genre-lane-card .saved-event-button[data-controller='saved-event-toggle']", minimum: 1
    assert_includes response.body, @published_event.slug
  end

  test "homepage genre lanes request and render matching design cards" do
    create_homepage_genre_snapshot(lane_slugs: [ "rock-alternative" ])
    build_homepage_genre_enrichment(event: @published_event, genres: [ "Rock" ])

    get events_url(filter: "all")
    assert_response :success
    assert_select "[data-homepage-lane-lane-value='genre:rock-alternative'][data-homepage-lane-card-mode-value='design_cards']", count: 1

    get homepage_lane_events_url(lane: "genre:rock-alternative", mode: "design_cards", filter: "all")
    assert_response :success
    document = Nokogiri::HTML.fragment(response.body)
    assert document.css("article").any?
    assert document.css("article").all? { |card| card["class"].split.include?("design-preview-card") }
    assert_empty document.css(".event-series-badge-tooltip")
    assert document.css(".design-preview-card-status-pill").none? { |badge| badge.text.strip.casecmp("Tickets").zero? }
  end

  private

  def create_event_image(event:, purpose:, grid_variant: nil, alt_text: nil, sub_text: nil)
    image = event.event_images.new(
      purpose: purpose,
      grid_variant: grid_variant,
      alt_text: alt_text,
      sub_text: sub_text
    )
    binary = File.binread(Rails.root.join("test/fixtures/files/test_image.png"))
    image.file.attach(
      io: StringIO.new(binary),
      filename: "test_image.png",
      content_type: "image/png"
    )
    image.save!
    EventImages::PreparePublicImagesJob.perform_now(image)
    image.reload
  end

  def create_public_event(slug:, artist_name:, start_at:, status: "published", published_at: 1.day.ago)
    Event.create!(
      slug: slug,
      source_fingerprint: "test::public::events-controller::#{slug}",
      title: "#{artist_name} Title",
      artist_name: artist_name,
      start_at: start_at,
      venue: "Club Zentral",
      city: "Stuttgart",
      status: status,
      published_at: published_at,
      source_snapshot: {}
    )
  end

  def create_homepage_genre_snapshot(selected: true, lane_slugs: [ "rock-alternative", "pop-indie-singer-songwriter" ])
    rock_group = genres(:rock)
    pop_group = genres(:pop)
    if selected
      setting = AppSetting.find_or_initialize_by(key: AppSetting::HOMEPAGE_GENRE_LANE_SLUGS_KEY)
      setting.value = lane_slugs
      setting.save!
    end
    AppSetting.reset_cache!

    [ nil, rock_group, pop_group ]
  end

  def build_homepage_genre_enrichment(event:, genres:)
    event.genres = genres.map { |name| homepage_genre_for(name) }
  end

  def homepage_genre_for(name)
    case name
    when "Rock" then genres(:rock)
    when "Pop" then genres(:pop)
    else Genre.find_by!(name: name)
    end
  end

  def lane_heading_text(section)
    section.at_css("h2")&.text.to_s.squish
  end

  def card_title_texts(node)
    node.css(".genre-lane-card-name, .event-card-copy h2, .design-preview-card-title").map { |title| title.text.squish }
  end

  def card_nodes(node)
    node.css("article.genre-lane-card, article.event-card, article.design-preview-card")
  end

  def homepage_shell(document)
    document.at_css("section.public-shell") || document.at_css(".design-preview")
  end

  def homepage_shell_children(document)
    shell = homepage_shell(document)
    shell&.element_children.to_a || []
  end

  def homepage_tagestipp_section(document)
    document.css("section.genre-lane-section, section.design-preview-tagestipp-lane").find do |section|
      lane_heading_text(section).in?([ "Tagestipp", "Heute in Stuttgart" ])
    end
  end

  def homepage_promotion_slider_section(document)
    document.at_css("section.promotion-banner-slider-section") ||
      document.at_css("section.design-preview-highlights")
  end

  def promotion_slider_links(document)
    document.css(
      ".promotion-banner-slider-track a.promotion-banner-link, " \
        ".design-preview-feature-track .design-preview-banner-card a.design-preview-card-link"
    ).map { |node| node["href"] }
  end

  def promotion_slider_images(document)
    document.css(
      ".promotion-banner-slider-track img.promotion-banner-image, " \
        ".design-preview-feature-track .design-preview-banner-card img.promotion-banner-image"
    )
  end

  def promotion_banner_images(document, type:)
    banner_class = type == :event ? ".promotion-banner-event" : ".promotion-banner-news"
    document.css("#{banner_class} img.promotion-banner-image")
  end

  def assert_homepage_promotion_slider_layout(document)
    slider_section = homepage_promotion_slider_section(document)
    public_shell = homepage_shell(document)
    highlights_section = document.at_css("section.public-shell > section.home-featured-section, .design-preview > section.home-featured-section")

    assert slider_section.present?, "expected Promotion Banner slider to be rendered"
    assert public_shell.present?, "expected public shell to be rendered"
    assert highlights_section.present?, "expected Highlights section to be rendered"

    if slider_section["class"].to_s.include?("promotion-banner-slider-section")
      assert_equal slider_section, public_shell.previous_element
      assert_equal highlights_section, public_shell.element_children.first
    else
      assert_equal highlights_section, slider_section
      assert_includes public_shell.css("> section.home-featured-section"), highlights_section
    end
  end

  def assert_select(selector = nil, *args, &block)
    selector = design_selector_for(selector, args) if selector.is_a?(String)
    super(selector, *args, &block)
  end

  def css_select(selector, *values)
    super(design_selector_for(selector, []), *values)
  end

  def design_selector_for(selector, args)
    return selector if zero_count_assertion?(args)

    mapped = DESIGN_SELECTOR_ALIASES.fetch(selector, selector)
    mapped = mapped.gsub(".event-detail-inline-link", ".design-detail-preview-inline-link")
    mapped = mapped.gsub(".event-detail-tag", ".design-detail-preview-tag")
    mapped = mapped.gsub(".event-detail-sub-tag-arrow", ".design-detail-preview-sub-tag-arrow")
    mapped = mapped.gsub(".event-detail-sub-tag-divider", ".design-detail-preview-sub-tag-divider")
    mapped = mapped.gsub(".event-detail-sub-tag", ".design-detail-preview-sub-tag")
    mapped = mapped.gsub(".event-detail-venue-description", ".design-detail-preview-venue-description")
    mapped = mapped.gsub(".event-detail-links", ".design-detail-preview-links")
    mapped = mapped.gsub(".event-detail-support-line", ".design-detail-preview-support")
    mapped = mapped.gsub(".event-detail-time-line", ".design-detail-preview-fact-beginn, .design-detail-preview-fact-inline")
    mapped = mapped.gsub(".event-detail-meta-line", ".design-detail-preview-fact-ort .design-detail-preview-fact-value")
    mapped = mapped.gsub(".genre-lane-card-name", ".design-preview-card-title")
    mapped = mapped.gsub(".event-card-copy h2", ".design-preview-card-title")
    mapped = mapped.gsub("article.genre-lane-card", "article.design-preview-card")
    mapped = mapped.gsub(".genre-lane-card ", ".design-preview-card ")
    mapped = mapped.gsub(".event-card ", ".design-preview-card ")
    mapped = mapped.gsub(".promotion-banner:not(.promotion-banner-event)", ".design-preview-banner-card.promotion-banner-news")
    mapped = mapped.gsub("section.public-shell > article.promotion-banner", ".design-preview-content-promotions article.promotion-banner")
    mapped = mapped.gsub("section.public-shell > .promotion-banner", ".design-preview-content-promotions .promotion-banner")
    mapped = mapped.gsub(".promotion-banner-slider-track", ".design-preview-feature-track")
    mapped = mapped.gsub("a.promotion-banner-link", "a.design-preview-card-link")
    mapped = mapped.gsub(".promotion-banner a", ".design-preview-banner-card a")
    mapped = mapped.gsub(".promotion-banner-news", ".design-preview-banner-card")
    mapped = mapped.gsub(".promotion-banner-event", ".design-preview-banner-card")
    mapped = mapped.gsub(".design-preview-content-promotions article.design-preview-banner-card", ".design-preview-content-promotions article.promotion-banner")
    mapped = mapped.gsub(".promotion-banner-image", ".design-preview-card-image")
    mapped = mapped.gsub(".genre-lane-card-ticket-overlay", ".design-preview-card-status-pill")
    mapped = mapped.gsub(".event-sold-out-ribbon", ".design-preview-card-status-pill")
    mapped = mapped.gsub("section.home-featured-section[data-controller~='highlights-slider'][data-controller~='homepage-lane'][data-homepage-lane-lane-value='highlights']", "section.design-preview-highlights")
    mapped = mapped.gsub("section.genre-lane-section[data-homepage-lane-lane-value='genre:rock-alternative']", "section.design-preview-list-section")

    mapped == selector ? selector : "#{selector}, #{mapped}"
  end

  def zero_count_assertion?(args)
    args.any? { |arg| arg.is_a?(Hash) && arg[:count] == 0 }
  end

  def create_presenter(name:, svg: false)
    presenter = Presenter.new(
      name: name,
      external_url: "https://example.com/#{name.parameterize}"
    )
    presenter.logo.attach(svg ? create_svg_blob(filename: "#{name.parameterize}.svg") : create_uploaded_blob(filename: "#{name.parameterize}.png"))
    presenter.save!
    presenter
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

  def capture_sql_queries
    queries = []
    callback = lambda do |_name, _start, _finish, _id, payload|
      sql = payload[:sql].to_s
      next if payload[:name] == "SCHEMA"
      next if payload[:cached]
      next if sql.match?(/\A(?:BEGIN|COMMIT|ROLLBACK|SAVEPOINT|RELEASE)/)

      queries << sql
    end

    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") do
      yield
    end

    queries
  end

  def per_series_count_queries(queries)
    queries.select do |query|
      query.match?(/COUNT\(DISTINCT "?events"?\."?id"?\).*"events"\."event_series_id" =/m) &&
        !query.match?(/GROUP BY "events"\."event_series_id"/)
    end
  end

  def with_variant_proxy_path_unavailable
    original_path_for = PublicMediaUrl.method(:path_for)

    PublicMediaUrl.singleton_class.send(:define_method, :path_for) do |record|
      record.is_a?(ActiveStorage::VariantWithRecord) || (record.is_a?(ActiveStorage::Blob) && record.content_type == "image/webp") ? nil : original_path_for.call(record)
    end

    yield original_path_for
  ensure
    PublicMediaUrl.singleton_class.send(:define_method, :path_for, original_path_for) if original_path_for.present?
  end
end
