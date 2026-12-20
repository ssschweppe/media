import { Controller } from "@hotwired/stimulus"

// «Поделиться»: системное меню, если оно есть, иначе копируем ссылку
export default class extends Controller {
  static values = { title: String, url: String, text: String }

  async share() {
    const url = this.urlValue || location.href
    if (navigator.share) {
      try { await navigator.share({ title: this.titleValue, text: this.textValue, url }) } catch {}
      return
    }
    await navigator.clipboard?.writeText(this.hasTextValue ? `${this.textValue} — ${url}` : url)
    const label = this.element.textContent
    this.element.textContent = "Ссылка скопирована"
    setTimeout(() => { this.element.textContent = label }, 2000)
  }
}
