import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "input",
    "zone",
    "filename",
    "preview",
    "removeButton",
    "error"
  ]

  connect() {
    this.previewUrl = null
  }

  disconnect() {
    this.releasePreview()
  }

  browse() {
    this.inputTarget.click()
  }

  select() {
    const file = this.inputTarget.files[0]

    if (file) {
      this.displayFile(file)
    } else {
      this.clear()
    }
  }

  dragOver(event) {
    event.preventDefault()

    event.dataTransfer.dropEffect = "copy"

    this.zoneTarget.classList.add("is-dragging")
  }

  dragLeave(event) {
    if (!this.zoneTarget.contains(event.relatedTarget)) {
      this.zoneTarget.classList.remove("is-dragging")
    }
  }

  drop(event) {
    event.preventDefault()

    this.zoneTarget.classList.remove("is-dragging")

    const files = event.dataTransfer.files

    if (files.length === 0) return

    if (files.length > 1) {
      this.showError("Please select only one image.")
      return
    }

    const file = files[0]

    if (!this.validateFile(file)) return

    const transfer = new DataTransfer()

    transfer.items.add(file)

    this.inputTarget.files = transfer.files

    this.displayFile(file)
  }

  validateFile(file) {
    const allowedTypes = [
      "image/jpeg",
      "image/png",
      "image/webp"
    ]

    if (!allowedTypes.includes(file.type)) {
      this.showError("Please select a JPG, PNG or WEBP image.")
      return false
    }

    if (file.size > 5 * 1024 * 1024) {
      this.showError("Image size must not exceed 5 MB.")
      return false
    }

    return true
  }

  displayFile(file) {
    if (!this.validateFile(file)) {
      this.clear(false)
      return
    }

    this.hideError()
    this.releasePreview()

    this.previewUrl = URL.createObjectURL(file)

    this.previewTarget.src = this.previewUrl
    this.previewTarget.hidden = false

    this.filenameTarget.textContent = file.name

    this.removeButtonTarget.hidden = false

    this.zoneTarget.classList.add("has-image")
  }

  clear(hideError = true) {
    this.inputTarget.value = ""

    this.filenameTarget.textContent = "No file selected"

    this.previewTarget.hidden = true
    this.previewTarget.removeAttribute("src")

    this.removeButtonTarget.hidden = true

    this.zoneTarget.classList.remove("has-image")

    this.releasePreview()

    if (hideError) {
      this.hideError()
    }
  }

  showError(message) {
    this.errorTarget.textContent = message
    this.errorTarget.hidden = false
  }

  hideError() {
    this.errorTarget.textContent = ""
    this.errorTarget.hidden = true
  }

  releasePreview() {
    if (this.previewUrl) {
      URL.revokeObjectURL(this.previewUrl)
      this.previewUrl = null
    }
  }
}