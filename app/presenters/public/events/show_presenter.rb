module Public
  module Events
    class ShowPresenter
      Link = Data.define(:label, :url)
      Slide = Data.define(:source, :alt_text, :caption)
      HeroGallerySlide = Data.define(:desktop_source, :mobile_source, :alt_text, :caption, :credit, :lightbox_source)
      FactItem = Data.define(:label, :value)
      GenreTag = Data.define(:label, :url)
      PresenterItem = Data.define(:name, :external_url, :logo_source)
      VenueInfo = Data.define(:name, :address, :external_url, :logo_source, :map_url)

      IMPORT_HERO_CREDIT_LABELS = {
        "easyticket" => "Easy Ticket Service",
        "eventim" => "Eventim",
        "reservix" => "Reservix"
      }.freeze
      TICKET_PROVIDER_DOMAINS = {
        "easyticket.de" => "Easy Ticket",
        "eventim.de" => "Eventim",
        "reservix.de" => "Reservix"
      }.freeze
      WEEKDAY_LABELS = [ "Sonntag", "Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag" ].freeze

      attr_reader :event

      def initialize(event, primary_offer:, browse_state:, view_context:)
        @event = event
        @primary_offer = primary_offer
        @browse_state = browse_state
        @view_context = view_context
      end

      def page_title
        "#{meta_title} | STUTTGART LIVE"
      end

      def meta_title
        [ schema_name, event_date_label, venue_location.presence || "Stuttgart" ].compact.join(" | ")
      end

      def meta_description
        summary = plain_text_description(primary_description).presence || plain_text_description(venue_description).presence
        return summary.truncate(160) if summary.present?

        [ schema_name, meta_schedule_label, venue_location.presence ].compact.join(" · ").truncate(160)
      end

      def og_image_url
        image = event.image_for(slot: :social_card, breakpoint: :desktop)
        return view_context.optimized_event_image_url(image) if image.is_a?(EventImage)

        image&.image_url
      end

      def canonical_url
        view_context.event_url(event.slug)
      end

      def back_path
        return view_context.search_path(**@browse_state.route_params) if @browse_state.search_query_present?

        view_context.root_path
      end

      def primary_source_label
        source = event.primary_source.to_s.strip.presence || primary_offer&.source.to_s.strip.presence
        return if source.blank?

        view_context.event_source_label(source)
      end

      def header_classes
        classes = [ "event-detail-header" ]
        classes << "event-detail-header-with-image" if has_hero_gallery?
        classes.join(" ")
      end

      def hero_image?
        hero_desktop_image_source.present?
      end

      def has_hero_gallery?
        hero_gallery_slides.any?
      end

      def hero_desktop_image_source
        @hero_desktop_image_source ||= view_context.event_image_source(hero_desktop_image)
      end

      def hero_mobile_image_source
        @hero_mobile_image_source ||= view_context.event_image_source(hero_mobile_image)
      end

      def hero_alt_text
        @hero_alt_text ||= display_headline.to_s.strip.presence || schema_name
      end

      def display_headline
        event.artist_name.to_s.strip.presence || event.title.to_s.strip.presence || llm_enrichment&.event_description.to_s.strip.presence
      end

      def display_title
        event.title.to_s.strip.presence
      end

      def show_distinct_title?
        display_title.present? && !same_meaning?(display_headline, display_title)
      end

      def title_line
        display_title if show_distinct_title?
      end

      def hero_image_credit
        return editorial_hero_credit if editorial_hero_credit.present?
        source_label = import_hero_credit_label
        return if source_label.blank?

        "Bildquelle: #{source_label} / Veranstalter"
      end

      def hero_gallery_slides
        @hero_gallery_slides ||= begin
          slides = []

          if slider_items.empty? && hero_image?
            slides << HeroGallerySlide.new(
              desktop_source: hero_desktop_image_source,
              mobile_source: hero_mobile_image_source,
              alt_text: hero_alt_text,
              caption: nil,
              credit: hero_image_credit,
              lightbox_source: hero_desktop_image_source
            )
          end

          slides.concat(
            slider_items.map do |item|
              HeroGallerySlide.new(
                desktop_source: item.source,
                mobile_source: nil,
                alt_text: item.alt_text,
                caption: nil,
                credit: formatted_credit(item.caption),
                lightbox_source: item.source
              )
            end
          )

          slides
        end
      end

      def hero_gallery_rotates?
        hero_gallery_slides.size > 1
      end

      def hero_stage_aspect_ratio
        width, height = hero_stage_dimensions
        return unless width && height

        "#{width} / #{height}"
      end

      def hero_stage_max_width
        width, height = hero_stage_dimensions
        return unless width && height

        "#{(32.0 * width / height).round(4)}rem"
      end

      private

      def hero_stage_dimensions
        return unless hero_desktop_image.is_a?(EventImage)

        blob = hero_desktop_image.file.blob if hero_desktop_image.file.attached?
        metadata = blob&.metadata || {}
        width = metadata[:width] || metadata["width"]
        height = metadata[:height] || metadata["height"]
        return if width.to_i <= 0 || height.to_i <= 0

        [ width.to_i, height.to_i ]
      end

      public

      def fact_items
        @fact_items ||= [
          build_fact_item("Datum", meta_schedule_label),
          build_fact_item("Beginn", formatted_start_time.present? ? "#{formatted_start_time} Uhr" : nil),
          build_fact_item("Einlass", formatted_doors_time.present? ? "#{formatted_doors_time} Uhr" : nil),
          build_fact_item("Ort", venue_location)
        ].compact
      end

      def hero_meta_line
        [
          meta_schedule_label,
          venue_location
        ].compact.join(", ")
      end

      def hero_time_line
        [
          (formatted_start_time.present? ? "Beginn: #{formatted_start_time} Uhr" : nil),
          (formatted_doors_time.present? ? "Einlass #{formatted_doors_time} Uhr" : nil)
        ].compact.join(", ")
      end

      def schedule_line
        return if formatted_start_time.blank? || doors_at.blank?

        "Beginn: #{formatted_start_time} Uhr · Einlass: #{formatted_doors_time} Uhr"
      end

      def show_ticket_panel?
        show_ticket_link? || show_unavailable_note? || show_ticket_special_note?
      end

      def show_ticket_cta?
        show_ticket_panel?
      end

      def show_ticket_link?
        !event.past? && !event.public_canceled? && !event.public_sold_out? && raw_ticket_url.present?
      end

      def show_sold_out_note?
        !event.past? && event.public_sold_out?
      end

      def show_canceled_note?
        !event.past? && event.public_canceled?
      end

      def show_expired_note?
        event.public_expired?
      end

      def show_unavailable_note?
        show_canceled_note? || show_expired_note? || show_sold_out_note?
      end

      def ticket_badge_text
        event.badge_text.presence
      end

      def ticket_url
        return unless show_ticket_link?

        raw_ticket_url
      end

      def ticket_provider_label
        return unless show_ticket_link?

        uri = URI.parse(raw_ticket_url)
        return unless uri.is_a?(URI::HTTP)

        host = uri.host.to_s.downcase
        TICKET_PROVIDER_DOMAINS.find { |domain, _label| host == domain || host.end_with?(".#{domain}") }&.last
      rescue URI::InvalidURIError
        nil
      end

      def ticket_price_text
        return unless show_ticket_link?

        view_context.public_event_ticket_price(event, primary_offer, format: :detail)
      end

      def ticket_special_note
        event.ticket_special_note.to_s.presence
      end

      def sold_out_note_text
        return unless show_unavailable_note?

        event.public_ticket_status_label
      end

      def show_ticket_special_note?
        event.public_ticket_status_offer&.sold_out? == true && ticket_special_note.present?
      end

      def ticket_special_note_text
        return unless show_ticket_special_note?

        ticket_special_note
      end

      def visibility_badges
        @visibility_badges ||= view_context.public_event_visibility_badges(event)
      end

      def genres
        @genres ||= if event.association(:genres).loaded?
          event.genres.sort_by { |genre| [ genre.name.to_s, genre.id.to_i ] }.map(&:name)
        else
          event.genres.order(:name).pluck(:name)
        end
      end

      def sub_genres
        @sub_genres ||= if event.association(:sub_genres).loaded?
          event.sub_genres.sort_by { |sub_genre| [ sub_genre.name.to_s, sub_genre.id.to_i ] }.map(&:name)
        else
          event.sub_genres.order(:name).pluck(:name)
        end
      end

      def genre_tags
        genres
      end

      def genre_tag_links
        @genre_tag_links ||= sorted_genres.map do |genre|
          GenreTag.new(label: genre.name, url: view_context.genre_lane_path(genre.slug))
        end
      end

      def sub_genre_tags
        sub_genres
      end

      def detail_genres
        (genres + sub_genres).uniq
      end

      def external_links
        @external_links ||= [
          build_link("Homepage", event.homepage_url, llm_enrichment&.homepage_link),
          build_link("Instagram", event.instagram_url, llm_enrichment&.instagram_link),
          build_link("Facebook", event.facebook_url, llm_enrichment&.facebook_link)
        ].compact.concat(youtube_links)
      end

      def social_links
        external_links
      end

      def youtube_embed_url
        embed_url_for(youtube_embed_source_url)
      end

      def primary_description
        @primary_description ||= begin
          text = event.event_info.to_s.strip.presence || llm_enrichment&.event_description.to_s.strip.presence
          normalized_copy(Importing::Easyticket::EventTime.description_for(text, from: event.start_at, to: event.opening_hours_end_at))
        end
      end

      def description_text
        primary_description
      end

      def artist_description
        nil
      end

      def venue_description
        @venue_description ||= normalized_copy(event.venue_description)
      end

      def support_text
        event.support.to_s.strip.presence
      end

      def has_media_block?
        youtube_embed_url.present?
      end

      def presenters
        @presenters ||= event.ordered_presenters.filter_map do |presenter|
          logo_source = view_context.presenter_logo_source(presenter, size: :detail)
          next if logo_source.blank?

          PresenterItem.new(
            name: presenter.name,
            external_url: presenter.external_url,
            logo_source:
          )
        end
      end

      def has_presenters?
        presenters.any?
      end

      def venue_info
        return @venue_info if defined?(@venue_info)

        venue = event.canonical_venue_record
        return @venue_info = nil if venue.blank?

        address = venue.address.to_s.strip.presence
        @venue_info = VenueInfo.new(
          name: venue.name,
          address: address,
          external_url: venue.external_url.to_s.strip.presence,
          logo_source: view_context.venue_logo_source(venue, size: :detail),
          map_url: venue_map_url_for(address)
        )
      end

      def show_venue_section?
        venue_description.present? || venue_info.present? || venue_vvs_ticket?
      end

      def venue_vvs_ticket?
        event.canonical_venue_record&.vvs_ticket?
      end

      def has_secondary_content?
        has_media_block? || venue_description.present? || support_text.present?
      end

      def slider_items
        return [] unless event.publish_slider_images_on_stuttgart_live?

        @slider_items ||= event.slider_images.to_a.filter_map do |image|
          source = view_context.event_image_source(image)
          next if source.blank?

          Slide.new(
            source: source,
            alt_text: view_context.event_image_alt(image, event),
            caption: image.sub_text.to_s
          )
        end
      end

      def schema_name
        [ display_headline, title_line ].compact.join(" – ").presence || display_headline
      end

      def schema_json_ld
        data = {
          "@context" => "https://schema.org",
          "@type" => schema_type,
          "@id" => "#{canonical_url}#event",
          name: schema_name,
          description: meta_description,
          startDate: event.public_start&.iso8601,
          endDate: event.opening_hours_end_at&.iso8601,
          url: canonical_url,
          eventAttendanceMode: "https://schema.org/OfflineEventAttendanceMode",
          eventStatus: schema_event_status,
          image: og_image_url.presence && [ og_image_url ],
          location: schema_location,
          organizer: schema_organizer,
          performer: schema_performer,
          offers: schema_offer
        }.compact

        if doors_at.present?
          data[:doorTime] = doors_at.iso8601
        end

        data.to_json
      end

      private

      attr_reader :primary_offer, :browse_state, :view_context

      def raw_ticket_url
        return unless primary_offer.present?

        primary_offer.resolved_ticket_url.to_s.presence
      end

      def schema_event_status
        return "https://schema.org/EventCancelled" if event.public_canceled?

        "https://schema.org/EventScheduled"
      end

      def venue_map_url_for(address)
        return if address.blank?

        "https://www.google.com/maps/search/?api=1&query=#{ERB::Util.url_encode(address)}"
      end

      def llm_enrichment
        @llm_enrichment ||= event.llm_enrichment
      end

      def sorted_genres
        if event.association(:genres).loaded?
          event.genres.sort_by { |genre| [ genre.name.to_s, genre.id.to_i ] }
        else
          event.genres.order(:name)
        end
      end

      def hero_desktop_image
        @hero_desktop_image ||= event.image_for(slot: :detail_hero, breakpoint: :desktop)
      end

      def hero_mobile_image
        @hero_mobile_image ||= event.image_for(slot: :grid_default, breakpoint: :mobile) || hero_desktop_image
      end

      def editorial_hero_credit
        return unless hero_desktop_image.is_a?(EventImage)

        formatted_credit(hero_desktop_image.sub_text)
      end

      def import_hero_credit_label
        return unless hero_desktop_image.respond_to?(:source)
        return if hero_desktop_image.is_a?(EventImage)

        IMPORT_HERO_CREDIT_LABELS[hero_desktop_image.source.to_s.downcase]
      end

      def formatted_credit(value)
        credit = value.to_s.strip
        return if credit.blank?

        credit.start_with?("©") ? credit : "© #{credit}"
      end

      def doors_at
        @doors_at ||= event.doors_at
      end

      def weekday_label
        return if event.start_at.blank?

        WEEKDAY_LABELS[event.start_at.wday]
      end

      def event_date_label
        return if event.start_at.blank?

        view_context.l(event.start_at.to_date, format: "%d.%m.%Y")
      end

      def formatted_start_time
        return if event.start_at.blank? || event.start_time_hidden?

        view_context.l(event.start_at, format: "%H:%M")
      end

      def formatted_doors_time
        return if doors_at.blank?

        view_context.l(doors_at, format: "%H:%M")
      end

      def venue_location
        venue = event.venue.to_s.strip.presence
        city = event.city.to_s.strip.presence
        return city if venue.blank?
        return venue if city.blank?
        return venue if venue_contains_city?(venue, city)

        [ venue, city ].join(", ")
      end

      def meta_schedule_label
        [ weekday_label, event_date_label ].compact.join(", ")
      end

      def meta_location_context
        [ event_date_label, venue_location.presence || "Stuttgart" ].compact.join(" · ")
      end

      def venue_contains_city?(venue, city)
        normalized_venue = normalize_comparison_token(venue)
        normalized_city = normalize_comparison_token(city)
        normalized_venue.include?(normalized_city)
      end

      def event_youtube_url
        event.youtube_url.to_s.strip.presence
      end

      def llm_youtube_url
        llm_enrichment&.youtube_link.to_s.strip.presence
      end

      def youtube_embed_source_url
        event_youtube_url || llm_youtube_url
      end

      def youtube_links
        [
          youtube_event_fallback_link,
          build_link("YouTube", llm_youtube_url)
        ].compact.uniq(&:url)
      end

      def youtube_event_fallback_link
        return if event_youtube_url.blank?
        return if embed_url_for(event_youtube_url).present?

        build_link("YouTube", event_youtube_url)
      end

      def embed_url_for(url)
        normalized_url = url.to_s.strip.presence
        return if normalized_url.blank?

        id = event.send(:extract_youtube_id, normalized_url)
        return if id.blank?

        "https://www.youtube-nocookie.com/embed/#{id}"
      end

      def build_link(label, *urls)
        normalized_url = urls.filter_map { |url| url.to_s.strip.presence }.first
        return if normalized_url.blank?

        Link.new(label: label, url: normalized_url)
      end

      def build_fact_item(label, value)
        normalized_value = value.to_s.strip.presence
        return if normalized_value.blank?

        FactItem.new(label: label, value: normalized_value)
      end

      def normalized_copy(text)
        normalized_text = text.to_s.strip
        return if normalized_text.blank?

        paragraphs = normalized_text.split(/\n{2,}/).map { |paragraph| paragraph.strip }.reject(&:blank?)
        unique_paragraphs = paragraphs.uniq { |paragraph| normalize_comparison_token(paragraph) }
        unique_paragraphs.join("\n\n")
      end

      def plain_text_description(text)
        fragment = Nokogiri::HTML.fragment(text.to_s)
        fragment.css("script, style").remove
        fragment.css("br, p, div, li, h1, h2, h3, h4, h5, h6, blockquote").each do |node|
          node.add_previous_sibling(" ")
          node.add_next_sibling(" ")
        end
        fragment.text.squish
      end

      def same_meaning?(left, right)
        normalize_comparison_token(left) == normalize_comparison_token(right)
      end

      def normalize_comparison_token(value)
        value.to_s.downcase.gsub(/[^[:alnum:]]+/, "")
      end

      def schema_type
        "Event"
      end

      def schema_location
        return if event.venue.blank? && event.city.blank? && event.venue_address.blank?

        {
          "@type" => "Place",
          name: event.venue.to_s.strip.presence,
          address: event.venue_address.to_s.strip.presence || event.city.to_s.strip.presence
        }.compact
      end

      def schema_organizer
        return unless event.show_public_organizer_notes?

        {
          "@type" => "Organization",
          name: "Russ Live"
        }
      end

      def schema_performer
        performer_name = event.artist_name.to_s.strip.presence
        return if performer_name.blank?

        {
          "@type" => "PerformingGroup",
          name: performer_name
        }
      end

      def schema_offer
        return if ticket_url.blank?

        offer = {
          "@type" => "Offer",
          url: ticket_url,
          availability: "https://schema.org/InStock",
          priceCurrency: "EUR"
        }

        if event.min_price.present?
          offer[:lowPrice] = event.min_price.to_s
          offer[:price] = event.min_price.to_s if event.max_price.blank? || event.min_price == event.max_price
        end

        offer[:highPrice] = event.max_price.to_s if event.max_price.present?
        offer
      end
    end
  end
end
