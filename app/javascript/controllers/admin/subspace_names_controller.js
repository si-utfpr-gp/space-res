import { Controller } from '@hotwired/stimulus'

// Connects to data-controller="admin--subspace-names"
// Tells the names that will be created. The server decides them, in Space#next_subspace_names; this
// is the same rule, only to show them while the administrator types.
export default class extends Controller {
    static targets = ['name', 'quantity', 'summary']
    static values = { taken: Array, max: Number, one: String, many: String, none: String }

    connect() {
        this.preview()
    }

    preview() {
        const names = this.names()
        const text = names.length === 0 ? this.noneValue : names.length === 1 ? this.oneValue : this.manyValue

        this.summaryTarget.textContent = text
            .replace('{count}', () => names.length)
            .replace('{first}', () => names[0])
            .replace('{last}', () => names[names.length - 1])
    }

    names() {
        const name = this.nameTarget.value.trim().replace(/\s+/g, ' ')
        const quantity = Number(this.quantityTarget.value)
        if (!name || !Number.isInteger(quantity) || quantity < 1 || quantity > this.maxValue) return []

        const prefix = `${name.toLowerCase()} `
        const numbers = this.takenValue.map((taken) => taken.toLowerCase())
            .filter((taken) => taken.startsWith(prefix) && /^\d+$/.test(taken.slice(prefix.length)))
            .map((taken) => Number(taken.slice(prefix.length)))
        if (quantity === 1 && numbers.length === 0) return [name]

        const first = Math.max(0, ...numbers) + 1
        return Array.from({ length: quantity }, (_, index) => `${name} ${first + index}`)
    }
}
