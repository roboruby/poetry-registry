// The connected-accounts page's browser work: sorting each table by a
// heading, opening a row's detail panel, Expand all and Collapse all, and
// the time range. The server draws every group open, every row closed and
// every change figure once per range (data-astryx-template-table-collapsible-when-range),
// hiding those of the other ranges; the controller shows the chosen
// range's, sends each detail chart its window, and sorts a table again
// when its order follows the change.
//
// Sorting is the original's sortable plugin: a press on a heading's label
// or its Sort button cycles that column ascending, descending and back to
// the rows' own order, ties kept in that order. The table's state is
// data-astryx-template-table-collapsible-sort-key and -sort-direction on
// the element naming the table; each heading's sort row carries
// data-direction, its cell aria-sort, and its hidden description what the
// next press does. The rows carry their sort values as JSON
// (data-astryx-template-table-collapsible-row), and a row's detail panel
// moves with it.
//
// Adapted from Astryx's template-table-collapsible (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.jsx as @astryxdesign/cli 0.7.23 ships it, with
// packages/core/src/Table/plugins/sortable/useTableSortable.tsx,
// useTableSortableState.tsx and plugins/rowExpansion/useTableRowExpansion.tsx
// at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-table-collapsible"
const TICK = `${DATA}-tick`
const LIVE = "poetry--charts--live"
const STATE = "poetry--core--state"
// The least room, in pixels, between two date labels the axis keeps.
const MIN_TICK_GAP = 5
// Each direction's next, the original's cycle with the unsorted state.
const SORT_NEXT = { none: "ascending", ascending: "descending", descending: "none" }
const SORT_WORD = { ascending: "sortAscending", descending: "sortDescending", none: "sortClear" }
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

  // -- sorting ------------------------------------------------------------------

  /**
   * A press on a sortable heading's sort row (its label or its Sort
   * button): the column's next direction, then the rows in that order.
   *
   * @param {Event} event
   */
  sort(event) {
    const control = event.target.closest(`[${DATA}-sort]`)
    const table = control?.closest(`[${DATA}-table]`)
    if (!table) return

    const key = control.getAttribute(`${DATA}-sort`)
    const current = table.getAttribute(`${DATA}-sort-key`) === key ? table.getAttribute(`${DATA}-sort-direction`) : null
    const next = SORT_NEXT[current ?? "none"]
    if (next === "none") {
      table.removeAttribute(`${DATA}-sort-key`)
      table.removeAttribute(`${DATA}-sort-direction`)
    } else {
      table.setAttribute(`${DATA}-sort-key`, key)
      table.setAttribute(`${DATA}-sort-direction`, next)
    }
    this.#sortRows(table)
    this.#sortHeadings(table)
  }

  /**
   * Puts a table's rows in its sort's order, each detail panel after its
   * row; with no sort, in their own order. Moves nothing when the order
   * holds.
   *
   * @param {Element} table - the element naming the table
   */
  #sortRows(table) {
    const body = table.querySelector("tbody")
    if (!body) return

    const key = table.getAttribute(`${DATA}-sort-key`)
    const sign = table.getAttribute(`${DATA}-sort-direction`) === "descending" ? -1 : 1
    const rows = [...body.querySelectorAll(`:scope > tr[${DATA}-row]`)]
    const entries = rows.map((row) => ({
      row,
      panel: row.nextElementSibling?.hasAttribute(`${DATA}-panel`) ? row.nextElementSibling : null,
      values: JSON.parse(row.getAttribute(`${DATA}-row`))
    }))
    const ordered = [...entries].sort((a, b) => {
      const order = key ? this.#sortCompare(a.values, b.values, key) * sign : 0
      return order || a.values.index - b.values.index
    })
    if (ordered.every((entry, index) => entry.row === rows[index])) return

    for (const { row, panel } of ordered) {
      body.append(row)
      if (panel) body.append(panel)
    }
  }

  /**
   * The original's comparators: text by the locale's order, figures by
   * size, and the change by its percent over the chosen range.
   *
   * @param {Object} a - one row's sort values
   * @param {Object} b - the other's
   * @param {string} key - the sort key
   * @returns {number}
   */
  #sortCompare(a, b, key) {
    const left = key === "change" ? a.change?.[this.rangeValue] : a[key]
    const right = key === "change" ? b.change?.[this.rangeValue] : b[key]
    if (typeof left === "string" && typeof right === "string") return left.localeCompare(right)
    return (Number(left) || 0) - (Number(right) || 0)
  }

  /**
   * Shows a table's sort on its headings: the direction on each sort row
   * (its glyph), aria-sort on the sorted cell, and on every button the
   * words of what its next press does.
   *
   * @param {Element} table - the element naming the table
   */
  #sortHeadings(table) {
    const key = table.getAttribute(`${DATA}-sort-key`)
    const direction = table.getAttribute(`${DATA}-sort-direction`)
    for (const control of table.querySelectorAll(`[${DATA}-sort]`)) {
      const own = key != null && control.getAttribute(`${DATA}-sort`) === key ? direction : null
      if (own) control.setAttribute("data-direction", own)
      else control.removeAttribute("data-direction")

      const cell = control.closest("th")
      if (own) cell?.setAttribute("aria-sort", own)
      else cell?.removeAttribute("aria-sort")

      const next = control.querySelector("[id][hidden]")
      const words = this.wordsValue[SORT_WORD[SORT_NEXT[own ?? "none"]]]
      if (next && words && next.textContent !== words) next.textContent = words
    }
  }

  // -- rows and groups ------------------------------------------------------------

  /**
   * A row's toggle: opens or closes its detail panel.
   *
   * @param {Event} event
   */
  toggle(event) {
    const button = event.target.closest(`[${DATA}-toggle]`)
    const row = button?.closest("tr")
    if (!row) return

    this.#expand(row, button.getAttribute("aria-expanded") !== "true")
    this.#label()
  }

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
    for (const row of this.element.querySelectorAll(`tr[${DATA}-row]`)) this.#expand(row, open)
    this.#label()
  }

  /**
   * A group opened or closed (Poetry's poetry:state-change): Expand all
   * reads again.
   */
  changed() {
    this.#label()
  }

  /**
   * Opens or closes a row's detail panel: the panel takes the row's rule,
   * and the toggle says what its next press does.
   *
   * @param {Element} row
   * @param {boolean} open
   */
  #expand(row, open) {
    const button = row.querySelector(`[${DATA}-toggle]`)
    const panel = row.nextElementSibling?.hasAttribute(`${DATA}-panel`) ? row.nextElementSibling : null
    if (!button || !panel || (button.getAttribute("aria-expanded") === "true") === open) return

    button.setAttribute("aria-expanded", String(open))
    button.setAttribute("aria-label", this.wordsValue[open ? "collapseRow" : "expandRow"])
    row.toggleAttribute(`${DATA}-expanded`, open)
    panel.toggleAttribute("hidden", !open)
  }

  /** @returns {boolean} whether every group and every row is open */
  #everything() {
    const groups = [...this.element.querySelectorAll(`[${DATA}-group] [data-slot="collapsible"]`)]
    const toggles = [...this.element.querySelectorAll(`[${DATA}-toggle]`)]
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
   * chart shows it, and a table sorted by its change sorts again.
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
    for (const table of this.element.querySelectorAll(`[${DATA}-table][${DATA}-sort-key="change"]`)) this.#sortRows(table)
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
}
