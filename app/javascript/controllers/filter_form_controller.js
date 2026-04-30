import { Controller } from "@hotwired/stimulus"

// Handles the filter form: auto-submits on change with debounce for text inputs.
export default class extends Controller {
  static values = { debounce: { type: Number, default: 400 } }

  connect() {
    this._timer = null
  }

  disconnect() {
    clearTimeout(this._timer)
  }

  // Triggered by text/number inputs (debounced)
  search() {
    clearTimeout(this._timer)
    this._timer = setTimeout(() => this.#submit(), this.debounceValue)
  }

  // Triggered by selects and date inputs (immediate)
  filter() {
    clearTimeout(this._timer)
    this.#submit()
  }

  // Clears all filter inputs and submits
  clear() {
    this.element.querySelectorAll("input, select").forEach(el => {
      if (!["submit", "hidden"].includes(el.type)) el.value = ""
    })
    this.#submit()
  }

  #submit() {
    // Reset to page 1 whenever filters change
    const pageField = this.element.querySelector('[name="page"]')
    if (pageField) pageField.value = ""

    this.element.requestSubmit()
  }
}
