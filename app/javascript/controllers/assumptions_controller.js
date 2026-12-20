import { Controller } from "@hotwired/stimulus"
import { moneyRange } from "helpers/money"

// «Поменяйте допущения»: часы × (объём функций) × ставка × (1 + резерв).
// Инфраструктура от объёма функций не зависит. Срок — часы на команду по 160 ч в месяц.
const DEFAULTS = { team: "2500", rate: 2500, reserve: 15, scope: 14 }
const KEY = "tk-assumptions-slova"

export default class extends Controller {
  static targets = ["team", "rate", "reserve", "scope", "rateLabel", "reserveLabel", "scopeLabel",
                    "sum", "hours", "months", "rateValue", "bar", "status", "save"]
  static values = { low: Number, high: Number, fixed: String }

  connect() {
    const saved = JSON.parse(localStorage.getItem(KEY) || "null")
    if (saved) this.apply(saved)
    this.update()
  }

  team({ target }) {
    this.rateTarget.value = target.value
    this.update()
  }

  update() {
    const rate = +this.rateTarget.value, reserve = +this.reserveTarget.value, scope = +this.scopeTarget.value
    const [fixedLow, fixedHigh] = this.fixedValue.split(",").map(Number)
    const scale = (total, fixed) => Math.round(fixed + (total - fixed) * scope / 14)
    const low = scale(this.lowValue, fixedLow), high = scale(this.highValue, fixedHigh)
    const cost = hours => hours * rate * (1 + reserve / 100)
    const people = +(this.teamTargets.find(input => input.checked)?.dataset.people || 6)
    const number = value => value.toLocaleString("ru-RU")

    this.rateLabelTarget.textContent = `${number(rate)} ₽/ч`
    this.reserveLabelTarget.textContent = `${reserve} %`
    this.scopeLabelTarget.textContent = `${scope} из 14`
    this.sumTarget.textContent = moneyRange(cost(low), cost(high))
    this.hoursTarget.textContent = `${number(low)}–${number(high)}`
    this.monthsTarget.textContent = `${Math.ceil(low / people / 160)}–${Math.ceil(high / people / 160)} месяцев`
    this.rateValueTarget.textContent = `${number(rate)} ₽/ч`

    const base = (this.lowValue + this.highValue) / 2 * 2500 * 1.15
    const mine = (cost(low) + cost(high)) / 2
    this.barTarget.style.width = `${Math.min(100, mine / base * 50)}%`
    this.statusTarget.textContent = Math.abs(mine - base) / base < .05 ? "как в оценке редакции"
      : mine > base ? "выше оценки редакции" : "ниже оценки редакции"
    this.element.querySelectorAll("input[type=range]").forEach(input => {
      input.style.setProperty("--fill", `${(input.value - input.min) / (input.max - input.min) * 100}%`)
    })
  }

  reset() {
    localStorage.removeItem(KEY)
    this.apply(DEFAULTS)
    this.update()
    this.saveTarget.textContent = "Сохранить расчёт"
  }

  save() {
    const team = this.teamTargets.find(input => input.checked)?.value
    localStorage.setItem(KEY, JSON.stringify({ team, rate: this.rateTarget.value, reserve: this.reserveTarget.value, scope: this.scopeTarget.value }))
    this.saveTarget.textContent = "Расчёт сохранён"
  }

  apply({ team, rate, reserve, scope }) {
    this.teamTargets.forEach(input => { input.checked = input.value === String(team) })
    this.rateTarget.value = rate
    this.reserveTarget.value = reserve
    this.scopeTarget.value = scope
  }
}
