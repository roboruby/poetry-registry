// The todo list's fold. Show more unhides the folded rows (their entrance
// replays as they appear), Show less hides them again; aria-expanded, the
// root's data-expanded and the label follow. Writes only on change. The
// server's markup is the truth: a morph re-applies an expanded state.
//
// Adapted from @assistant-ui/elements-todo-list (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle"]
  static values = { more: Number }

  #expanded = false

  toggle() {
    this.#expanded = !this.#expanded
    this.#apply()
  }

  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => { if (this.#expanded) this.#apply() })
  }

  #apply() {
    const expanded = this.#expanded
    for (const row of this.element.querySelectorAll("[data-folded]")) {
      if (row.hidden === !expanded) continue
      row.hidden = !expanded
    }
    this.#set(this.element, "data-expanded", String(expanded))
    if (!this.hasToggleTarget) return
    this.#set(this.toggleTarget, "aria-expanded", String(expanded))
    const label = expanded ? "Show less" : `Show ${this.moreValue} more`
    if (this.toggleTarget.textContent !== label) this.toggleTarget.textContent = label
  }

  #set(node, name, value) {
    if (node.getAttribute(name) !== value) node.setAttribute(name, value)
  }
}
