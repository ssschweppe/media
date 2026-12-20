import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["submit", "consent"]

  connect() {
    this.reset()
  }

  submit(event) {
    const form = this.submitTarget.form
    if (form.hasAttribute("aria-busy")) {
      event.preventDefault()
      return
    }
    form.setAttribute("aria-busy", "true")
    this.submitTarget.dataset.originalText = this.submitTarget.textContent
    this.submitTarget.textContent = this.submitTarget.dataset.turboSubmitsWith
    this.submitTarget.disabled = true
  }

  reset() {
    const button = this.submitTarget
    button.form.removeAttribute("aria-busy")
    if (button.dataset.originalText) button.textContent = button.dataset.originalText
    this.toggle()
  }

  toggle() {
    this.submitTarget.disabled = this.submitTarget.form.hasAttribute("aria-busy") ||
      (this.hasConsentTarget && !this.consentTarget.checked)
  }
}
