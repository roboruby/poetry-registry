// The alert-rail dashboard's browser work: the time window, the
// environment and the region. The server draws every piece a filter
// changes once for each state it can take, each naming the values it
// shows for (data-astryx-template-dashboard-alert-rail-when-window,
// -when-environment, -when-region, space-separated); a choice shows the
// pieces whose values all hold and hides the rest, recounts each group's
// shown rows into its count and shows its empty state when none is left.
// The two charts are live: a window or an environment sends each its
// rows, built from the server's samples for the window and scaled to
// the environment, as the original's chart cards do. After every layout
// it marks the time axis's ticks for the window and writes the value
// axis's unit, which a live chart cannot format.
//
// Adapted from Astryx's template-dashboard-alert-rail (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const FILTERS = ["window", "environment", "region"]
const DATA = "data-astryx-template-dashboard-alert-rail"
const WHEN = FILTERS.map((filter) => `[${DATA}-when-${filter}]`).join(", ")
const TICK = `${DATA}-tick`
const LIVE = "poetry--charts--live"
// The least room, in pixels, between two time labels the axis writes.
const MIN_TICK_GAP = 5

export default class extends Controller {
  static values = { window: String, environment: String, region: String, series: Object, charts: Object }

  /** Marks the server's charts for the chosen window. */
  connect() {
    for (const chart of this.element.querySelectorAll(`[${DATA}-chart]`)) this.#mark(chart)
  }

  /**
   * A filter's control chose a value: the segmented control's
   * poetry:toggle-group:change or a selector's change, each carrying the
   * value in its detail.
   *
   * @param {CustomEvent} event
   */
  choose(event) {
    const filter = event.target.closest(`[${DATA}-filter]`)?.getAttribute(`${DATA}-filter`)
    const value = event.detail?.value
    if (!FILTERS.includes(filter) || value == null || this[`${filter}Value`] === value) return

    this[`${filter}Value`] = value
    this.#show()
    if (filter !== "region") this.#plot()
  }

  /**
   * A chart was laid out again (an update, or a new size): its ticks and
   * axis unit are written again.
   *
   * @param {CustomEvent} event
   */
  mark(event) {
    const chart = event.target.closest(`[${DATA}-chart]`)
    if (chart && this.element.contains(chart)) this.#mark(chart)
  }

  // -- internals -------------------------------------------------------------

  /**
   * Shows the pieces drawn for the chosen filters, then each group's count
   * and empty state. The hidden attribute, not the property: a sparkline
   * is an SVG element, which has no hidden property.
   */
  #show() {
    const chosen = { window: this.windowValue, environment: this.environmentValue, region: this.regionValue }
    for (const piece of this.element.querySelectorAll(WHEN)) {
      const shown = FILTERS.every((filter) => {
        const values = piece.getAttribute(`${DATA}-when-${filter}`)
        return values == null || values.split(" ").includes(chosen[filter])
      })
      this.#hide(piece, !shown)
    }

    const counts = {}
    for (const item of this.element.querySelectorAll(`[${DATA}-item]`)) {
      const group = item.getAttribute(`${DATA}-item`)
      counts[group] = (counts[group] ?? 0) + (item.hasAttribute("hidden") ? 0 : 1)
    }
    for (const count of this.element.querySelectorAll(`[${DATA}-count]`)) {
      const words = String(counts[count.getAttribute(`${DATA}-count`)] ?? 0)
      if (count.textContent !== words) count.textContent = words
    }
    for (const empty of this.element.querySelectorAll(`[${DATA}-empty]`)) {
      this.#hide(empty, (counts[empty.getAttribute(`${DATA}-empty`)] ?? 0) > 0)
    }
  }

  /** Sets or drops an element's hidden attribute, only when it changes. */
  #hide(element, hidden) {
    if (element.hasAttribute("hidden") !== hidden) element.toggleAttribute("hidden", hidden)
  }

  /** Sends each chart the rows of the chosen window, scaled to the chosen environment. */
  #plot() {
    const samples = this.seriesValue[this.windowValue]
    if (!samples) return

    for (const [name, chart] of Object.entries(this.chartsValue)) {
      const frame = this.element.querySelector(`[${DATA}-chart="${name}"] [data-controller~="${LIVE}"]`)
      if (!frame) continue

      const scale = chart.scale?.[this.environmentValue] ?? 1
      const data = samples.label.map((label, index) => {
        const row = { label }
        for (const key of chart.keys) row[key] = Math.round(samples[key][index] * scale)
        return row
      })
      frame.dispatchEvent(new CustomEvent("poetry-chart:update", { detail: { data } }))
    }
  }

  /**
   * Marks the time axis's labels at the window's tick indexes (the others
   * are hidden by the block's stylesheet), drops the ones that would
   * crowd, and writes the value axis's unit after each figure.
   *
   * @param {Element} chart - the element naming the chart
   */
  #mark(chart) {
    const ticks = new Set(this.seriesValue[this.windowValue]?.ticks ?? [])
    chart.querySelectorAll('[data-slot="chart-x-axis"] text').forEach((text, index) => {
      if (text.hasAttribute(TICK) !== ticks.has(index)) text.toggleAttribute(TICK, ticks.has(index))
    })
    this.#thin(chart)

    const unit = this.chartsValue[chart.getAttribute(`${DATA}-chart`)]?.axisUnit
    if (!unit) return
    for (const text of chart.querySelectorAll('[data-slot="chart-y-axis"] text')) {
      if (!text.textContent.endsWith(unit)) text.textContent += unit
    }
  }

  /**
   * The original's axis drops a tick label that would come within 5px of
   * the next one kept, walking back from the last, which always stays,
   * and keeps none that would leave the chart. A narrow chart writes
   * fewer times, as the original's does.
   *
   * @param {Element} chart - the element naming the chart
   */
  #thin(chart) {
    const width = chart.querySelector('[data-slot="chart-svg"]')?.viewBox?.baseVal?.width
    if (!width) return

    const marked = Array.from(chart.querySelectorAll(`[data-slot="chart-x-axis"] text[${TICK}]`)).reverse()
    let end = width
    marked.forEach((text, index) => {
      const half = text.getBBox().width / 2
      const at = index === 0 ? Math.min(Number(text.getAttribute("x")), width - half) : Number(text.getAttribute("x"))
      if (index === 0 || (at - half >= 0 && at + half <= end)) end = at - half - MIN_TICK_GAP
      else text.removeAttribute(TICK)
    })
  }
}
