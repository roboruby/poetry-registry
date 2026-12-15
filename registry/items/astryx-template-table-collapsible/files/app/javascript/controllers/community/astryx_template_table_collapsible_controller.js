// The connected-accounts page's browser work: Expand all and Collapse
// all, the time range, and the detail charts. Each table sorts and opens
// its rows on its own. The server draws every group open, every row
// closed and every change figure once per range
// (data-astryx-template-table-collapsible-when-range), hiding those of the
// other ranges; the controller shows the chosen range's, writes each
// Change cell's sort value for it and sends every table --resort, and
// sends each detail chart its window.
//
// Adapted from Astryx's template-table-collapsible (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.jsx as @astryxdesign/cli 0.7.23 ships it, over
// packages/core/src at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-table-collapsible"
const TICK = `${DATA}-tick`
const LIVE = "poetry--charts--live"
const STATE = "poetry--core--state"
const TABLE = '[data-slot="astryx-component-table"]'
const TOGGLE = "[data-astryx-component-table-toggle]"
// The least room, in pixels, between two date labels the axis keeps.
const MIN_TICK_GAP = 5
const WHOLE_CURRENCY = new Intl.NumberFormat("en-US", { style: "currency", currency: "USD", maximumFractionDigits: 0 })

export default class extends Controller {
  static values = { range: String, days: Object, labels: Array, words: Object }

  #observer = null

  /**
   * Marks every chart's date ticks and the Expand all label, and watches
   * each chart's size: a chart a sort has moved is laid out again here.
   */
  connect() {
    if (typeof ResizeObserver === "function") {
      this.#observer = new ResizeObserver((entries) => this.#resized(entries))
      for (const svg of this.element.querySelectorAll(`[${DATA}-plot] [data-slot="chart-svg"]`)) this.#observer.observe(svg)
    }
    for (const plot of this.element.querySelectorAll(`[${DATA}-plot]`)) this.#mark(plot)
    this.#label()
  }

