// The diff viewer's Show all / Show less toggle for one long file: flips
// data-collapsed on the file (CSS hides the rows past max_collapsed_lines
// and swaps the label off it) and the toggle's aria-expanded, at once, and
// dispatches community--assistant-ui-diff-viewer:toggle with { expanded }.
// A Turbo morph puts the server's attributes back, so the state is
// re-applied after one.
//
// Adapted from assistant-ui's diff-viewer (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle"]
  static events = ["toggle"]

  connect() {
    this.expanded = false
    this.reapply = () => queueMicrotask(() => this.apply())
    this.element.addEventListener("turbo:morph-element", this.reapply)
    this.apply()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.reapply)
  }

  toggle(event) {
    event.preventDefault()
    this.expanded = !this.expanded
    this.apply()
    this.dispatch("toggle", { detail: { expanded: this.expanded } })
  }

  apply() {
    this.element.toggleAttribute("data-collapsed", !this.expanded)
    if (this.hasToggleTarget) this.toggleTarget.setAttribute("aria-expanded", String(this.expanded))
  }
}
