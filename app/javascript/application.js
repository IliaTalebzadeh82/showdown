// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import { isMuted, setMuted } from "lib/sounds"

setMuted(isMuted())

// Live refreshes morph the page for everyone. Don't let them clobber what *you* are doing:
// keep the text you're typing, and keep an open <details> menu open.
document.addEventListener("turbo:before-morph-element", (event) => {
  const el = event.target
  if (el === document.activeElement && el.matches("input[type=text], textarea")) event.preventDefault()
})
document.addEventListener("turbo:before-morph-attribute", (event) => {
  if (event.target.tagName === "DETAILS" && event.detail.attributeName === "open") event.preventDefault()
})

// Picking something from a <details> menu (e.g. avatar) closes it.
document.addEventListener("submit", (event) => {
  event.target.closest("details[open]")?.removeAttribute("open")
})
