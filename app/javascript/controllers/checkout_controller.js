import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "delivery",
    "fee",
    "total",
    "addressGroup",
    "address"
  ]

  static values = {
    subtotal: Number,
    fees: Object
  }

  connect() {
    this.update()
  }

  update() {
    const selected = this.deliveryTargets.find(
      radio => radio.checked
    )

    const method = selected?.value || "Self Pickup"

    const fee = Number(this.feesValue[method] || 0)

    this.feeTarget.textContent = this.formatMoney(fee)

    this.totalTarget.textContent = this.formatMoney(
      this.subtotalValue + fee
    )

    const requiresAddress = method !== "Self Pickup"

    this.addressGroupTarget.hidden = !requiresAddress

    this.addressTarget.required = requiresAddress
  }

  formatMoney(amount) {
    return "UAH " + amount.toLocaleString("en-US", {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    })
  }
}