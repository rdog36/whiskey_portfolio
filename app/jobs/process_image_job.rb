# app/jobs/process_image_job.rb
class ProcessImageJob < ApplicationJob
    queue_as :default
    
    def perform(photo)
      return unless photo.original.attached?
      
      # Extract EXIF data first
      extract_and_store_exif(photo)
      
      if using_cloudinary?
        process_with_cloudinary(photo)
      else
        process_locally(photo)
      end
    end
    
    private
    
    def using_cloudinary?
      Rails.application.config.active_storage.service == :cloudinary
    end
    
    def process_with_cloudinary(photo)
      # Upload original to Cloudinary (private)
      photo.original.analyze
      
      # Create display version with watermark transformations
      # Cloudinary will apply watermark on-the-fly when URL is accessed
      photo.display.attach(photo.original.blob)
      
      # Create thumbnail
      photo.thumbnail.attach(photo.original.blob)
      
      # Upload watermark image to Cloudinary if not already there
      upload_watermark_to_cloudinary
    end
    
    def upload_watermark_to_cloudinary
      # This uploads your watermark once to Cloudinary
      watermark_path = Rails.root.join("app/assets/images/watermark.png")
      
      Cloudinary::Uploader.upload(
        watermark_path,
        public_id: "watermark_signature",
        type: "authenticated",
        invalidate: true
      )
    rescue Cloudinary::Api::AlreadyExists
      # Watermark already uploaded
    end
    
    def process_locally(photo)
      # For future Backblaze migration
      service = WatermarkService.new(photo)
      service.create_local_watermarked_version
    end
    
    def extract_and_store_exif(photo)
      return unless photo.original.attached?
      
      photo.original.open do |file|
        # EXIFR handles both JPEG and RAW formats
        exif_data = case file.path.downcase
                    when /\.jpe?g$/
                      EXIFR::JPEG.new(file.path)
                    when /\.tiff?$/
                      EXIFR::TIFF.new(file.path)
                    else
                      EXIFR::JPEG.new(file.path) rescue nil
                    end
        
        return unless exif_data
        
        photo.update(
          camera_info: [exif_data.make, exif_data.model].compact.join(' '),
          exposure_data: build_exposure_string(exif_data),
          taken_at: exif_data.date_time_original,
          exif_data: {
            aperture: exif_data.f_number,
            shutter_speed: exif_data.exposure_time,
            iso: exif_data.iso_speed_ratings,
            focal_length: exif_data.focal_length,
            lens: exif_data.try(:lens_model),
            gps: extract_gps_coordinates(exif_data)
          }.compact
        )
      end
    rescue => e
      Rails.logger.error "EXIF extraction failed: #{e.message}"
    end
    
    def build_exposure_string(exif_data)
      parts = []
      parts << "#{exif_data.exposure_time}s" if exif_data.exposure_time
      parts << "f/#{exif_data.f_number}" if exif_data.f_number
      parts << "ISO #{exif_data.iso_speed_ratings}" if exif_data.iso_speed_ratings
      parts.join(', ')
    end
    
    def extract_gps_coordinates(exif_data)
      return nil unless exif_data.gps_latitude && exif_data.gps_longitude
      [exif_data.gps_latitude, exif_data.gps_longitude]
    end
  end