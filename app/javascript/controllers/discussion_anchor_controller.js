import { Controller } from "@hotwired/stimulus"

// Fetch не передаёт фрагмент после редиректа формы Turbo.
export default class extends Controller {
  connect() {
    const target = document.getElementById(this.element.dataset.anchor)
    if (!target) return

    this.element.remove()
    requestAnimationFrame(() => {
      history.replaceState(history.state, "", "#" + target.id)
      target.scrollIntoView()
    })
  }
}
