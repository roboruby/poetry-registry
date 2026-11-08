// The code block's collapse: the toggle flips the root's data-collapsed
// (CSS caps the height and swaps the label) and aria-expanded, and
// dispatches community--tool-ui-code-block:toggle with { expanded }.
//
// Adapted from tool-ui's code-block (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle"]

  connect() {
    this.expanded = this.element.dataset.collapsed === "false"
    this.reapply = () => this.#reflect()
    this.element.addEventListener("turbo:morph-element", this.reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.reapply)
  }

  toggle(event) {
    event.preventDefault()
    this.expanded = !this.expanded
    this.#reflect()
    this.dispatch("toggle", { detail: { expanded: this.expanded } })
  }

  #reflect() {
    if (!this.element.hasAttribute("data-collapsed")) return

    this.element.dataset.collapsed = this.expanded ? "false" : "true"
    if (this.hasToggleTarget) this.toggleTarget.setAttribute("aria-expanded", String(this.expanded))
  }
}
