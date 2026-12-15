// Overflow list: fits the host's items into the row's width (or its
// parent's), up to max_visible_items and across max_rows rows, and hides
// the rest from the end or the start. The indicator shows while anything
// is hidden, its count spans read the hidden count, and the menu rows that
// stand for an item show only while that item is hidden. Each change of
// the hidden set dispatches overflow-change with { indexes }; nothing is
// dispatched while nothing has been hidden.
//
// A count span holds no text: its words are drawn from an attribute this
// controller rewrites, so the page's text is the same whatever the row
// hides. The button or link round a count is named with its words, the
// count drawn in, unless the host gave it a name of its own.
//
// It measures on connect, a frame after the row or its parent resizes (so
// a fold never resizes what the observer is reporting), once the page's
// fonts load, and after a Turbo morph. To measure, it shows every item and
// the indicator at its widest count, reads their widths and puts the
// result in place within one task, so nothing paints in between.
//
// Adapted from Astryx's OverflowList and useOverflow (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/OverflowList/OverflowList.tsx, hooks/useOverflow.ts and
// hooks/computeOverflow.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const INDEX = "data-astryx-component-overflow-list-index"
const TEMPLATE = "data-astryx-component-overflow-list-template"
// The words a count span draws.
const TEXT = "data-astryx-component-overflow-list-text"
// Marks a row this controller disabled, so showing it again enables only
// the rows it disabled.
const HELD = "data-astryx-component-overflow-list-held"
// Marks a control this controller named, so a name the host gave stays.
const NAMED = "data-astryx-component-overflow-list-named"
// A control round a count, which takes its words as its name.
const CONTROL = 'button, a[href], [role="button"], [role="link"]'
const COUNT = "%{count}"
const FLOOR = "--astryx-component-overflow-list-floor"
const PREFERRED = "--astryx-component-overflow-list-preferred"
const MAX_HEIGHT = "--astryx-component-overflow-list-max-height"

const sum = (widths) => widths.reduce((total, width) => total + width, 0)
const span = (widths, gap) => sum(widths) + gap * Math.max(0, widths.length - 1)
const clamp = (value, min, max) => Math.max(Math.min(value, max), min)
const range = (from, to) => Array.from({ length: Math.max(0, to - from) }, (_, offset) => from + offset)

// How many items fit one line, reserving the indicator's width beside
// every item but the last.
function singleLineFit(widths, gap, available, indicator, floor, ceiling) {
  if (widths.length <= ceiling && span(widths, gap) <= available) return widths.length

  let total = 0
  let count = 0
  for (let index = 0; index < widths.length; index++) {
    if (count >= ceiling) break

    const candidate = total + widths[index] + (index > 0 ? gap : 0)
    const last = index === widths.length - 1
    const reserve = last ? 0 : indicator + (count > 0 || indicator > 0 ? gap : 0)
    if (candidate + reserve > available && count >= floor) break

    total = candidate
    count++
  }
  return count
}

// Packs items into rows of the available width, keeping the indicator's
// width free on the last allowed row.
function packRows(widths, gap, available, reserveWidth, maxRows) {
  let placed = 0
  let row = 1
  let rowWidth = 0
  for (let index = 0; index < widths.length; index++) {
    const first = rowWidth === 0
    const candidate = first ? widths[index] : rowWidth + gap + widths[index]
    const reserve = row === maxRows && reserveWidth > 0 ? reserveWidth + gap : 0
    if (candidate + reserve <= available) {
      rowWidth = candidate
      placed++
      continue
    }
    if (first) {
      // An item wider than the row has the row alone, unless it cannot sit
      // beside the indicator on the last row.
      if (reserve > 0) break

      rowWidth = candidate
      placed++
      continue
    }
    if (row >= maxRows) break

    row++
    rowWidth = 0
    index--
  }
  return placed
}

function multiRowFit(widths, gap, available, indicator, maxRows) {
  if (widths.length === 0) return 0
  if (packRows(widths, gap, available, 0, maxRows) === widths.length) return widths.length

  return packRows(widths, gap, available, indicator, maxRows)
}

// The row folded as far as it folds (the kept items and the indicator), and
// unfolded to every item it may show, for its minimum and preferred widths.
function inlineBounds(widths, indicator, gap, floor, ceiling, end) {
  const pick = (count) => (end ? widths.slice(0, count) : widths.slice(widths.length - count))
  const kept = pick(floor)
  const collapsed = floor < widths.length ? span(kept, gap) + (kept.length > 0 ? gap : 0) + indicator : span(widths, gap)
  const allowed = pick(Math.max(floor, ceiling))
  const capped = allowed.length < widths.length && indicator > 0
  const rendered = span(allowed, gap) + (capped ? (allowed.length > 0 ? gap : 0) + indicator : 0)
  return { collapsed: Math.ceil(collapsed), rendered }
}

