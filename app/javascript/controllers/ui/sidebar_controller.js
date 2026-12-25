import { Controller } from '@hotwired/stimulus'

// Connects to data-controller="ui--sidebar"
//
// On wide screens the menu starts expanded and the cookie remembers it collapsed. On phones it
// starts collapsed on every page, and expands over the content.
export default class extends Controller {
    static targets = ['sidebar', 'backdrop', 'button', 'label', 'content']
    static values = { collapse: String, expand: String }

    connect() {
        // Tailwind's md breakpoint, the same of .side-menu in the stylesheet.
        this.wideScreen = window.matchMedia('(min-width: 48rem)')
        this.sync = this.sync.bind(this)
        this.wideScreen.addEventListener('change', this.sync)
        this.sync()
    }

    disconnect() {
        this.wideScreen.removeEventListener('change', this.sync)
    }

    toggle() {
        const expanded = !this.isExpanded

        if (this.wideScreen.matches) {
            this.sidebarTarget.dataset.collapsed = !expanded
            document.cookie = `menu_collapsed=${!expanded}; path=/; max-age=31536000; samesite=lax`
        } else {
            this.sidebarTarget.dataset.open = expanded
        }

        this.sync()
    }

    close() {
        if (this.dismiss()) this.buttonTarget.focus()
    }

    // Only the menu that covers the page is dismissed; returns whether it was.
    dismiss() {
        if (this.wideScreen.matches || !this.isExpanded) return false

        this.sidebarTarget.dataset.open = false
        this.sync()
        return true
    }

    sync() {
        const expanded = this.isExpanded
        const coversPage = expanded && !this.wideScreen.matches

        this.buttonTarget.setAttribute('aria-expanded', expanded)
        this.labelTarget.textContent = expanded ? this.collapseValue : this.expandValue
        this.backdropTarget.classList.toggle('hidden', !coversPage)
        this.contentTarget.inert = coversPage
    }

    get isExpanded() {
        const { collapsed, open } = this.sidebarTarget.dataset

        return this.wideScreen.matches ? collapsed !== 'true' : open === 'true'
    }
}
