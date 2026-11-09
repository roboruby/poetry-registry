// Flips the card to generating the moment the regenerate form submits, while
// the request goes; the server's next render replaces it. A Turbo morph of
// the root puts the flip back.
//
// Adapted from @assistant-ui/elements-image-generation (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["regenerate"]

  start() {
    this.started = true
    this.#apply()
  }

  morphed(event) {
    if (event.target === this.element) this.#apply()
  }

  #apply() {
    if (!this.started) return
    if (this.element.dataset.generating !== "true") this.element.dataset.generating = "true"
    this.regenerateTargets.forEach((button) => {
      if (button.getAttribute("aria-hidden") !== "true") button.setAttribute("aria-hidden", "true")
    })
  }
}
