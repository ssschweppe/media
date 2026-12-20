import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["text", "counter", "submit"]

  connect() {
    const draft = localStorage.getItem(this.element.id)
    if (draft) {
      this.textTarget.value = draft
    }
    this.update()
  }

  change() {
    localStorage.setItem(this.element.id, this.textTarget.value)
    this.update()
  }

  update() {
    const text = this.textTarget.value
    this.counterTarget.textContent = text.length + " / 2 000"
    this.counterTarget.classList.remove("failed")
    this.submitTarget.disabled = !text.trim()
  }

  done(event) {
    if (event.detail.success) {
      localStorage.removeItem(this.element.id)
      this.textTarget.value = ""
      this.update()
    } else {
      this.counterTarget.classList.add("failed")
      this.counterTarget.textContent = "Не удалось отправить"
      this.submitTarget.textContent = "Отправить ещё раз"
    }
  }
}
