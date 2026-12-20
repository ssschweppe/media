import { Controller } from "@hotwired/stimulus"

// Блок каталога (полоса фильтров + лента) перерисовывается сам, без перезагрузки страницы.
// Пока старое содержимое заменяется новым, держим высоту блока: иначе страница на миг
// становится короче и браузер прокручивает её вверх.
export default class extends Controller {
  remember(event) {
    this.jumpPending = !event.ctrlKey && !event.metaKey && !!event.target.closest?.("[data-catalog-jump]")
  }

  hold(event) {
    if (event.target !== this.element) return
    const render = event.detail.render
    const y = window.scrollY
    event.detail.render = async (current, next) => {
      current.style.minHeight = `${current.offsetHeight}px`
      try {
        await render(current, next)
      } finally {
        requestAnimationFrame(() => {
          current.style.minHeight = ""
          this.place(y)
        })
      }
    }
  }

  place(y) {
    if (!this.jumpPending) return window.scrollTo({ top: y, behavior: "instant" })
    this.jumpPending = false
    const top = this.element.querySelector("#filters").getBoundingClientRect().top + window.scrollY
    const offset = top < window.scrollY ? document.querySelector(".tk-nav").offsetHeight : 0
    window.scrollTo({ top: top - offset, behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "instant" : "smooth" })
  }
}
