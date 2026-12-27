// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

import "trix"
import "@rails/actiontext"
import "trix_locale"

// A frame request that got a whole page instead, such as the sign in after the session ended: show the page.
document.addEventListener("turbo:frame-missing", (event) => {
    event.preventDefault()
    event.detail.visit(event.detail.response)
})
