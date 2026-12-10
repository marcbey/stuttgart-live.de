require "test_helper"

class Backend::NewsletterIssuesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @editor = users(:one)
    @admin = users(:two)
  end

  test "requires authentication" do
    get backend_newsletters_url

    assert_redirected_to new_session_url
  end

  test "index shows the three weekly mix variants without issue counter" do
    sign_in_as(@editor)
    create_issue

    get backend_newsletters_url

    assert_response :success
    assert_not_includes response.body, "status-chip status-chip-active"
    assert_includes response.body, ">Wochenmix</span>"
    assert_includes response.body, "(10 Events im Mix)"
    assert_includes response.body, ">Genre small</span>"
    assert_includes response.body, "(3 Events pro Genre)"
    assert_includes response.body, ">Genre large</span>"
    assert_includes response.body, "(6 Events pro Genre)"
    assert_includes response.body, "newsletter-issue-list-delete"
    assert_includes response.body, 'data-turbo-method="delete"'
    assert_operator response.body.index(">Wochenmix</span>"), :<, response.body.index(">Genre small</span>")
    assert_operator response.body.index(">Genre small</span>"), :<, response.body.index(">Genre large</span>")
  end

  test "editor can delete newsletter issue from the list" do
    sign_in_as(@editor)
    issue = create_issue

    assert_difference("NewsletterIssue.count", -1) do
      delete backend_newsletter_url(issue)
    end

    assert_redirected_to backend_newsletters_url
  end

  test "editor can create newsletter issue" do
    sign_in_as(@editor)

    assert_difference("NewsletterIssue.count", 1) do
      post backend_newsletters_url, params: {
        newsletter_issue: {
          title: "KW 33",
          subject: "Deine Konzertwoche",
          jump_menu_title: "Wähle dein Genre",
          intro: "Hallo Stuttgart",
          team_tip_profile_key: "sarah-sandner",
          team_tip_text: "Sarah empfiehlt diese Woche kleine Shows.",
          team_tip_event_id: events(:published_one).id
        }
      }
    end

    issue = NewsletterIssue.order(:created_at).last
    assert_redirected_to backend_newsletter_url(issue)
    assert_equal @editor, issue.created_by
    assert_equal "Wähle dein Genre", issue.jump_menu_title
    assert_equal "Sarah", issue.team_tip_name
    assert_includes issue.team_tip_text, "Sarah empfiehlt"
    assert_equal events(:published_one), issue.team_tip_event
  end

  test "editor can change the prefilled personal tip heading" do
    sign_in_as(@editor)
    issue = create_issue(team_tip_name: "Sarah", team_tip_text: "Mein Tipp.")

    get backend_newsletter_url(issue)
    assert_select "input[name='newsletter_issue[team_tip_title]'][value='Empfehlung']"

    patch backend_newsletter_url(issue), params: {
      newsletter_issue: { team_tip_title: "  Unser Konzerttipp  " }
    }
    assert_redirected_to backend_newsletter_url(issue)
    get backend_newsletter_url(issue)
    assert_select "input[name='newsletter_issue[team_tip_title]'][value='Unser Konzerttipp']"

    rendered = Newsletter::Renderer.call(issue.reload)
    assert_includes rendered.html, "Unser Konzerttipp"
    assert_includes rendered.text, "Unser Konzerttipp"
    assert_not_includes rendered.html, "Sarahs Wochentipp"

    patch backend_newsletter_url(issue), params: {
      newsletter_issue: { team_tip_title: "   " }
    }
    assert_redirected_to backend_newsletter_url(issue)
    assert_nil issue.reload.team_tip_title
    assert_equal "Empfehlung", issue.display_team_tip_title
  end

  test "editor can hide and restore the personal tip without losing its contents" do
    sign_in_as(@editor)
    issue = create_issue(team_tip_name: "Kathi", team_tip_text: "Mein Tipp.", team_tip_event: events(:published_one))

    get backend_newsletter_url(issue)
    assert_select "input[type='checkbox'][name='newsletter_issue[team_tip_enabled]'][checked]"

    patch backend_newsletter_url(issue), params: { newsletter_issue: { team_tip_enabled: "0" } }
    assert_redirected_to backend_newsletter_url(issue)
    assert_not issue.reload.team_tip?
    assert_equal "Mein Tipp.", issue.team_tip_text
    assert_equal "Kathi", issue.team_tip_name
    assert_equal events(:published_one), issue.team_tip_event
    get backend_newsletter_url(issue)
    assert_select "input[type='checkbox'][name='newsletter_issue[team_tip_enabled]'][checked]", count: 0

    patch backend_newsletter_url(issue), params: { newsletter_issue: { team_tip_enabled: "1" } }
    assert_redirected_to backend_newsletter_url(issue)
    assert issue.reload.team_tip?
  end

  test "new newsletter form enables the personal tip by default" do
    sign_in_as(@editor)

    get new_backend_newsletter_url

    assert_select "input[type='checkbox'][name='newsletter_issue[team_tip_enabled]'][checked]"
  end

  test "personal tip form only offers current team profiles and hides manual profile fields" do
    sign_in_as(@editor)
    issue = create_issue(team_tip_profile_key: "sarah-sandner", team_tip_text: "Mein Tipp.")

    get backend_newsletter_url(issue)

    assert_select "select[name='newsletter_issue[team_tip_profile_key]']" do
      assert_select "option[value='paul-woog']", count: 0
      assert_select "option[value='johanna-backmund']", count: 0
      assert_select "option[value='katharina-schopper'][data-tip-title='Empfehlung']", text: "Kathi"
    end
    %w[team_tip_name team_tip_role team_tip_image_url].each do |field|
      assert_select "input[name='newsletter_issue[#{field}]']", count: 0
    end
  end

  test "changing the personal tip profile replaces the previous author and default heading" do
    sign_in_as(@editor)
    issue = create_issue(
      team_tip_profile_key: "sarah-sandner", team_tip_title: "Sarahs Wochentipp",
      team_tip_text: "Mein Tipp.", team_tip_image_url: "https://example.com/sarah.jpg"
    )

    patch backend_newsletter_url(issue), params: {
      newsletter_issue: { team_tip_profile_key: "katharina-schopper", team_tip_title: "Sarahs Wochentipp" }
    }

    assert_redirected_to backend_newsletter_url(issue)
    issue.reload
    assert_equal "Kathi", issue.team_tip_name
    assert_equal "Grafik/Layout", issue.team_tip_role
    assert_equal "Empfehlung", issue.display_team_tip_title
    assert_nil issue.team_tip_image_url
    rendered = Newsletter::Renderer.call(issue)
    assert_includes rendered.text, "Empfehlung"
    assert_includes rendered.html, "newsletter/team/kathi"

    patch backend_newsletter_url(issue), params: { newsletter_issue: { team_tip_profile_key: "" } }

    assert_redirected_to backend_newsletter_url(issue)
    assert_not issue.reload.team_tip?
  end

  test "editor can select a linked event for the personal tip" do
    sign_in_as(@editor)
    issue = create_issue
    event = events(:published_one)

    patch backend_newsletter_url(issue), params: {
      newsletter_issue: {
        title: issue.title,
        subject: issue.subject,
        team_tip_name: "Sarah",
        team_tip_text: "Mein Tipp für diese Woche.",
        team_tip_event_id: event.id
      }
    }

    assert_redirected_to backend_newsletter_url(issue)
    assert_equal event, issue.reload.team_tip_event
    assert_empty issue.newsletter_issue_items
  end

  test "editor can add event and see preview" do
    sign_in_as(@editor)
    issue = create_issue

    assert_difference("NewsletterIssueItem.count", 1) do
      post backend_newsletter_items_url(issue), params: {
        item_type: "Event",
        item_id: events(:published_one).id
      }
    end

    get backend_newsletter_url(issue)

    assert_response :success
    assert_includes response.body, "Published Event"
    assert_includes response.body, "Newsletter-Vorschau"
  end

  test "editor can add event to selected weekly mix genre" do
    sign_in_as(@editor)
    issue = create_issue(layout_variant: "genre_weekly_mix")
    event = events(:published_one)
    event.genres << genres(:pop)
    event.update!(start_at: 1.week.from_now)

    assert_difference("NewsletterIssueItem.count", 1) do
      post backend_newsletter_items_url(issue), params: {
        item_type: "Event",
        item_id: event.id,
        section_key: genres(:jazz).slug
      }
    end

    item = issue.newsletter_issue_items.order(:created_at).last
    assert_redirected_to backend_newsletter_url(issue)
    assert_equal genres(:jazz).slug, item.section_key
  end

  test "weekly mix event requires explicit genre selection" do
    sign_in_as(@editor)
    issue = create_issue(layout_variant: "genre_weekly_mix")
    event = events(:published_one)
    event.genres << genres(:pop)

    assert_no_difference("NewsletterIssueItem.count") do
      post backend_newsletter_items_url(issue), params: {
        item_type: "Event",
        item_id: event.id,
        section_key: ""
      }
    end

    assert_redirected_to backend_newsletter_url(issue)
    follow_redirect!
    assert_includes response.body, "Bitte ein Genre auswählen"
  end

  test "shows selected items as compact expandable rows" do
    sign_in_as(@editor)
    issue = create_issue
    issue.newsletter_issue_items.create!(item: events(:published_one), position: 1)

    get backend_newsletter_url(issue)

    assert_response :success
    assert_includes response.body, "newsletter-issue-toolbar"
    assert_includes response.body, "newsletter_form_newsletter_issue_#{issue.id}"
    assert_includes response.body, "form=\"newsletter_form_newsletter_issue_#{issue.id}\""
    assert_includes response.body, "Speichern"
    assert_select "a[href='#newsletter-preview']", text: "Vorschau"
    assert_select "#newsletter-preview a[href='#newsletter-editor']", text: "Bearbeiten"
    assert_equal 3, response.body.scan("Hast du vorher gespeichert und den Mailjet-Draft aktualisiert?").length
    assert_includes response.body, "newsletter-item-summary"
    assert_includes response.body, "newsletter-item-editor-body"
    assert_includes response.body, "newsletter-item-summary-remove"
    assert_includes response.body, "Löschen"
    assert_not_includes response.body, "newsletter-danger-zone"
    assert_includes response.body, "Published Artist"
  end

  test "weekly mix editor shows genre placeholder without automatic option" do
    sign_in_as(@editor)
    issue = create_issue(layout_variant: "genre_weekly_mix")
    issue.newsletter_issue_items.create!(item: events(:published_one), position: 1, section_key: genres(:pop).slug)

    get backend_newsletter_url(issue)

    assert_response :success
    assert_includes response.body, "Genre auswählen"
    assert_not_includes response.body, "Automatisch aus Event-Genre"
  end

  test "groups weekly mix selected items by genre in editor" do
    sign_in_as(@editor)
    issue = create_issue(layout_variant: "genre_weekly_mix")
    news = BlogPost.create!(
      title: "Neue Meldung",
      teaser: "Kurz notiert.",
      body: "<p>Text</p>",
      author: @editor,
      status: "published",
      published_at: 1.hour.ago,
      published_by: @editor
    )
    issue.newsletter_issue_items.create!(item: news, position: 1)
    issue.newsletter_issue_items.create!(item: events(:published_one), position: 1, section_key: genres(:rock).slug)

    get backend_newsletter_url(issue)

    assert_response :success
    assert_operator response.body.index("News"), :<, response.body.index("Rock")
    assert_includes response.body, "Rock"
    assert_includes response.body, "newsletter-items-group-title"
    assert_includes response.body, "Genre im Wochenmix"
  end

  test "sorts selected items by newest event date first" do
    sign_in_as(@editor)
    issue = create_issue
    late_item = issue.newsletter_issue_items.create!(item: events(:published_one), position: 1)
    early_item = issue.newsletter_issue_items.create!(item: events(:published_past_one), position: 2)

    post sort_by_date_backend_newsletter_url(issue)

    assert_redirected_to backend_newsletter_url(issue)
    assert_equal 1, late_item.reload.position
    assert_equal 2, early_item.reload.position
  end

  test "event selections show current highlights chronologically with dates and refresh as days pass" do
    AppSetting.create!(key: AppSetting::SKS_PROMOTER_IDS_KEY, value: [ "10135" ])
    AppSetting.reset_cache!
    sign_in_as(@editor)
    issue = create_issue
    travel_to Time.zone.local(2026, 11, 3, 12) do
      today_event = events(:published_one)
      later_event = events(:published_past_one)
      today_event.update!(start_at: Time.current.beginning_of_day, highlighted: true)
      later_event.update!(start_at: 2.days.from_now, highlighted: false, promoter_id: Event.sks_promoter_ids.first)
      regular_event = events(:needs_review_one)
      regular_event.update!(status: "published", published_at: 1.day.ago, start_at: 1.day.from_now,
        highlighted: false, promoter_id: "99999", promoter_name: nil)
      old_event = events(:needs_review_two)
      old_event.update!(status: "published", published_at: 2.days.ago, start_at: 1.day.ago, highlighted: true)

      get backend_newsletter_url(issue)

      assert_response :success
      [ "select[name='newsletter_issue[team_tip_event_id]']", "select[name='item_id']" ].each do |selector|
        assert_select "#{selector} option[value]:not([value=''])" do |options|
          assert_equal [ today_event.id, later_event.id ], options.map { |option| option["value"].to_i }
          assert_equal "03.11.2026 - #{today_event.artist_name} - #{today_event.title}", options.first.text
          assert_equal "05.11.2026 - #{later_event.artist_name} - #{later_event.title}", options.last.text
        end
      end
    end

    travel_to Time.zone.local(2026, 11, 4, 12) do
      get backend_newsletter_url(issue)
      assert_select "select[name='item_id'] option[value='#{events(:published_one).id}']", count: 0
      assert_select "select[name='item_id'] option[value='#{events(:published_past_one).id}']", count: 1
    end
  ensure
    AppSetting.reset_cache!
  end

  test "preserves an existing past team tip link without offering it for new items" do
    sign_in_as(@editor)
    event = events(:published_past_one)
    event.update!(start_at: 1.day.ago, highlighted: true)
    issue = create_issue(team_tip_event: event)

    get backend_newsletter_url(issue)

    assert_response :success
    assert_select "select[name='newsletter_issue[team_tip_event_id]'] option[selected][value='#{event.id}']",
      text: "#{event.start_at.strftime('%d.%m.%Y')} - #{event.artist_name} - #{event.title}"
    assert_select "select[name='item_id'] option[value='#{event.id}']", count: 0
  end

  test "editor can populate themed newsletter with matching events" do
    sign_in_as(@editor)
    issue = create_issue(newsletter_interest: newsletter_interests(:pop))
    event = events(:published_one)
    event.genres << genres(:pop)
    event.update!(start_at: 2.weeks.from_now, highlighted: true)

    assert_difference("NewsletterIssueItem.count", 1) do
      post populate_from_interest_backend_newsletter_url(issue)
    end

    assert_redirected_to backend_newsletter_url(issue)
    assert_equal event.id, issue.newsletter_issue_items.order(:position).last.item_id
  end

  test "editor can create weekly genre mix draft" do
    sign_in_as(@editor)
    event = events(:published_one)
    event.genres << genres(:pop)
    event.update!(start_at: 1.week.from_now, highlighted: true)

    assert_difference("NewsletterIssue.count", 1) do
      post create_weekly_genre_mix_backend_newsletters_url
    end

    issue = NewsletterIssue.order(:created_at).last
    assert_redirected_to backend_newsletter_url(issue)
    assert_predicate issue, :genre_weekly_mix?
    assert_equal @editor, issue.created_by
    assert_equal event.id, issue.newsletter_issue_items.first.item_id
  end

  test "editor can create compact weekly genre mix draft" do
    sign_in_as(@editor)

    4.times do |index|
      event = Event.create!(
        slug: "compact-weekly-mix-#{index}",
        source_fingerprint: "test::compact-weekly-mix-#{index}",
        title: "Compact Wochenmix #{index}",
        artist_name: "Compact Artist #{index}",
        normalized_artist_name: "compact-artist-#{index}",
        start_at: (index + 1).days.from_now,
        venue_record: venues(:lka_longhorn),
        city: "Stuttgart",
        event_info: "Infos",
        status: "published",
        published_at: 1.day.ago,
        published_by: @editor,
        completeness_score: 100,
        completeness_flags: [],
        primary_source: "test",
        auto_published: false
      )
      event.genres << genres(:rock)
    end

    assert_difference("NewsletterIssue.count", 1) do
      post create_weekly_genre_mix_backend_newsletters_url, params: { items_per_genre: 3 }
    end

    issue = NewsletterIssue.order(:created_at).last
    rock_items = issue.newsletter_issue_items.select do |item|
      item.item.genres.include?(genres(:rock))
    end

    assert_redirected_to backend_newsletter_url(issue)
    assert_equal 3, rock_items.size
  end

  test "editor can create mixed weekly mix draft" do
    sign_in_as(@editor)
    event = events(:published_one)
    event.genres << genres(:pop)
    event.update!(start_at: 1.week.from_now, highlighted: true)

    assert_difference("NewsletterIssue.count", 1) do
      post create_weekly_genre_mix_backend_newsletters_url, params: { variant: "mixed" }
    end

    issue = NewsletterIssue.order(:created_at).last

    assert_redirected_to backend_newsletter_url(issue)
    assert_predicate issue, :mixed_weekly_mix?
    assert_equal @editor, issue.created_by
    assert_operator issue.newsletter_issue_items.size, :<=, 10
  end

  test "sync mailjet reports success" do
    sign_in_as(@admin)
    issue = create_issue
    issue.newsletter_issue_items.create!(item: events(:published_one), position: 1)

    with_mailjet_sync_result(true) do
      post sync_mailjet_backend_newsletter_url(issue)
    end

    assert_redirected_to backend_newsletter_url(issue)
    follow_redirect!
    assert_includes response.body, "Mailjet-Draft wurde aktualisiert"
  end

  test "send test reports fixed test address" do
    sign_in_as(@admin)
    issue = create_issue(mailjet_campaign_draft_id: 12345)

    with_mailjet_test_result(true) do
      post send_test_backend_newsletter_url(issue)
    end

    assert_redirected_to backend_newsletter_url(issue)
    follow_redirect!
    assert_includes response.body, "katharinaschopper@russ-live.de"
    assert_includes response.body, "mail@inorange.org"
    assert_includes response.body, "chantalerler@russ-live.de"
  end

  test "send test list reports success" do
    sign_in_as(@admin)
    issue = create_issue(mailjet_campaign_draft_id: 12345)

    with_mailjet_test_list_result(true) do
      post send_test_list_backend_newsletter_url(issue)
    end

    assert_redirected_to backend_newsletter_url(issue)
    follow_redirect!
    assert_includes response.body, "Mailjet-Testliste"
  end

  test "final send remains blocked by default" do
    sign_in_as(@admin)
    issue = create_issue(mailjet_campaign_draft_id: 12345)

    post send_now_backend_newsletter_url(issue)

    assert_redirected_to backend_newsletter_url(issue)
    assert_equal "failed", issue.reload.status
    assert_includes issue.mailjet_error_message, "disabled"
  end

  private

  def create_issue(attributes = {})
    NewsletterIssue.create!(
      {
        title: "KW 33",
        subject: "Deine Konzertwoche",
        created_by: @editor
      }.merge(attributes)
    )
  end

  def with_mailjet_sync_result(result)
    original = Newsletter::SyncIssueToMailjet.method(:call)
    Newsletter::SyncIssueToMailjet.singleton_class.define_method(:call) { |_| result }
    yield
  ensure
    Newsletter::SyncIssueToMailjet.singleton_class.define_method(:call, original)
  end

  def with_mailjet_test_result(result)
    original = Newsletter::SendIssueTest.method(:call)
    Newsletter::SendIssueTest.singleton_class.define_method(:call) { |_| result }
    yield
  ensure
    Newsletter::SendIssueTest.singleton_class.define_method(:call, original)
  end

  def with_mailjet_test_list_result(result)
    original = Newsletter::SendIssueTestList.method(:call)
    Newsletter::SendIssueTestList.singleton_class.define_method(:call) { |_, user:| result }
    yield
  ensure
    Newsletter::SendIssueTestList.singleton_class.define_method(:call, original)
  end
end
