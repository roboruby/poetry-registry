// Feature voting: the browser half. The server renders every count, voted
// state and the order. A click on a row's button adds the person's vote or
// takes it back (never below zero), writes the count, aria-pressed, the
// button's name and the row's data attributes at once, re-sorts the rows by
// their counts (ties keep the order the rows were declared in) and dispatches change
// with the feature, whether it is voted and its count. A locked list or row
// does nothing.
//
// Adapted from cult-ui's feature-voting (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["item", "trigger", "count"]
  static events = ["change"]

  static values = {
    // desc, asc or none.
    sort: String,
    // Every row is locked.
    disabled: Boolean,
    // The button's name before a vote and after it, from the server.
    voteLabel: String,
    removeLabel: String
  }

  #reapply = (event) => {
    if (event.target === this.element) queueMicrotask(() => this.#sort())
  }

  connect() {
    this.element.addEventListener("turbo:morph-element", this.#reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
  }

  // A button's click: vote, or take the vote back.
  toggle(event) {
    const button = event.currentTarget
    const item = button.closest('[data-slot="cult-ui-feature-voting-item"]')
    if (!item || button.disabled || this.disabledValue || item.hasAttribute("data-disabled")) return

    const voted = !item.hasAttribute("data-voted")
    const votes = Math.max((Number(item.dataset.voteCount) || 0) + (voted ? 1 : -1), 0)
    this.#write(item, voted, votes)
    this.#sort()
    this.dispatch("change", { detail: { value: item.dataset.feature, voted, votes } })
  }

  #write(item, voted, votes) {
    set(item, "data-vote-count", String(votes))
    if (item.hasAttribute("data-voted") !== voted) item.toggleAttribute("data-voted", voted)
    for (const count of this.countTargets) {
      if (count.closest('[data-slot="cult-ui-feature-voting-item"]') === item && count.textContent !== String(votes)) {
        count.textContent = String(votes)
      }
    }
    for (const button of this.triggerTargets) {
      if (button.closest('[data-slot="cult-ui-feature-voting-item"]') !== item) continue
      set(button, "aria-pressed", String(voted))
      set(button, "data-state", voted ? "voted" : "idle")
      set(button, "aria-label", voted ? this.removeLabelValue : this.voteLabelValue)
    }
  }

  // Puts the rows in order of their counts, moving only what is out of place
  // and keeping focus on the button that had it.
  #sort() {
    if (this.sortValue !== "asc" && this.sortValue !== "desc") return

    const sign = this.sortValue === "desc" ? -1 : 1
    const rows = [...this.itemTargets].sort((a, b) => {
      const gap = sign * ((Number(a.dataset.voteCount) || 0) - (Number(b.dataset.voteCount) || 0))
      return gap || (Number(a.dataset.position) || 0) - (Number(b.dataset.position) || 0)
    })
    const parent = this.element
    const focused = document.activeElement
    let moved = false
    rows.forEach((row, index) => {
      if (parent.children[index] !== row) {
        parent.insertBefore(row, parent.children[index] || null)
        moved = true
      }
    })
    if (moved && focused && focused !== document.activeElement && parent.contains(focused)) focused.focus()
  }
}

function set(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}
