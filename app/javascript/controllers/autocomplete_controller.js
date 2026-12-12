import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "list"]
  static values = { options: Array }

  connect() {
    this.activeIndex = -1
  }

  search() {
    const query = this.inputTarget.value.trim().toLocaleLowerCase("ja")
    const matches = query.length === 0 ? [] : this.optionsValue.filter((option) => option.toLocaleLowerCase("ja").includes(query)).slice(0, 6)
    this.render(matches)
  }

  navigate(event) {
    const items = [...this.listTarget.querySelectorAll("[role=option]")]
    if (event.key === "Escape") return this.hide()
    if (!["ArrowDown", "ArrowUp", "Enter"].includes(event.key) || items.length === 0) return

    event.preventDefault()
    if (event.key === "Enter" && this.activeIndex >= 0) return this.select(items[this.activeIndex].dataset.value)
    const direction = event.key === "ArrowDown" ? 1 : -1
    this.activeIndex = (this.activeIndex + direction + items.length) % items.length
    items.forEach((item, index) => item.setAttribute("aria-selected", index === this.activeIndex ? "true" : "false"))
    items[this.activeIndex].scrollIntoView({ block: "nearest" })
  }

  choose(event) {
    this.select(event.currentTarget.dataset.value)
  }

  select(value) {
    this.inputTarget.value = value
    this.hide()
    this.inputTarget.focus()
  }

  hide() {
    window.setTimeout(() => {
      this.listTarget.classList.add("hidden")
      this.listTarget.replaceChildren()
      this.inputTarget.setAttribute("aria-expanded", "false")
      this.activeIndex = -1
    }, 100)
  }

  render(matches) {
    this.listTarget.replaceChildren(...matches.map((value) => {
      const item = document.createElement("li")
      item.role = "option"
      item.dataset.value = value
      item.dataset.action = "mousedown->autocomplete#choose"
      item.className = "cursor-pointer px-4 py-3 text-sm hover:bg-zinc-800 aria-selected:bg-lime-300 aria-selected:text-zinc-950"
      item.textContent = value
      return item
    }))
    this.listTarget.classList.toggle("hidden", matches.length === 0)
    this.inputTarget.setAttribute("aria-expanded", matches.length > 0 ? "true" : "false")
    this.activeIndex = -1
  }
}
