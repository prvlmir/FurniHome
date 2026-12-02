import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]

  connect() {
    if (!window.intlTelInput) return

    this.form = this.inputTarget.closest("form")

    this.iti = window.intlTelInput(this.inputTarget, {
      initialCountry: "ua",
      separateDialCode: true,
      countrySearch: true,
      formatAsYouType: true,
      autoPlaceholder: "aggressive",
      validationNumberTypes: null
    })

    this.validate = this.validate.bind(this)
    this.clearError = this.clearError.bind(this)
    this.preparePhone = this.preparePhone.bind(this)
    this.disconnect = this.disconnect.bind(this)

    this.form.addEventListener("submit", this.validate, true)
    this.form.addEventListener("formdata", this.preparePhone)

    this.inputTarget.addEventListener("input", this.clearError)
    this.inputTarget.addEventListener("countrychange", this.clearError)

    document.addEventListener("turbo:before-cache", this.disconnect)
  }

  clearError() {
    this.inputTarget.setCustomValidity("")
  }

  validPhone() {
    return /^[+0-9 ()-]+$/.test(this.inputTarget.value) &&
           this.iti.isValidNumber()
  }

  validate(event) {
    this.clearError()

    if (!this.validPhone()) {
      event.preventDefault()
      event.stopImmediatePropagation()

      this.inputTarget.setCustomValidity(
        "Please enter a valid phone number."
      )

      this.inputTarget.reportValidity()
    }
  }

  preparePhone(event) {
    if (this.validPhone()) {
      event.formData.set(
        this.inputTarget.name,
        this.iti.getNumber()
      )
    }
  }

  disconnect() {
    if (!this.iti) return

    this.form.removeEventListener("submit", this.validate, true)
    this.form.removeEventListener("formdata", this.preparePhone)

    this.inputTarget.removeEventListener("input", this.clearError)
    this.inputTarget.removeEventListener("countrychange", this.clearError)

    document.removeEventListener("turbo:before-cache", this.disconnect)

    const number = this.validPhone()
      ? this.iti.getNumber()
      : this.inputTarget.value

    this.iti.destroy()
    this.inputTarget.value = number
    this.iti = null
  }
}