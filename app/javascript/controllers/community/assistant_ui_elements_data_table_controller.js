// Sorts the data table in the browser: a sortable header cycles ascending,
// descending, then cleared (the original order). The table rows and the
// card list reorder at once from the ranks the server writes on each
// (data-rank-<column>, "empty" sorting last either way, ties by
// data-index); aria-sort, the header arrow and the polite announcement
// follow, and community--assistant-ui-elements-data-table:sort carries
// {key, direction}, or null when cleared.
//
// Dates are written again in the viewer's time zone and locale, as the
// original formats them (a plain date stays in UTC, as there), and relative
// dates count from the viewer's clock and are written again on the
// original's timer (every second for the freshest under a minute, up to
// once a day), unless the relative-to value fixes the time they count from.
//
// Adapted from @assistant-ui/elements-data-table (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-data-table"
const SORT = `[data-slot="${SLOT}-sort"]`
const DATE = `[data-slot="${SLOT}-date"]`
const DATE_ONLY = /^\d{4}-\d{2}-\d{2}$/
const RELATIVE_UNITS = [
  ["year", 31_536_000], ["month", 2_592_000], ["week", 604_800], ["day", 86_400],
  ["hour", 3_600], ["minute", 60], ["second", 1]
]

// "2 hours ago", "yesterday": the largest unit the distance fills.
const relativeDate = (time, from, locale) => {
  const seconds = Math.round((time - from) / 1000)
  const [unit, size] = RELATIVE_UNITS.find(([, length]) => Math.abs(seconds) >= length) ?? ["second", 1]
  return new Intl.RelativeTimeFormat(locale, { numeric: "auto" }).format(Math.round(seconds / size), unit)
}

// How soon the freshest relative date can change its words.
const refreshDelay = (age) => {
  if (age < 60_000) return 1_000
  if (age < 3_600_000) return 30_000
  if (age < 86_400_000) return 60_000
  if (age < 604_800_000) return 3_600_000
  return 86_400_000
}

export default class extends Controller {
  static values = { sortKey: String, sortDirection: String, locale: { type: String, default: "en-US" }, relativeTo: Number }

  #timer = 0
  #connected = false

  #click = (event) => {
    const button = event.target.closest?.(SORT)
    if (button && this.element.contains(button)) this.#cycle(button)
  }
  #onMorph = (event) => {
    if (this.element.contains(event.target) || event.target.contains?.(this.element)) {
      this.#apply()
      this.#dates()
    }
  }

  connect() {
    this.element.addEventListener("click", this.#click)
    document.addEventListener("turbo:morph-element", this.#onMorph)
    this.#dates()
    this.#connected = true
  }

  disconnect() {
    this.element.removeEventListener("click", this.#click)
    document.removeEventListener("turbo:morph-element", this.#onMorph)
    clearTimeout(this.#timer)
    this.#timer = 0
    this.#connected = false
  }

  relativeToValueChanged() {
    if (this.#connected) this.#dates()
  }

  // Each date as the original prints it, from the value the server keeps on
  // the cell; a locale Intl refuses leaves the server's text.
  #dates() {
    clearTimeout(this.#timer)
    this.#timer = 0
    const fixed = this.hasRelativeToValue
    const now = fixed ? this.relativeToValue : Date.now()
    let freshest = Infinity
    for (const cell of this.element.querySelectorAll(DATE)) {
      const raw = cell.dataset.date ?? ""
      const time = /^-?\d+(\.\d+)?$/.test(raw) ? Number(raw) : Date.parse(raw)
      if (Number.isNaN(time)) continue
      const style = cell.dataset.dateStyle
      let text
      try {
        text = style === "relative"
          ? relativeDate(time, now, this.localeValue)
          : new Intl.DateTimeFormat(this.localeValue, style === "datetime"
            ? { dateStyle: "medium", timeStyle: "short" }
            : { dateStyle: "medium", ...(DATE_ONLY.test(raw) ? { timeZone: "UTC" } : {}) }).format(new Date(time))
      } catch {
        continue
      }
      if (cell.textContent !== text) cell.textContent = text
      const iso = new Date(time).toISOString()
      if (cell.title !== iso) cell.title = iso
      if (style === "relative") freshest = Math.min(freshest, Math.abs(now - time))
    }
    if (!fixed && freshest < Infinity) this.#timer = setTimeout(() => this.#dates(), refreshDelay(freshest))
  }

  #cycle(button) {
    const key = button.dataset.key
    let direction = "asc"
    if (this.sortKeyValue === key) direction = this.sortDirectionValue === "asc" ? "desc" : ""
    this.sortKeyValue = direction ? key : ""
    this.sortDirectionValue = direction
    this.#apply()
    const label = button.dataset.label
    this.#announce(direction ? `Sorted by ${label}, ${direction === "asc" ? "ascending" : "descending"}` : "Sorting cleared")
    this.dispatch("sort", { detail: direction ? { key, direction } : null })
  }

  // Writes the current sort into the headers and the row order; touches
  // only what differs, so a morph that already matches is left alone.
  #apply() {
    const key = this.sortKeyValue
    const direction = this.sortDirectionValue
    let column = null
    for (const button of this.element.querySelectorAll(SORT)) {
      const on = Boolean(direction) && button.dataset.key === key
      if (on) column = button.dataset.column
      const header = button.closest("th")
      const sort = on ? (direction === "asc" ? "ascending" : "descending") : null
      if (header && header.getAttribute("aria-sort") !== sort) {
        if (sort) header.setAttribute("aria-sort", sort)
        else header.removeAttribute("aria-sort")
      }
      let arrow = button.querySelector("span[aria-hidden]")
      const glyph = on ? (direction === "asc" ? "↑" : "↓") : null
      if (!glyph) { arrow?.remove(); continue }
      if (!arrow) {
        arrow = document.createElement("span")
        arrow.setAttribute("aria-hidden", "true")
        arrow.className = "ms-1"
        button.append(arrow)
      }
      if (arrow.textContent !== glyph) arrow.textContent = glyph
    }
    if (column === null && direction) return
    this.#reorder(`[data-slot="${SLOT}-row"]`, column, direction)
    this.#reorder(`[data-slot="${SLOT}-card"]`, column, direction)
  }

  #reorder(selector, column, direction) {
    const items = [...this.element.querySelectorAll(selector)]
    if (items.length < 2) return
    const parent = items[0].parentElement
    const index = (item) => Number(item.dataset.index)
    const rank = (item) => item.getAttribute(`data-rank-${column}`)
    const sorted = [...items].sort((a, b) => {
      if (column === null) return index(a) - index(b)
      const first = rank(a)
      const second = rank(b)
      const emptyA = first === null || first === "empty"
      const emptyB = second === null || second === "empty"
      if (emptyA || emptyB) return emptyA === emptyB ? index(a) - index(b) : emptyA ? 1 : -1
      const result = Number(first) - Number(second)
      if (result === 0) return index(a) - index(b)
      return direction === "asc" ? result : -result
    })
    if (sorted.every((item, i) => item === items[i])) return
    for (const item of sorted) parent.append(item)
  }

  #announce(text) {
    const region = this.element.querySelector(`[data-slot="${SLOT}-announcement"]`)
    if (!region) return
    region.textContent = ""
    requestAnimationFrame(() => { region.textContent = text })
  }
}
