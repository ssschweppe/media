import { Controller } from "@hotwired/stimulus"
import { moneyRange } from "helpers/money"

// «Вычеркните лишнее»: отмеченный пункт вычеркнут. Пересчитываем смету, срок,
// полосу бюджета и четыре группы сравнения с редакцией. Выбор храним в браузере.
const KEY = "tk-strike-construction"

export default class extends Controller {
  static targets = ["item", "sum", "weeks", "count", "bar", "status", "group", "save", "saved"]
  static values = { budget: Number }

  connect() {
    if (location.hash === "#compare") this.element.querySelector("#compare").hidden = false
    const saved = JSON.parse(localStorage.getItem(KEY) || "null")
    if (saved) this.itemTargets.forEach(item => { item.checked = saved.includes(item.dataset.name) })
    this.update()
  }

  update() {
    const left = this.itemTargets.filter(item => !item.checked)
    const [low, high] = this.total(left, "low", "high")
    this.sumTarget.textContent = moneyRange(low, high)
    this.weeksTarget.textContent = this.weeks(left)
    this.countTarget.textContent = `${left.length} из ${this.itemTargets.length}`
    const maximum = Number(this.barTarget.dataset.maximum)
    this.barTarget.style.setProperty("--from", `${low / maximum * 100}%`)
    this.barTarget.style.setProperty("--to", `${high / maximum * 100}%`)
    this.statusTarget.textContent =
      high <= this.budgetValue ? "в бюджете компании"
        : low <= this.budgetValue ? "почти в бюджете компании" : "больше бюджета компании"
    this.element.classList.toggle("over-budget", low > this.budgetValue)
    this.compare()
  }

  compare() {
    const kept = item => item.dataset.keep === "true"
    const groups = {
      same: this.itemTargets.filter(item => !item.checked && kept(item)),
      cut: this.itemTargets.filter(item => item.checked && !kept(item)),
      lost: this.itemTargets.filter(item => item.checked && kept(item)),
      extra: this.itemTargets.filter(item => !item.checked && !kept(item))
    }
    const sign = { cut: "−", lost: "+", extra: "+" }
    this.groupTargets.forEach(row => {
      const key = row.dataset.group, list = groups[key]
      const cell = name => row.querySelector(`[data-cell=${name}]`)
      row.hidden = key !== "same" && list.length === 0
      cell("count").textContent = list.length
      if (key === "same" || list.length === 0) {
        cell("weeks").textContent = "—"
        cell("money").textContent = "—"
        cell("names").textContent = key === "same" ? "вы решили как редакция" : "—"
        return
      }
      // Убрали важное — считаем не цену пункта, а последствия: восстановление и дни без заявок
      const risk = item => (item.dataset.risk || `${item.dataset.low},${item.dataset.high},${item.dataset.dmin}`).split(",").map(Number)
      const [dmin, dmax] = key === "lost" ? [list.reduce((sum, item) => sum + risk(item)[2], 0)] .flatMap(days => [days, days]) : this.total(list, "dmin", "dmax")
      const [low, high] = key === "lost"
        ? [0, 1].map(i => list.reduce((sum, item) => sum + risk(item)[i], 0))
        : this.total(list, "low", "high")
      const [w1, w2] = [dmin, dmax].map(days => Math.max(1, Math.round(days / 7)))
      cell("weeks").textContent = `${sign[key]}${w1 === w2 ? w1 : `${w1}–${w2}`} нед.${key === "lost" ? " потом" : ""}`
      cell("money").textContent = sign[key] + moneyRange(low, high)
      cell("names").textContent = list.map(({ dataset: { name } }) => name[0].toLowerCase() + name.slice(1)).join(", ")
    })
  }

  reset() {
    this.element.querySelector("#compare").hidden = true
    this.itemTargets.forEach(item => { item.checked = false })
    localStorage.removeItem(KEY)
    this.update()
  }

  save() {
    localStorage.setItem(KEY, JSON.stringify(this.itemTargets.filter(item => item.checked).map(item => item.dataset.name)))
    this.saveTarget.textContent = "Смета сохранена"
    if (this.hasSavedTarget) this.savedTarget.hidden = false
  }

  total(list, a, b) {
    return [a, b].map(key => list.reduce((sum, item) => sum + Number(item.dataset[key]), 0))
  }

  weeks(list) {
    const [dmin, dmax] = this.total(list, "dmin", "dmax")
    return `${Math.ceil(dmin / 7)}–${Math.ceil(dmax / 7)} недель`
  }
}
