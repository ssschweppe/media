import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["item", "reserve", "cost", "hours", "answer", "rate", "delta", "caption", "selected", "budget", "count"]

  connect() { this.update() }

  update() {
    const reserve = this.hasReserveTarget ? Math.min(100, Math.max(0, +this.reserveTarget.value)) : 0
    const selected = this.itemTargets.filter(input => input.checked || input.type === "number")
    if (this.hasCountTarget) this.countTarget.textContent = `${selected.length} из 24 в полной версии`
    const sum = high => Math.round(selected.reduce((total, input) =>
      total + Math.min(100000, Math.max(0, Number(high && input.dataset.high || input.value))), 0) * (1 + reserve / 100))
    const min = sum(false), max = sum(true)
    if (this.hasRateTarget && !this.rateTarget.validity.valid) {
      this.hoursTarget.textContent = "Введите ставку от 1 до 1 000 000 ₽"
      this.costTarget.textContent = "—"
      return
    }
    if (this.hasReserveTarget && !this.reserveTarget.validity.valid) {
      this.hoursTarget.textContent = "Укажите резерв от 0 до 100 %"
      this.costTarget.textContent = "—"
      return
    }
    const rate = this.hasRateTarget ? Number(this.rateTarget.value) : 0
    if (this.hasDeltaTarget) {
      const delta = min - 412
      this.selectedTarget.textContent = `Выбрано ${selected.length} из ${this.itemTargets.length} пунктов`
      this.budgetTarget.value = max
      this.deltaTarget.textContent = delta ? `Ваш выбор на ${Math.abs(delta)} ч ${delta > 0 ? "дольше" : "быстрее"}.` : "Трудозатраты совпали."
    }
    if (this.hasCaptionTarget) this.captionTarget.textContent = `Итого с резервом ${reserve} %`
    const price = n => n.toLocaleString("ru-RU")
    this.hoursTarget.textContent = min === max ? `${min} ч, ${Math.ceil(max / 40)} нед.` : `${min}–${max} часов`
    const low = min * (rate || 1500), high = max * (rate || 2500)
    const million = value => (value / 1e6).toFixed(1).replace(".", ",")
    this.costTarget.textContent = this.hasCaptionTarget && low >= 1e6 && !rate
      ? `${million(low)}–${million(high)} млн ₽`
      : `${price(low)}–${price(high)} ₽`
  }

  expand({ currentTarget }) {
    const list = this.element.querySelector("#more-items")
    list.hidden = !list.hidden
    currentTarget.setAttribute("aria-expanded", !list.hidden)
    currentTarget.textContent = list.hidden ? "Открыть ТЗ" : "Свернуть ТЗ"
  }

  compare({ currentTarget }) {
    this.answerTarget.hidden = !this.answerTarget.hidden
    currentTarget.setAttribute("aria-expanded", !this.answerTarget.hidden)
  }
}
