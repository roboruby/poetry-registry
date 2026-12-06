// The approval card's decision: Approve and Deny (and Escape) swap the
// question for its receipt at once and dispatch
// community--tool-ui-approval-card:confirm or :cancel for the page to act on.
//
// Adapted from tool-ui's approval-card (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["card", "receipt", "approved", "denied", "label"]
  static events = ["confirm", "cancel"]

  confirm(event) {
    event?.preventDefault()
    this.#decide(true)
  }

  cancel(event) {
    event?.preventDefault()
    this.#decide(false)
  }

  escape(event) {
    if (this.cardTarget.hidden) return
    this.cancel(event)
  }

  #decide(approved) {
    if (this.cardTarget.hidden) return
    this.cardTarget.hidden = true
    this.receiptTarget.hidden = false
    this.approvedTarget.hidden = !approved
    this.deniedTarget.hidden = approved
    this.labelTarget.textContent = approved ? "Approved" : "Denied"
    // The receipt is a status named by its label, as the original's is.
    this.receiptTarget.setAttribute("aria-label", this.labelTarget.textContent)
    this.dispatch(approved ? "confirm" : "cancel")
  }
}
