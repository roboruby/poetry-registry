// Metadata list: the Show more button shows the items the server rendered
// hidden past max_items:, turns to Show less and says it is expanded; a
// second press hides them again. Focus stays on the button, which stays
// where it is. A Turbo morph puts the server's collapsed markup back, so
// the controller writes its own state again after one.
//
// Adapted from Astryx's MetadataList (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/MetadataList/MetadataList.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["row", "toggle"]
  static values = {
    // The button's words while the rest is hidden, and while it shows.
    moreLabel: String,
    lessLabel: String
  }

  #expanded = false
  #morphing = false

  /** Reads the state the server rendered (collapsed). */
  connect() {
    this.#expanded = this.hasToggleTarget && this.toggleTarget.getAttribute("aria-expanded") === "true"
    this.#apply()
  }

  /** click on the button: shows or hides the rest. */
  toggle() {
    this.#expanded = !this.#expanded
    this.#apply()
  }

  /** turbo:morph-element: writes the state again once the morph is done. */
  morphed() {
    if (this.#morphing) return

    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (this.element.isConnected) this.#apply()
    })
  }

  /** Writes the rows' hidden, the button's state and words, each only when it changes. */
  #apply() {
    const expanded = this.#expanded
    for (const row of this.rowTargets) {
      if (row.hidden === expanded) row.hidden = !expanded
    }
    if (!this.hasToggleTarget) return

    const toggle = this.toggleTarget
    const state = String(expanded)
    if (toggle.getAttribute("aria-expanded") !== state) toggle.setAttribute("aria-expanded", state)
    const words = expanded ? this.lessLabelValue : this.moreLabelValue
    if (words && toggle.textContent !== words) toggle.textContent = words
  }
}
