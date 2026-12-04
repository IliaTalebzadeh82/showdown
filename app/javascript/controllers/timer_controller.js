import { Controller } from "@hotwired/stimulus"
import { play } from "lib/sounds"

// Counts down locally from the seconds the server says are left
// (seconds, not a timestamp, so laptops with skewed clocks still agree).
export default class extends Controller {
  static values = { remaining: Number }
  static targets = ["display"]

  remainingValueChanged(remaining) {
    clearInterval(this.interval)
    this.deadline = Date.now() + remaining * 1000
    this.wasRunning = remaining > 0
    this.render()
    if (remaining > 0) this.interval = setInterval(() => this.render(), 250)
  }

  disconnect() {
    clearInterval(this.interval)
  }

  render() {
    const left = Math.max(0, Math.ceil((this.deadline - Date.now()) / 1000))
    this.displayTarget.textContent = `${Math.floor(left / 60)}:${String(left % 60).padStart(2, "0")}`
    this.element.classList.toggle("timer--low", left > 0 && left <= 10)
    this.element.classList.toggle("timer--done", left === 0)

    if (left === 0 && this.wasRunning) {
      this.wasRunning = false
      clearInterval(this.interval)
      play("alarm")
    }
  }
}
