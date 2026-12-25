import { Controller } from '@hotwired/stimulus'

// Connects to data-controller="ui--dropdown"
export default class extends Controller {
    static targets = ['menu', 'button']

    toggle() {
        this.setOpen(!this.isOpen)
    }

    close(event) {
        if (!this.isOpen) return

        event.stopPropagation()
        this.buttonTarget.focus()
        this.setOpen(false)
    }

    // A click or the focus going elsewhere. A focusout without a destination is a click, which
    // arrives here by itself.
    closeOutside(event) {
        const destination = event.type === 'focusout' ? event.relatedTarget : event.target

        if (destination && !this.element.contains(destination)) this.setOpen(false)
    }

    setOpen(open) {
        this.menuTarget.classList.toggle('hidden', !open)
        this.buttonTarget.setAttribute('aria-expanded', open)
    }

    get isOpen() {
        return !this.menuTarget.classList.contains('hidden')
    }
}
