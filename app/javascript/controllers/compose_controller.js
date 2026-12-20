import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["reply", "edit"]

  reply() { this.toggle(this.replyTarget) }
  edit() { this.toggle(this.editTarget) }

  toggle(panel) {
    panel.hidden = !panel.hidden
    if (!panel.hidden) panel.querySelector("textarea").focus()
  }
}
