// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Локальные якоря не должны заново монтировать страницу через Turbo.
document.addEventListener("click", event => {
  const link = event.target.closest('body.tk a[href*="#"]')
  if (!link || event.defaultPrevented || event.button || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return
  if (link.origin !== location.origin || link.pathname !== location.pathname || link.search !== location.search) return
  const target = document.getElementById(link.hash.slice(1))
  if (!target) return
  event.preventDefault()
  if (target.hasAttribute("data-reveal-on-anchor")) target.hidden = false
  const behavior = matchMedia("(prefers-reduced-motion: reduce)").matches ? "instant" : "smooth"
  if (target.id === "top") window.scrollTo({ top: 0, behavior })
  else scrollToAnchor(target, behavior)
})

// Куда встанет якорь. Учитываем то, что окажется над ним после прокрутки:
// вниз шапка уезжает (header_controller), вверх возвращается; в «Материалах» под ней липкая строка фильтров.
// Верхний отступ прозрачной секции пропускаем, чтобы у края оказался заголовок, а не пустое поле.
function anchorTop(target, down) {
  const root = document.documentElement
  const rem = parseFloat(getComputedStyle(root).fontSize)
  const style = getComputedStyle(target)
  const transparent = style.backgroundColor === "rgba(0, 0, 0, 0)" || style.backgroundColor === "transparent"
  const padding = transparent ? parseFloat(style.paddingTop) || 0 : 0
  const y = target.getBoundingClientRect().top + window.scrollY + padding
  const nav = document.querySelector(".tk-nav")
  const filters = document.getElementById("filters")
  const bar = filters && filters.compareDocumentPosition(target) & Node.DOCUMENT_POSITION_FOLLOWING && !filters.contains(target)
    ? parseFloat(getComputedStyle(root).getPropertyValue("--bar-h")) * rem || 0
    : 0
  const covered = (down ? 0 : nav?.offsetHeight || 0) + bar
  const max = root.scrollHeight - window.innerHeight
  return Math.min(max, Math.max(0, Math.round(y - covered - 2 * rem)))
}

// Плавная прокрутка может закончиться не там, если по пути догрузились картинки или сдвинулась вёрстка.
// Когда прокрутка 200 мс стоит на месте, досчитываем место и доводим без анимации.
function scrollToAnchor(target, behavior) {
  // Направление считаем один раз: от него зависит, будет ли видна шапка
  const down = anchorTop(target, true) > window.scrollY
  window.scrollTo({ top: anchorTop(target, down), behavior })
  let timer
  // Если человек сам начал крутить, не тянем его обратно к якорю
  const stop = () => {
    clearTimeout(timer)
    window.removeEventListener("scroll", wait)
    for (const type of [ "wheel", "touchstart", "keydown" ]) window.removeEventListener(type, stop)
  }
  const settle = () => {
    stop()
    const top = anchorTop(target, down)
    if (Math.abs(top - window.scrollY) > 2) window.scrollTo({ top, behavior: "instant" })
  }
  const wait = () => {
    clearTimeout(timer)
    timer = setTimeout(settle, 200)
  }
  window.addEventListener("scroll", wait, { passive: true })
  for (const type of [ "wheel", "touchstart", "keydown" ]) window.addEventListener(type, stop, { passive: true })
  wait()
}

// При возврате Turbo восстанавливает прежнюю позицию самостоятельно.
// Переход на другую страницу сразу к якорю (например, «Вопросы» в шапке) ставим так же, как клик по якорю на месте.
let openingArticle = false
let restoring = false
document.addEventListener("turbo:visit", ({ detail }) => {
  openingArticle = detail.action === "advance" && !new URL(detail.url, location.href).hash
  restoring = detail.action === "restore"
})
document.addEventListener("turbo:load", () => {
  if (openingArticle && document.querySelector(".tk-material, .tk-story")) {
    window.scrollTo({ top: 0, behavior: "instant" })
  }
  const target = !restoring && location.hash.length > 1 && document.getElementById(decodeURIComponent(location.hash.slice(1)))
  if (target && document.body.classList.contains("tk") && target.id !== "top") {
    requestAnimationFrame(() => scrollToAnchor(target, "instant"))
  }
  openingArticle = false
  restoring = false
})
