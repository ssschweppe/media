import { Controller } from "@hotwired/stimulus"

// Интерактив «Что проверить в смете»: считает найденные пункты и собирает вопросы студии
// по остальным. Отметки остаются в браузере, на сервер ничего не уходит
export default class extends Controller {
  static targets = ["box", "total", "result", "questions"]
  static values = { key: String }

  connect() {
    const saved = this.load()
    this.boxTargets.forEach((box) => (box.checked = saved.includes(box.value)))
    this.render()
  }

  change() {
    const found = this.boxTargets.filter((box) => box.checked).map((box) => box.value)
    localStorage.setItem(this.keyValue, JSON.stringify(found))
    this.render()
  }

  render() {
    const missing = this.boxTargets.filter((box) => !box.checked)

    this.totalTarget.textContent = `Нашлось ${this.boxTargets.length - missing.length} из ${this.boxTargets.length}`
    this.questionsTarget.replaceChildren(
      ...missing.filter((box) => box.dataset.question).map((box) => {
        const item = document.createElement("li")
        item.textContent = box.dataset.question
        return item
      })
    )
    this.resultTarget.hidden = this.questionsTarget.children.length === 0
  }

  load() {
    try {
      return JSON.parse(localStorage.getItem(this.keyValue)) || []
    } catch {
      return []
    }
  }
}
