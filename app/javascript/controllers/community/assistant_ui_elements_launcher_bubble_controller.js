// The launcher's disclosure: a click on the toggle flips data-open, the
// panel's hidden, the toggle's aria-expanded and aria-label and the unread
// badge at once; Escape inside the root closes it and returns focus to the
// toggle. Dispatches `toggle` with { open }. The state is re-applied after a
// Turbo morph rewrites the root.
//
// Adapted from @assistant-ui/elements-launcher-bubble (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "toggle", "badge"]

  toggle() {
    this.#set(this.element.dataset.open !== "true")
  }

  escape(event) {
    if (this.element.dataset.open !== "true") return
    event.preventDefault()
    this.#set(false)
    if (this.hasToggleTarget) this.toggleTarget.focus()
  }

  morphed(event) {
    if (event.target === this.element) this.#apply()
  }

  #set(isOpen) {
    this.element.dataset.open = String(isOpen)
    this.#apply()
    this.dispatch("toggle", { detail: { open: isOpen } })
  }

  #apply() {
    const isOpen = this.element.dataset.open === "true"
    if (this.hasPanelTarget && this.panelTarget.hidden === isOpen) this.panelTarget.hidden = !isOpen
    if (this.hasBadgeTarget && this.badgeTarget.hidden !== isOpen) this.badgeTarget.hidden = isOpen
    if (this.hasToggleTarget) {
      const label = isOpen ? "Close the assistant" : "Open the assistant"
      if (this.toggleTarget.getAttribute("aria-expanded") !== String(isOpen)) this.toggleTarget.setAttribute("aria-expanded", String(isOpen))
      if (this.toggleTarget.getAttribute("aria-label") !== label) this.toggleTarget.setAttribute("aria-label", label)
    }
  }
}
