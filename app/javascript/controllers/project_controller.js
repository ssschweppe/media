import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["preview", "amount", "unknown"]
  static values = { url: String }

  connect() { this.budget() }

  budget() {
    this.amountTargets.forEach(input => {
      input.required = !this.unknownTarget.checked
      input.disabled = this.unknownTarget.checked
      input.closest(".tk-field").querySelectorAll(".budget-stepper button").forEach(button => {
        button.disabled = input.disabled
      })
    })
  }

  step({ currentTarget, params }) {
    const input = currentTarget.closest(".tk-field").querySelector("input")
    if (input.disabled) return

    if (params.direction === "up") input.stepUp()
    else input.stepDown()
    input.dispatchEvent(new Event("input", { bubbles: true }))
    input.dispatchEvent(new Event("change", { bubbles: true }))
  }

  disconnect() {
    clearTimeout(this.timer)
    this.request?.abort()
  }

  preview({ target }) {
    this.disconnect()
    const data = new FormData(target.form)
    const params = new URLSearchParams()
    for (const field of ["category_id", "stage"]) {
      const value = data.get("project[" + field + "]")
      if (value) params.set(field, value)
    }
    this.timer = setTimeout(async () => {
      this.request = new AbortController()
      try {
        const response = await fetch(this.urlValue + "?" + params, { signal: this.request.signal })
        if (!response.ok || response.redirected) throw new Error()
        this.previewTarget.innerHTML = await response.text()
      } catch (error) {
        if (error.name !== "AbortError") this.previewTarget.textContent = "Не удалось обновить подборку."
      }
    }, 300)
  }
}
