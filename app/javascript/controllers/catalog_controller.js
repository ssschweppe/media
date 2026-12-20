import { Controller } from "@hotwired/stimulus"

// Каталог материалов: полная полоса фильтров под хиро и одна компактная строка,
// которая прилипает к верху, когда полная полоса ушла за край экрана.
// Выпадающие списки — <details>: открыт только один, закрываются кликом мимо и Esc.
export default class extends Controller {
  static targets = ["menu", "search", "full", "bar"]

  connect() {
    requestAnimationFrame(() => {
      const input = this.element.querySelector("#q")
      if (input && input !== document.activeElement) input.value = this.element.dataset.query || ""
    })
    this.scroll()
    if (this.element.dataset.setup === "true") {
      this.element.removeAttribute("data-setup")
      this.openFrame = requestAnimationFrame(() => {
        this.fullTarget.scrollIntoView({ block: "start", behavior: "instant" })
        this.scroll()
        const menu = this.fullTarget.querySelector(".tk-toggle-menu")
        if (menu) {
          menu.open = true
          this.fit(menu)
        }
      })
    }
  }

  disconnect() {
    clearTimeout(this.timer)
    cancelAnimationFrame(this.openFrame)
    document.documentElement.classList.remove("filters-stuck")
  }

  scroll() {
    const header = document.querySelector(".tk-nav")?.offsetHeight || 0
    const stuck = this.fullTarget.getBoundingClientRect().bottom < header
    this.menuTargets.filter(menu => menu.open).forEach(menu => this.fit(menu))
    if (stuck === this.stuck) return
    const initial = this.stuck === undefined
    this.stuck = stuck
    document.documentElement.classList.toggle("filters-stuck", stuck)
    this.barTarget.inert = !stuck
    // меню из одной строки не должно оставаться открытым в другой
    if (!initial || stuck) this.menuTargets.forEach(menu => { menu.open = false })
  }

  toggled(event) {
    const opened = event.target
    if (!(opened instanceof HTMLDetailsElement) || !opened.open) return
    this.menuTargets.forEach(menu => { if (menu !== opened && !menu.contains(opened)) menu.open = false })
    opened.querySelector("input[type=search]")?.focus()
    this.fit(opened)
  }

  // Карточка не должна уходить за нижний край окна: иначе её приходится листать страницей,
  // а прокрутка переключает строку фильтров и закрывает меню. Длинную карточку листаем внутри.
  fit(menu) {
    const popover = menu.querySelector(":scope > .tk-popover, :scope > ul")
    if (!popover) return
    const pill = menu.closest(".tk-project-pill")
    if (pill && this.fullTarget.contains(pill)) {
      const { top, bottom } = pill.getBoundingClientRect()
      const above = window.innerHeight - bottom < 224 && top > window.innerHeight - bottom
      popover.classList.toggle("above", above)
      if (above) {
        popover.style.maxHeight = `${Math.max(0, top - 24)}px`
        return
      }
    }
    const top = popover.getBoundingClientRect().top
    popover.style.maxHeight = `${Math.max(0, window.innerHeight - top - 16)}px`
  }

  outside(event) {
    this.menuTargets.forEach(menu => { if (menu.open && !menu.contains(event.target)) menu.open = false })
  }

  close() {
    const open = this.menuTargets.filter(menu => menu.open)
    open.forEach(menu => { menu.open = false })
    open.at(-1)?.querySelector("summary")?.focus()
  }

  toggleProject(event) {
    event.currentTarget.click()
  }

  searchStarted({ detail }) {
    this.submission = detail.formSubmission
    if (this.element.querySelector(".filter-sheet[open]")) this.pauseSearch()
  }

  searchEnded({ detail }) {
    if (this.submission === detail.formSubmission) this.submission = null
  }

  pauseSearch() {
    clearTimeout(this.timer)
    this.submission?.stop()
  }

  search() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.searchTarget.requestSubmit(), 300)
  }
}
