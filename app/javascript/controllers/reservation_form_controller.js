import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkIn", "checkOut", "roomCheckbox", "totalPrice", "nightsLabel", "summary"]

  connect() {
    this.calculate()
  }

  calculate() {
    const nights = this.#nights()
    const total = this.#selectedRoomsTotal()

    if (this.hasTotalPriceTarget) {
      this.totalPriceTarget.textContent = this.#formatCurrency(total * nights)
    }

    if (this.hasNightsLabelTarget) {
      if (nights > 0) {
        this.nightsLabelTarget.textContent = `(${nights} noite${nights !== 1 ? "s" : ""})`
      } else {
        this.nightsLabelTarget.textContent = ""
      }
    }

    if (this.hasSummaryTarget) {
      this.summaryTarget.classList.toggle("summary-active", total > 0 && nights > 0)
    }
  }

  #nights() {
    if (!this.hasCheckInTarget || !this.hasCheckOutTarget) return 0
    const checkIn = new Date(this.checkInTarget.value)
    const checkOut = new Date(this.checkOutTarget.value)
    if (isNaN(checkIn) || isNaN(checkOut)) return 0
    const diff = (checkOut - checkIn) / (1000 * 60 * 60 * 24)
    return diff > 0 ? diff : 0
  }

  #selectedRoomsTotal() {
    if (!this.hasRoomCheckboxTarget) return 0
    return this.roomCheckboxTargets
      .filter(cb => cb.checked)
      .reduce((sum, cb) => sum + parseFloat(cb.dataset.price || 0), 0)
  }

  #formatCurrency(value) {
    return value.toLocaleString("pt-BR", { style: "currency", currency: "BRL" })
  }
}
