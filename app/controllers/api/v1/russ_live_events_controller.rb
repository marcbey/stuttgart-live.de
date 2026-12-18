module Api
  module V1
    class RussLiveEventsController < ActionController::API
      before_action :disable_caching
      rate_limit to: 60, within: 1.minute, with: :rate_limited

      rescue_from StandardError, with: :internal_error
      rescue_from ActiveRecord::ConnectionNotEstablished, ActiveRecord::StatementInvalid,
        ActiveRecord::ConnectionTimeoutError, with: :temporarily_unavailable
      rescue_from Public::EventDateRange::Invalid, with: :invalid_date_range

      def index
        date_range = Public::EventDateRange.new(from: params[:from], to: params[:to])
        render json: Public::RussLiveEventsQuery.new(date_range: date_range).call
      end

      private

      def disable_caching
        response.headers["Cache-Control"] = "no-store"
      end

      def invalid_date_range(error)
        render_error(:bad_request, "invalid_date_range", error.message)
      end

      def rate_limited
        response.headers["Retry-After"] = "60"
        render_error(:too_many_requests, "rate_limit_exceeded", "Zu viele Anfragen. Bitte nach 60 Sekunden erneut versuchen.")
      end

      def temporarily_unavailable(error)
        Rails.error.report(error)
        response.headers["Retry-After"] = "60"
        render_error(:service_unavailable, "temporarily_unavailable", "Die Veranstaltungsdaten sind vorübergehend nicht verfügbar.")
      end

      def internal_error(error)
        Rails.error.report(error)
        render_error(:internal_server_error, "internal_error", "Die Veranstaltungsdaten konnten nicht abgerufen werden.")
      end

      def render_error(status, code, message)
        render json: { error: { code: code, message: message } }, status: status
      end
    end
  end
end
