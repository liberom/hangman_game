import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    const delay = this.element.dataset.alertHideDelay
    if (delay) {
      setTimeout(() => this.close(), parseInt(delay))
    }
  }

  close() {
    // Use Bootstrap's dismiss functionality
    const closeButton = this.element.querySelector('[data-bs-dismiss="alert"]')
    if (closeButton) {
      closeButton.click()
    } else {
      // Fallback: remove the element
      this.element.remove()
    }
  }
}
