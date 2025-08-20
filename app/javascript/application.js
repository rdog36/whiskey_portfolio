// app/javascript/application.js
import "@hotwired/turbo-rails"
import "controllers"

// Disable Turbo cache for protected images
document.addEventListener("turbo:before-cache", () => {
  document.querySelectorAll('img[data-controller="image-protection"]').forEach(img => {
    img.src = "" // Clear src to prevent caching
  })
})

// Progressive image loading
document.addEventListener("turbo:load", () => {
  const images = document.querySelectorAll('img[data-src]')
  const imageOptions = {
    threshold: 0.01,
    rootMargin: '0px 0px 50px 0px'
  }
  
  const imageObserver = new IntersectionObserver((entries, observer) => {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        const img = entry.target
        img.src = img.dataset.src
        img.classList.remove('blur-sm')
        observer.unobserve(img)
      }
    })
  }, imageOptions)
  
  images.forEach(img => imageObserver.observe(img))
})