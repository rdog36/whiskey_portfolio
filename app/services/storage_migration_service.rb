# app/services/storage_migration_service.rb
class StorageMigrationService
    def self.migrate_to_backblaze
      Photo.find_each do |photo|
        next unless photo.original.attached?
        
        # Download from Cloudinary
        original_blob = photo.original.blob
        
        # Create watermarked version locally
        watermark_service = WatermarkService.new(photo)
        watermark_service.create_local_watermarked_version
        
        # Upload to Backblaze
        photo.original.service_name = :backblaze
        photo.display.service_name = :backblaze
        photo.thumbnail.service_name = :backblaze
        
        photo.save!
      end
    end
  end
  
  # config/initializers/storage_strategy.rb
  Rails.application.config.after_initialize do
    # Easy switch between storage providers
    if ENV['USE_BACKBLAZE'].present?
      Rails.application.config.active_storage.service = :backblaze
    else
      Rails.application.config.active_storage.service = :cloudinary
    end
  end