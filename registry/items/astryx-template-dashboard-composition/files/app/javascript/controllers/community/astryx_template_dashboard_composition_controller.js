// The portfolio dashboard's browser work: the time-range menu relabels its
// own button with the chosen row's words, as the original's does, and
// changes nothing else on the page; View more stamps its demo toast, one at
// a time, so a second press replaces the first as the original's uniqueID
// does; the area chart's hover card reads its value as dollars.
//
// Adapted from Astryx's template-dashboard-composition (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-dashboard-composition"
const TOAST = "poetry--core--toast"
const PORTFOLIO = "astryx-template-dashboard-composition-portfolio"

export default class extends Controller {
  static values = { id: String, offset: Number }
  static targets = [ "rangeLabel" ]

  /**
   * A menu row of this block was chosen (Poetry's select, bridged home from
   * the open panel): the button takes the row's words.
   *
   * @param {CustomEvent} event - poetry:menu:select
   */
  choose(event) {
    const range = event.detail?.item?.getAttribute(`${DATA}-range`)
    if (!range || !this.hasRangeLabelTarget) return

    if (this.rangeLabelTarget.textContent !== range) this.rangeLabelTarget.textContent = range
  }

  /**
   * The area chart's hover card opened on a day: its value is written as
   * dollars.
   *
   * Wired to poetry--charts--tooltip:show.
   */
  tip() {
    const value = this.element.querySelector(`.${PORTFOLIO} [data-slot='chart-tooltip-item'][data-key='value'] [data-slot='chart-tooltip-value']`)
    if (!value) return

    const number = Number(value.textContent.replace(/[^0-9.-]/g, ""))
    if (!Number.isFinite(number) || value.textContent.startsWith("$")) return

    value.textContent = (number + this.offsetValue).toLocaleString("en-US", { style: "currency", currency: "USD", maximumFractionDigits: 0 })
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
}
