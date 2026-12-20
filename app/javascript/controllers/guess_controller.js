import { Controller } from "@hotwired/stimulus"

// Ответы хранятся на странице, чтобы восстановить шаг из кеша Turbo.
export default class extends Controller {
  static targets = ["question", "answer", "score", "summary", "result", "action", "bar", "controls", "status"]
  static values = { total: Number, choices: Array, step: Number }

  connect() {
    this.render()
  }

  choose() {
    this.actionTarget.disabled = false
  }

  advance() {
    if (this.choicesValue.length === this.stepValue) {
      const picked = this.questionTargets[this.stepValue].querySelector("input:checked")
      if (!picked) return
      this.choicesValue = [...this.choicesValue, Number(picked.value)]
    } else {
      this.stepValue++
    }
    this.render(true)
  }

  render(focus = false) {
    const step = this.stepValue
    const finished = step === this.totalValue
    const picked = this.choicesValue[step]
    const checked = picked !== undefined
    this.questionTargets.forEach((page, index) => { page.inert = index !== step })
    this.answerTargets.forEach((details, index) => {
      details.hidden = index !== step || !checked
      if (details.hidden) details.open = false
    })
    this.controlsTarget.hidden = finished
    this.resultTarget.inert = !finished
    if (finished) return this.finish(focus)

    const page = this.questionTargets[step]
    const correct = Number(page.dataset.correct)
    const verdict = page.querySelector(".guess-verdict")
    verdict.inert = !checked
    page.querySelector(".guess-facts").inert = checked
    page.querySelectorAll("input").forEach((input, index) => {
      if (checked) input.checked = index === picked
      input.disabled = checked
      input.closest("label").classList.toggle("correct", checked && index === correct)
    })
    verdict.querySelector("[data-verdict]").textContent = picked === correct ? "Верно!" : "Не угадали"
    this.barTarget.style.width = `${100 * (step + 1) / this.totalValue}%`
    this.actionTarget.disabled = !page.querySelector("input:checked")
    this.actionTarget.textContent = !checked ? "Проверить ответ"
      : step + 1 === this.totalValue ? "Посмотреть результат" : "Следующий вопрос"
    this.statusTarget.textContent = checked ? verdict.textContent : page.querySelector(".mat-heading").textContent
    if (focus && !checked) page.querySelector("input").focus({ preventScroll: true })
  }

  finish(focus) {
    const errors = this.choicesValue.map((value, index) => value - Number(this.questionTargets[index].dataset.correct))
    const score = errors.filter(value => value === 0).length
    const balance = errors.reduce((sum, value) => sum + Math.sign(value), 0)
    this.scoreTarget.textContent = `${score} из ${this.totalValue}`
    this.resultTarget.querySelector("[data-controller=share]").dataset.shareTextValue = `Угадано ${score} из ${this.totalValue} в тесте Терракота`
    this.summaryTarget.textContent = score === this.totalValue ? "Все оценки верны!"
      : balance === 0 ? "Вы одинаково часто завышали и занижали стоимость."
      : balance < 0 ? "Вы чаще недооценивали стоимость. Проверьте, учли ли вы интеграции, согласования и тестирование."
      : "Вы чаще переоценивали стоимость. Готовые платформы и шаблоны могут заметно снизить цену."
    if (focus) {
      const title = this.resultTarget.querySelector("h2")
      title.tabIndex = -1
      title.focus({ preventScroll: true })
    }
  }

  restart() {
    this.stepValue = 0
    this.choicesValue = []
    this.questionTargets.forEach(page => page.querySelectorAll("input").forEach(input => { input.checked = false }))
    this.render(true)
  }
}
