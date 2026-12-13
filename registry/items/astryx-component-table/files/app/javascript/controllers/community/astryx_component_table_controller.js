// The table's browser work: its scroll region, and the original's three
// row plugins where the table asks for them.
//
// The scroll region. The server renders the region named (a group called
// by the table's label, "Table" by default) and scrolling sideways; while
// the table is wider than the region by more than a pixel, this controller
// makes the region a keyboard stop (tabindex="0") and marks it
// data-scrollable, and marks each edge that hides content
// (data-scroll-start, data-scroll-end) for the stylesheet's edge fades.
// When the table fits again, what it wrote goes. It measures once on
// connect, then once a frame after the region or its table resizes, the
// window resizes or the region scrolls. A hidden region is not measured:
// the last answer stands. A morph puts the server's attributes back, so it
// writes again after one.
//
// Sorting. A press on a sortable heading (its label, its Sort button or
// the cell around them) cycles the column ascending, descending and, with
// allowUnsorted, back to the rows' own order (data-row-order); Shift with
// multiSort adds the column as a tie-breaker. The rows are put in order
// from each sortable cell's data-sort-value (a custom row's from its
// data-astryx-component-table-sort-values): a missing value last going up,
// two numbers by size, text by the page language's collator with its
// digits read as numbers, ties in the rows' own order. Each detail panel
// moves with its row. The heading takes aria-sort, its sort row
// data-direction (the glyph), and the Sort button's description what the
// next press does. The sort value holds the state; sort-change carries it.
//
// Selection. The boxes are the state. A checked row carries data-selected
// and aria-selected; the heading's box is checked, mixed or clear; the
// root's data-selected-count follows; selection-change carries the keys
// and the count.
//
// Expansion. A chevron opens or closes the panel row it controls: its
// aria-expanded and name follow, its row takes data-expanded, and
// expansion-change carries the open keys.
//
// From outside, a button with commandfor the table's id sends a command:
// --clear-selection, --select-all, --expand-all, --collapse-all, --sort
// (the button's value: "key", "key:descending", or "" to clear) and
// --resort (the rows in the current sort again, after a host changed a
// sort value). A script sends the same as a "command" CustomEvent whose
// detail is { command, value }.
//
// Adapted from Astryx's Table (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: the scroll wrapper in
// packages/core/src/Table/Table.tsx, its scroll state from
// hooks/useScrollableArea.ts and its fades from hooks/scrollEdgeFade.ts,
// the plugins plugins/sortable/useTableSortable.tsx,
// useTableSortableState.tsx, plugins/selection/useTableSelection.tsx,
// useTableSelectionState.tsx and plugins/rowExpansion/useTableRowExpansion.tsx
// at v0.7.22.
import { Controller } from "@hotwired/stimulus"

