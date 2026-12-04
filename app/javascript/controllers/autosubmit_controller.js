import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }

  // Enter in a text field: leave the field (which fires "change" → submit once),
  // so keyboard shortcuts work again right away.
  commit(event) {
    event.preventDefault()
    event.target.blur()
  }
}