  /** Stops watching the charts' sizes. */
  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
  }

  // -- groups, rows and Expand all ---------------------------------------------------

  /**
   * Expand all opens every group and every row; once everything is open
   * it reads Collapse all and closes them all.
   */
  toggleAll() {
    const open = !this.#everything()
    for (const group of this.element.querySelectorAll(`[${DATA}-group] [data-slot="collapsible"]`)) {
      if (group.hasAttribute("data-open") === open) continue
      const state = this.application.getControllerForElementAndIdentifier(group, STATE)
      if (open) state?.open()
      else state?.close()
    }
    for (const table of this.#tables()) this.#command(table, open ? "--expand-all" : "--collapse-all")
    this.#label()
  }

  /**
   * A group opened or closed (Poetry's poetry:state-change), or a row
   * (the table's expansion-change): Expand all reads again.
   */
  changed() {
    this.#label()
  }

  /** @returns {boolean} whether every group and every row is open */
  #everything() {
    const groups = [...this.element.querySelectorAll(`[${DATA}-group] [data-slot="collapsible"]`)]
    const toggles = [...this.element.querySelectorAll(`${TABLE} ${TOGGLE}`)]
    return groups.every((group) => group.hasAttribute("data-open")) &&
      toggles.every((toggle) => toggle.getAttribute("aria-expanded") === "true")
  }

  /** Writes Expand all or Collapse all on the page's button. */
  #label() {
    const button = this.element.querySelector(`[${DATA}-expand-all]`)
    const label = button?.querySelector('[data-slot="label"]') ?? button
    const words = this.wordsValue[this.#everything() ? "collapseAll" : "expandAll"]
    if (label && words && label.textContent !== words) label.textContent = words
  }

  // -- the time range ---------------------------------------------------------------

  /**
   * The range's segmented control chose a value: every change figure and
   * chart shows it, each Change cell sorts by it, and every table sorts
   * again (a table sorted by its change moves; the others stay).
   *
   * @param {CustomEvent} event - poetry:toggle-group:change
   */
  choose(event) {
    if (!event.target.closest?.(`[${DATA}-range-control]`)) return
    const value = event.detail?.value
    if (value == null || !(value in this.daysValue) || value === this.rangeValue) return

    this.rangeValue = value
    for (const piece of this.element.querySelectorAll(`[${DATA}-when-range]`)) {
      const hidden = piece.getAttribute(`${DATA}-when-range`) !== value
      if (piece.hasAttribute("hidden") !== hidden) piece.toggleAttribute("hidden", hidden)
    }
    for (const plot of this.element.querySelectorAll(`[${DATA}-plot]`)) this.#plot(plot)
    for (const table of this.#tables()) {
      for (const row of table.querySelectorAll(`tbody > tr[${DATA}-changes]`)) this.#change(row, value)
      this.#command(table, "--resort")
    }
  }

  /**
   * Writes a row's change over the range into its Change cell's sort value.
   *
   * @param {Element} row
   * @param {string} range
   */
  #change(row, range) {
    let change
    try {
      change = JSON.parse(row.getAttribute(`${DATA}-changes`))?.[range]
    } catch {
      return
    }
    const cell = [...row.cells].find((each) => each.getAttribute("data-column-key") === "change")
    if (!cell || typeof change !== "number") return
    const sortValue = String(change)
    if (cell.getAttribute("data-sort-value") !== sortValue) cell.setAttribute("data-sort-value", sortValue)
  }

  // -- the detail charts ---------------------------------------------------------------

  /**
   * A chart was laid out again (an update, or a new size): its date ticks
   * are marked again.
   *
   * @param {CustomEvent} event
   */
  mark(event) {
    const plot = event.target.closest?.(`[${DATA}-plot]`)
    if (plot && this.element.contains(plot)) this.#mark(plot)
  }

  /**
   * A chart's tooltip opened at an index: it shows that day's amount in
   * whole dollars, as the original's tooltip does.
   *
   * @param {CustomEvent} event - poetry--charts--tooltip:show
   */
  tip(event) {
    const plot = event.target.closest?.(`[${DATA}-plot]`)
    const index = event.detail?.index
    if (!plot || index == null) return

    const cents = this.#window(plot).values[index]
    const value = plot.querySelector('[data-slot="chart-tooltip-item"][data-key="value"] [data-slot="chart-tooltip-value"]')
    if (value && cents != null) value.textContent = WHOLE_CURRENCY.format(cents / 100)
  }

  /**
   * The chosen range's window of a chart's history: its values in cents,
   * and whether its move was good (a liability's fall is).
   *
   * @param {Element} plot
   * @returns {{ values: number[], up: boolean }}
   */
  #window(plot) {
    const history = JSON.parse(plot.getAttribute(`${DATA}-history`))
    const days = this.daysValue[this.rangeValue] ?? history.values.length
    const values = history.values.slice(-days)
    const delta = values[values.length - 1] - values[0]
    return { values, up: history.liability ? delta <= 0 : delta >= 0 }
  }

  /**
   * Sends a chart the chosen range's window, each day's value scaled 0 to
   * 1000 between the window's low and high; moves the reference line to
   * the day the window opened, and the tone follows the move.
   *
   * @param {Element} plot
   */
  #plot(plot) {
    const frame = plot.querySelector(`[data-controller~="${LIVE}"]`)
    if (!frame) return

    const { values, up } = this.#window(plot)
    const low = Math.min(...values)
    const span = Math.max(Math.max(...values) - low, 1)
    const scaled = (value) => Math.round(((value - low) * 1000) / span * 10) / 10
    const labels = this.labelsValue.slice(-values.length)
    const data = values.map((value, day) => ({ label: labels[day], value: scaled(value) }))

    const opened = String(1000 - scaled(values[0]))
    const line = plot.querySelector(".astryx-template-table-collapsible-baseline line")
    if (line && line.getAttribute("y1") !== opened) {
      line.setAttribute("y1", opened)
      line.setAttribute("y2", opened)
    }
    const tone = up ? "up" : "down"
    if (plot.getAttribute(`${DATA}-tone`) !== tone) plot.setAttribute(`${DATA}-tone`, tone)
    frame.dispatchEvent(new CustomEvent("poetry-chart:update", { detail: { data } }))
  }

  /**
   * Marks the five evenly spaced dates the original's axis writes (the
   * others are hidden by the block's stylesheet), keeps the first and
   * last inside the chart, and drops a middle one that would come within
   * 5px of a neighbour, as the original's axis does on a narrow chart.
   *
   * @param {Element} plot
   */
  #mark(plot) {
    const texts = [...plot.querySelectorAll('[data-slot="chart-x-axis"] text')]
    const stops = Math.min(5, texts.length)
    const ticks = new Set(stops < 2 ? [0] : Array.from({ length: stops }, (_, stop) => Math.round((stop * (texts.length - 1)) / (stops - 1))))
    texts.forEach((text, index) => {
      if (text.hasAttribute(TICK) !== ticks.has(index)) text.toggleAttribute(TICK, ticks.has(index))
    })

    const width = plot.querySelector('[data-slot="chart-svg"]')?.viewBox?.baseVal?.width
    const marked = texts.filter((text) => text.hasAttribute(TICK))
    if (!width || marked.length === 0 || marked[0].getBBox().width === 0) return

    const boxes = marked.map((text) => {
      const half = text.getBBox().width / 2
      let at = Number(text.getAttribute("x"))
      at = Math.min(Math.max(at, half), width - half)
      if (Number(text.getAttribute("x")) !== at) text.setAttribute("x", String(at))
      return { text, start: at - half, end: at + half }
    })
    const last = boxes[boxes.length - 1]
    let end = boxes[0].end
    for (const box of boxes.slice(1, -1)) {
      if (box.start >= end + MIN_TICK_GAP && box.end <= last.start - MIN_TICK_GAP) end = box.end
      else box.text.removeAttribute(TICK)
    }
  }

  /**
   * A chart's box changed size: one that is not laid out at that size is
   * laid out again. Poetry's fit controller does this too, but stops
   * watching a chart that a sort has moved.
   *
   * @param {ResizeObserverEntry[]} entries
   */
  #resized(entries) {
    for (const entry of entries) {
      const svg = entry.target
      const width = Math.round(entry.contentRect.width)
      const height = Math.round(entry.contentRect.height)
      if (!(width > 0 && height > 0)) continue

      const box = svg.viewBox?.baseVal
      if (svg.getAttribute("data-fit") === "fitted" && box?.width === width && box?.height === height) continue

      const frame = svg.closest(`[data-controller~="${LIVE}"]`)
      const live = frame && this.application.getControllerForElementAndIdentifier(frame, LIVE)
      live?.relayout({ width, height })
    }
  }

  // -- helpers -------------------------------------------------------------------

  /** @returns {Element[]} each group's table root */
  #tables() {
    return [...this.element.querySelectorAll(`[${DATA}-table] ${TABLE}`)]
  }

  /**
   * Sends a table a command.
   *
   * @param {Element} table - its root
   * @param {string} command
   */
  #command(table, command) {
    table.dispatchEvent(new CustomEvent("command", { detail: { command } }))
  }
}