// A pixel of rounding is no overflow.
const TOLERANCE = 1
const SLOT = '[data-slot="astryx-component-table"]'
const DATA = "data-astryx-component-table"
const CHECKED = "poetry--core--checked"
// Each direction's next press, with and without the unsorted state.
const NEXT_UNSORTED = { none: "ascending", ascending: "descending", descending: "none" }
const NEXT_CYCLE = { none: "ascending", ascending: "descending", descending: "ascending" }
const NEXT_WORDS = { ascending: "ascending", descending: "descending", none: "clear" }
// A sort value both sides read as a number.
const NUMBER = /^-?(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?$/i
// Controls in a heading that keep their own press.
const OWN_PRESS = 'a, button, input, select, textarea, [role="button"], [role="checkbox"], [role="menuitem"]'

export default class extends Controller {
  static values = {
    sort: { type: Array, default: [] },
    allowUnsorted: { type: Boolean, default: true },
    multiSort: Boolean,
    words: Object
  }

  // True while the controller writes a box itself, so its own change
  // events are not read as a person's.
  #applying = false
  #collator = null
  #resync = false
  // The keys selection-change last carried, so a sync that changes
  // nothing dispatches nothing.
  #lastSelected = null

  /** Starts watching the region, measures it at once, and reads the selection's state. */
  connect() {
    this.answer = null
    this.frame = null
    this.schedule = () => this.#schedule()
    if (typeof ResizeObserver !== "undefined") {
      this.resizes = new ResizeObserver(this.schedule)
      this.resizes.observe(this.element)
      const table = this.#table()
      if (table) this.resizes.observe(table)
    }
    this.element.addEventListener("scroll", this.schedule, { passive: true })
    window.addEventListener("resize", this.schedule)
    this.#measure()
    this.#collator = new Intl.Collator(document.documentElement.lang || undefined, { numeric: true })
    if (this.element.hasAttribute("data-selection")) this.#syncSelection(false)
  }

  /** Stops watching and takes back what it wrote. */
  disconnect() {
    if (this.frame != null) cancelAnimationFrame(this.frame)
    this.frame = null
    this.resizes?.disconnect()
    this.element.removeEventListener("scroll", this.schedule)
    window.removeEventListener("resize", this.schedule)
    this.#write({ scrolls: false, start: false, end: false })
    this.answer = null
  }

  /**
   * A morph put the server's attributes back: writes the scroll answer
   * again on the root, and the selection's state wherever the morph
   * reached, once the morph has finished.
   *
   * @param {Event} event - turbo:morph-element
   */
  morphed(event) {
    if (!(event.target instanceof Node) || !this.element.contains(event.target)) return
    if (event.target === this.element) {
      queueMicrotask(() => {
        if (this.element.isConnected && this.answer) this.#write(this.answer, true)
      })
    }
    if (this.#resync || !this.element.hasAttribute("data-selection")) return
    this.#resync = true
    queueMicrotask(() => {
      this.#resync = false
      if (this.element.isConnected) this.#syncSelection(false)
    })
  }

  /**
   * A click in the table: a chevron opens or closes its panel; a press on
   * a sortable heading, outside any other control in it, sorts.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const target = event.target
    if (!(target instanceof Element)) return

    const toggle = target.closest(`[${DATA}-toggle]`)
    if (toggle && this.#owns(toggle)) {
      this.#expand(toggle, toggle.getAttribute("aria-expanded") !== "true", true)
      return
    }

    const heading = target.closest("th[data-sort-key]")
    if (!heading || !this.#owns(heading) || event.defaultPrevented) return
    const control = target.closest(OWN_PRESS)
    if (control && heading.contains(control) && !control.hasAttribute(`${DATA}-sort-button`)) return
    this.#press(heading.getAttribute("data-sort-key"), event.shiftKey)
  }

  /**
   * A command from a button outside (commandfor the table's id), or a
   * "command" CustomEvent with { command, value } in its detail.
   *
   * @param {Event} event
   */
  command(event) {
    if (event.target !== this.element) return
    const name = event.command ?? event.detail?.command
    const value = event.source?.value ?? event.detail?.value ?? ""
    switch (name) {
      case "--clear-selection": this.#selectEvery(false); break
      case "--select-all": this.#selectEvery(true); break
      case "--expand-all": this.#expandEvery(true); break
      case "--collapse-all": this.#expandEvery(false); break
      case "--sort": this.#sortFrom(String(value)); break
      case "--resort": this.#sortRows(this.#sortState()); break
    }
  }

  // -- scroll region ----------------------------------------------------------

  /** Measures on the next frame, once however many signals arrive in this one. */
  #schedule() {
    if (this.frame != null) return
    this.frame = requestAnimationFrame(() => {
      this.frame = null
      this.#measure()
    })
  }

  /** Reads whether the table overflows the region, and which edges hide content. */
  #measure() {
    const region = this.element
    if (!region.isConnected || region.clientWidth === 0) return
    const overflow = region.scrollWidth - region.clientWidth
    const scrolls = overflow > TOLERANCE
    // Right to left, the offset runs from 0 at the start edge to minus the overflow.
    const offset = Math.abs(region.scrollLeft)
    this.#write({
      scrolls,
      start: scrolls && offset > TOLERANCE,
      end: scrolls && overflow - offset > TOLERANCE
    })
  }

  /** Writes the stop and the edge marks for the answer, only when it changes or `force` says so. */
  #write(answer, force = false) {
    const last = this.answer
    if (!force && last && last.scrolls === answer.scrolls && last.start === answer.start && last.end === answer.end) return
    this.answer = answer
    this.#toggle("tabindex", answer.scrolls ? "0" : null)
    this.#toggle("data-scrollable", answer.scrolls ? "" : null)
    this.#toggle("data-scroll-start", answer.start ? "" : null)
    this.#toggle("data-scroll-end", answer.end ? "" : null)
  }

  /** Sets an attribute on the root, or removes it for null, touching it only when it differs. */
  #toggle(name, value) {
    this.#attribute(this.element, name, value)
  }

  // -- sorting ------------------------------------------------------------------

  /**
   * A press on a sortable heading: alone, the column's next direction
   * replaces the sort; with Shift and multiSort, the column's entry moves
   * on in place, or joins at the end.
   *
   * @param {string} key - the heading's sort key
   * @param {boolean} shift
   */
  #press(key, shift) {
    const sort = this.#sortState()
    const next = (direction) => (this.allowUnsortedValue ? NEXT_UNSORTED : NEXT_CYCLE)[direction ?? "none"]
    let result
    if (shift && this.multiSortValue) {
      const index = sort.findIndex((entry) => entry.sortKey === key)
      if (index < 0) {
        result = [...sort, { sortKey: key, direction: "ascending" }]
      } else {
        const direction = next(sort[index].direction)
        result = direction === "none"
          ? sort.filter((_, place) => place !== index)
          : sort.map((entry, place) => (place === index ? { sortKey: key, direction } : entry))
      }
    } else {
      const direction = next(sort.find((entry) => entry.sortKey === key)?.direction)
      result = direction === "none" ? [] : [{ sortKey: key, direction }]
    }
    this.#applySort(result)
  }

  /**
   * The --sort command: "key" sorts it ascending, "key:descending" the
   * other way, and "" clears the sort.
   *
   * @param {string} value
   */
  #sortFrom(value) {
    const [key, way] = value.split(":")
    if (!key) return this.#applySort([])
    this.#applySort([{ sortKey: key, direction: way === "descending" ? "descending" : "ascending" }])
  }

  /**
   * Takes a sort: the state, the rows in its order, the headings, and
   * sort-change.
   *
   * @param {Array<{sortKey: string, direction: string}>} sort
   */
  #applySort(sort) {
    this.sortValue = sort
    this.#sortRows(sort)
    this.#sortHeadings(sort)
    this.dispatch("sort-change", { detail: { sort } })
  }

  /** @returns {Array<{sortKey: string, direction: string}>} the sort, entries with a key and a direction */
  #sortState() {
    return (this.sortValue ?? []).filter((entry) => entry && typeof entry.sortKey === "string" &&
      (entry.direction === "ascending" || entry.direction === "descending"))
  }

  /**
   * Puts the body's rows in the sort's order, each panel after its row;
   * with no sort, in their own order. Moves nothing when the order holds,
   * and moves a row without taking focus out of it where the browser can.
   *
   * @param {Array<{sortKey: string, direction: string}>} sort
   */
  #sortRows(sort) {
    const body = this.#table()?.tBodies[0]
    if (!body) return
    const columns = this.#sortColumns()
    const rows = this.#rows()
    const entries = rows.map((row, place) => ({
      row,
      order: Number(row.getAttribute("data-row-order") ?? place),
      panel: this.#panelOf(row),
      values: new Map()
    }))
    const read = (entry, key) => {
      if (!entry.values.has(key)) entry.values.set(key, this.#sortValueOf(entry.row, key, columns))
      return entry.values.get(key)
    }
    const ordered = [...entries].sort((a, b) => {
      for (const { sortKey, direction } of sort) {
        const compared = this.#compare(read(a, sortKey), read(b, sortKey))
        if (compared !== 0) return direction === "descending" ? -compared : compared
      }
      return a.order - b.order
    })
    if (ordered.every((entry, place) => entry.row === rows[place])) return

    const move = (node) => (typeof body.moveBefore === "function" ? body.moveBefore(node, null) : body.append(node))
    for (const { row, panel } of ordered) {
      move(row)
      if (panel) move(panel)
    }
  }

  /** @returns {Map} each sort key's column key, from the first heading that sorts by it */
  #sortColumns() {
    const columns = new Map()
    for (const heading of this.#headings()) {
      const key = heading.getAttribute("data-sort-key")
      if (key != null && !columns.has(key)) columns.set(key, heading.getAttribute("data-column-key"))
    }
    return columns
  }

  /**
   * A row's sort value for a key: its column's cell's data-sort-value, or
   * a custom row's own; undefined when it has none (missing).
   *
   * @param {Element} row
   * @param {string} key
   * @param {Map} columns
   * @returns {string | undefined}
   */
  #sortValueOf(row, key, columns) {
    const column = columns.get(key)
    if (column != null) {
      for (const cell of row.cells) {
        if (cell.getAttribute("data-column-key") === column) {
          return cell.hasAttribute("data-sort-value") ? cell.getAttribute("data-sort-value") : undefined
        }
      }
    }
    const own = row.getAttribute(`${DATA}-sort-values`)
    if (!own) return undefined
    try {
      const value = JSON.parse(own)?.[key]
      return value == null ? undefined : String(value)
    } catch {
      return undefined
    }
  }

  /**
   * The original's comparison: a missing value after any other, two
   * numbers by size, text by the collator with its digits as numbers.
   *
   * @param {string | undefined} a
   * @param {string | undefined} b
   * @returns {number}
   */
  #compare(a, b) {
    if (a === undefined && b === undefined) return 0
    if (a === undefined) return 1
    if (b === undefined) return -1
    if (NUMBER.test(a) && NUMBER.test(b)) return Math.sign(Number(a) - Number(b))
    return this.#collator.compare(a, b)
  }

  /**
   * Shows the sort on the headings: aria-sort on each sorted heading cell, the
   * direction on its sort row (the glyph), the rank with multiSort, and on
   * every Sort button the words of what its next press does.
   *
   * @param {Array<{sortKey: string, direction: string}>} sort
   */
  #sortHeadings(sort) {
    const ranked = this.multiSortValue && sort.length > 1
    for (const heading of this.#headings()) {
      const key = heading.getAttribute("data-sort-key")
      if (key == null) continue
      const index = sort.findIndex((entry) => entry.sortKey === key)
      const direction = index < 0 ? null : sort[index].direction
      this.#attribute(heading, "aria-sort", direction)
      const row = heading.querySelector('[data-slot="astryx-component-table-sort"]')
      if (!row) continue
      this.#attribute(row, "data-direction", direction)

      const button = row.querySelector(`[${DATA}-sort-button]`)
      const nextId = button?.getAttribute("aria-describedby")?.split(" ")[0]
      const next = nextId ? document.getElementById(nextId) : null
      const after = (this.allowUnsortedValue ? NEXT_UNSORTED : NEXT_CYCLE)[direction ?? "none"]
      const words = this.wordsValue?.[NEXT_WORDS[after]]
      if (next && words != null) this.#text(next, words)

      const rank = ranked && index >= 0 ? index + 1 : null
      const badge = row.querySelector('[data-slot="astryx-component-table-sort-rank"]')
      if (badge) this.#text(badge, rank == null ? "" : String(rank))
      const priority = nextId ? document.getElementById(nextId.replace(/-next$/, "-priority")) : null
      if (priority && button) {
        this.#text(priority, rank == null ? "" : this.#fill(this.wordsValue?.priority, { rank, total: sort.length }))
        this.#attribute(button, "aria-describedby", rank == null ? nextId : `${nextId} ${priority.id}`)
      }
    }
  }

  // -- selection ------------------------------------------------------------------

  /**
   * A box changed (Poetry's poetry:checkbox:change): the heading's box
   * selects every row or none, a row's box its row; then the table shows
   * the selection.
   *
   * @param {CustomEvent} event
   */
  checked(event) {
    if (this.#applying) return
    const box = event.target
    if (!(box instanceof Element) || !this.#owns(box)) return

    if (box.hasAttribute(`${DATA}-select-all`)) {
      const on = event.detail?.checked === true
      for (const each of this.#boxes()) this.#check(each, on)
    } else if (!box.hasAttribute(`${DATA}-select`)) {
      return
    }
    this.#syncSelection(true)
  }

  /**
   * --select-all and --clear-selection: every row's box.
   *
   * @param {boolean} on
   */
  #selectEvery(on) {
    if (!this.element.hasAttribute("data-selection")) return
    for (const box of this.#boxes()) this.#check(box, on)
    this.#syncSelection(true)
  }

  /**
   * Shows the selection: each row's data-selected and aria-selected, the
   * heading's box, the root's count; and, when asked and it changed,
   * selection-change.
   *
   * @param {boolean} announce - whether to dispatch selection-change
   */
  #syncSelection(announce) {
    const boxes = this.#boxes()
    const chosen = []
    for (const box of boxes) {
      const on = box.getAttribute("aria-checked") === "true"
      const row = box.closest("tr")
      if (row) {
        this.#attribute(row, "data-selected", on ? "true" : null)
        this.#attribute(row, "aria-selected", on ? "true" : null)
      }
      if (on) chosen.push(box.getAttribute(`${DATA}-select`))
    }
    const all = this.#table()?.tHead?.querySelector(`[${DATA}-select-all]`)
    this.#check(all, chosen.length === 0 ? false : chosen.length === boxes.length ? true : "indeterminate")

    const before = this.element.getAttribute("data-selected-count")
    this.#attribute(this.element, "data-selected-count", String(chosen.length))
    if (announce && (before !== String(chosen.length) || this.#lastSelected !== chosen.join("\n"))) {
      this.dispatch("selection-change", { detail: { selected: chosen, count: chosen.length } })
    }
    this.#lastSelected = chosen.join("\n")
  }


  /**
   * Writes a box through its own controller (the input, aria-checked and
   * the state attributes together), only when it differs.
   *
   * @param {Element | null | undefined} box - the role="checkbox" button
   * @param {boolean | "indeterminate"} state
   */
  #check(box, state) {
    if (!box) return
    const wanted = state === "indeterminate" ? "mixed" : String(state === true)
    if (box.getAttribute("aria-checked") === wanted) return

    const controller = this.application.getControllerForElementAndIdentifier(box, CHECKED)
    if (!controller) return
    this.#applying = true
    try {
      controller.set(state)
    } finally {
      this.#applying = false
    }
  }

  // -- expansion -------------------------------------------------------------------

  /**
   * Opens or closes a chevron's panel: its aria-expanded and name, its
   * row's data-expanded and the panel's hidden.
   *
   * @param {Element} toggle - the chevron button
   * @param {boolean} open
   * @param {boolean} announce - whether to dispatch expansion-change
   */
  #expand(toggle, open, announce) {
    const panel = document.getElementById(toggle.getAttribute("aria-controls") ?? "")
    if ((toggle.getAttribute("aria-expanded") === "true") === open) return

    toggle.setAttribute("aria-expanded", String(open))
    const label = toggle.getAttribute(open ? "data-collapse-label" : "data-expand-label")
    if (label) toggle.setAttribute("aria-label", label)
    const row = toggle.closest("tr")
    if (row) this.#attribute(row, "data-expanded", open ? "" : null)
    if (panel) panel.hidden = !open
    if (announce) this.#announceExpansion(toggle.getAttribute(`${DATA}-toggle`), open)
  }

  /**
   * --expand-all and --collapse-all: every chevron.
   *
   * @param {boolean} open
   */
  #expandEvery(open) {
    let changed = false
    for (const toggle of this.#toggles()) {
      if ((toggle.getAttribute("aria-expanded") === "true") === open) continue
      this.#expand(toggle, open, false)
      changed = true
    }
    if (changed) this.#announceExpansion(null, open)
  }

  /**
   * expansion-change: the open keys, and the row that changed (null for
   * every row).
   *
   * @param {string | null} key
   * @param {boolean} open
   */
  #announceExpansion(key, open) {
    const expanded = this.#toggles()
      .filter((toggle) => toggle.getAttribute("aria-expanded") === "true")
      .map((toggle) => toggle.getAttribute(`${DATA}-toggle`))
    this.dispatch("expansion-change", { detail: { expanded, key, open } })
  }

  // -- the table -------------------------------------------------------------------

  /** @returns {HTMLTableElement | null} this region's table */
  #table() {
    return this.element.querySelector(":scope > [data-slot='table-container'] > table")
  }

  /** @returns {HTMLTableCellElement[]} the heading row's cells */
  #headings() {
    const row = this.#table()?.tHead?.rows[0]
    return row ? [...row.cells] : []
  }

  /** @returns {HTMLTableRowElement[]} the body's rows, panels and the empty row aside */
  #rows() {
    const body = this.#table()?.tBodies[0]
    if (!body) return []
    return [...body.rows].filter((row) => row.getAttribute("data-slot") === "table-row" && !row.hasAttribute("data-expansion-panel"))
  }

  /**
   * @param {Element} row
   * @returns {Element | null} the panel its chevron controls
   */
  #panelOf(row) {
    const toggle = row.querySelector(`:scope > td > [${DATA}-toggle]`)
    return toggle ? document.getElementById(toggle.getAttribute("aria-controls") ?? "") : null
  }

  /** @returns {Element[]} the body rows' boxes, in their order */
  #boxes() {
    return this.#rows().map((row) => row.querySelector(`:scope > td [${DATA}-select]`)).filter(Boolean)
  }

  /** @returns {Element[]} the body rows' chevrons */
  #toggles() {
    return this.#rows().map((row) => row.querySelector(`:scope > td > [${DATA}-toggle]`)).filter(Boolean)
  }

  /**
   * @param {Element} node
   * @returns {boolean} whether the node is this table's and not a nested one's
   */
  #owns(node) {
    return node.closest(SLOT) === this.element
  }

  /**
   * Fills a phrase's %{names}.
   *
   * @param {string} words
   * @param {Object} fills
   * @returns {string}
   */
  #fill(words, fills) {
    return String(words ?? "").replace(/%\{(\w+)\}/g, (match, name) => (name in fills ? String(fills[name]) : match))
  }

  /**
   * Writes an element's text when it differs.
   *
   * @param {Element} node
   * @param {string} text
   */
  #text(node, text) {
    if (node.textContent !== text) node.textContent = text
  }

  /**
   * Sets an attribute, or removes it for null, touching it only when it differs.
   *
   * @param {Element} node
   * @param {string} name
   * @param {string | null} value
   */
  #attribute(node, name, value) {
    if (value == null) {
      if (node.hasAttribute(name)) node.removeAttribute(name)
    } else if (node.getAttribute(name) !== value) {
      node.setAttribute(name, value)
    }
  }
}
