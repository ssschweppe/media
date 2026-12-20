import { Controller } from "@hotwired/stimulus"

// «Показать ещё» перерисовывает только список (turbo-frame feed-list).
// Пока старые карточки заменяются новыми, держим высоту списка, иначе страница
// на мгновение становится короче и браузер прокручивает её вверх.
// После загрузки фокус переходит на первую новую карточку, без прокрутки.
export default class extends Controller {
  static values = { count: Number }

  hold(event) {
    const render = event.detail.render
    event.detail.render = async (current, next) => {
      current.style.minHeight = `${current.offsetHeight}px`
      try {
        await render(current, next)
      } finally {
        requestAnimationFrame(() => { current.style.minHeight = "" })
      }
    }
  }

  loaded() {
    const items = this.element.querySelectorAll(".tk-card, .tk-row, .tk-test-card, .tk-shop")
    const first = items[this.countValue]
    if (first && !this.element.contains(document.activeElement)) first.focus({ preventScroll: true })
    this.countValue = items.length
  }
}