function isFlexRow(parent) {
  if (!parent) return false

  const style = getComputedStyle(parent)
  return (style.display === "flex" || style.display === "inline-flex") && style.flexDirection.startsWith("row")
}

export default class extends Controller {
  static targets = ["item", "overflow", "count", "row"]
  static values = {
    // Items always shown, and at most shown (absent: no cap).
    minVisible: Number,
    maxVisible: Number,
    // Rows the items wrap across before collapsing; 1 is one line.
    maxRows: { type: Number, default: 1 },
    // "end" hides the last items, "start" the first.
    collapseFrom: { type: String, default: "end" },
    // Whether the parent's width is the room to fit.
    observeParent: Boolean
  }

  #observer = null
  #frame = 0
  #reported = "[]"

  /** Measures at once, then follows the row's and its parent's size. */
  connect() {
    this.#measure()
    this.#observer = new ResizeObserver(() => this.#schedule())
    this.#observer.observe(this.element)
    if (this.element.parentElement) this.#observer.observe(this.element.parentElement)
    document.fonts?.ready.then(() => this.#schedule())
  }

  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
    if (this.#frame) cancelAnimationFrame(this.#frame)
    this.#frame = 0
  }

  /** An item added or removed (a stream, a morph) measures again. */
  itemTargetConnected() {
    this.#schedule()
  }

  itemTargetDisconnected() {
    this.#schedule()
  }

  /** turbo:morph-element: the server's attributes are back, so measure again. */
  morphed() {
    this.#schedule()
  }

  #schedule() {
    if (this.#frame) return

    this.#frame = requestAnimationFrame(() => {
      this.#frame = 0
      if (this.element.isConnected) this.#measure()
    })
  }

  #measure() {
    const list = this.element
    const items = this.itemTargets
    const count = items.length
    if (count === 0) return

    const indicator = this.hasOverflowTarget ? this.overflowTarget : null
    const style = getComputedStyle(list)
    const px = (value) => Number.parseFloat(value) || 0
    const chrome = px(style.paddingLeft) + px(style.paddingRight) + px(style.borderLeftWidth) + px(style.borderRightWidth)
    const box = list.getBoundingClientRect()
    // A row under a transform (a panel scaling in) is read at its layout size.
    const ratio = list.offsetWidth > 0 ? box.width / list.offsetWidth : 1
    const scale = Math.abs(ratio - 1) > 0.01 ? ratio : 1
    const width = (element) => element.getBoundingClientRect().width / scale

    // The room, read before anything is shown for measuring.
    let available
    if (this.observeParentValue && list.parentElement) {
      const parent = list.parentElement
      const parentStyle = getComputedStyle(parent)
      available = parent.clientWidth - px(parentStyle.paddingLeft) - px(parentStyle.paddingRight)
    } else {
      // Layout snaps widths to fractions of a pixel; the allowance keeps a
      // row at its own published width holding every item.
      available = box.width / scale - chrome + 0.05
    }

    // Every item, and the indicator at its widest count, for one reading.
    for (const item of items) if (item.hidden) item.hidden = false
    if (indicator?.hidden) indicator.hidden = false
    this.#writeCount(count)
    const gap = px(style.columnGap)
    const widths = items.map(width)
    const rowHeight = Math.max(0, ...items.map((item) => item.offsetHeight))
    const indicatorWidth = indicator ? width(indicator) : 0

    const floor = clamp(this.minVisibleValue, 0, count)
    const ceiling = this.hasMaxVisibleValue ? clamp(this.maxVisibleValue, 0, count) : count
    const end = this.collapseFromValue !== "start"
    const ordered = end ? widths : [...widths].reverse()
    const rows = Math.max(1, this.maxRowsValue)
    const fit = rows > 1
      ? multiRowFit(ordered, gap, available, indicatorWidth, rows)
      : singleLineFit(ordered, gap, available, indicatorWidth, floor, ceiling)
    const visible = clamp(fit, floor, ceiling)
    const hidden = end ? range(visible, count) : range(0, count - visible)

    this.#apply(items, indicator, hidden)
    if (rows > 1) {
      this.#setVar(MAX_HEIGHT, rowHeight > 0 ? `${rowHeight * rows + gap * (rows - 1)}px` : "")
    } else {
      const bounds = inlineBounds(widths, indicatorWidth, gap, floor, ceiling, end)
      const inFlexRow = !this.observeParentValue && isFlexRow(list.parentElement)
      this.#setVar(FLOOR, `${Math.min(bounds.collapsed, bounds.rendered) + chrome}px`)
      this.#setVar(PREFERRED, inFlexRow ? `${bounds.rendered + chrome}px` : "")
      this.#flag("data-in-flex-row", inFlexRow)
    }
    this.#report(hidden)
  }

  /** Hides the items in hidden, shows the rest, and sets the indicator, its count and its rows to match. */
  #apply(items, indicator, hidden) {
    const shut = new Set(hidden)
    items.forEach((item, index) => {
      if (item.hidden !== shut.has(index)) item.hidden = shut.has(index)
    })
    if (indicator && indicator.hidden !== (hidden.length === 0)) indicator.hidden = hidden.length === 0
    this.#writeCount(hidden.length)
    this.#nameControls()
    for (const row of this.#rows()) this.#showRow(row, shut.has(Number(row.getAttribute(INDEX))))
    this.#flag("data-overflowing", hidden.length > 0)
  }

  /** Writes the words each count span draws, with number in place of %{count}. */
  #writeCount(number) {
    for (const target of this.countTargets) {
      const text = (target.getAttribute(TEMPLATE) ?? COUNT).replaceAll(COUNT, String(number))
      if (target.getAttribute(TEXT) !== text) target.setAttribute(TEXT, text)
    }
  }

  /** Names the button or link round each count with its words, the count drawn in, unless the host named it. */
  #nameControls() {
    for (const target of this.countTargets) {
      const control = target.closest(CONTROL)
      if (!control || !this.element.contains(control)) continue
      if (control.hasAttribute("aria-label") && !control.hasAttribute(NAMED)) continue

      const words = this.#words(control)
      if (control.getAttribute("aria-label") !== words) control.setAttribute("aria-label", words)
      if (!control.hasAttribute(NAMED)) control.setAttribute(NAMED, "")
    }
  }

  /**
   * A control's words as a person reads them: its text with each count's
   * drawn words in place, leaving out what is hidden from assistive
   * technology.
   *
   * @param {Element} control
   * @returns {string}
   */
  #words(control) {
    const copy = control.cloneNode(true)
    for (const quiet of copy.querySelectorAll('[aria-hidden="true"], svg, template')) quiet.remove()
    for (const count of copy.querySelectorAll(`[${TEXT}]`)) count.textContent = count.getAttribute(TEXT)
    return copy.textContent.replace(/\s+/g, " ").trim()
  }

  // The menu rows: the targets inside the row, and those in a panel a
  // control in the indicator names, which a menu moves to the end of the
  // page while it is open.
  #rows() {
    const rows = new Set(this.rowTargets)
    if (!this.hasOverflowTarget) return rows

    const selector = `[data-${this.identifier}-target~="row"]`
    for (const control of this.overflowTarget.querySelectorAll("[aria-controls]")) {
      for (const id of control.getAttribute("aria-controls").split(/\s+/)) {
        const panel = id ? document.getElementById(id) : null
        if (panel) for (const row of panel.querySelectorAll(selector)) rows.add(row)
      }
    }
    return rows
  }

  // A row out of view is also disabled, so the menu's first-row focus and
  // its typeahead pass over it.
  #showRow(row, show) {
    if (row.hidden === show) row.hidden = !show
    if (show) {
      if (!row.hasAttribute(HELD)) return

      row.removeAttribute(HELD)
      row.removeAttribute("data-disabled")
    } else if (!row.hasAttribute("data-disabled")) {
      row.setAttribute("data-disabled", "")
      row.setAttribute(HELD, "")
    }
  }

  #flag(name, on) {
    if (this.element.hasAttribute(name) !== on) this.element.toggleAttribute(name, on)
  }

  #setVar(name, value) {
    if (this.element.style.getPropertyValue(name) === value) return

    if (value) this.element.style.setProperty(name, value)
    else this.element.style.removeProperty(name)
  }

  #report(hidden) {
    const key = JSON.stringify(hidden)
    if (key === this.#reported) return

    this.#reported = key
    this.dispatch("overflow-change", { detail: { indexes: hidden } })
  }
}
