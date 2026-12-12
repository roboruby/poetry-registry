// The cohort-funnel dashboard's browser work: the segment, the funnel
// window, the funnel's hover card and the Export toast. The server draws
// every piece a filter changes once for each state it can take, each
// naming the value it shows for
// (data-astryx-template-dashboard-cohort-funnel-when-segment and
// -when-window); a choice shows the pieces whose values hold and hides
// the rest. The funnel is live: a segment sends it that segment's bars,
// as the original's funnel does. A bar's hover card takes the original's
// words for the bar, from the server, in place of the chart's own row.
// The funnel's value axis drops the ticks that would crowd, as the
// original's does on a narrow chart. Export stamps its demo toast, one
// at a time.
//
// Adapted from Astryx's template-dashboard-cohort-funnel (MIT, Copyright
// (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const FILTERS = ["segment", "window"]
const DATA = "data-astryx-template-dashboard-cohort-funnel"
const WHEN = FILTERS.map((filter) => `[${DATA}-when-${filter}]`).join(", ")
const LIVE = "poetry--charts--live"
const TOAST = "poetry--core--toast"
const CROWDED = `${DATA}-crowded`
// The least room, in pixels, between two value ticks the axis writes.
const MIN_TICK_GAP = 5

export default class extends Controller {
  static values = { id: String, segment: String, window: String, funnel: Object }

  /** Thins the funnel's value axis for the width the page gives it. */
  connect() {
    this.#thin()
  }

  /**
   * A chart was laid out again at a new size: the funnel's value axis is
   * thinned again.
   */
  mark() {
    this.#thin()
  }

  /**
   * A filter's control chose a value: the segmented control's
   * poetry:toggle-group:change or the selector's change, each carrying
   * the value in its detail.
   *
   * @param {CustomEvent} event
   */
  choose(event) {
    const filter = event.target.closest(`[${DATA}-filter]`)?.getAttribute(`${DATA}-filter`)
    const value = event.detail?.value
    if (!FILTERS.includes(filter) || value == null || this[`${filter}Value`] === value) return

    this[`${filter}Value`] = value
    this.#show()
    if (filter === "segment") {
      this.#plot()
      this.#thin()
    }
  }

  /**
   * The funnel's hover card opened on a bar: its rows read the bar's
   * users and share of the top, then its share of the step before.
   *
   * @param {CustomEvent} event - poetry--charts--tooltip:show, detail.index the bar
   */
  tip(event) {
    const chart = event.target.closest(`[${DATA}-chart]`)
    if (chart?.getAttribute(`${DATA}-chart`) !== "funnel") return

    const lines = this.funnelValue[this.segmentValue]?.tips?.[event.detail?.index]
    const row = chart.querySelector('[data-slot="chart-tooltip-item"]')
    if (!lines || !row) return

    this.#write(row.querySelector('[data-slot="chart-tooltip-name"]'), lines[0])
    this.#write(row.querySelector('[data-slot="chart-tooltip-value"]'), lines[1] ?? "")
  }

  /**
   * A demo button: its toast, replacing one of its kind still showing, as
   * the original's uniqueID does.
   *
   * @param {Event} event
   */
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

  /**
   * Shows the pieces drawn for the chosen filters and hides the rest. The
   * hidden attribute, not the property, so any element takes it.
   */
  #show() {
    const chosen = { segment: this.segmentValue, window: this.windowValue }
    for (const piece of this.element.querySelectorAll(WHEN)) {
      const shown = FILTERS.every((filter) => {
        const value = piece.getAttribute(`${DATA}-when-${filter}`)
        return value == null || value === chosen[filter]
      })
      if (piece.hasAttribute("hidden") === shown) piece.toggleAttribute("hidden", !shown)
    }
  }

  /** Sends the funnel the chosen segment's bars. */
  #plot() {
    const rows = this.funnelValue[this.segmentValue]?.rows
    const frame = this.element.querySelector(`[${DATA}-chart="funnel"] [data-controller~="${LIVE}"]`)
    if (!rows || !frame) return

    frame.dispatchEvent(new CustomEvent("poetry-chart:update", { detail: { data: rows } }))
  }

  /**
   * The original's axis keeps its last tick and walks back from it,
   * dropping a tick whose words would come within 5px of the next one
   * kept or leave the chart. A dropped tick keeps its place, unseen.
   */
  #thin() {
    const chart = this.element.querySelector(`[${DATA}-chart="funnel"]`)
    const frame = chart?.querySelector('[data-slot="chart-svg"]')?.getBoundingClientRect()
    const row = chart?.querySelector(`[${DATA}-when-segment="${this.segmentValue}"]:not([hidden])`)
    if (!frame?.width || !row) return

    const ticks = Array.from(row.children).reverse()
    let end = frame.right
    ticks.forEach((tick, index) => {
      const words = document.createRange()
      words.selectNodeContents(tick)
      const half = words.getBoundingClientRect().width / 2
      const at = tick.getBoundingClientRect().left
      const kept = index === 0 || (at - half >= frame.left && at + half <= end)
      if (kept) end = at - half - MIN_TICK_GAP
      if (tick.hasAttribute(CROWDED) === kept) tick.toggleAttribute(CROWDED, !kept)
    })
  }

  /**
   * Writes an element's text when it differs.
   *
   * @param {Element|null} element
   * @param {string} words
   */
  #write(element, words) {
    if (element && element.textContent !== words) element.textContent = words
  }
}
