module DirectUploadLimit
  extend ActiveSupport::Concern

  MAX_MIB = 25

  included do
    before_action :check_upload_size, only: :create
  end

  private
    def check_upload_size
      size = params.expect(blob: [ :byte_size ])[:byte_size].to_s
      unless size.match?(/\A[0-9]+\z/)
        return render json: { error: "Ungültige Dateigröße." }, status: :bad_request
      end

      if size.to_i > MAX_MIB.megabytes
        render json: { error: "Die Datei ist zu groß. Maximal #{MAX_MIB} MiB pro Datei." }, status: 413
      end
    end
end
