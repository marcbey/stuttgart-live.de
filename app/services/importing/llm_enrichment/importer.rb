require "json"

module Importing
  module LlmEnrichment
    class Importer
      RUN_STALE_AFTER = 4.hours
      RUN_HEARTBEAT_STALE_AFTER = 10.minutes
      EVENT_INFO_MAX_LENGTH = 1000
      PROMPT_VERSION = "v9"
      SEARCH_LINK_FIELDS = %i[youtube_link instagram_link homepage_link facebook_link].freeze
      VALIDATED_LINK_FIELDS = %i[venue_external_url].freeze
      META_GENRE_TERMS = [
        "show",
        "shows",
        "concert",
        "concerts",
        "event",
        "events",
        "live event",
        "live-event",
        "veranstaltung",
        "veranstaltungen",
        "konzert",
        "konzerte",
        "live"
      ].freeze
      NORMALIZED_META_GENRE_TERMS = META_GENRE_TERMS.map do |term|
        term.to_s.strip.downcase.gsub(/[-\s]+/, " ")
      end.freeze

      Item = Data.define(:event_id, :artist_name, :event_name, :venue, :event_info, :search_results) do
        def as_json(*)
          {
            event_id: event_id,
            artist_name: artist_name,
            event_name: event_name,
            venue: venue,
            event_info: event_info,
            search_results: search_results
          }
        end
      end

      Result = Data.define(
        :selected_count,
        :skipped_count,
        :enriched_count,
        :api_calls_count,
        :api_calls_completed_count,
        :merge_run_id,
        :model,
        :web_search_provider,
        :links_checked_count,
        :links_rejected_count,
        :links_unverifiable_count,
        :web_search_request_count,
        :web_search_candidate_count,
        :links_found_via_web_search_count,
        :links_null_after_link_lookup_count,
        :canceled
      )

      LinkSelectionResult = Data.define(:attributes, :payload, :links_found_count, :links_null_count)

      def initialize(
        run:,
        client: nil,
        logger: Importing::Logging.logger,
        link_validator: nil,
        link_finder: nil
      )
        AppSetting.reset_cache!
        @run = run
        @client = client || OpenAi::ResponsesClient.new(
          model: AppSetting.llm_enrichment_model,
          temperature: AppSetting.llm_enrichment_temperature,
          on_retry: ->(_event) { touch_run_heartbeat! }
        )
        @logger = logger
        @link_validator = link_validator || LinkValidator.new
        @api_call_recorder = ApiCallRecorder.new(run: run)
        @link_finder = link_finder || LinkFinder.new(api_call_recorder: api_call_recorder)
      end

      def call
        reset_link_validation_counts!
        reset_link_lookup_counts!
        selection_started_at = resolved_selection_started_at(Time.current)
        persist_selection_started_at!(selection_started_at)
        selected_events = selected_events_scope(selection_started_at)
        selected_count = selected_events.count
        skipped_count = skip_existing_enrichments? ? already_enriched_count(selected_events) : 0
        pending_events = pending_events_scope(selected_events).order(:start_at, :id).to_a
        api_calls_count = pending_events.size
        api_calls_completed_count = 0
        enriched_count = 0

        logger.info(
          "[LlmEnrichmentImporter] run_id=#{run.id} started selected=#{selected_count} " \
          "skipped=#{skipped_count} api_calls=#{api_calls_count}"
        )

        update_run_progress!(
          selected_count: selected_count,
          skipped_count: skipped_count,
          enriched_count: enriched_count,
          api_calls_count: api_calls_count,
          api_calls_completed_count: api_calls_completed_count,
          "merge_run_id" => nil,
          "model" => client_model,
          "selection_started_at" => selection_started_at.iso8601,
          "web_search_provider" => web_search_provider,
          "links_checked_count" => links_checked_count,
          "links_rejected_count" => links_rejected_count,
          "links_unverifiable_count" => links_unverifiable_count,
          "web_search_request_count" => web_search_request_count,
          "web_search_candidate_count" => web_search_candidate_count,
          "links_found_via_web_search_count" => links_found_via_web_search_count,
          "links_null_after_link_lookup_count" => links_null_after_link_lookup_count
        )

        pending_events.each_with_index do |event, index|
          current_event_index = index + 1
          check_stop_requested!(message: "before event", current_event_index:)
          touch_run_heartbeat!(current_event_metadata(event, current_event_index))

          logger.info(
            "[LlmEnrichmentImporter] run_id=#{run.id} processing event=#{current_event_index}/#{api_calls_count} " \
            "event_id=#{event.id}"
          )

          search_context_result = resolve_links_for(event)
          prompt_input = request_input(item_for(event, search_context_result.payload))
          response = create_openai_response!(event: event, prompt_input: prompt_input)
          api_calls_completed_count += 1

          check_stop_requested!(message: "after response", current_event_index:)
          payload = extract_payload!(response)
          check_stop_requested!(message: "before persist", current_event_index:)

          enriched_count += persist_event!(
            payload: payload,
            prompt_input: prompt_input,
            run: run,
            event: event,
            search_context_result: search_context_result,
            stop_requested: -> { stop_requested? }
          )

          update_run_progress!(
            selected_count: selected_count,
            skipped_count: skipped_count,
            enriched_count: enriched_count,
            api_calls_count: api_calls_count,
            api_calls_completed_count: api_calls_completed_count,
            **current_event_metadata(event, current_event_index),
            **last_completed_event_metadata(event, current_event_index),
            "links_checked_count" => links_checked_count,
            "links_rejected_count" => links_rejected_count,
            "links_unverifiable_count" => links_unverifiable_count,
            "web_search_request_count" => web_search_request_count,
            "web_search_candidate_count" => web_search_candidate_count,
            "links_found_via_web_search_count" => links_found_via_web_search_count,
            "links_null_after_link_lookup_count" => links_null_after_link_lookup_count
          )
        end

        Result.new(
          selected_count: selected_count,
          skipped_count: skipped_count,
          enriched_count: enriched_count,
          api_calls_count: api_calls_count,
          api_calls_completed_count: api_calls_completed_count,
          merge_run_id: nil,
          model: client_model,
          web_search_provider: web_search_provider,
          links_checked_count: links_checked_count,
          links_rejected_count: links_rejected_count,
          links_unverifiable_count: links_unverifiable_count,
          web_search_request_count: web_search_request_count,
          web_search_candidate_count: web_search_candidate_count,
          links_found_via_web_search_count: links_found_via_web_search_count,
          links_null_after_link_lookup_count: links_null_after_link_lookup_count,
          canceled: false
        )
      rescue Importing::StopRequested
        logger.info("[LlmEnrichmentImporter] run_id=#{run.id} stopped cooperatively")
        canceled_result(
          selected_count: selected_count,
          skipped_count: skipped_count,
          enriched_count: enriched_count,
          api_calls_count: api_calls_count,
          api_calls_completed_count: api_calls_completed_count
        )
      rescue StandardError => e
        logger.error("[LlmEnrichmentImporter] run_id=#{run.id} failed: #{e.class}: #{e.message}")
        raise
      end

      private

      Error = Class.new(StandardError)

      attr_reader :api_call_recorder, :client, :link_finder, :link_validator, :logger, :run

      def selected_events_scope(selection_started_at)
        return Event.where(id: target_event_ids) if target_event_ids.present?

        apply_resume_cursor(Event.where("start_at >= ?", selection_started_at))
      end

      def already_enriched_count(scope)
        scope.joins(:llm_enrichment).distinct.count
      end

      def pending_events_scope(scope)
        return scope unless skip_existing_enrichments?

        scope.where.missing(:llm_enrichment)
      end

      def item_for(event, search_results)
        Item.new(
          event_id: event.id,
          artist_name: event.artist_name.to_s,
          event_name: event.title.to_s,
          venue: event.venue.to_s,
          event_info: truncated_event_info(event),
          search_results: search_results
        )
      end

      def request_input(item)
        AppSetting.llm_enrichment_prompt_template.gsub("{{input_json}}", JSON.pretty_generate(item.as_json))
      end

      def truncated_event_info(event)
        event.event_info.to_s[0, EVENT_INFO_MAX_LENGTH]
      end

      def output_format
        OutputSchema.format
      end

      def create_openai_response!(event:, prompt_input:)
        started_at = Time.current
        response = client.create!(
          input: prompt_input,
          text_format: output_format
        )
        finished_at = Time.current
        record_openai_api_call!(
          event:,
          prompt_input:,
          started_at:,
          finished_at:,
          status: "succeeded",
          response_payload: openai_response_payload(response)
        )
        response
      rescue StandardError => e
        finished_at = Time.current
        record_openai_api_call!(
          event:,
          prompt_input:,
          started_at:,
          finished_at:,
          status: "failed",
          error_class: e.class.to_s,
          error_message: e.message,
          response_payload: openai_error_payload(e)
        )
        raise
      end

      def record_openai_api_call!(
        event:,
        prompt_input:,
        started_at:,
        finished_at:,
        status:,
        response_payload: {},
        error_class: nil,
        error_message: nil
      )
        api_call_recorder.record(
          provider: "openai",
          operation: "responses.create",
          status: status,
          cached: false,
          event_id: event.id,
          started_at: started_at,
          finished_at: finished_at,
          duration_ms: ((finished_at - started_at) * 1000).round,
          request_payload: {
            model: client_model,
            temperature: client.respond_to?(:temperature) ? client.temperature : nil,
            input: prompt_input,
            text_format: output_format
          }.compact,
          response_payload: response_payload,
          error_class: error_class,
          error_message: error_message
        )
      end

      def openai_response_payload(response)
        payload = safe_response_hash(response)
        status = response_value(response, :status).to_s.presence || "completed"

        {
          status: status,
          response: payload
        }
      end

      def openai_error_payload(error)
        return error.details_payload if error.respond_to?(:details_payload)

        {}
      end

      def safe_response_hash(response)
        if response.respond_to?(:deep_to_h)
          response.deep_to_h
        elsif response.respond_to?(:to_h)
          response.to_h
        elsif response.is_a?(Hash)
          response
        else
          { "inspect" => response.inspect }
        end
      end

      def extract_payload!(response)
        raise_response_failure!(response)

        parsed_payload = extract_parsed_payload(response)
        return extract_item_payload(parsed_payload) if parsed_payload.present?

        output_text = extract_output_text(response)
        raise Error, "OpenAI-Antwort enthält keinen JSON-Text." if output_text.blank?

        payload = JSON.parse(output_text)
        extract_item_payload(payload)
      rescue JSON::ParserError => e
        logger.error("[LlmEnrichmentImporter] run_id=#{run.id} invalid json response=#{safe_response_dump(response)}")
        raise Error, "OpenAI-Antwort enthält ungültiges JSON: #{e.message}"
      end

      def raise_response_failure!(response)
        status = response_value(response, :status).to_s
        raise Error, "OpenAI-Antwort wurde nicht abgeschlossen: #{status}" if %w[failed incomplete canceled cancelled].include?(status)

        refusal = extract_refusal(response)
        raise Error, "OpenAI-Antwort wurde verweigert: #{refusal}" if refusal.present?
      end

      def extract_refusal(response)
        return response_value(response, :refusal).to_s.presence if response_value(response, :refusal).present?

        response_output_items(response).each do |item|
          response_content_items(item).each do |content|
            next unless response_value(content, :type).to_s == "refusal"

            return response_value(content, :refusal).to_s.presence ||
              response_value(content, :text).to_s.presence ||
              response_value(content, :content).to_s.presence ||
              "ohne Begründung"
          end
        end

        nil
      end

      def extract_item_payload(payload)
        raise Error, "OpenAI-Antwort ist kein JSON-Objekt." unless payload.is_a?(Hash)

        payload
      end

      def extract_parsed_payload(response)
        return extract_parsed_payload_from_object(response) if response.respond_to?(:output)

        extract_parsed_payload_from_hash(response)
      end

      def extract_parsed_payload_from_object(response)
        response_output_items(response).each do |item|
          response_content_items(item).each do |content|
            next unless response_value(content, :type).to_s == "output_text"

            parsed = content.respond_to?(:parsed) ? content.parsed : nil
            next if parsed.blank?

            return parsed.respond_to?(:to_h) ? parsed.to_h : parsed
          end
        end

        nil
      end

      def extract_parsed_payload_from_hash(response)
        response_output_items(response).each do |item|
          response_content_items(item).each do |content|
            next unless response_value(content, :type).to_s == "output_text"

            parsed = response_value(content, :parsed)
            return parsed if parsed.present?
          end
        end

        nil
      end

      def extract_output_text(response)
        return response.output_text.to_s if response.respond_to?(:output_text)

        response_value(response, :output_text).to_s.presence || extract_output_text_from_content(response)
      end

      def extract_output_text_from_content(response)
        response_output_items(response).each do |item|
          response_content_items(item).each do |content|
            next unless response_value(content, :type).to_s == "output_text"

            return response_value(content, :text).to_s
          end
        end

        ""
      end

      def response_output_items(response)
        Array(response_value(response, :output))
      end

      def response_content_items(item)
        Array(response_value(item, :content))
      end

      def response_value(object, key)
        return object.public_send(key) if object.respond_to?(key)
        return object[key.to_s] if object.is_a?(Hash) && object.key?(key.to_s)
        return object[key.to_sym] if object.is_a?(Hash) && object.key?(key.to_sym)

        nil
      end

      def safe_response_dump(response)
        return response.deep_to_h.inspect if response.respond_to?(:deep_to_h)
        return response.to_h.inspect if response.respond_to?(:to_h)

        response.inspect
      end

      def persist_event!(payload:, prompt_input:, run:, event:, search_context_result:, stop_requested: nil)
        Importing::CooperativeStop.check!(stop_requested)
        attributes = normalize_payload_item(payload)
        event_id = attributes.fetch(:event_id)
        raise Error, "OpenAI-Antwort enthält event_id=#{event_id}, die nicht zum aktuellen Event passt." unless event_id == event.id

        filtered_attributes, genre_filter_payload = filter_meta_sub_genres(attributes)
        validated_genres = validate_static_genres!(filtered_attributes[:genres])
        sub_genres = validate_sub_genres!(filtered_attributes[:sub_genres])
        selected_link_result = resolve_selected_links(attributes: filtered_attributes, search_context_result:)
        validated_attributes, validation_payload = validate_payload_attributes(selected_link_result.attributes)
        raw_result = payload.is_a?(Hash) ? payload.deep_stringify_keys : {}
        raw_response = {
          "llm_prompt" => prompt_input,
          "llm_raw_result" => raw_result
        }
        raw_response.merge!(raw_result)
        raw_response["genre_filter"] = genre_filter_payload if genre_filter_payload.present?
        raw_response["search_context"] = search_context_result.payload if search_context_result.payload.present?
        raw_response["link_selection"] = selected_link_result.payload if selected_link_result.payload.present?
        raw_response["link_validation"] = validation_payload if validation_payload.present?

        increment_final_link_counts!(selected_link_result)

        ActiveRecord::Base.transaction do
          enrichment = EventLlmEnrichment.find_or_initialize_by(event_id: event_id)
          enrichment.source_run = run
          enrichment.venue = validated_attributes[:venue]
          enrichment.event_description = validated_attributes[:event_description]
          enrichment.venue_description = validated_attributes[:venue_description]
          enrichment.venue_external_url = validated_attributes[:venue_external_url]
          enrichment.venue_address = validated_attributes[:venue_address]
          enrichment.youtube_link = validated_attributes[:youtube_link]
          enrichment.instagram_link = validated_attributes[:instagram_link]
          enrichment.homepage_link = validated_attributes[:homepage_link]
          enrichment.facebook_link = validated_attributes[:facebook_link]
          enrichment.model = client_model
          enrichment.prompt_version = PROMPT_VERSION
          enrichment.raw_response = raw_response
          enrichment.save!

          event.genres = genre_records_for(validated_genres)
          event.sub_genres = sub_genre_records_for(sub_genres)
          Venues::LlmFallbackAssignment.call(event: event, enrichment: enrichment)
        end

        1
      end

      def normalize_payload_item(item)
        raise Error, "OpenAI-Antwort enthält keinen gültigen Eintrag." unless item.is_a?(Hash)

        {
          event_id: Integer(item["event_id"] || item[:event_id], exception: false),
          genres: Array(item["genres"] || item[:genres]),
          sub_genres: Array(item["sub_genres"] || item[:sub_genres]),
          venue: item["venue"] || item[:venue],
          event_description: item["event_description"] || item[:event_description],
          venue_description: item["venue_description"] || item[:venue_description],
          venue_external_url: item["venue_external_url"] || item[:venue_external_url],
          venue_address: item["venue_address"] || item[:venue_address],
          youtube_link: item["youtube_link"] || item[:youtube_link],
          instagram_link: item["instagram_link"] || item[:instagram_link],
          homepage_link: item["homepage_link"] || item[:homepage_link],
          facebook_link: item["facebook_link"] || item[:facebook_link]
        }.tap do |attributes|
          raise Error, "OpenAI-Antwort enthält keine gültige event_id." if attributes[:event_id].blank?
        end
      end

      def resolve_selected_links(attributes:, search_context_result:)
        resolved_attributes = attributes.deep_dup
        fields_payload = {}
        links_found_count = 0

        SEARCH_LINK_FIELDS.each do |field_name|
          requested_url = attributes[field_name].to_s.strip.presence
          field_context = search_context_result.payload.dig("fields", field_name.to_s) || default_search_context_field
          candidates = Array(field_context["candidates"])
          selected_candidate = find_selected_candidate(field_name:, requested_url:, candidates:)
          selected_url = selected_candidate&.fetch("link", nil)

          resolved_attributes[field_name] = selected_url
          links_found_count += 1 if selected_url.present?

          fields_payload[field_name.to_s] = {
            "query_name" => field_context["query_name"],
            "query" => field_context["query"],
            "provider" => field_context["provider"],
            "search_id" => field_context["search_id"],
            "requested_url" => requested_url,
            "selected_url" => selected_url,
            "rejection_reason" => requested_url.present? && selected_url.blank? ? "not_in_supplied_candidates" : nil,
            "candidates" => candidates
          }.compact
        end

        LinkSelectionResult.new(
          attributes: resolved_attributes,
          payload: { "fields" => fields_payload },
          links_found_count: links_found_count,
          links_null_count: SEARCH_LINK_FIELDS.size - links_found_count
        )
      end

      def find_selected_candidate(field_name:, requested_url:, candidates:)
        return if requested_url.blank?

        normalized_requested_url = LinkFinder.normalize_candidate_url(requested_url, field_name:)
        return if normalized_requested_url.blank?

        candidates.find do |candidate|
          LinkFinder.normalize_candidate_url(candidate["link"], field_name:) == normalized_requested_url
        end
      end

      def validate_payload_attributes(attributes)
        validated_attributes = attributes.deep_dup
        validation_payload = {}

        VALIDATED_LINK_FIELDS.each do |field_name|
          url = attributes[field_name].to_s.strip
          next if url.blank?

          result = link_validator.call(url:, field_name:)
          validation_payload[field_name.to_s] = result.as_json
          increment_link_validation_counts!(result)
          validated_attributes[field_name] = result.sanitized_url
        rescue StandardError => e
          increment_link_validation_counts!(
            LinkValidator::Result.new(
              accepted: true,
              sanitized_url: url,
              status: "kept_unverifiable",
              final_url: nil,
              http_status: nil,
              error_class: e.class.to_s,
              matched_phrase: nil,
              checked_at: Time.current
            )
          )
          validation_payload[field_name.to_s] = {
            status: "kept_unverifiable",
            error_class: e.class.to_s,
            checked_at: Time.current.iso8601
          }
          validated_attributes[field_name] = url
        end

        [ validated_attributes, validation_payload ]
      end

      def resolve_links_for(event)
        result = link_finder.call(event:, no_cache: no_cache?)
        increment_search_context_counts!(result)
        result
      rescue StandardError => e
        raise if e.is_a?(WebSearchResponse::FatalError)

        LinkFinder::Result.new(
          payload: {
            "web_search_provider" => web_search_provider,
            "queries" => [],
            "fields" => SEARCH_LINK_FIELDS.index_with do
              default_search_context_field.merge("error_class" => e.class.to_s, "error_message" => e.message)
            end.deep_stringify_keys
          },
          web_search_request_count: 0,
          web_search_candidate_count: 0
        )
      end

      def default_search_context_field
        {
          "query_name" => nil,
          "query" => nil,
          "provider" => web_search_provider,
          "search_id" => nil,
          "candidates" => []
        }
      end

      def filter_meta_sub_genres(attributes)
        filtered_attributes = attributes.deep_dup
        filtered_sub_genres = []
        rejected_terms = []

        Array(attributes[:sub_genres]).each do |entry|
          sub_genre = entry.to_s.strip
          next if sub_genre.blank?

          if meta_genre?(sub_genre)
            rejected_terms << sub_genre
          else
            filtered_sub_genres << sub_genre
          end
        end

        filtered_attributes[:sub_genres] = filtered_sub_genres.uniq

        [
          filtered_attributes,
          rejected_terms.any? ? { "rejected_terms" => rejected_terms.uniq } : nil
        ]
      end

      def touch_run_heartbeat!(extra_metadata = {})
        return unless run_running?

        metadata = current_run_metadata.merge(extra_metadata.deep_stringify_keys)
        run.update_columns(metadata: metadata, updated_at: Time.current)
        Backend::ImportRunsBroadcaster.broadcast!
      end

      def update_run_progress!(selected_count:, skipped_count:, enriched_count:, api_calls_count:, api_calls_completed_count:, **extra_metadata)
        return unless run_running?

        run.update!(
          fetched_count: selected_count,
          filtered_count: skipped_count,
          imported_count: enriched_count,
          upserted_count: api_calls_completed_count,
          metadata: current_run_metadata.merge(
            {
              "events_selected_count" => selected_count,
              "events_skipped_count" => skipped_count,
              "events_enriched_count" => enriched_count,
              "api_calls_count" => api_calls_count,
              "api_calls_completed_count" => api_calls_completed_count
            }
          ).merge(extra_metadata.deep_stringify_keys)
        )
        Backend::ImportRunsBroadcaster.broadcast!
      end

      def stop_requested?
        ActiveModel::Type::Boolean.new.cast(current_run_metadata["stop_requested"])
      end

      def check_stop_requested!(message:, **details)
        Importing::CooperativeStop.check!(-> { stop_requested? }, message:, **details)
      end

      def run_running?
        run.reload.status == "running"
      end

      def canceled_result(selected_count:, skipped_count:, enriched_count:, api_calls_count:, api_calls_completed_count:)
        Result.new(
          selected_count: selected_count,
          skipped_count: skipped_count,
          enriched_count: enriched_count,
          api_calls_count: api_calls_count,
          api_calls_completed_count: api_calls_completed_count,
          merge_run_id: nil,
          model: client_model,
          web_search_provider: web_search_provider,
          links_checked_count: links_checked_count,
          links_rejected_count: links_rejected_count,
          links_unverifiable_count: links_unverifiable_count,
          web_search_request_count: web_search_request_count,
          web_search_candidate_count: web_search_candidate_count,
          links_found_via_web_search_count: links_found_via_web_search_count,
          links_null_after_link_lookup_count: links_null_after_link_lookup_count,
          canceled: true
        )
      end

      def increment_link_validation_counts!(result)
        @links_checked_count += 1
        @links_rejected_count += 1 if result.rejected?
        @links_unverifiable_count += 1 if result.unverifiable?
      end

      def reset_link_validation_counts!
        @links_checked_count = 0
        @links_rejected_count = 0
        @links_unverifiable_count = 0
      end

      def increment_search_context_counts!(result)
        @web_search_request_count += result.web_search_request_count
        @web_search_candidate_count += result.web_search_candidate_count
      end

      def increment_final_link_counts!(selection_result)
        @links_found_via_web_search_count += selection_result.links_found_count
        @links_null_after_link_lookup_count += selection_result.links_null_count
      end

      def reset_link_lookup_counts!
        @web_search_request_count = 0
        @web_search_candidate_count = 0
        @links_found_via_web_search_count = 0
        @links_null_after_link_lookup_count = 0
      end

      def links_checked_count
        @links_checked_count || 0
      end

      def links_rejected_count
        @links_rejected_count || 0
      end

      def links_unverifiable_count
        @links_unverifiable_count || 0
      end

      def web_search_provider
        AppSetting.llm_enrichment_web_search_provider
      end

      def web_search_request_count
        @web_search_request_count || 0
      end

      def web_search_candidate_count
        @web_search_candidate_count || 0
      end

      def links_found_via_web_search_count
        @links_found_via_web_search_count || 0
      end

      def links_null_after_link_lookup_count
        @links_null_after_link_lookup_count || 0
      end

      def normalized_metadata(metadata)
        metadata.is_a?(Hash) ? metadata.deep_stringify_keys : {}
      end

      def current_run_metadata
        normalized_metadata(run.reload.metadata)
      end

      def resolved_selection_started_at(default_time)
        parsed_metadata_time("selection_started_at") || default_time
      end

      def persist_selection_started_at!(selection_started_at)
        return unless run_running?
        return if current_run_metadata["selection_started_at"].present?

        run.update!(
          metadata: current_run_metadata.merge("selection_started_at" => selection_started_at.iso8601)
        )
      end

      def apply_resume_cursor(scope)
        cursor = resume_cursor
        return scope if cursor.blank?

        start_at = cursor.fetch(:start_at)
        event_id = cursor.fetch(:event_id)
        operator = cursor.fetch(:inclusive) ? ">=" : ">"

        scope.where("start_at > :start_at OR (start_at = :start_at AND id #{operator} :event_id)", start_at:, event_id:)
      end

      def resume_cursor
        start_at = parsed_metadata_time("resume_from_start_at")
        event_id = Integer(current_run_metadata["resume_from_event_id"], exception: false)
        return if start_at.blank? || event_id.blank?

        {
          start_at: start_at,
          event_id: event_id,
          inclusive: ActiveModel::Type::Boolean.new.cast(current_run_metadata.fetch("resume_from_inclusive", true))
        }
      end

      def parsed_metadata_time(key)
        raw_value = current_run_metadata[key].to_s.strip
        return if raw_value.blank?

        Time.zone.parse(raw_value)
      rescue ArgumentError
        nil
      end

      def current_event_metadata(event, index)
        {
          "current_event_id" => event.id,
          "current_event_start_at" => event.start_at&.iso8601,
          "current_event_index" => index
        }
      end

      def last_completed_event_metadata(event, index)
        {
          "last_completed_event_id" => event.id,
          "last_completed_event_start_at" => event.start_at&.iso8601,
          "last_completed_event_index" => index
        }
      end

      def client_model
        client.model
      end

      def meta_genre?(genre)
        NORMALIZED_META_GENRE_TERMS.include?(normalize_meta_genre_term(genre))
      end

      def self.normalize_meta_genre_term(value)
        value.to_s.strip.downcase.gsub(/[-\s]+/, " ")
      end

      def normalize_meta_genre_term(value)
        self.class.normalize_meta_genre_term(value)
      end

      def validate_static_genres!(values)
        genres = Array(values).filter_map { |entry| entry.to_s.strip.presence }.uniq
        raise Error, "OpenAI-Antwort muss 1 bis 3 statische Genres enthalten." unless (1..3).cover?(genres.size)

        invalid_genres = genres.reject { |genre| Genre.static_name?(genre) }
        if invalid_genres.any?
          raise Error, "OpenAI-Antwort enthält unbekannte statische Genres: #{invalid_genres.join(', ')}"
        end

        genres
      end

      def validate_sub_genres!(values)
        sub_genres = Array(values).filter_map { |entry| entry.to_s.strip.presence }.uniq
        raise Error, "OpenAI-Antwort muss 1 bis 4 Sub-Genres enthalten." unless (1..4).cover?(sub_genres.size)

        sub_genres
      end

      def genre_records_for(names)
        records_by_name = Genre.where(name: names).index_by(&:name)
        return records_by_name.values_at(*names) if names.all? { |name| records_by_name.key?(name) }

        Genre.ensure_static_records!
        records_by_name = Genre.where(name: names).index_by(&:name)
        missing_names = names.reject { |name| records_by_name.key?(name) }
        raise Error, "Statische Genres fehlen in der Datenbank: #{missing_names.join(', ')}" if missing_names.any?

        records_by_name.values_at(*names)
      end

      def sub_genre_records_for(names)
        names.map do |name|
          SubGenre.find_or_create_by!(slug: name.parameterize) do |sub_genre|
            sub_genre.name = name
          end
        end
      end

      def refresh_existing?
        ActiveModel::Type::Boolean.new.cast(current_run_metadata["refresh_existing"])
      end

      def no_cache?
        ActiveModel::Type::Boolean.new.cast(current_run_metadata["no_cache"])
      end

      def skip_existing_enrichments?
        !refresh_existing? && target_event_ids.blank?
      end

      def target_event_ids
        @target_event_ids ||= begin
          ids = Array(current_run_metadata["target_event_ids"]).filter_map do |value|
            Integer(value, exception: false)
          end
          ids << target_event_id if target_event_id.present?
          ids.uniq
        end
      end

      def target_event_id
        Integer(current_run_metadata["target_event_id"], exception: false)
      end
    end
  end
end
