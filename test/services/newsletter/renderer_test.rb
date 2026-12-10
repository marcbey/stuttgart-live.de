require "test_helper"

class Newsletter::RendererTest < ActiveSupport::TestCase
  test "renders selected events and news as html and text" do
    issue = newsletter_issue_with_items

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, "Published Artist"
    assert_includes rendered.html, "Newsletter News"
    assert_includes rendered.text, "Published Artist"
    assert_includes rendered.text, "Newsletter News"
  end

  test "renders event image when one is available" do
    event = events(:published_one)
    event.import_event_images.create!(
      source: "easyticket",
      image_type: "image_url",
      image_url: "https://img.example.test/newsletter-event-1200x800.jpg",
      role: "cover",
      aspect_hint: "landscape",
      position: 0
    )
    issue = NewsletterIssue.create!(title: "KW 1", subject: "Deine Woche", created_by: users(:one))
    issue.newsletter_issue_items.create!(item: event, position: 1)

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, "<img"
    assert_match %r{<img[^>]+src="https://[^"]+"}, rendered.html
  end

  test "renders images in a compact left column" do
    event = events(:published_one)
    event.import_event_images.create!(
      source: "easyticket",
      image_type: "image_url",
      image_url: "https://img.example.test/newsletter-event-1200x800.jpg",
      role: "cover",
      aspect_hint: "landscape",
      position: 0
    )
    issue = NewsletterIssue.create!(title: "KW 1", subject: "Deine Woche", created_by: users(:one))
    issue.newsletter_issue_items.create!(item: event, position: 1)

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, "newsletter-item-media"
    assert_includes rendered.html, "newsletter-item-content"
    assert_includes rendered.html, 'width="112"'
    assert_includes rendered.html, "width:112px;max-width:112px"
  end

  test "renders intro line breaks in html newsletter" do
    issue = newsletter_issue_with_items
    issue.update!(intro: "Erste Zeile\nZweite Zeile mit **fett** und <Tag>")

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, 'Erste Zeile<br>Zweite Zeile mit <strong style="font-weight:700;">fett</strong> und &lt;Tag&gt;'
    assert_includes rendered.text, "Erste Zeile\nZweite Zeile mit **fett** und <Tag>"
  end

  test "renders intro heart markers as an absolute square favicon image" do
    issue = newsletter_issue_with_items
    issue.update!(intro: "Persönlich für dich ♥ 🩵 💜 💚")

    rendered = Newsletter::Renderer.call(issue)

    document = Nokogiri::HTML(rendered.html)
    hearts = document.css('img[src$="/icon.png"]')
    assert_equal 4, hearts.length
    assert hearts.all? { |image| image["alt"] == "♥" }
    heart = hearts.first
    assert heart, "Expected the intro heart to use an image"
    assert_match %r{\Ahttps?://[^/]+/icon\.png\z}, heart["src"]
    assert_equal "20", heart["width"]
    assert_equal heart["width"], heart["height"]
    assert_includes rendered.text, "Persönlich für dich ♥"
  end

  test "renders legal footer with unsubscribe and company details" do
    issue = newsletter_issue_with_items

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, "Noch nicht genug?"
    assert_not_includes rendered.html, "Du willst mehr? Wir haben mehr!"
    assert_includes rendered.html, "Mehr Events entdecken"
    assert_includes rendered.html, "www.stuttgart-live.de"
    assert_includes rendered.html, "hier abmelden"
    assert_includes rendered.html, 'href="[[UNSUB_LINK_DE]]"'
    assert_includes rendered.html, "Datenschutz"
    assert_includes rendered.html, "Impressum"
    assert_includes rendered.html, "SKS Michael Russ GmbH"
    assert_includes rendered.html, "Charlottenplatz 17, 70173 Stuttgart"
    assert_includes rendered.html, "Dies ist eine automatisch generierte E-Mail."
    assert_includes rendered.html, "newsletter/instagram"
    assert_includes rendered.html, "newsletter/tiktok"
    assert_includes rendered.html, "newsletter/facebook"
    assert_includes rendered.text, "Mehr Events entdecken: https://example.com/"
    assert_includes rendered.text, "Newsletter abbestellen: [[UNSUB_LINK_DE]]"
    assert_includes rendered.text, "Dies ist eine automatisch generierte E-Mail."
    assert_includes rendered.text, "info@stuttgart-live.de"
  end

  test "renders a more understated Stuttgart Live branded layout" do
    issue = newsletter_issue_with_items

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, "<span style=\"font-weight:800;\">STUTTGART</span>"
    assert_includes rendered.html, "<span style=\"font-weight:300;\">LIVE</span>"
    assert_not_includes rendered.html, "border-bottom:1px solid #d8d8d8;padding:12px 0"
    assert_not_includes rendered.html, "text-transform:uppercase;font-weight:800;\">Published Artist"
    assert_not_includes rendered.html, "#2bd7cf"
  end

  test "renders weekly mix header with logo and social icons" do
    event = create_published_event(
      slug: "newsletter-header-title-pop",
      title: "Header Title Pop",
      artist_name: "Header Title Artist",
      start_at: 1.week.from_now,
      genre: genres(:pop)
    )
    issue = NewsletterIssue.create!(
      title: "Wochenmix",
      subject: "Dein Stuttgart Live Wochenmix",
      header_title: "Alter ausgeblendeter Header",
      jump_menu_title: "Wähle dein Genre",
      layout_variant: "genre_weekly_mix",
      created_by: users(:one)
    )
    issue.newsletter_issue_items.create!(item: event, position: 1, section_key: genres(:pop).slug)

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, "newsletter/logo-sl"
    assert_includes rendered.html, "newsletter/instagram"
    assert_includes rendered.html, "newsletter/tiktok"
    assert_includes rendered.html, "newsletter/facebook"
    assert_includes rendered.html, "https://www.instagram.com/stuttgart.live.concert/"
    assert_includes rendered.html, "https://www.tiktok.com/@stuttgart.live.concert"
    assert_includes rendered.html, "https://www.facebook.com/stuttgartlive"
    assert_includes rendered.html, "DEIN STUTTGART LIVE WOCHENMIX"
    assert_not_includes rendered.html, "Alter ausgeblendeter Header"
    assert_includes rendered.html, "Wähle dein Genre"
  end

  test "falls back to default header and jump menu titles when blank" do
    event = create_published_event(
      slug: "newsletter-default-title-pop",
      title: "Default Title Pop",
      artist_name: "Default Title Artist",
      start_at: 1.week.from_now,
      genre: genres(:pop)
    )
    issue = NewsletterIssue.create!(
      title: "Wochenmix",
      subject: "Dein Wochenmix",
      layout_variant: "genre_weekly_mix",
      created_by: users(:one)
    )
    issue.newsletter_issue_items.create!(item: event, position: 1, section_key: genres(:pop).slug)

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, "newsletter/logo-sl"
    assert_includes rendered.html, "DEIN WOCHENMIX"
    assert_includes rendered.html, "Für was interessierst du dich? Spring hinein ins Vergnügen :-)"
  end

  test "mobile event cards put the headline above image and details and omit the tour" do
    event = create_published_event(slug: "compact-mobile", title: "The Tour 2026", artist_name: "Not Scientists",
      start_at: Time.zone.local(2026, 11, 20, 20), genre: genres(:rock))
    event.import_event_images.create!(source: "easyticket", image_type: "image_url",
      image_url: "https://img.example.test/compact-mobile.jpg", role: "cover", position: 0)

    %w[mixed_weekly_mix genre_weekly_mix].each do |variant|
      issue = NewsletterIssue.create!(title: "Mobile", subject: "Mobile", layout_variant: variant, created_by: users(:one))
      issue.newsletter_issue_items.create!(item: event, position: 1, section_key: genres(:rock).slug)
      document = Nokogiri::HTML(Newsletter::Renderer.call(issue).html)
      mobile = document.at_css(".newsletter-mobile-item-row")
      rows = mobile.at_css("table").xpath("./tr | ./tbody/tr")

      assert_equal "Not Scientists", rows.first.at_css("td[colspan='2'] .newsletter-mobile-title")&.text
      assert rows.last.at_css(".newsletter-mobile-image")
      assert_equal "20.11.26, 20 Uhr", mobile.at_css(".newsletter-mobile-date")&.text
      assert_equal event.venue, mobile.at_css(".newsletter-mobile-venue")&.text
      assert_not_includes mobile.text, "The Tour 2026"
      assert_includes document.text, "The Tour 2026", "Desktop must keep the tour subtitle"
    end
  end

  test "compact mobile dates retain minutes and cards work without an image" do
    event = create_published_event(slug: "compact-mobile-minutes", title: "Tour", artist_name: "Artist",
      start_at: Time.zone.local(2026, 11, 20, 20, 30), genre: genres(:rock))
    issue = NewsletterIssue.create!(title: "Mobile", subject: "Mobile", layout_variant: "mixed_weekly_mix", created_by: users(:one))
    issue.newsletter_issue_items.create!(item: event, position: 1)

    mobile = Nokogiri::HTML(Newsletter::Renderer.call(issue).html).at_css(".newsletter-mobile-item-row")

    assert_equal "20.11.26, 20:30 Uhr", mobile.at_css(".newsletter-mobile-date")&.text
    assert_equal "Artist", mobile.at_css("td[colspan='2'] .newsletter-mobile-title")&.text
    assert_nil mobile.at_css(".newsletter-mobile-image")
    assert mobile.at_css(".newsletter-event-button[href]")
  end

  test "renders mixed weekly mix with one heading and genre labels" do
    event = create_published_event(
      slug: "newsletter-mixed-pop",
      title: "Mixed Pop",
      artist_name: "Mixed Pop Artist",
      start_at: 1.week.from_now,
      genre: genres(:pop)
    )
    event.import_event_images.create!(
      source: "easyticket",
      image_type: "image_url",
      image_url: "https://img.example.test/newsletter-mixed-pop-1200x800.jpg",
      role: "cover",
      aspect_hint: "landscape",
      position: 0
    )
    issue = NewsletterIssue.create!(
      title: "Wochenmix gemischt",
      subject: "Dein Stuttgart Live Wochenmix",
      layout_variant: "mixed_weekly_mix",
      created_by: users(:one)
    )
    issue.newsletter_issue_items.create!(item: event, position: 1, section_key: genres(:pop).slug)

    rendered = Newsletter::Renderer.call(issue)

    assert_not_includes rendered.html, ">DEIN WOCHENMIX</h2>"
    assert_includes rendered.html, "newsletter-item-genre"
    assert_includes rendered.html, "background:#d9f5f2"
    assert_match(/newsletter-item-genre[^>]*>Pop<\/span><br>\s*<span class="newsletter-item-date"/, rendered.html)
    assert_not_includes rendered.html, "Pop ·"
    assert_equal 1, rendered.html.scan('class="newsletter-mobile-item-row"').length
    assert_includes rendered.html, 'class="newsletter-item-desktop-row newsletter-mixed-item-desktop-row"'
    assert_includes rendered.html, ".newsletter-mixed-item-desktop-row"
    assert_includes rendered.html, "display: none !important"
    assert_includes rendered.html, "newsletter-mobile-image"
    assert_includes rendered.html, "newsletter-mobile-title"
    assert_match(/class="newsletter-item-image"[^>]+border-radius:8px/, rendered.html)
    assert_match(/class="newsletter-mobile-image"[^>]+border-radius:8px/, rendered.html)
    assert_not_includes rendered.html, '<nav class="newsletter-genre-jump-nav"'
  end

  test "uses configured newsletter public url for media" do
    with_env("NEWSLETTER_PUBLIC_URL" => "https://newsletter-preview.example.test") do
      issue = NewsletterIssue.create!(
        title: "Wochenmix",
        subject: "Dein Wochenmix",
        layout_variant: "genre_weekly_mix",
        created_by: users(:one)
      )

      rendered = Newsletter::Renderer.call(issue)

      assert_includes rendered.html, "https://newsletter-preview.example.test/assets/newsletter/logo-sl"
      assert_not_includes rendered.html, "localhost"
    end
  end

  test "renders team tip after weekly jump menu and before genre sections" do
    event = events(:published_one)
    event.genres << genres(:pop)
    event.update!(start_at: 1.week.from_now)
    issue = NewsletterIssue.create!(
      title: "Wochenmix",
      subject: "Dein Wochenmix",
      layout_variant: "genre_weekly_mix",
      intro: "Intro unter dem Kopfbereich.",
      team_tip_profile_key: "sarah-sandner",
      team_tip_name: "Sarah",
      team_tip_role: "Marketing",
      team_tip_text: "Sarah empfiehlt diese Woche besondere Konzertabende.",
      team_tip_event: event,
      created_by: users(:one)
    )
    issue.newsletter_issue_items.create!(item: event, position: 1, section_key: genres(:pop).slug)

    rendered = Newsletter::Renderer.call(issue)

    assert_operator rendered.html.index("DEIN WOCHENMIX"), :<, rendered.html.index("Intro unter dem Kopfbereich.")
    assert_operator rendered.html.index("Intro unter dem Kopfbereich."), :<, rendered.html.index("Empfehlung")
    assert_operator rendered.html.index("Empfehlung"), :<, rendered.html.index("Für was interessierst du dich? Spring hinein ins Vergnügen :-)")
    assert_operator rendered.html.index("Für was interessierst du dich? Spring hinein ins Vergnügen :-)"), :<, rendered.html.index('id="genre-pop-indie-singer-songwriter"')
    assert_not_includes rendered.html, "Sarahs heißer Tipp"
    assert_not_includes rendered.html, ">Wochentipp</p>"
    assert_includes rendered.html, "newsletter/team/sarah"
    assert_includes rendered.html, 'class="newsletter-team-tip-header"'
    assert_includes rendered.html, "von Sarah"
    assert_includes rendered.html, "&#8222;"
    assert_includes rendered.html, "&#8220;"
    assert_includes rendered.html, "Sarah empfiehlt diese Woche"
    assert_includes rendered.html, ">→ Zum Event</a>"
    assert_includes rendered.html, "border:0;background:transparent;color:#326765"
    assert_includes rendered.html, "/events/#{event.slug}"
    assert_includes rendered.text, "Zum Event: https://example.com/events/#{event.slug}"
  end

  test "personal tip shows linked image and complete event details in every layout" do
    event = events(:published_one)
    event.genres = [ genres(:pop) ]
    event.assign_attributes(title: "Live Tour 2026", start_at: Time.zone.local(2026, 11, 27, 20))
    event.import_event_images.destroy_all
    event.import_event_images.create!(
      source: "easyticket", image_type: "image_url",
      image_url: "https://img.example.test/tip-event.jpg", role: "cover", position: 0
    )
    NewsletterIssue::LAYOUT_VARIANTS.each do |layout|
      issue = NewsletterIssue.new(
        title: "Newsletter", subject: "Highlights", layout_variant: layout,
        team_tip_name: "Sarah", team_tip_text: "Mein Tipp.", team_tip_event: event
      )
      rendered = Newsletter::Renderer.call(issue)
      document = Nokogiri::HTML(rendered.html)
      document.css(".newsletter-team-tip").each do |tip|
        card = tip.at_css(".newsletter-team-tip-event")
        assert card, "The tip should show the linked event"
        assert_equal event.artist_name, card.at_css("h3").text
        assert_equal "https://img.example.test/tip-event.jpg", card.at_css("img")["src"]
        assert_equal event.artist_name, card.at_css("img")["alt"]
        assert card.css("a").all? { |link| link["href"].end_with?("/events/#{event.slug}") }
        assert_includes card.text, "Zum Event"
        details = card.at_css(".newsletter-team-tip-event-details")
        assert details, "Event information should be beside the tip image"
        assert_equal "Pop", details.at_css(".newsletter-item-genre")&.text
        assert_includes details.text, "27.11.2026 20:00 Uhr"
        assert_includes details.text, event.venue
        assert_includes details.text, "Live Tour 2026"
        assert_equal event.artist_name, details.at_css("h3 a")&.text
        assert_operator card.to_html.index("<img"), :<, card.to_html.index("<h3")
      end
      assert_equal 1, document.css(".newsletter-team-tip-event").size
      assert_includes rendered.text, event.artist_name
    end
  end

  test "personal tip without an event image keeps its linked title without an empty image" do
    event = events(:published_one)
    event.import_event_images.destroy_all
    issue = NewsletterIssue.new(
      title: "Newsletter", subject: "Highlights", team_tip_name: "Sarah",
      team_tip_text: "Mein Tipp.", team_tip_event: event
    )
    document = Nokogiri::HTML(Newsletter::Renderer.call(issue).html)
    card = document.at_css(".newsletter-team-tip-event")
    assert card
    assert_equal event.artist_name, card.at_css("h3").text
    assert_empty card.css("img")
  end

  test "disabled personal tip is absent from both email formats in every layout" do
    NewsletterIssue::LAYOUT_VARIANTS.each do |layout|
      issue = NewsletterIssue.new(
        title: "Newsletter", subject: "Highlights", layout_variant: layout,
        team_tip_enabled: false, team_tip_name: "Kathi",
        team_tip_text: "Mein persönlicher Tipp.", team_tip_event: events(:published_one)
      )

      rendered = Newsletter::Renderer.call(issue)

      assert_empty Nokogiri::HTML(rendered.html).css(".newsletter-team-tip")
      assert_not_includes rendered.text, "Mein persönlicher Tipp."
      assert_not_includes rendered.text, "/events/#{events(:published_one).slug}"
    end
  end

  test "event and footer spacing survives clients that discard HTML5 containers" do
    issue = newsletter_issue_with_items
    issue.update!(layout_variant: "mixed_weekly_mix")
    events(:published_one).import_event_images.create!(
      source: "easyticket", image_type: "image_url",
      image_url: "https://img.example.test/newsletter-event.jpg", role: "cover", position: 0
    )

    document = Nokogiri::HTML(Newsletter::Renderer.call(issue).html)

    assert_empty document.css("article, footer")
    item_cells = document.css('td[style="padding:12px 0;"]')
    assert_equal 2, item_cells.size
    assert_includes item_cells.first.text, "Published Artist"
    assert_includes item_cells.last.text, "Newsletter News"
    assert document.at_css('td[height="32"]'), "The footer gap must not depend on margins"
    assert document.at_css('td[style*="padding:28px 0 0;"]')
  end

  test "personal tip sits outside the padded event list" do
    issue = NewsletterIssue.new(
      title: "Newsletter", subject: "Highlights", layout_variant: "standard",
      intro: "Unsere Highlights", team_tip_name: "Sarah", team_tip_text: "Unser Tipp."
    )
    document = Nokogiri::HTML(Newsletter::Renderer.call(issue).html)
    tip = document.at_css("td.newsletter-team-tip")

    assert_equal "padding:0;", tip.ancestors("td").first["style"]
  end

  test "weekly layouts keep tip background and section spacing on email safe table cells" do
    %w[mixed_weekly_mix genre_weekly_mix].each do |layout|
      issue = NewsletterIssue.new(
        title: "Wochenmix", subject: "Dein Wochenmix", layout_variant: layout,
        intro: "Unsere Highlights", team_tip_name: "Sarah", team_tip_text: "Unser Tipp für diese Woche."
      )
      document = Nokogiri::HTML(Newsletter::Renderer.call(issue).html)

      assert_empty document.css("aside, section, header"), "Layout must survive email clients that discard HTML5 containers"
      tip = document.at_css("td.newsletter-team-tip")
      assert tip, "The tip needs a table-cell background in clients without CSS background support"
      assert_includes tip.text, "Empfehlung"
      assert_equal "#edf8f8", tip["bgcolor"]
      assert_equal "td", document.at_css(".newsletter-weekly-header").name
      assert_equal "padding:0;", tip.ancestors("td").first["style"]
      assert_includes tip.at_css(".newsletter-team-tip-header").text, "Unser Tipp für diese Woche."
    end
  end

  test "renders weekly mix news after team tip and before genre sections" do
    event = events(:published_one)
    event.genres << genres(:pop)
    event.update!(start_at: 1.week.from_now)
    issue = NewsletterIssue.create!(
      title: "Wochenmix",
      subject: "Dein Wochenmix",
      layout_variant: "genre_weekly_mix",
      team_tip_name: "Sarah",
      team_tip_text: "Sarah empfiehlt diese Woche besondere Konzertabende.",
      created_by: users(:one)
    )
    issue.newsletter_issue_items.create!(item: event, position: 1, section_key: genres(:pop).slug)
    issue.newsletter_issue_items.create!(item: blog_post, position: 2)

    rendered = Newsletter::Renderer.call(issue)

    assert_operator rendered.html.index("Empfehlung"), :<, rendered.html.index("Für was interessierst du dich? Spring hinein ins Vergnügen :-)")
    assert_operator rendered.html.index("Für was interessierst du dich? Spring hinein ins Vergnügen :-)"), :<, rendered.html.index(">News</h2>")
    assert_operator rendered.html.index(">News</h2>"), :<, rendered.html.index('id="genre-pop-indie-singer-songwriter"')
    document = Nokogiri::HTML(rendered.html)
    headings = document.css("h2").select { |heading| heading.text == "News" || heading["class"] == "newsletter-section-heading-title" }
    assert_equal 2, headings.size
    headings.each do |heading|
      assert_equal "td", heading.parent.name
      assert_includes heading.parent["style"], "padding-top:18px"
    end
    assert_includes rendered.text, "NEWS"
    assert_operator rendered.text.index("NEWS"), :<, rendered.text.index("POP")
  end

  test "renders weekly genre mix with jump menu and genre sections" do
    event = events(:published_one)
    event.genres << genres(:pop)
    event.update!(start_at: 1.week.from_now)
    event.import_event_images.create!(
      source: "easyticket",
      image_type: "image_url",
      image_url: "https://img.example.test/newsletter-card-1200x800.jpg",
      role: "cover",
      aspect_hint: "landscape",
      position: 0
    )
    issue = NewsletterIssue.create!(
      title: "Wochenmix",
      subject: "Dein Wochenmix",
      layout_variant: "genre_weekly_mix",
      created_by: users(:one)
    )
    issue.newsletter_issue_items.create!(item: event, position: 1, section_key: genres(:pop).slug)

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, '<meta name="viewport" content="width=device-width, initial-scale=1">'
    assert_includes rendered.html, 'class="newsletter-shell"'
    assert_includes rendered.html, "width:640px;max-width:640px;border-collapse:collapse;background:#fff;margin:0 auto"
    assert_includes rendered.html, ".newsletter-shell"
    assert_includes rendered.html, "width: 100% !important"
    assert_includes rendered.html, "max-width: 100% !important"
    assert_includes rendered.html, "newsletter-weekly-header"
    assert_includes rendered.html, "padding:24px 24px 22px;background:#fff;color:#102223;"
    assert_includes rendered.html, "margin:0;padding:0"
    assert_includes rendered.html, "@media only screen and (max-width: 680px)"
    assert_includes rendered.html, ".newsletter-weekly-header"
    assert_includes rendered.html, "padding-top: 18px !important"
    assert_includes rendered.html, "padding-bottom: 20px !important"
    assert_includes rendered.html, ".newsletter-weekly-logo-cell"
    assert_includes rendered.html, ".newsletter-weekly-copy"
    assert_includes rendered.html, ".newsletter-genre-link:hover"
    assert_includes rendered.html, ".newsletter-event-button:hover"
    assert_includes rendered.html, ".newsletter-card-row"
    assert_includes rendered.html, ".newsletter-mobile-item-row"
    assert_includes rendered.html, "display: table-row !important"
    assert_includes rendered.html, ".newsletter-header-social-icons"
    assert_includes rendered.html, ".newsletter-header-title"
    assert_includes rendered.html, ".newsletter-genre-jump-nav"
    assert_includes rendered.html, ".newsletter-genre-back-link"
    assert_includes rendered.html, ".newsletter-mobile-more-row"
    assert_includes rendered.html, ".newsletter-team-tip"
    assert_includes rendered.html, ".newsletter-team-tip-text"
    assert_includes rendered.html, "<!--[if !mso]><!-->"
    assert_includes rendered.html, "<!--<![endif]-->"
    assert_includes rendered.html, "display: none !important"
    assert_includes rendered.html, "width: 88px !important"
    assert_includes rendered.html, "font-size: 17px !important"
    assert_includes rendered.html, "-webkit-text-size-adjust: 100%"
    assert_includes rendered.html, "font-size: 24px !important"
    assert_includes rendered.html, "font-size: 13px !important"
    assert_includes rendered.html, "newsletter-footer-headline"
    assert_includes rendered.html, "newsletter-footer-cta"
    assert_includes rendered.html, "font-size: 22px !important"
    assert_includes rendered.html, "background: #303636"
    assert_includes rendered.html, "border-color: #303636"
    assert_includes rendered.html, "color: #ffffff"
    assert_includes rendered.html, "padding:5px 8px"
    assert_includes rendered.html, 'class="newsletter-genre-link"'
    assert_includes rendered.html, "border:1px solid #303636"
    assert_includes rendered.html, "background:#fff;color:#102223"
    assert_includes rendered.html, "font-size:12px;font-weight:bold;line-height:1.2"
    assert_includes rendered.html, "Für was interessierst du dich? Spring hinein ins Vergnügen :-)"
    assert_includes rendered.html, "Newsletter im Browser öffnen"
    assert_includes rendered.html, 'href="[[PERMALINK]]"'
    assert_includes rendered.html, 'id="newsletter-genres"'
    assert_includes rendered.html, 'name="newsletter-genres"'
    assert_includes rendered.html, 'style="display:block;font-size:1px;line-height:1px;mso-line-height-rule:exactly;color:transparent;text-decoration:none;">&nbsp;</a>'
    assert_includes rendered.html, 'href="#genre-pop-indie-singer-songwriter" target="_self"'
    assert_includes rendered.html, 'id="genre-pop-indie-singer-songwriter"'
    assert_includes rendered.html, '<h2 class="newsletter-section-heading-title"'
    assert_includes rendered.html, ">Pop</h2>"
    assert_includes rendered.html, 'href="#newsletter-genres" target="_self"'
    assert_includes rendered.html, "Zur Genre-Auswahl ↑"
    assert_includes rendered.html, ">Pop</h2>"
    assert_includes Nokogiri::HTML.fragment(rendered.html).text, "Mehr Pop auf STUTTGARTLIVE"
    assert_includes rendered.html, 'href="https://example.com/pop-indie-singer-songwriter"'
    assert_includes rendered.html, "newsletter-card-column"
    assert_includes rendered.html, "newsletter-card-row"
    assert_includes rendered.html, "newsletter-mobile-item-row"
    assert_includes rendered.html, "newsletter-mobile-image"
    assert_includes rendered.html, "newsletter-mobile-title"
    assert_includes rendered.html, "newsletter-weekly-copy"
    assert_includes rendered.html, "newsletter-jump-title"
    assert_includes rendered.html, "newsletter-section-heading-title"
    assert_includes rendered.html, "newsletter-footer-copy"
    assert_includes rendered.html, "newsletter-card-image"
    assert_includes rendered.html, 'class="newsletter-event-button"'
    assert_includes rendered.html, "font-size:9px;letter-spacing:.05em;color:#667071"
    assert_not_includes rendered.html, "font-size:9px;text-transform:uppercase;letter-spacing:.05em;color:#667071"
    assert_includes rendered.html, 'width="33.33%"'
    assert_includes rendered.html, "width:33.33%;vertical-align:top"
    assert_not_includes rendered.html, 'width="50%"'
    assert_includes rendered.html, 'width="176"'
    assert_includes rendered.html, 'height="176"'
    assert_includes rendered.html, 'width="104"'
    assert_includes rendered.html, 'height="104"'
    assert_includes rendered.html, "width:176px;max-width:100%;height:176px"
    assert_includes rendered.html, "width:104px;max-width:104px;height:104px"
    assert_includes rendered.html, "height:186px"
    assert_includes rendered.html, "height:72px"
    assert_includes rendered.html, "height:36px;vertical-align:top;padding-top:5px"
    assert_not_includes rendered.html, "object-fit:cover"
    assert_includes rendered.html, "border-radius:10px"
    assert_includes rendered.text, "POP"
  end

  test "limits mobile genre rows and links to the website genre page" do
    events = 3.times.map do |index|
      create_published_event(
        slug: "newsletter-mobile-pop-#{index}",
        title: "Mobile Pop #{index}",
        artist_name: "Mobile Pop Artist #{index}",
        start_at: (index + 1).days.from_now,
        genre: genres(:pop)
      )
    end
    issue = NewsletterIssue.create!(
      title: "Wochenmix",
      subject: "Dein Wochenmix",
      layout_variant: "genre_weekly_mix",
      created_by: users(:one)
    )
    events.each.with_index(1) do |event, position|
      issue.newsletter_issue_items.create!(item: event, position:, section_key: genres(:pop).slug)
    end

    rendered = Newsletter::Renderer.call(issue)

    assert_equal 3, rendered.html.scan('class="newsletter-card-column"').length
    assert_equal 2, rendered.html.scan('class="newsletter-mobile-item-row"').length
    assert_includes rendered.html, "Mobile Pop Artist 0"
    assert_includes rendered.html, "Mobile Pop Artist 1"
    assert_not_includes rendered.html, "newsletter-mobile-title\" style=\"margin:0 0 5px;font-size:16px;line-height:1.18;font-weight:600;\">Mobile Pop Artist 2"
    assert_includes Nokogiri::HTML.fragment(rendered.html).text, "Mehr Pop auf STUTTGARTLIVE"
    assert_includes rendered.html, 'href="https://example.com/pop-indie-singer-songwriter"'
  end

  test "renders weekly genre mix card image variants with padded background" do
    event = create_published_event(
      slug: "newsletter-attached-image-pop",
      title: "Attached Image Pop",
      artist_name: "Attached Image Artist",
      start_at: 1.week.from_now,
      genre: genres(:pop)
    )
    event.promotion_banner_image.attach(create_uploaded_blob(filename: "newsletter-attached-image.png", width: 1200, height: 800))
    issue = NewsletterIssue.create!(
      title: "Wochenmix",
      subject: "Dein Wochenmix",
      layout_variant: "genre_weekly_mix",
      created_by: users(:one)
    )
    issue.newsletter_issue_items.create!(item: event, position: 1, section_key: genres(:pop).slug)

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, "newsletter-card-image"
    assert_includes rendered.html, "Attached Image Artist"
  end

  test "renders weekly genre items by upcoming date within each genre" do
    later_event = create_published_event(
      slug: "newsletter-later-pop",
      title: "Later Pop",
      artist_name: "Later Pop Artist",
      start_at: 2.weeks.from_now,
      genre: genres(:pop)
    )
    sooner_event = create_published_event(
      slug: "newsletter-sooner-pop",
      title: "Sooner Pop",
      artist_name: "Sooner Pop Artist",
      start_at: 2.days.from_now,
      genre: genres(:pop)
    )
    issue = NewsletterIssue.create!(
      title: "Wochenmix",
      subject: "Dein Wochenmix",
      layout_variant: "genre_weekly_mix",
      created_by: users(:one)
    )
    issue.newsletter_issue_items.create!(item: later_event, position: 1, section_key: genres(:pop).slug)
    issue.newsletter_issue_items.create!(item: sooner_event, position: 2, section_key: genres(:pop).slug)

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, "padding:12px 6px 18px 0"
    assert_includes rendered.html, "padding:12px 0 18px 6px"
    assert_operator rendered.html.index("Sooner Pop Artist"), :<, rendered.html.index("Later Pop Artist")
  end

  test "renders only the next upcoming date for event series in weekly genre mix" do
    series = EventSeries.create!(origin: "manual", name: "Mamma Mia")
    later_event = create_published_event(
      slug: "renderer-mamma-mia-later",
      title: "Mamma Mia",
      artist_name: "Mamma Mia",
      start_at: 2.weeks.from_now,
      genre: genres(:musical),
      event_series: series
    )
    sooner_event = create_published_event(
      slug: "renderer-mamma-mia-sooner",
      title: "Mamma Mia",
      artist_name: "Mamma Mia",
      start_at: 2.days.from_now,
      genre: genres(:musical),
      event_series: series
    )
    issue = NewsletterIssue.create!(
      title: "Wochenmix",
      subject: "Dein Wochenmix",
      layout_variant: "genre_weekly_mix",
      created_by: users(:one)
    )
    issue.newsletter_issue_items.create!(item: later_event, position: 1, section_key: genres(:musical).slug)
    issue.newsletter_issue_items.create!(item: sooner_event, position: 2, section_key: genres(:musical).slug)

    rendered = Newsletter::Renderer.call(issue)

    assert_includes rendered.html, I18n.l(sooner_event.start_at, format: "%d.%m.%Y %H:%M Uhr")
    assert_not_includes rendered.html, I18n.l(later_event.start_at, format: "%d.%m.%Y %H:%M Uhr")
  end

  private

  def newsletter_issue_with_items
    issue = NewsletterIssue.create!(title: "KW 1", subject: "Deine Woche", created_by: users(:one))
    issue.newsletter_issue_items.create!(item: events(:published_one), position: 1)
    issue.newsletter_issue_items.create!(item: blog_post, position: 2)
    issue
  end

  def blog_post
    @blog_post ||= BlogPost.create!(
      title: "Newsletter News",
      teaser: "Ein kurzer Teaser.",
      body: "<div>Inhalt.</div>",
      author: users(:one),
      status: "published",
      published_at: 1.hour.ago,
      published_by: users(:one)
    )
  end

  def create_published_event(slug:, title:, artist_name:, start_at:, genre:, event_series: nil)
    Event.create!(
      slug:,
      source_fingerprint: "renderer::#{slug}",
      title:,
      artist_name:,
      normalized_artist_name: artist_name.parameterize,
      start_at:,
      venue_record: venues(:lka_longhorn),
      city: "Stuttgart",
      event_info: "Infos",
      status: "published",
      published_at: 1.day.ago,
      published_by: users(:one),
      completeness_score: 100,
      completeness_flags: [],
      primary_source: "test",
      auto_published: false,
      event_series:,
      event_series_assignment: event_series.present? ? "manual" : "auto"
    ).tap { |event| event.genres << genre }
  end

  def with_env(values)
    original_values = values.each_key.to_h { |key| [ key, ENV[key] ] }

    values.each do |key, value|
      value.nil? ? ENV.delete(key) : ENV[key] = value
    end

    yield
  ensure
    original_values.each do |key, value|
      value.nil? ? ENV.delete(key) : ENV[key] = value
    end
  end
end
