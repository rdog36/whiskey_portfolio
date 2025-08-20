# app/models/photo.rb
class Photo < ApplicationRecord
    extend FriendlyId
    friendly_id :title, use: :slugged
    
    # Three versions of each photo
    has_one_attached :original    # Full resolution, never shown publicly
    has_one_attached :display      # Watermarked display version
    has_one_attached :thumbnail    # Small thumbnail for grids
    has_one_attached :purchase     # Clean version for purchases only
    
    belongs_to :album, optional: true
    has_many :photo_subjects, dependent: :destroy
    has_many :subjects, through: :photo_subjects
    has_many :print_options, dependent: :destroy
    
    scope :featured, -> { where(featured: true) }
    scope :for_sale, -> { where(sales_enabled: true) }
    scope :by_timeline, -> { order(taken_at: :desc) }
    
    after_commit :process_images, on: [:create, :update]
    
    # Watermarked display URL
    def watermarked_url(size: :large)
      return unless display.attached?
      
      if Rails.application.config.active_storage.service == :cloudinary
        # Use Cloudinary's on-the-fly watermarking
        transformations = case size
        when :thumbnail
          [
            { width: 400, height: 400, crop: "fill", quality: "auto" },
            { overlay: "watermark_signature", opacity: 20, gravity: "south_east", width: 80 }
          ]
        when :medium
          [
            { width: 800, quality: "auto" },
            { overlay: "watermark_signature", opacity: 25, gravity: "center", width: 150, flags: "tiled" }
          ]
        when :large
          [
            { width: 1920, quality: "auto" },
            { overlay: "watermark_signature", opacity: 30, gravity: "center", width: 200, flags: "tiled" }
          ]
        end
        
        Cloudinary::Utils.cloudinary_url(display.key, transformation: transformations)
      else
        # Fallback for other storage services
        rails_storage_proxy_url(display)
      end
    end
    
    private
    
    def process_images
      ProcessImageJob.perform_later(self) if original.attached?
    end
  end