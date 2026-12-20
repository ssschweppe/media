import { Controller } from "@hotwired/stimulus"

// Липкая шапка: при прокрутке вниз прячется, при прокрутке вверх выезжает.
// Состояние пишем на <html>, чтобы липкая строка фильтров в «Материалах»
// знала, вставать ли ей под шапку или к самому верху.
export default class extends Controller {
  connect() {
    this.last = window.scrollY
    this.root = document.documentElement
    this.update(true)
  }

  disconnect() {
    this.root.classList.remove("nav-hidden", "nav-stuck")
  }

  scroll() {
    this.update(false)
  }

  update(initial) {
    const y = Math.max(0, window.scrollY)
    const delta = y - this.last
    if (!initial && Math.abs(delta) < 6) return
    this.last = y
    const height = this.element.offsetHeight
    this.root.classList.toggle("nav-stuck", y > 0)
    const menuOpen = this.element.contains(document.activeElement)
    this.root.classList.toggle("nav-hidden", y > height * 2 && delta > 0 && !menuOpen)
  }
}
