import { Controller } from "@hotwired/stimulus"

// Схема магазина: выбор части на схеме или в таблице открывает её карточку,
// переключатель уровня меняет цену и параметры. «Добавить в мою смету» — в браузере.
const KEY = "tk-shop-estimate"

export default class extends Controller {
  static targets = ["node", "levels", "add", "selection"]

  connect() {
    this.card = this.element.querySelector("#part")
    this.part = JSON.parse(this.nodeTargets.find(node => node.getAttribute("aria-pressed") === "true").dataset.part)
    this.render("достаточно")
  }

  choose({ currentTarget }) {
    this.nodeTargets.forEach(node => node.setAttribute("aria-pressed", node === currentTarget))
    this.part = JSON.parse(currentTarget.dataset.part)
    this.render("достаточно")
  }

  pick(event) {
    const node = this.element.querySelector(`#${event.currentTarget.dataset.node}`)
    if (node) this.choose({ currentTarget: node })
  }

  level({ target }) { this.render(target.value) }

  render(level) {
    const part = this.part, card = this.card
    card.querySelector(".mat-heading h2").textContent = part.title
    card.querySelector(".mat-heading p").textContent = part.text

    const refocus = this.levelsTarget.contains(document.activeElement)
    this.levelsTarget.querySelectorAll("label").forEach(label => label.remove())
    Object.keys(part.levels).forEach(name => {
      const label = document.createElement("label")
      const input = Object.assign(document.createElement("input"), { type: "radio", name: "part-level", value: name, checked: name === level })
      input.dataset.action = "shop-scheme#level"
      const text = document.createElement("span")
      text.textContent = name
      label.append(input, text)
      this.levelsTarget.append(label)
    })

    if (refocus) this.levelsTarget.querySelector("input:checked")?.focus({ preventScroll: true })
    const [price, caption, rows] = part.levels[level]
    card.querySelector(".part-kv").replaceChildren(...rows.map(([key, value]) => {
      const row = document.createElement("div"), term = document.createElement("dt"), definition = document.createElement("dd")
      term.textContent = key
      definition.textContent = value
      row.append(term, definition)
      return row
    }))
    this.selectionTarget.textContent = `${part.title}: ${price}`
    const note = card.querySelector(".part-note")
    note.textContent = part.note || ""
    note.hidden = !part.note
    this.fact(".part-level", level, price, caption)
    this.fact(".part-without", "если убрать", ...part.without)

    const saved = JSON.parse(localStorage.getItem(KEY) || "{}")
    this.addTarget.textContent = saved[part.title] === level ? "Добавлено в смету" : "Добавить в мою смету"
  }

  fact(selector, label, value, text) {
    const fact = this.card.querySelector(`${selector} .mat-fact`)
    fact.querySelector("small").textContent = `■ ${label}`
    fact.querySelector("strong").textContent = value
    fact.querySelector("p").textContent = text
  }

  add() {
    const level = this.levelsTarget.querySelector("input:checked")?.value
    const saved = JSON.parse(localStorage.getItem(KEY) || "{}")
    saved[this.part.title] = level
    localStorage.setItem(KEY, JSON.stringify(saved))
    this.addTarget.textContent = "Добавлено в смету"
  }
}
