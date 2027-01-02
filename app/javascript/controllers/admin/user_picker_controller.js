import { Controller } from '@hotwired/stimulus'

// Connects to data-controller="admin--user-picker"
// A select of many users, made of a <details> with checkboxes. It shows the first matches of the search
// by name or e-mail, without regard to case and accents. Who was checked stays checked, and named in
// the closed field, when the option is hidden. A disabled option is not part of the choice.
export default class extends Controller {
    static targets = ['select', 'query', 'option', 'empty', 'more', 'chosen']
    static values = { limit: Number, prompt: String, more: String }

    connect() {
        this.filter()
        this.summarize()
    }

    // Each opening starts from the whole list.
    opened() {
        if (!this.selectTarget.open) return

        this.queryTarget.value = ''
        this.filter()
        this.queryTarget.focus()
    }

    closeOutside(event) {
        if (!this.selectTarget.contains(event.target)) this.selectTarget.open = false
    }

    // Esc closes the list first, and the modal only when the list is already closed.
    closeList(event) {
        if (!this.selectTarget.open) return

        event.preventDefault()
        this.selectTarget.open = false
        this.selectTarget.querySelector('summary').focus()
    }

    filter() {
        const query = this.normalize(this.queryTarget.value.trim())
        const matches = this.optionTargets.filter((option) => this.normalize(option.textContent).includes(query))
        const shown = matches.slice(0, this.limitValue)

        this.optionTargets.forEach((option) => { option.hidden = !shown.includes(option) })
        this.emptyTarget.hidden = matches.length > 0
        this.moreTarget.hidden = matches.length === shown.length
        this.moreTarget.textContent = this.moreValue.replace('{shown}', shown.length).replace('{total}', matches.length)
    }

    summarize() {
        const names = this.optionTargets.filter((option) => option.querySelector('input:checked:enabled'))
            .map((option) => option.dataset.name)

        this.chosenTarget.textContent = names.join(', ') || this.promptValue
    }

    normalize(text) {
        return text.normalize('NFD').replace(/\p{Diacritic}/gu, '').toLowerCase()
    }
}
