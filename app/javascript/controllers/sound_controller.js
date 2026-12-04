import { Controller } from "@hotwired/stimulus"
import { isMuted, play, setMuted } from "lib/sounds"

// Mute toggle + the little "pop" when you play a card.
export default class extends Controller {
  toggle() {
    setMuted(!isMuted())
    play("pop")
  }

  pop() {
    play("pop")
  }
}
