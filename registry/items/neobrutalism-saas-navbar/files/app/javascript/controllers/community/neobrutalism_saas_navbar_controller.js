// The navbar's menu below md. The menu button shows and hides the panel
// under the bar at once and flips its own aria-expanded and its name (the
// open and close labels the server hands down); the icon follows
// aria-expanded in the item's stylesheet. A click on a link in the panel
// closes it. A Turbo morph puts the server's closed markup back, so the
// state is applied again after one.
//
// Adapted from neobrutalism components' saas-navbar (MIT, Copyright (c)
// 2023 Samuel Breznjak), https://github.com/ekmas/neobrutalism-components.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle", "menu"]
  static values = { openLabel: String, closeLabel: String }

  connect() {
    this.opened = this.hasToggleTarget && this.toggleTarget.getAttribute("aria-expanded") === "true"
    this.morphQueued = false
    this.#apply()
  }

  toggle() {
    this.opened = !this.opened
    this.#apply()
  }

  close() {
    if (!this.opened) return
    this.opened = false
    this.#apply()
  }

  morphed() {
    if (this.morphQueued) return
    this.morphQueued = true
    queueMicrotask(() => {
      this.morphQueued = false
      this.#apply()
    })
  }

  #apply() {
    const open = this.opened
    if (this.hasMenuTarget && this.menuTarget.hidden === open) this.menuTarget.hidden = !open
    if (!this.hasToggleTarget) return

    const expanded = String(open)
    if (this.toggleTarget.getAttribute("aria-expanded") !== expanded) this.toggleTarget.setAttribute("aria-expanded", expanded)
    const label = open ? this.closeLabelValue : this.openLabelValue
    if (label && this.toggleTarget.getAttribute("aria-label") !== label) this.toggleTarget.setAttribute("aria-label", label)
  }
}
