import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "poster", "player", "template"]

  toggle() {
    const playing = !this.posterTarget.hidden
    this.posterTarget.hidden = playing
    this.buttonTarget.setAttribute("aria-pressed", playing)
    this.buttonTarget.setAttribute("aria-label", playing ? "Остановить анимацию" : "Включить анимацию с котом")
    if (playing) this.playerTarget.replaceChildren(this.templateTarget.content.cloneNode(true))
    else this.playerTarget.replaceChildren()
  }
}
