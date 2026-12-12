import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button"]

  start() {
    this.buttonTarget.disabled = true
    this.buttonTarget.value = "検索中…"
    this.buttonTarget.setAttribute("aria-busy", "true")
  }
}
