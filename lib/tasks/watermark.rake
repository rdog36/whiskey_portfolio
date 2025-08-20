# lib/tasks/watermark.rake
namespace :watermark do
    desc "Create watermark from signature"
    task create: :environment do
      # Using MiniMagick to create watermark
      MiniMagick::Tool::Convert.new do |convert|
        convert << Rails.root.join("app/assets/images/signature-logo.png")
        convert.merge! ["-fill", "white"]
        convert.merge! ["-colorize", "100%"]
        convert.merge! ["-background", "none"]
        convert.merge! ["-alpha", "set"]
        convert.merge! ["-channel", "A"]
        convert.merge! ["-evaluate", "multiply", "0.3"] # 30% opacity
        convert << Rails.root.join("app/assets/images/watermark.png")
      end
      
      puts "Watermark created at app/assets/images/watermark.png"
    end
  end