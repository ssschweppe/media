import { Controller } from "@hotwired/stimulus"

// Схема «Внутри продукта»: выбор узла меняет панель под схемой,
// «Открыть схему целиком» разворачивает схему на весь экран.
export default class extends Controller {
  static targets = ["scheme", "node", "count", "title", "description", "risks", "facts", "expand"]

  connect() {
    this.onFullscreen = () => {
      const open = document.fullscreenElement === this.schemeTarget
      this.expandTarget.textContent = open ? "Закрыть" : "Открыть схему целиком"
    }
    document.addEventListener("fullscreenchange", this.onFullscreen)
    if (!this.schemeTarget.requestFullscreen) this.expandTarget.hidden = true
  }

  disconnect() {
    document.removeEventListener("fullscreenchange", this.onFullscreen)
  }

  choose({ currentTarget }) {
    const info = JSON.parse(currentTarget.dataset.info)
    this.nodeTargets.forEach(node => node.setAttribute("aria-pressed", node === currentTarget))
    this.countTarget.textContent = "Открытый узел"
    this.titleTarget.textContent = info.title
    this.descriptionTarget.textContent = info.text
    this.risksTarget.replaceChildren(...info.risks.map(risk => {
      const item = document.createElement("li")
      const icon = this.risksTarget.closest("article").querySelector(".scheme-risks svg")?.cloneNode(true)
      const text = document.createElement("span")
      text.textContent = risk
      item.append(...[icon, text].filter(Boolean))
      return item
    }))
    this.factsTarget.replaceChildren(...info.facts.map(([label, value]) => {
      const row = document.createElement("div")
      const term = document.createElement("dt")
      const definition = document.createElement("dd")
      term.textContent = label
      definition.textContent = value
      row.append(term, definition)
      return row
    }))
  }

  fullscreen() {
    if (document.fullscreenElement) document.exitFullscreen()
    else this.schemeTarget.requestFullscreen().catch(() => { this.expandTarget.hidden = true })
  }
}
