// The thread list's browser work. Submitting a row's select form marks that
// row active at once (data-active on every row, aria-current on every
// select button), writing only what changes; a failed submit puts the
// server's state back. The server's re-render is the truth.
//
// Adapted from @assistant-ui/elements-thread-list (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["row", "select"]

  #previous = null

  submitted(event) {
    const row = event.target.closest?.('[data-slot="assistant-ui-elements-thread-list-row"]')
    if (!row || !this.rowTargets.includes(row)) return
    this.#previous = this.rowTargets.findIndex((r) => r.dataset.active === "true")
    this.#activate(this.rowTargets.indexOf(row))
  }

  finished(event) {
    if (this.#previous === null) return
    const failed = event.detail && event.detail.success === false
    const previous = this.#previous
    this.#previous = null
    if (failed) this.#activate(previous)
  }

  morphed(event) {
    if (event.target !== this.element) return
    this.#previous = null
  }

  #activate(index) {
    this.rowTargets.forEach((row, i) => {
      const active = String(i === index)
      if (row.dataset.active !== active) row.dataset.active = active
      const button = row.querySelector('[data-slot="assistant-ui-elements-thread-list-select"]')
      if (!button) return
      if (i === index) {
        if (button.getAttribute("aria-current") !== "true") button.setAttribute("aria-current", "true")
      } else if (button.hasAttribute("aria-current")) {
        button.removeAttribute("aria-current")
      }
    })
  }
}
