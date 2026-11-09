// The task tray's paging: every row is in the HTML, those past the first
// page hidden; "Show N more" reveals the next page at once, and closing the
// popover goes back to the first page, as the original's onOpenChange does.
// A Turbo morph puts the server's first page back, so the reader's page is
// re-applied after one.
//
// Adapted from @assistant-ui/agent-status (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["row", "more", "count"]
  static values = { pageSize: { type: Number, default: 4 } }

  connect() {
    this.onClosed = (event) => {
      if (this.#ownsPopover(event.target)) this.reset()
    }
    document.addEventListener("poetry:popover:closed", this.onClosed)
    this.reset()
  }

  disconnect() {
    document.removeEventListener("poetry:popover:closed", this.onClosed)
  }

  more() {
    this.shown += this.pageSizeValue
    this.#apply()
  }

  reset() {
    this.shown = this.pageSizeValue
    this.#apply()
  }

  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => this.#apply())
  }

  #apply() {
    this.rowTargets.forEach((row, index) => { row.hidden = index >= this.shown })
    const left = Math.max(0, this.rowTargets.length - this.shown)
    if (this.hasMoreTarget) this.moreTarget.parentElement.hidden = left === 0
    if (this.hasCountTarget) this.countTarget.textContent = String(Math.min(left, this.pageSizeValue))
  }

  // The closed event comes from the popover root that holds this list's
  // trigger (the panel itself may sit in body while open).
  #ownsPopover(root) {
    const content = this.element.closest('[data-slot="popover-content"]')
    if (!content || !content.id || !(root instanceof Element)) return false
    return root.querySelector(`[aria-controls="${CSS.escape(content.id)}"]`) !== null
  }
}
