import { Controller } from "@hotwired/stimulus"

/**
 * Heat graph: the tooltip over the hovered or focused day, and arrow-key
 * travel between days. The server renders every square with its label;
 * this shows one tooltip element above the square (below it when there is
 * no room), clamped to the viewport, and keeps one square in the tab
 * order. Nothing animates, so reduced motion changes nothing.
 *
 * Adapted from assistant-ui's heat-graph (MIT, Copyright (c) 2026 AgentbaseAI Inc.).
 */
const CELL = '[data-slot="assistant-ui-heat-graph-cell"]'
const OFFSET = 8

export default class extends Controller {
  static targets = ["grid", "tooltip", "count", "date"]

  connect() {
    this.anchor = null
    this.stop = this.#cells().findIndex((cell) => cell.tabIndex === 0)
    this.onMorph = () => queueMicrotask(() => this.#restore())
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    this.#hide()
  }

  enter(event) {
    const cell = event.target.closest?.(CELL)
    if (cell && this.gridTarget.contains(cell)) this.#show(cell)
  }

  leave(event) {
    if (!event.relatedTarget?.closest?.(CELL)) this.#hide()
  }

  dismiss(event) {
    if (event.key === "Escape" && this.anchor && !event.isComposing) this.#hide()
  }

  reposition() {
    if (this.anchor) this.#place(this.anchor)
  }

  navigate(event) {
    const cells = this.#cells()
    const index = cells.indexOf(event.target)
    if (index < 0) return
    const row = index % 7
    const moves = {
      ArrowLeft: index - 7,
      ArrowRight: index + 7,
      ArrowUp: row > 0 ? index - 1 : index,
      ArrowDown: row < 6 ? index + 1 : index,
      Home: index - row,
      End: Math.min(index - row + 6, cells.length - 1),
    }
    if (!(event.key in moves)) return
    event.preventDefault()
    const next = cells[moves[event.key]]
    if (next) this.#focus(cells, next)
  }

  #focus(cells, next) {
    for (const cell of cells) cell.tabIndex = cell === next ? 0 : -1
    this.stop = cells.indexOf(next)
    next.focus()
  }

  #show(cell) {
    this.anchor = cell
    this.countTarget.textContent = cell.dataset.contributions
    this.dateTarget.textContent = cell.dataset.date
    this.tooltipTarget.hidden = false
    this.#place(cell)
  }

  #hide() {
    this.anchor = null
    if (this.hasTooltipTarget) this.tooltipTarget.hidden = true
  }

  // Centred above the cell, flipped below near the top, kept inside the viewport; written in the root's coordinates.
  #place(cell) {
    const tip = this.tooltipTarget
    const box = cell.getBoundingClientRect()
    const root = this.element.getBoundingClientRect()
    const width = tip.offsetWidth
    const height = tip.offsetHeight
    const viewport = document.documentElement.clientWidth
    let left = box.left + box.width / 2 - width / 2
    left = Math.max(0, Math.min(left, viewport - width))
    let top = box.top - OFFSET - height
    if (top < 0) top = box.bottom + OFFSET
    tip.style.left = `${Math.round(left - root.left)}px`
    tip.style.top = `${Math.round(top - root.top)}px`
  }

  // A morph puts the server's tab stop and hidden tooltip back.
  #restore() {
    const cells = this.#cells()
    const stop = cells[this.stop] ?? cells[cells.length - 1]
    for (const cell of cells) cell.tabIndex = cell === stop ? 0 : -1
    if (this.anchor && this.anchor.isConnected) this.#show(this.anchor)
    else this.#hide()
  }

  #cells() {
    return this.hasGridTarget ? Array.from(this.gridTarget.querySelectorAll(CELL)) : []
  }
}
