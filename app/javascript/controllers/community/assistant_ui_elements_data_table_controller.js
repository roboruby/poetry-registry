// Sorts the data table in the browser: a sortable header cycles ascending,
// descending, then cleared (the original order). The table rows and the
// card list reorder at once from the ranks the server writes on each
// (data-rank-<column>, "empty" sorting last either way, ties by
// data-index); aria-sort, the header arrow and the polite announcement
// follow, and community--assistant-ui-elements-data-table:sort carries
// {key, direction}, or null when cleared.
//
// Adapted from @assistant-ui/elements-data-table (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-data-table"
const SORT = `[data-slot="${SLOT}-sort"]`

export default class extends Controller {
  static values = { sortKey: String, sortDirection: String }

  #click = (event) => {
    const button = event.target.closest?.(SORT)
    if (button && this.element.contains(button)) this.#cycle(button)
  }
  #onMorph = (event) => {
    if (this.element.contains(event.target) || event.target.contains?.(this.element)) this.#apply()
  }

  connect() {
    this.element.addEventListener("click", this.#click)
    document.addEventListener("turbo:morph-element", this.#onMorph)
  }

  disconnect() {
    this.element.removeEventListener("click", this.#click)
    document.removeEventListener("turbo:morph-element", this.#onMorph)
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
