import { Controller } from "@hotwired/stimulus"
import { play } from "lib/sounds"

// When the room flips to "revealed" while you're watching: 3-2-1 countdown,
// cards flip one by one, confetti if everybody agreed.
export default class extends Controller {
  static values = { revealed: Boolean, consensus: Boolean }
  static targets = ["overlay"]

  revealedValueChanged(revealed, previous) {
    if (previous === undefined) return // first render, nothing to celebrate
    if (revealed && !previous) this.countdown()
  }

  async countdown() {
    this.element.classList.add("room--counting")
    for (const n of [3, 2, 1]) {
      this.overlayTarget.textContent = n
      this.overlayTarget.hidden = false
      this.overlayTarget.classList.remove("countdown--beat")
      void this.overlayTarget.offsetWidth
      this.overlayTarget.classList.add("countdown--beat")
      play("tick")
      await sleep(650)
    }
    this.overlayTarget.hidden = true
    this.element.classList.remove("room--counting")
    play("reveal")

    if (this.consensusValue) {
      await sleep(600)
      play("fanfare")
      this.confetti()
    }
  }

  confetti() {
    const colors = ["#f5b342", "#3d5afe", "#ff6b6b", "#4cd18a", "#c77dff", "#ffffff"]
    for (let i = 0; i < 140; i++) {
      const piece = document.createElement("span")
      piece.className = "confetti"
      piece.style.left = `${Math.random() * 100}vw`
      piece.style.background = colors[i % colors.length]
      piece.style.animationDelay = `${Math.random() * 0.6}s`
      piece.style.animationDuration = `${2.2 + Math.random() * 1.5}s`
      piece.style.setProperty("--drift", `${Math.random() * 200 - 100}px`)
      piece.addEventListener("animationend", () => piece.remove())
      document.body.append(piece)
    }
  }
}

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms))
