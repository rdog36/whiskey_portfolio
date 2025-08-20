# app/controllers/purchases_controller.rb
class PurchasesController < ApplicationController
    before_action :set_photo
    
    def show
      @print_options = @photo.print_options
    end
    
    def create
      @print_option = @photo.print_options.find(params[:print_option_id])
      
      # Create Stripe session for payment
      session = Stripe::Checkout::Session.create(
        payment_method_types: ['card'],
        line_items: [{
          price_data: {
            currency: 'usd',
            product_data: {
              name: "#{@photo.title} - #{@print_option.size}",
              description: "High-quality print without watermark",
              images: [@photo.watermarked_url(size: :medium)], # Show watermarked in checkout
            },
            unit_amount: (@print_option.price * 100).to_i,
          },
          quantity: 1,
        }],
        mode: 'payment',
        success_url: purchase_success_url(@photo),
        cancel_url: photo_url(@photo),
        metadata: {
          photo_id: @photo.id,
          print_option_id: @print_option.id
        }
      )
      
      redirect_to session.url, allow_other_host: true
    end
    
    def success
      # After successful payment, customer gets access to unwatermarked version
      # This could be handled via email with download link
      PurchaseMailer.send_download_link(params[:session_id]).deliver_later
    end
    
    private
    
    def set_photo
      @photo = Photo.friendly.find(params[:photo_id] || params[:id])
    end
  end