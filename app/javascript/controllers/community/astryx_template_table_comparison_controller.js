// The model comparison's browser work. The server draws one table column
// per catalog model after the pinned label column: the chosen models'
// first, in the reader's order, then every other model's, which the table
// hides (its hidden_columns:). Each model's cells exist exactly once, and
// each ranked row's best mark is drawn over the models shown.
//
// The columns are slots, a position holding whichever model the reader
// picked. Choosing a model in a column's selector, Add model (the first
// catalog model not shown) and a column's clear control (never below the
// fewest columns, min) change the slots. After each change every row's
// cells move to the column of their model's place, the table hides the
// columns past the slots (--hide-columns: it lays the widths, the floor,
// the pinned column and the group rows' span out again), every selector is
// given its column's model with the models of the other columns disabled
// in its list, and the best marks are worked out again over the models
// shown. Highlight best is the switch's own state, read by the stylesheet;
// the group rows and the pinned column are the table's.
//
// An uptime strip reads the day under the pointer in its line, and the
// month's average again when the pointer leaves.
//
// Adapted from Astryx's template-table-comparison (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-table-comparison"
const SELECTOR = "community--astryx-component-selector"
const TABLE = '[data-slot="astryx-component-table"]'
const SLOT_HEADING = 'th[data-column-key^="slot-"]'
const SLOT_CELL = ':scope > td[data-column-key^="slot-"]'

export default class extends Controller {
  static values = { slots: Array, catalog: Array, min: Number }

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

  // Shows the slots: the cells, the columns, the headings, the marks and
  // Add model. Focus in a column that goes moves to the last one.
  #apply(slots) {
    const focused = document.activeElement instanceof Element ? document.activeElement.closest(SLOT_HEADING) : null
    const was = focused ? this.#slotOf(focused) : null

    this.slotsValue = slots
    this.#attribute(this.element, `${DATA}-removable`, slots.length > this.minValue ? "" : null)
    this.#seat(slots)
    this.#hide(slots)
    this.#headings(slots)
    this.#mark(slots)

    const add = this.element.querySelector(`[${DATA}-add]`)
    if (add) add.disabled = this.catalogValue.every((each) => slots.includes(each))
    if (was !== null && was >= slots.length) this.#trigger(slots.length - 1)?.focus()
  }

  // Every row's cells in the column of their model's place: the slots'
  // models first, then the others in the catalog's order, as the server
  // drew them. Each cell moves within its row; none is built.
  #seat(slots) {
    const order = [...slots, ...this.catalogValue.filter((each) => !slots.includes(each))]
    for (const row of this.element.querySelectorAll(`tr[${DATA}-row]`)) {
      const columns = [...row.querySelectorAll(SLOT_CELL)]
      const cells = new Map()
      for (const td of columns) {
        const cell = td.querySelector(`:scope > [${DATA}-cell]`)
        if (cell) cells.set(cell.getAttribute(`${DATA}-model`), cell)
      }
      for (const td of columns) {
        const cell = cells.get(order[this.#slotOf(td)])
        if (cell && cell.parentElement !== td) td.append(cell)
      }
    }
  }

  // The table hides the columns past the slots and lays itself out again.
  #hide(slots) {
    const hidden = this.catalogValue.slice(slots.length).map((_, at) => `slot-${slots.length + at}`)
    this.element.querySelector(TABLE)?.dispatchEvent(new CustomEvent("command", { detail: { command: "--hide-columns", value: hidden } }))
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
  // marked. Cells in the hidden columns keep no mark.
  #mark(slots) {
    for (const row of this.element.querySelectorAll(`tr[${DATA}-better]`)) {
      const cells = [...row.querySelectorAll(`${SLOT_CELL} > [${DATA}-cell][${DATA}-value]`)]
      const shown = cells.filter((cell) => this.#slotOf(cell.parentElement) < slots.length)
      const values = shown.map((cell) => Number(cell.getAttribute(`${DATA}-value`)))
      const best = row.getAttribute(`${DATA}-better`) === "lower" ? Math.min(...values) : Math.max(...values)
      for (const cell of cells) {
        const at = shown.indexOf(cell)
        this.#attribute(cell, `${DATA}-best`, at >= 0 && values[at] === best ? "" : null)
      }
    }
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
}
