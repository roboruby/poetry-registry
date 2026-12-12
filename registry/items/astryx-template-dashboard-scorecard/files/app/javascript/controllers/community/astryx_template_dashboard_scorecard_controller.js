// The weekly business review's browser work: the comparison period and
// the demo toast. The server draws every piece the period changes once
// for each period (data-astryx-template-dashboard-scorecard-when-period):
// the line under the heading, each tile's change and each set of
// commentary. A choice shows the pieces of the chosen period and hides
// the rest. Export stamps its demo toast, one at a time, so a second
// press replaces the first, as the original's uniqueID does.
//
// Adapted from Astryx's template-dashboard-scorecard (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-dashboard-scorecard"
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static values = { id: String, period: String }

  /**
   * The period control chose a period (poetry:toggle-group:change, the
   * value in its detail).
   *
   * @param {CustomEvent} event
   */
  choose(event) {
    if (!event.target.closest(`[${DATA}-filter="period"]`)) return
    const value = event.detail?.value
    if (value == null || value === this.periodValue) return

    this.periodValue = value
    this.#show()
  }

  /**
   * Export: its demo toast, replacing one still shown.
   *
   * @param {Event} event
   */
  toast(event) {
    const key = event.currentTarget.getAttribute(`${DATA}-toast`)
    if (!key) return

    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[${DATA}-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }

  // -- internals -------------------------------------------------------------

  /** Shows the pieces drawn for the chosen period and hides the others. */
  #show() {
    for (const piece of this.element.querySelectorAll(`[${DATA}-when-period]`)) {
      const hidden = piece.getAttribute(`${DATA}-when-period`) !== this.periodValue
      if (piece.hasAttribute("hidden") !== hidden) piece.toggleAttribute("hidden", hidden)
    }
  }
}
