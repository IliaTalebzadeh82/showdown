import { Controller } from "@hotwired/stimulus"
import { cable } from "@hotwired/turbo-rails"
import { play } from "lib/sounds"

// Holds the room's websocket subscription (presence + tosses) and animates tosses.
export default class extends Controller {
  static values = { slug: String }

  async connect() {
    this.connected = true
    const subscription = await cable.subscribeTo(
      { channel: "RoomChannel", slug: this.slugValue },
      { received: (data) => this.received(data) }
    )
    if (this.connected) this.subscription = subscription
    else subscription.unsubscribe() // we left before the subscription was ready
  }

  disconnect() {
    this.connected = false
    this.subscription?.unsubscribe()
  }

  toss({ params: { to, emoji } }) {
    if (Date.now() - (this.lastToss || 0) < 300) return // no machine-gunning
    this.lastToss = Date.now()
    this.subscription?.perform("toss", { to, emoji })
  }

  received(data) {
    if (data.type === "toss") this.animateToss(data)
  }

  animateToss({ from, to, emoji }) {
    const target = this.element.querySelector(`[data-seat-id="${to}"] .card`)
    if (!target) return
    const source = this.element.querySelector(`[data-seat-id="${from}"]`)
    const start = source ? center(source) : { x: innerWidth / 2, y: innerHeight }
    const end = center(target)

    const projectile = document.createElement("span")
    projectile.className = "projectile"
    projectile.textContent = emoji
    projectile.style.left = `${start.x}px`
    projectile.style.top = `${start.y}px`
    document.body.append(projectile)
    play("whoosh")

    const dx = end.x - start.x, dy = end.y - start.y
    const lift = -Math.max(80, Math.abs(dx) * 0.3)
    projectile.animate([
      { transform: "translate(-50%, -50%) rotate(0) scale(0.8)" },
      { transform: `translate(calc(-50% + ${dx / 2}px), calc(-50% + ${dy / 2 + lift}px)) rotate(360deg) scale(1.4)` },
      { transform: `translate(calc(-50% + ${dx}px), calc(-50% + ${dy}px)) rotate(720deg) scale(1)` }
    ], { duration: 650, easing: "ease-in" }).finished.then(() => {
      projectile.remove()
      this.splat(target, emoji, end)
    })
  }

  splat(target, emoji, { x, y }) {
    play("splat")
    const splat = document.createElement("span")
    splat.className = "splat"
    splat.textContent = emoji
    splat.style.left = `${x}px`
    splat.style.top = `${y}px`
    document.body.append(splat)
    splat.addEventListener("animationend", () => splat.remove())

    const seat = target.closest(".seat")
    seat.classList.remove("seat--hit")
    void seat.offsetWidth // restart the shake animation
    seat.classList.add("seat--hit")
  }
}

function center(el) {
  const r = el.getBoundingClientRect()
  return { x: r.left + r.width / 2, y: r.top + r.height / 2 }
}
