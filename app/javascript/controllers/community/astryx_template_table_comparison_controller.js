// The model comparison's browser work. The server draws the chosen
// models' columns, every model's cells exactly once (those of the models
// not shown wait in a hidden store), each ranked row's best mark over the
// models shown and every group open.
//
// The columns are slots, a position holding whichever model the reader
// picked. Choosing a model in a column's selector moves that model's
// cells into the column and the old model's into the store; Add model
// appends the first catalog model not shown; a column's clear control
// drops it, never below the fewest columns (min). After each change every
// selector is given its column's model, the models shown in other columns
// are disabled in its list, the best marks are worked out again over the
// models shown, and the root's count hides the columns past it. Highlight
// best is the switch's own state, read by the stylesheet.
//
// A group's row (a click anywhere on it, or its chevron) folds the rows
// under it. An uptime strip reads the day under the pointer in its line,
// and the month's average again when the pointer leaves.
//
// Adapted from Astryx's template-table-comparison (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.jsx as @astryxdesign/cli 0.7.23 ships it, with
// packages/core/src/Table/plugins/groupedRows/useTableGroupedRows.tsx at
// v0.7.22.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-table-comparison"
const SELECTOR = "community--astryx-component-selector"
const SLOT_HEADING = 'th[data-column-key^="slot-"]'

export default class extends Controller {
  static values = { slots: Array, catalog: Array, min: Number, words: Object }

  /** Gives each selector its clear key only while a column can go. */
  connect() {
    this.#headings(this.slotsValue)
  }

  /**
   * A column's selector changed: a model takes the column, and a cleared
   * selector drops the column while more than the fewest show (else its
   * model comes back).
   *
   * @param {CustomEvent} event community--astryx-component-selector:change
   */
  choose(event) {
    const index = this.#slotOf(event.target)
    if (index === null) return

    const slots = [...this.slotsValue]
    const value = event.detail?.value
    if (value == null || value === "") {
      if (slots.length > this.minValue) slots.splice(index, 1)
    } else if (index < slots.length && !slots.some((each, at) => each === value && at !== index)) {
      slots[index] = value
    }
    this.#apply(slots)
  }

  /** Appends the first catalog model not shown. */
  add() {
    const next = this.catalogValue.find((each) => !this.slotsValue.includes(each))
    if (next) this.#apply([...this.slotsValue, next])
  }

  /**
   * Folds or unfolds the rows of the group whose row was pressed.
   *
   * @param {MouseEvent} event
   */
  toggle(event) {
    const row = event.currentTarget
    const group = row.getAttribute(`${DATA}-heading`)
    const chevron = row.querySelector(`[${DATA}-chevron]`)
    if (!group || !chevron) return

    const open = chevron.getAttribute("aria-expanded") !== "true"
    chevron.setAttribute("aria-expanded", String(open))
    chevron.setAttribute("aria-label", this.#say(open ? "collapseGroup" : "expandGroup", group))
    for (const each of this.element.querySelectorAll(`tr[${DATA}-group]`)) {
      if (each.getAttribute(`${DATA}-group`) === group && each.hidden === open) each.hidden = !open
    }
  }

  /**
   * The day under the pointer, in its strip's line.
   *
   * @param {PointerEvent} event
   */
  day(event) {
    const day = event.target instanceof Element ? event.target.closest(`[${DATA}-day]`) : null
    const line = day && this.#lineOf(day)
    if (line) this.#write(line, day.getAttribute(`${DATA}-day`))
  }

  /**
   * The month's average again, as the pointer leaves the strip.
   *
   * @param {PointerEvent} event
   */
  month(event) {
    const line = this.#lineOf(event.currentTarget)
    if (line) this.#write(line, line.getAttribute(`${DATA}-reading`))
  }

  // --- the columns ---

  // Shows the slots: the root's count, the cells, the headings, the marks
  // and Add model. Focus in a column that goes moves to the last one.
  #apply(slots) {
    const focused = document.activeElement instanceof Element ? document.activeElement.closest(SLOT_HEADING) : null
    const was = focused ? this.#slotOf(focused) : null

    this.slotsValue = slots
    this.#attribute(this.element, `${DATA}-count`, String(slots.length))
    this.#attribute(this.element, `${DATA}-removable`, slots.length > this.minValue ? "" : null)
    for (const cell of this.element.querySelectorAll(`tr[${DATA}-heading] > td`)) this.#attribute(cell, "colspan", String(slots.length + 1))
    this.#fill(slots)
    this.#headings(slots)
    this.#mark(slots)

    const add = this.element.querySelector(`[${DATA}-add]`)
    if (add) add.disabled = this.catalogValue.every((each) => slots.includes(each))
    if (was !== null && was >= slots.length) this.#trigger(slots.length - 1)?.focus()
  }

