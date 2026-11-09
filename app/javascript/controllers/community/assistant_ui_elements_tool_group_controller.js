// The tool group's browser work: a header click flips the root's data-open,
// the header's aria-expanded and the list's hidden at once, writing only on
// change, and dispatches `toggle` { open }. A Turbo morph takes the
// server's state back from the DOM it just wrote.
//
// Adapted from @assistant-ui/elements-tool-group (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["header", "list"]

  toggle() {
    this.#show(this.element.dataset.open !== "true")
    this.dispatch("toggle", { detail: { open: this.element.dataset.open === "true" } })
  }

  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => this.#show(this.element.dataset.open === "true"))
  }

  #show(open) {
    const value = String(open)
    if (this.element.dataset.open !== value) this.element.dataset.open = value
    if (this.hasHeaderTarget && this.headerTarget.getAttribute("aria-expanded") !== value) {
      this.headerTarget.setAttribute("aria-expanded", value)
    }
    if (this.hasListTarget && this.listTarget.hidden === open) this.listTarget.hidden = !open
  }
}
