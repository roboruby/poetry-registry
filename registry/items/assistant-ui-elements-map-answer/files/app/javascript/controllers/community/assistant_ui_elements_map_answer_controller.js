// Marks a place at once when a pin or row is clicked: sets data-active and
// aria-current on every pin and row by id, then dispatches select with
// { id }. Writes only when the id changes. The server's active-id value is
// re-applied after a Turbo morph.
//
// Adapted from @assistant-ui/elements-map-answer (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { activeId: String }

  connect() {
    this.current = null
    this.#apply(this.activeIdValue)
  }

  pick(event) {
    const id = event.currentTarget.dataset.pinId
    if (id === undefined) return
    const changed = id !== this.current
    this.#apply(id)
    if (changed) this.dispatch("select", { detail: { id } })
  }

  morphed(event) {
    if (event.target !== this.element) return
    this.current = null
    this.#apply(this.activeIdValue)
  }

  #apply(id) {
    if (id === this.current) return
    this.current = id
    this.element.querySelectorAll("[data-pin-id]").forEach((node) => {
      const on = node.dataset.pinId === id
      const next = String(on)
      if (node.dataset.active !== next) node.dataset.active = next
      if (on) {
        if (node.getAttribute("aria-current") !== "true") node.setAttribute("aria-current", "true")
      } else if (node.hasAttribute("aria-current")) {
        node.removeAttribute("aria-current")
      }
    })
  }
}
