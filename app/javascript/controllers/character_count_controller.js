import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["count"]
  static values = { max: Number }

  connect() {
    const textarea = this.element.closest("form")?.querySelector("textarea")
    if (textarea) {
      textarea.addEventListener("input", () => this.update(textarea))
      this.update(textarea)
    }
  }

  update(textarea) {
    const remaining = this.maxValue - textarea.value.length
    this.countTarget.textContent = remaining
    this.countTarget.classList.toggle("text-red-500", remaining < 20)
  }
}
