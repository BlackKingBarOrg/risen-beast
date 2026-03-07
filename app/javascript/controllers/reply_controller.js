import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["box"]

  toggle(event) {
    event.preventDefault()
    this.boxTarget.hidden = !this.boxTarget.hidden
  }

  cancel(event) {
    event.preventDefault()
    this.boxTarget.hidden = true
  }
}
