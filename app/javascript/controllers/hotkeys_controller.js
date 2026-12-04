import { Controller } from "@hotwired/stimulus"

// Keyboard play. Type a card's value (1, 3, 13, 100, xs, xl…), "." or "h" for ½, "c" for ☕.
// Buttons marked data-hotkey="r" etc. are clicked by that key.
export default class extends Controller {
  static WAIT = 450 // ms to wait for a second digit ("1" might become "13")

  keydown(event) {
    if (event.ctrlKey || event.metaKey || event.altKey || event.repeat) return
    if (event.target.closest("input, textarea, select, [contenteditable]")) return

    const key = event.key.toLowerCase()
    const hotkey = this.element.querySelector(`[data-hotkey="${CSS.escape(key)}"]:not(:disabled)`)
    if (hotkey) { event.preventDefault(); return hotkey.click() }

    const card = { ".": "½", h: "½", c: "☕" }[key]
    if (card) return this.play(card)
    if (key.length === 1) this.type(key)
  }

  type(key) {
    clearTimeout(this.timer)
    this.buffer = (this.buffer || "") + key
    if (!this.cards().some((c) => c.startsWith(this.buffer))) this.buffer = key

    const candidates = this.cards().filter((c) => c.startsWith(this.buffer))
    if (candidates.length === 0) return (this.buffer = "")

    const exact = candidates.find((c) => c === this.buffer)
    if (exact && candidates.length === 1) return this.play(exact)
    this.timer = setTimeout(() => exact && this.play(exact), this.constructor.WAIT)
  }

  play(card) {
    this.buffer = ""
    const button = [...this.element.querySelectorAll("[data-card]")].find((b) => b.dataset.card === card)
    button?.click()
  }

  cards() {
    return [...this.element.querySelectorAll("[data-card]")].map((b) => b.dataset.card.toLowerCase())
  }
}
