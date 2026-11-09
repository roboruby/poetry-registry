// The task card's disclosure: the header button shows and hides the
// transcript at once, mirroring aria-expanded (the chevron turns from it in
// CSS). A Turbo morph puts the server's state back, so the reader's choice
// is re-applied after one.
//
// Adapted from @assistant-ui/elements-task-card (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["trigger", "transcript"]

  connect() {
    this.readerOpen = null
  }

  toggle() {
    if (!this.hasTriggerTarget) return
    this.readerOpen = this.triggerTarget.getAttribute("aria-expanded") !== "true"
    this.#apply(this.readerOpen)
  }

  morphed(event) {
    if (this.readerOpen === null || !this.element.contains(event.target)) return
    queueMicrotask(() => this.#apply(this.readerOpen))
  }

  #apply(open) {
    if (this.hasTriggerTarget) this.triggerTarget.setAttribute("aria-expanded", String(open))
    if (this.hasTranscriptTarget) this.transcriptTarget.hidden = !open
  }
}
