# Сметы приватные, поэтому лежат вне public: по прямой ссылке их не открыть
class EstimateUploader < CarrierWave::Uploader::Base
  storage :file

  def root
    Rails.root.join("storage").to_s
  end

  def store_dir
    "estimates/#{model.id}"
  end

  def cache_dir
    "estimates/tmp"
  end

  def extension_allowlist
    %w[pdf jpg jpeg png xlsx]
  end

  def size_range
    1..(10.megabytes)
  end
end
