# Core functionality
gem 'cloudinary'
gem 'activestorage-cloudinary-service'
gem 'friendly_id', '~> 5.5'
gem 'kaminari' # pagination
gem 'view_component'
gem 'image_processing', '~> 1.2'

# Database
gem 'pg'

# Watermarking
gem 'mini_magick' # for local watermark processing
gem 'ruby-vips' # faster image processing alternative

# Admin/CMS
# gem 'avo', '~> 3.0'  # Temporarily commented out due to Rails 8.0 compatibility

# Payment/Print Integration
gem 'stripe'

# Development tools
group :development do
  gem 'annotate'
  gem 'better_errors'
  gem 'binding_of_caller'
  gem 'dotenv-rails'
end

# SEO & Performance
gem 'meta-tags'
gem 'sitemap_generator'
gem 'redis' # for ActionCable/Turbo Streams
gem 'sidekiq'

# Image metadata (only use exifr, not exif - simpler and no C dependencies)
gem 'exifr'

# Boot performance
gem 'bootsnap', require: false