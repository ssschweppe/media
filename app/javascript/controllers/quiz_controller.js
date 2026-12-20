import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["step", "next", "result"]

  connect() { this.reset() }

  reset() {
    this.index = this.score = 0
    this.stepTargets.forEach((step, index) => {
      step.hidden = index !== 0
      step.querySelector("p").hidden = true
      step.querySelectorAll("input").forEach(input => input.disabled = input.checked = false)
    })
    this.resultTarget.hidden = true
    this.nextTarget.disabled = true
    this.nextTarget.textContent = "Следующий вопрос"
  }

  answer({ target }) {
    const step = this.stepTargets[this.index]
    const right = target.value === "1"
    if (right) this.score++
    step.querySelectorAll("input").forEach(input => input.disabled = true)
    step.querySelector("strong").textContent = right ? "Верно!" : "Не совсем."
    step.querySelector("p").hidden = false
    this.nextTarget.disabled = false
    if (this.index === this.stepTargets.length - 1) this.nextTarget.textContent = "Показать результат"
  }

  next() {
    if (!this.resultTarget.hidden) return this.reset()
    this.stepTargets[this.index++].hidden = true
    if (this.index < this.stepTargets.length) {
      this.stepTargets[this.index].hidden = false
      this.stepTargets[this.index].querySelector("input").focus({ preventScroll: true })
      this.nextTarget.disabled = true
    } else {
      this.resultTarget.hidden = false
      this.resultTarget.textContent = `Правильных ответов: ${this.score} из ${this.index}`
      this.resultTarget.tabIndex = -1
      this.resultTarget.focus({ preventScroll: true })
      this.nextTarget.textContent = "Пройти ещё раз"
    }
  }
}
