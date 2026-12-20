import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle"]

  connect() {
    if (this.hasToggleTarget) this.toggleTarget.hidden = false
  }

  toggle() {
    const input = this.element.querySelector("input")
    input.type = input.type === "password" ? "text" : "password"
    this.toggleTarget.textContent = input.type === "password" ? "Показать" : "Скрыть"
  }
}
