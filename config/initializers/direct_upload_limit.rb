Rails.application.config.to_prepare do
  ActiveStorage::DirectUploadsController.include(DirectUploadLimit)
end
