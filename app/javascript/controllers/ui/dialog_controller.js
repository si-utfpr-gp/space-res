import { Controller } from '@hotwired/stimulus'

// Connects to data-controller="ui--dialog"
// A native dialog that arrives inside a Turbo Frame and opens by itself.
export default class extends Controller {
    connect() {
        this.element.showModal()
    }

    close() {
        this.element.close()
    }

    // Also after Esc. Without the address, the same link fills the frame again.
    dismiss() {
        this.element.closest('turbo-frame').removeAttribute('src')
        this.element.remove()
    }
}
