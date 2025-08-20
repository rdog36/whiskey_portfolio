# app/javascript/controllers/gallery_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["photo", "filter", "modal", "modalImage", "loader"]
  static values = { 
    currentFilter: String,
    layout: String 
  }
  
  connect() {
    this.layoutValue = "grid"
    this.lazyLoadImages()
    this.preventRightClick()
  }
  
  // Prevent right-click on images (basic protection)
  preventRightClick() {
    this.photoTargets.forEach(photo => {
      photo.addEventListener('contextmenu', (e) => {
        e.preventDefault()
        this.showWatermarkNotice()
        return false
      })
    })
  }
  
  // Show notice when someone tries to save image
  showWatermarkNotice() {
    const notice = document.createElement('div')
    notice.className = 'fixed bottom-4 right-4 bg-red-600 text-white px-6 py-3 rounded-lg shadow-lg z-50'
    notice.textContent = 'Images are watermarked. Prints available for purchase.'
    document.body.appendChild(notice)
    setTimeout(() => notice.remove(), 3000)
  }
  
  // Filter photos without page reload
  filter(event) {
    const filter = event.currentTarget.dataset.filter
    this.currentFilterValue = filter
    
    // Use Turbo Frames for filtering
    const url = new URL(window.location)
    url.searchParams.set('filter', filter)
    
    Turbo.visit(url, { frame: "gallery-frame" })
  }
  
  // Lazy load images for performance
  lazyLoadImages() {
    const imageObserver = new IntersectionObserver((entries, observer) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          const img = entry.target
          img.src = img.dataset.src
          img.classList.remove('blur-sm')
          observer.unobserve(img)
        }
      })
    })
    
    this.photoTargets.forEach(img => imageObserver.observe(img))
  }
  
  // Open photo in modal
  openModal(event) {
    event.preventDefault()
    const photoUrl = event.currentTarget.dataset.fullsize
    const title = event.currentTarget.dataset.title
    
    this.modalImageTarget.src = photoUrl
    this.modalTarget.classList.remove('hidden')
    document.body.style.overflow = 'hidden'
  }
  
  closeModal() {
    this.modalTarget.classList.add('hidden')
    document.body.style.overflow = 'auto'
  }
  
  // Switch between grid and list layout
  toggleLayout() {
    this.layoutValue = this.layoutValue === "grid" ? "list" : "grid"
    this.element.dataset.layout = this.layoutValue
  }
}

// app/javascript/controllers/image_protection_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    // Disable drag
    this.element.draggable = false
    
    // Disable selection
    this.element.style.userSelect = 'none'
    this.element.style.webkitUserSelect = 'none'
    
    // Add CSS overlay to prevent saving
    this.element.style.pointerEvents = 'none'
    this.element.parentElement.style.position = 'relative'
    
    // Create invisible overlay
    const overlay = document.createElement('div')
    overlay.style.position = 'absolute'
    overlay.style.top = 0
    overlay.style.left = 0
    overlay.style.width = '100%'
    overlay.style.height = '100%'
    overlay.style.zIndex = 1
    overlay.style.background = 'transparent'
    this.element.parentElement.appendChild(overlay)
  }
}