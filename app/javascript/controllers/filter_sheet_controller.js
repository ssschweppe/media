import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog", "form", "apply", "query", "input"]

  connect() {
    this.viewport = matchMedia("(max-width:767px)")
    this.onResize = () => {
      if (this.hasInputTarget) this.inputTargetConnected(this.inputTarget)
      if (!this.viewport.matches && this.hasDialogTarget && this.dialogTarget.open) this.close()
    }
    this.viewport.addEventListener("change", this.onResize)
    this.onResize()
  }

  inputTargetConnected(input) {
    input.placeholder = matchMedia("(max-width:767px)").matches ? "Поиск" : "Поиск по материалам"
  }

  disconnect() {
    this.viewport.removeEventListener("change", this.onResize)
    this.request?.abort()
  }

  open() {
    this.applying = false
    this.formTarget.reset()
    const query = this.hasInputTarget ? this.inputTarget.value.trim() : this.element.dataset.query || ""
    this.queryTarget.value = query
    this.queryTarget.disabled = !query
    this.dialogTarget.showModal()
    this.dialogTarget.querySelector(".filter-options").scrollTop = 0
    this.count()
  }

  outside(event) {
    if (event.target === this.dialogTarget) this.close()
  }

  close(event) {
    this.applying = event?.type === "submit"
    this.dialogTarget.close()
  }

  closed() {
    this.request?.abort()
    if (!this.applying && this.hasInputTarget && this.inputTarget.value !== this.element.dataset.query) {
      this.inputTarget.dispatchEvent(new Event("input", { bubbles: true }))
    }
  }

  select({ target }) {
    for (const input of target.closest("fieldset").querySelectorAll("input")) {
      if (input !== target) input.checked = false
    }
    this.count()
  }

  clear() {
    this.formTarget.querySelectorAll("input[type=checkbox]").forEach(input => { input.checked = false })
    this.count()
  }

  async count() {
    this.request?.abort()
    const request = this.request = new AbortController()
    const url = new URL(this.formTarget.action)
    url.search = new URLSearchParams(new FormData(this.formTarget))
    this.applyTarget.textContent = "Показать…"
    try {
      const response = await fetch(url, { headers: { Accept: "application/json" }, signal: request.signal })
      if (!response.ok) throw new Error()
      const { label } = await response.json()
      if (!request.signal.aborted) this.applyTarget.textContent = "Показать " + label
    } catch (error) {
      if (error.name !== "AbortError") this.applyTarget.textContent = "Показать материалы"
    }
  }
}
