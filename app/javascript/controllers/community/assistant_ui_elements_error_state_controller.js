// Shows the Retrying view the moment the Retry form submits, while the
// request goes; the server's next render replaces it. A Turbo morph of the
// root puts the swap back.
//
// Adapted from @assistant-ui/elements-error-state (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["errorView", "retryingView"]

  retry() {
    this.swapped = true
    this.#apply()
  }

  morphed(event) {
    if (event.target === this.element) this.#apply()
  }

  #apply() {
    if (!this.swapped) return
    if (this.element.dataset.state !== "retrying") this.element.dataset.state = "retrying"
    if (this.element.getAttribute("role") !== "status") this.element.setAttribute("role", "status")
    this.errorViewTargets.forEach((view) => { if (!view.hidden) view.hidden = true })
    this.retryingViewTargets.forEach((view) => { if (view.hidden) view.hidden = false })
  }
}
