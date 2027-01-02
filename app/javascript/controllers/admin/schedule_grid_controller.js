import { Controller } from '@hotwired/stimulus'

const WORKDAYS = ['1', '2', '3', '4', '5']

// Connects to data-controller="admin--schedule-grid"
// Marks or clears a whole shift of a day and, without room for the seven days, shows one at a time.
export default class extends Controller {
    static targets = ['slot', 'toggle', 'day', 'dayButton', 'dayTitle', 'repeated', 'empty']
    static values = { mark: String, clear: String, repeated: String }

    connect() {
        this.refresh()
    }

    openDay({ currentTarget }) {
        const { day, label } = currentTarget.dataset
        this.dayTarget.value = day
        this.dayTitleTarget.textContent = label
        this.dayButtonTargets.forEach((button) => button.setAttribute('aria-pressed', button === currentTarget))
        this.element.querySelectorAll('th[data-day], td[data-day]').forEach((cell) => {
            cell.classList.toggle('@max-xl:hidden', cell.dataset.day !== day)
        })
        this.refresh()
    }

    toggleShift({ currentTarget }) {
        const { day, shift } = currentTarget.dataset
        const slots = this.slotsOf(day).filter((slot) => slot.dataset.shift === shift)
        const mark = !slots.every((slot) => slot.checked)
        slots.forEach((slot) => { slot.checked = mark })
        this.refresh()
    }

    // Every day has the same periods, in the same order.
    repeatOnWorkdays() {
        const model = this.slotsOf(this.dayTarget.value).map((slot) => slot.checked)
        WORKDAYS.forEach((day) => this.slotsOf(day).forEach((slot, index) => { slot.checked = model[index] }))
        this.refresh()
        this.repeatedTarget.textContent = this.repeatedValue
    }

    refresh() {
        this.toggleTargets.forEach((button) => {
            const { day, shift } = button.dataset
            const full = this.slotsOf(day).every((slot) => slot.checked || slot.dataset.shift !== shift)
            button.querySelector('[data-label]').textContent = full ? this.clearValue : this.markValue
        })
        this.dayButtonTargets.forEach((button) => {
            button.querySelector('[data-count]').textContent = this.slotsOf(button.dataset.day).filter((slot) => slot.checked).length
        })
        this.repeatedTarget.textContent = ''
        this.emptyTarget.hidden = this.slotTargets.some((slot) => slot.checked)
    }

    slotsOf(day) {
        return this.slotTargets.filter((slot) => slot.dataset.day === day)
    }
}
