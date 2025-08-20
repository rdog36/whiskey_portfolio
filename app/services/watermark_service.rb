# app/services/watermark_service.rb
class WatermarkService
    WATERMARK_STRATEGIES = {
      tile: :apply_tiled_watermark,
      corner: :apply_corner_watermark,
      center: :apply_center_watermark,
      diagonal: :apply_diagonal_watermark
    }.freeze
  
    def initialize(photo)
      @photo = photo
    end
  
    # Cloudinary watermarking (most efficient)
    def cloudinary_watermarked_url(strategy: :tile)
      return unless @photo.display.attached?
      
      base_transformations = []
      
      case strategy
      when :tile
        # Tiled watermark - extremely hard to remove
        base_transformations = [
          { 
            overlay: "watermark_signature",
            opacity: 25,
            gravity: "center",
            effect: "brightness:20",
            width: 150,
            flags: "tiled" # This tiles across entire image
          }
        ]
      when :diagonal
        # Diagonal watermarks at multiple positions
        positions = ["north_west", "center", "south_east"]
        base_transformations = positions.map do |pos|
          {
            overlay: "watermark_signature",
            opacity: 30,
            gravity: pos,
            angle: 45,
            width: 200
          }
        end
      when :smart
        # Smart placement based on image content (Cloudinary AI)
        base_transformations = [
          {
            overlay: "watermark_signature",
            opacity: 40,
            gravity: "auto", # AI-based placement
            width: 250
          }
        ]
      end
      
      Cloudinary::Utils.cloudinary_url(
        @photo.display.key,
        transformation: base_transformations,
        secure: true
      )
    end
    
    # Local watermarking for Backblaze migration
    def create_local_watermarked_version
      return unless @photo.original.attached?
      
      original_path = ActiveStorage::Blob.service.path_for(@photo.original.key)
      
      image = MiniMagick::Image.open(original_path)
      watermark = MiniMagick::Image.open(Rails.root.join("app/assets/images/watermark.png"))
      
      # Resize watermark proportionally
      watermark.resize "#{image.width / 6}x"
      
      # Create tiled watermark
      result = image.composite(watermark) do |c|
        c.compose "Over"
        c.geometry "+0+0"
        c.tile # This creates a tiled pattern
        c.dissolve "25%" # 25% opacity
      end
      
      # Save watermarked version
      watermarked_io = StringIO.new(result.to_blob)
      @photo.watermarked.attach(
        io: watermarked_io,
        filename: "watermarked_#{@photo.original.filename}",
        content_type: @photo.original.content_type
      )
    end
  end