  // Each column's cells: the model's own, moved from wherever they are; the
  // cells a column gives up go to the store.
  #fill(slots) {
    const store = this.element.querySelector(`[${DATA}-store]`)
    for (const row of this.element.querySelectorAll(`tr[${DATA}-row]`)) {
      const id = row.getAttribute(`${DATA}-row`)
      for (const td of row.querySelectorAll(':scope > td[data-column-key^="slot-"]')) {
        const wanted = slots[this.#slotOf(td)] ?? null
        const current = td.querySelector(`:scope > [${DATA}-cell]`)
        if ((current?.getAttribute(`${DATA}-model`) ?? null) === wanted) continue

        if (current) store.append(current)
        if (!wanted) continue
        const cell = this.element.querySelector(`[${DATA}-cell][${DATA}-model="${CSS.escape(wanted)}"][${DATA}-row="${CSS.escape(id)}"]`)
        if (cell) td.append(cell)
      }
    }
  }

  // Each column's selector holds its model, with the models of the other
  // columns disabled in its list; the clear key works while a column can go.
  #headings(slots) {
    const clearable = String(slots.length > this.minValue)
    for (const th of this.element.querySelectorAll(SLOT_HEADING)) {
      const root = th.querySelector(`[data-controller~="${SELECTOR}"]`)
      if (!root) continue

      const model = slots[this.#slotOf(th)] ?? ""
      this.#attribute(root, `data-${SELECTOR}-value-value`, model)
      this.#attribute(root, `data-${SELECTOR}-clearable-value`, clearable)
      for (const option of root.querySelectorAll('[role="option"][data-value]')) {
        const taken = option.dataset.value !== model && slots.includes(option.dataset.value)
        this.#attribute(option, "data-disabled", taken ? "" : null)
        this.#attribute(option, "aria-disabled", taken ? "true" : null)
      }
    }
  }

  // The best figure of each ranked row over the columns shown; ties are all
  // marked. Cells in the store keep no mark.
  #mark(slots) {
    for (const row of this.element.querySelectorAll(`tr[${DATA}-better]`)) {
      const cells = [...row.querySelectorAll(`:scope > td[data-column-key^="slot-"] > [${DATA}-cell][${DATA}-value]`)]
        .filter((cell) => this.#slotOf(cell.parentElement) < slots.length)
      const values = cells.map((cell) => Number(cell.getAttribute(`${DATA}-value`)))
      const best = row.getAttribute(`${DATA}-better`) === "lower" ? Math.min(...values) : Math.max(...values)
      cells.forEach((cell, at) => this.#attribute(cell, `${DATA}-best`, values[at] === best ? "" : null))
    }
    for (const cell of this.element.querySelectorAll(`[${DATA}-store] [${DATA}-best]`)) cell.removeAttribute(`${DATA}-best`)
  }

  // --- helpers ---

  // The column a node sits in (its heading's or cell's slot-N key), or null.
  #slotOf(node) {
    const cell = node instanceof Element ? node.closest("[data-column-key]") : null
    const match = cell?.dataset.columnKey?.match(/^slot-(\d+)$/)
    return match ? Number(match[1]) : null
  }

  #trigger(index) {
    return this.element.querySelector(`th[data-column-key="slot-${index}"] [role="combobox"]`)
  }

  // A strip's reading line, in the same cell.
  #lineOf(node) {
    return node.closest(`[${DATA}-cell]`)?.querySelector(`[${DATA}-reading]`) ?? null
  }

  #write(node, text) {
    if (text != null && node.textContent !== text) node.textContent = text
  }

  // Writes an attribute only when it changes (null removes it), so a
  // Poetry controller watching it hears nothing it already holds.
  #attribute(node, name, value) {
    if (value === null) {
      if (node.hasAttribute(name)) node.removeAttribute(name)
    } else if (node.getAttribute(name) !== value) {
      node.setAttribute(name, value)
    }
  }

  #say(word, group) {
    return (this.wordsValue[word] ?? "").replace("%{group}", group)
  }
}
