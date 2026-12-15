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
// Grouping. A press on a group header row (or its chevron) folds or opens
// its group: the chevron's aria-expanded and name follow, the header takes
// data-collapsed, the group's rows are hidden or shown, and group-change
// carries the folded keys. --group-by moves the rows under another
// grouping's headers, in the current sort within each group.
//
// Filtering. --filter shows the rows whose keys it lists (every row for
// "") and hides the rest; group headers count what they show and hide when
// empty, the empty row shows when nothing is left, and filter-change
// carries the keys shown. A row is hidden while it is filtered out or its
// group is folded; its open panel goes with it. Select-all and its mixed
// state count the rows shown.
//
// Columns. --hide-columns hides the columns whose keys it lists ("" shows
// every one): their cells, then the widths, the floors and the pinned
// offsets laid out again for the columns left, and every spanning cell's
// colspan. columns-change carries the keys hidden.
//
// From outside, a button with commandfor the table's id sends a command:
// --clear-selection, --select-all, --expand-all, --collapse-all, --sort
// (the button's value: "key", "key:descending", or "" to clear), --resort
// (the rows in the current sort again, after a host changed a sort value;
// it dispatches sort-change as a press does), --filter, --toggle-group
// (value: the group's key), --expand-groups, --collapse-groups, --group-by
// (value: the grouping's name) and --hide-columns. A list value is JSON
// ('["a","b"]') or comma-separated. A script sends the same as a "command"
// CustomEvent whose detail is { command, value } (value may be an array).
//
// Adapted from Astryx's Table (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: the scroll wrapper in
// packages/core/src/Table/Table.tsx, its scroll state from
// hooks/useScrollableArea.ts and its fades from hooks/scrollEdgeFade.ts,
// the plugins plugins/sortable/useTableSortable.tsx,
// useTableSortableState.tsx, plugins/selection/useTableSelection.tsx,
// useTableSelectionState.tsx, plugins/rowExpansion/useTableRowExpansion.tsx,
// plugins/groupedRows/useTableGroupedRows.tsx,
// plugins/stickyColumns/useTableStickyColumns.tsx, plugins/filtering and
// columnUtils.ts at v0.7.22.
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
const OWN_PRESS = 'a, button, input, select, textarea, [role="button"], [role="checkbox"], [role="menuitem"], [role="separator"]'
const GROUP_TOGGLE = '[data-slot="astryx-component-table-group-toggle"]'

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

    const header = target.closest("tr[data-group-header]")
    if (header && this.#owns(header)) {
      const control = target.closest(OWN_PRESS)
      if (control && header.contains(control) && !control.matches(GROUP_TOGGLE)) return
      this.#toggleGroup(header.getAttribute("data-group") ?? "")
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
      case "--resort": this.#resort(); break
      case "--filter": this.#filter(value); break
      case "--toggle-group": this.#toggleGroup(String(value)); break
      case "--expand-groups": this.#foldEvery(false); break
      case "--collapse-groups": this.#foldEvery(true); break
      case "--group-by": this.#groupBy(String(value)); break
      case "--hide-columns": this.#hideColumns(value); break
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
    const sequence = this.#sequence(ordered)
    const current = [...body.children]
    if (sequence.length === current.length && sequence.every((node, place) => node === current[place])) return

    const move = (node) => (typeof body.moveBefore === "function" ? body.moveBefore(node, null) : body.append(node))
    for (const node of sequence) move(node)
  }

  /**
   * The body's rows in their final order: each row with its panel; when
   * grouped, under the current grouping's headers in their order, the
   * other groupings' headers after them; the empty row last.
   *
   * @param {Array<{row: Element, panel: Element | null}>} ordered
   * @returns {Element[]}
   */
  #sequence(ordered) {
    const body = this.#table()?.tBodies[0]
    const withPanels = (list) => list.flatMap(({ row, panel }) => (panel ? [row, panel] : [row]))
    const others = [...(body?.children ?? [])].filter((node) => node.matches(`[data-slot="astryx-component-table-empty"]`))
    if (!this.element.hasAttribute("data-grouped")) return [...withPanels(ordered), ...others]

    const grouping = this.element.getAttribute("data-grouping") ?? ""
    const headers = this.#groupHeaders()
    const active = headers.filter((header) => header.getAttribute("data-grouping") === grouping)
    const byGroup = new Map(active.map((header) => [header.getAttribute("data-group"), []]))
    const loose = []
    for (const entry of ordered) {
      const bucket = byGroup.get(this.#groupOf(entry.row, grouping))
      if (bucket) bucket.push(entry)
      else loose.push(entry)
    }
    return [
      ...active.flatMap((header) => [header, ...withPanels(byGroup.get(header.getAttribute("data-group")))]),
      ...withPanels(loose),
      ...headers.filter((header) => header.getAttribute("data-grouping") !== grouping),
      ...others
    ]
  }

  /** --resort: the rows in the current sort again, and sort-change as a press sends it. */
  #resort() {
    const sort = this.#sortState()
    this.#sortRows(sort)
    if (this.element.hasAttribute(`data-${this.identifier}-sort-value`)) this.dispatch("sort-change", { detail: { sort } })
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
      this.#setEvery(event.detail?.checked === true)
    } else if (!box.hasAttribute(`${DATA}-select`)) {
      return
    }
    this.#syncSelection(true)
  }

  /**
   * --select-all: every row shown, as select-all's press; --clear-selection:
   * every row's box, hidden rows too.
   *
   * @param {boolean} on
   */
  #selectEvery(on) {
    if (!this.element.hasAttribute("data-selection")) return
    if (on) this.#setEvery(true)
    else for (const box of this.#boxes()) this.#check(box, false)
    this.#syncSelection(true)
  }

  /**
   * Select-all's press, as the original's onSelectAll: on, every row shown
   * is selected; off, every row shown is let go. A row a filter or a
   * folded group hides keeps its state either way (--clear-selection
   * empties the selection).
   *
   * @param {boolean} on
   */
  #setEvery(on) {
    for (const box of this.#boxes()) {
      if (!box.closest("tr")?.hidden) this.#check(box, on)
    }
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
    let shown = 0
    let shownOn = 0
    for (const box of boxes) {
      const on = box.getAttribute("aria-checked") === "true"
      const row = box.closest("tr")
      if (row) {
        this.#attribute(row, "data-selected", on ? "true" : null)
        this.#attribute(row, "aria-selected", on ? "true" : null)
      }
      if (on) chosen.push(box.getAttribute(`${DATA}-select`))
      if (row?.hidden) continue
      shown += 1
      if (on) shownOn += 1
    }
    // Select-all reads the rows shown; the count and the event every row.
    const all = this.#table()?.tHead?.querySelector(`[${DATA}-select-all]`)
    this.#check(all, shownOn === 0 ? false : shownOn === shown ? true : "indeterminate")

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
    if (panel) panel.hidden = !open || row?.hidden === true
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

  // -- grouping and filtering -------------------------------------------------------

  /**
   * Folds or opens a group of the current grouping, then shows it.
   *
   * @param {string} key - the group's key
   * @param {boolean} [collapsed] - its new state; the other one when unset
   */
  #toggleGroup(key, collapsed) {
    const header = this.#activeHeaders().find((each) => each.getAttribute("data-group") === key)
    if (!header) return
    const fold = collapsed ?? !header.hasAttribute("data-collapsed")
    if (fold === header.hasAttribute("data-collapsed")) return
    this.#fold(header, fold)
    this.#applyVisibility()
    this.#announceGroups(key, fold)
  }

  /**
   * --expand-groups and --collapse-groups: every group of the current grouping.
   *
   * @param {boolean} collapsed
   */
  #foldEvery(collapsed) {
    let changed = false
    for (const header of this.#activeHeaders()) {
      if (header.hasAttribute("data-collapsed") === collapsed) continue
      this.#fold(header, collapsed)
      changed = true
    }
    if (!changed) return
    this.#applyVisibility()
    this.#announceGroups(null, collapsed)
  }

  /**
   * A header's state: data-collapsed, and its chevron's aria-expanded and name.
   *
   * @param {Element} header
   * @param {boolean} collapsed
   */
  #fold(header, collapsed) {
    this.#attribute(header, "data-collapsed", collapsed ? "" : null)
    const toggle = header.querySelector(GROUP_TOGGLE)
    if (!toggle) return
    this.#attribute(toggle, "aria-expanded", String(!collapsed))
    const label = toggle.getAttribute(collapsed ? "data-expand-label" : "data-collapse-label")
    if (label) this.#attribute(toggle, "aria-label", label)
  }

  /**
   * --group-by: the rows under another grouping's headers, in the current
   * sort within each group.
   *
   * @param {string} name - the grouping
   */
  #groupBy(name) {
    if (!this.element.hasAttribute("data-grouped") || name === this.element.getAttribute("data-grouping")) return
    if (!this.#groupHeaders().some((header) => header.getAttribute("data-grouping") === name)) return
    this.element.setAttribute("data-grouping", name)
    for (const row of this.#rows()) this.#attribute(row, "data-group", this.#groupOf(row, name))
    this.#sortRows(this.#sortState())
    this.#applyVisibility()
    this.#announceGroups(null, null)
  }

  /**
   * group-change: the grouping, the group that changed (null for every
   * group), its state, and the folded keys.
   *
   * @param {string | null} group
   * @param {boolean | null} collapsed
   */
  #announceGroups(group, collapsed) {
    const collapsedGroups = this.#activeHeaders()
      .filter((header) => header.hasAttribute("data-collapsed"))
      .map((header) => header.getAttribute("data-group"))
    const grouping = this.element.getAttribute("data-grouping")
    this.dispatch("group-change", { detail: { grouping, group, collapsed, collapsedGroups } })
  }

  /**
   * --filter: shows the rows whose keys the value lists (every row for an
   * empty value), hides the rest, and sends filter-change.
   *
   * @param {string | string[]} value
   */
  #filter(value) {
    if (!this.element.hasAttribute("data-filterable")) return
    const keys = this.#list(value)
    const shown = keys == null ? null : new Set(keys)
    for (const row of this.#rows()) {
      const out = shown != null && !shown.has(row.getAttribute("data-key") ?? "")
      this.#attribute(row, `${DATA}-filtered`, out ? "" : null)
    }
    this.#applyVisibility()
    const kept = this.#rows().filter((row) => !row.hasAttribute(`${DATA}-filtered`)).map((row) => row.getAttribute("data-key"))
    this.dispatch("filter-change", { detail: { shown: kept, count: kept.length } })
  }

  /**
   * Shows what the filter and the folded groups leave: each row, its
   * panel, each group header and its count, and the empty row; then the
   * selection over the rows shown.
   */
  #applyVisibility() {
    const grouped = this.element.hasAttribute("data-grouped")
    if (!grouped && !this.element.hasAttribute("data-filterable")) return
    const grouping = this.element.getAttribute("data-grouping") ?? ""
    const headers = grouped ? this.#groupHeaders() : []
    const folded = new Set(headers
      .filter((header) => header.getAttribute("data-grouping") === grouping && header.hasAttribute("data-collapsed"))
      .map((header) => header.getAttribute("data-group")))
    const counts = new Map()
    let left = 0
    for (const row of this.#rows()) {
      const filtered = row.hasAttribute(`${DATA}-filtered`)
      const groups = grouped ? this.#groupsOf(row) : {}
      if (!filtered) {
        left += 1
        for (const [name, group] of Object.entries(groups)) counts.set(`${name}\n${group}`, (counts.get(`${name}\n${group}`) ?? 0) + 1)
      }
      const hide = filtered || (grouped && folded.has(groups[grouping]))
      if (row.hidden !== hide) row.hidden = hide
      const panel = this.#panelOf(row)
      if (panel && panel.hidden !== (hide || !row.hasAttribute("data-expanded"))) panel.hidden = !panel.hidden
    }
    for (const header of headers) {
      const count = counts.get(`${header.getAttribute("data-grouping")}\n${header.getAttribute("data-group")}`) ?? 0
      const hide = header.getAttribute("data-grouping") !== grouping || count === 0
      if (header.hidden !== hide) header.hidden = hide
      for (const number of header.querySelectorAll(`[${DATA}-group-count]`)) this.#text(number, String(count))
    }
    const empty = this.#table()?.tBodies[0]?.querySelector(':scope > tr[data-filter-empty]')
    if (empty && empty.hidden !== left > 0) empty.hidden = left > 0
    if (this.element.hasAttribute("data-selection")) this.#syncSelection(true)
  }

  /**
   * A row's group in every grouping: its JSON with several, else its data-group.
   *
   * @param {Element} row
   * @returns {Object<string, string>}
   */
  #groupsOf(row) {
    const own = row.getAttribute(`${DATA}-groups`)
    if (own) {
      try {
        return JSON.parse(own) ?? {}
      } catch {
        return {}
      }
    }
    return { [this.element.getAttribute("data-grouping") ?? ""]: row.getAttribute("data-group") ?? "" }
  }

  /**
   * @param {Element} row
   * @param {string} grouping
   * @returns {string} the row's group in a grouping
   */
  #groupOf(row, grouping) {
    return this.#groupsOf(row)[grouping] ?? row.getAttribute("data-group") ?? ""
  }

  /** @returns {HTMLTableRowElement[]} every group header row, in order */
  #groupHeaders() {
    const body = this.#table()?.tBodies[0]
    return body ? [...body.rows].filter((row) => row.hasAttribute("data-group-header")) : []
  }

  /** @returns {HTMLTableRowElement[]} the current grouping's header rows */
  #activeHeaders() {
    const grouping = this.element.getAttribute("data-grouping")
    return this.#groupHeaders().filter((header) => header.getAttribute("data-grouping") === grouping)
  }

  /**
   * A list a command carries: an array, JSON, or comma-separated words;
   * null for an empty value.
   *
   * @param {unknown} value
   * @returns {string[] | null}
   */
  #list(value) {
    if (Array.isArray(value)) return value.map(String)
    const text = String(value ?? "").trim()
    if (text === "") return null
    if (text.startsWith("[")) {
      try {
        const parsed = JSON.parse(text)
        if (Array.isArray(parsed)) return parsed.map(String)
      } catch {
        // Not JSON: read it as words.
      }
    }
    return text.split(",").map((word) => word.trim()).filter(Boolean)
  }

  // -- columns ------------------------------------------------------------------------

  /**
   * --hide-columns: hides the columns the value lists and shows the rest,
   * then lays the table out again and sends columns-change.
   *
   * @param {string | string[]} value
   */
  #hideColumns(value) {
    if (!this.element.hasAttribute("data-columns")) return
    const table = this.#table()
    if (!table) return
    const hidden = new Set(this.#list(value) ?? [])
    let changed = false
    for (const row of table.rows) {
      for (const cell of row.cells) {
        const key = cell.getAttribute("data-column-key")
        if (key == null || cell.hidden === hidden.has(key)) continue
        cell.hidden = hidden.has(key)
        changed = true
      }
    }
    if (!changed) return
    this.#layout()
    const keys = this.#headings().filter((heading) => heading.hidden).map((heading) => heading.getAttribute("data-column-key"))
    this.dispatch("columns-change", { detail: { hidden: keys } })
  }

  /**
   * The server's width rules again for the columns shown: each heading's
   * width and floor, the table's floor, each pinned column's offset (the
   * widths, at the floor, of the shown columns between it and its edge),
   * written through the stylesheet's object model; and every spanning
   * cell's colspan.
   */
  #layout() {
    const table = this.#table()
    if (!table) return
    const headings = this.#headings()
    const count = Math.max(1, headings.filter((heading) => !heading.hidden).length)
    for (const cell of table.querySelectorAll(`:scope > :is(tbody, tfoot) > tr > [${DATA}-span]`)) {
      if (cell.colSpan !== count) cell.colSpan = count
    }

    const specs = headings.map((heading) => {
      const [type, value, floor] = (heading.getAttribute(`${DATA}-width`) ?? "flexible 1 60").split(" ")
      return { heading, type, value: Number(value), floor: type === "pixel" ? Number(value) : Number(floor) }
    })
    const shown = specs.filter((spec) => !spec.heading.hidden)
    const total = shown.filter((spec) => spec.type !== "pixel").reduce((sum, spec) => sum + spec.value, 0)
    const pixels = shown.filter((spec) => spec.type === "pixel").reduce((sum, spec) => sum + spec.value, 0)
    const room = total > 0 ? Math.max(0, ...shown.filter((spec) => spec.type !== "pixel").map((spec) => spec.floor * total / spec.value)) : 0
    const number = (value) => String(Math.round(value * 10000) / 10000)
    const rules = []
    if (pixels + room > 0) rules.push(`TABLE { min-width: ${number(pixels + room)}px; }`)
    specs.forEach((spec, index) => {
      if (spec.heading.hidden) return
      const pixel = spec.type === "pixel"
      spec.atFloor = pixel ? spec.value : room * spec.value / total
      const width = pixel ? `${number(spec.value)}px` : total > 0 ? `${number(spec.value / total * 100)}%` : null
      rules.push(`TABLE > thead > tr > th:nth-child(${index + 1}) { ${width ? `width: ${width}; ` : ""}min-width: ${number(spec.floor)}px; }`)
    })
    for (const edge of ["start", "end"]) {
      const pinned = specs.map((spec, index) => ({ spec, index })).filter(({ spec }) => spec.heading.getAttribute("data-pinned") === edge)
      if (edge === "end") pinned.reverse()
      let travelled = 0
      for (const { spec, index } of pinned) {
        if (spec.heading.hidden) continue
        rules.push(`TABLE > :is(thead, tbody, tfoot) > tr > [data-pinned]:nth-child(${index + 1}) { inset-inline-${edge}: ${number(travelled)}px; }`)
        travelled += spec.atFloor
      }
    }

    const scope = this.element.getAttribute(`${DATA}-widths`)
    const sheet = this.element.querySelector(":scope > style")?.sheet
    if (!scope || !sheet) return
    const prefix = `[${DATA}-widths="${scope}"] > [data-slot="table-container"] > table`
    while (sheet.cssRules.length > 0) sheet.deleteRule(0)
    for (const rule of rules) sheet.insertRule(rule.replaceAll("TABLE", prefix), sheet.cssRules.length)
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

  /** @returns {HTMLTableRowElement[]} the body's rows, panels, group headers and the empty row aside */
  #rows() {
    const body = this.#table()?.tBodies[0]
    if (!body) return []
    return [...body.rows].filter((row) => row.getAttribute("data-slot") === "table-row" &&
      !row.hasAttribute("data-expansion-panel") && !row.hasAttribute("data-group-header"))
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
