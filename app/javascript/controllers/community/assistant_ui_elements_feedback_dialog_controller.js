// Shows the thank-you line the moment the feedback form is submitted: copies
// the thanks template into the already-mounted live region (so a screen
// reader announces it), hides the open part and flips the root's data-sent.
// The form still posts; the server answers with the sent: true card. A Turbo
// morph that brings the open card back is put right again.
//
// Adapted from @assistant-ui/elements-feedback-dialog (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["status", "open", "thanks"]

  submitted(event) {
    if (!this.hasOpenTarget || !this.openTarget.contains(event.target)) return
    this.sentHere = true
    this.#show()
  }

  morphed(event) {
    if (event.target !== this.element) return
    if (this.sentHere && this.element.dataset.sent !== "true") this.#show()
  }

  #show() {
    if (!this.hasStatusTarget || !this.hasThanksTarget) return
    if (this.element.dataset.sent !== "true") this.element.dataset.sent = "true"
    if (this.statusTarget.children.length === 0) {
      this.statusTarget.replaceChildren(this.thanksTarget.content.cloneNode(true))
    }
    this.statusTarget.className = "flex items-center gap-2.5"
    if (this.hasOpenTarget) this.openTarget.style.display = "none"
  }
}
