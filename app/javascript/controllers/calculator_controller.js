import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["intro", "form", "step", "result", "submit", "price", "explanation", "support"]

  start() {
    this.introTarget.hidden = this.resultTarget.hidden = true
    this.formTarget.hidden = false
    this.show(0)
  }

  show(index) {
    this.index = index
    this.stepTargets.forEach((step, i) => step.hidden = step.disabled = index !== i)
    this.submitTarget.textContent = index === this.stepTargets.length - 1 ? "Результат" : "Дальше"
    this.stepTargets[index].querySelector(":checked, input").focus({ preventScroll: true })
  }

  back() {
    if (this.index > 0) return this.show(this.index - 1)
    this.formTarget.hidden = true
    this.introTarget.hidden = false
  }

  next(event) {
    event.preventDefault()
    if (this.index + 1 < this.stepTargets.length) return this.show(this.index + 1)

    const values = this.stepTargets.map(step => Number(step.querySelector(":checked").value))
    const [base, account, catalog, payment, integrations, monthly, rate, reserve] = values
    const hours = base + account + catalog + payment + integrations
    const price = amount => Math.round(amount).toLocaleString("ru-RU")
    const min = hours * rate
    const max = min * (1 + reserve / 100)
    this.priceTarget.textContent = reserve ? `${price(min)}–${price(max)} ₽` : `${price(min)} ₽`
    this.explanationTarget.textContent = `${hours} ч × ${price(rate)} ₽/ч. Верхняя граница учитывает резерв ${reserve} %.`
    this.supportTarget.textContent = `Отдельно за инфраструктуру: ${price(monthly)} ₽ в месяц, или ${price(monthly * 12)} ₽ в год.`
    this.formTarget.hidden = true
    this.resultTarget.hidden = false
  }
}
