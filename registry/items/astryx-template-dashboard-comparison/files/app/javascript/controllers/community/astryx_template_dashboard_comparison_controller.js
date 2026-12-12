// The comparison dashboard's browser work: the three header filters (date
// range, segment, device) rewrite the header's supporting line and nothing
// else, as the original's do; Export stamps its demo toast, one at a time,
// so a second press replaces the first as the original's uniqueID does.
//
// Adapted from Astryx's template-dashboard-comparison (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-dashboard-comparison"
const FILTERS = ["segment", "device", "range"]
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static values = { id: String, segment: String, device: String, range: String, labels: Object }
  static targets = ["summary"]

  /**
   * A filter's selector chose a value: the supporting line is written
   * again from the chosen words. Nothing else on the page follows.
   *
   * @param {CustomEvent} event - community--astryx-component-selector:change
   */
  choose(event) {
    const filter = event.target.closest(`[${DATA}-filter]`)?.getAttribute(`${DATA}-filter`)
    const value = event.detail?.value
    if (!FILTERS.includes(filter) || value == null || this[`${filter}Value`] === value) return

    this[`${filter}Value`] = value
    this.#summarize()
  }

  /** A demo button: its toast, replacing one of its kind still showing. */
  toast(event) {
    const name = event.currentTarget.getAttribute(`${DATA}-toast`)
    if (!name) return

    const key = `${this.idValue}-${name}`
    document.querySelectorAll(`[${DATA}-toast-key="${key}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${name}`, toaster: null } }))
  }

  // -- internals -------------------------------------------------------------

  /** The segment, device and range words, joined as the original joins them. */
  #summarize() {
    if (!this.hasSummaryTarget) return

    const words = FILTERS.map((filter) => this.labelsValue[filter]?.[this[`${filter}Value`]] ?? "")
    const text = [words[0], words[1], words[2]].join(" · ")
    if (this.summaryTarget.textContent !== text) this.summaryTarget.textContent = text
  }
}
