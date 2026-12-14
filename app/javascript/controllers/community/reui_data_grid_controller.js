// Data grid: the server draws the page of rows, sorted and paged by the
// links in its headers and pagination. This controller keeps what a person
// changes without a round trip, as the original does in the browser:
//
// - column order and pinning, from the column menus' Pin and Move items, the
//   unpin buttons and the --pin, --move, --order, --show-column and
//   --hide-column commands. Every cell of a column (header, body, skeleton,
//   foot cells that name it, and its <col>) moves together; pinned columns
//   stick to their edge at offsets measured from the drawn widths;
// - column widths, from each header's resize handle (a drag, the arrow keys,
//   or a double click back to the server's width);
// - which tree rows are open, from each row's toggle and --expand-all or
//   --collapse-all; a row shows while every row above it is open;
// - the selection, which Poetry's checkbox group keeps, reported here;
// - the page size: the select's pick follows its link.
//
// Each change dispatches from the root: column-order-change { order },
// column-pin-change { column, pinned }, column-visibility-change { column,
// visible }, column-resize { column, size }, expanded-change { row,
// expanded, rows }, selection-change { count, ids } and page-size-change
// { pageSize, url } (cancelable: a cancelled one does not navigate). A morph
// puts the server's markup back; what a person changed is applied again.
//
// Adapted from ReUI's data grid (MIT, Copyright (c) 2025 Keenthemes Inc),
// https://github.com/keenthemes/reui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const TABLE = '[data-slot="reui-data-grid-table"]'
const HEAD = '[data-slot="reui-data-grid-head"]'
const EXPAND = '[data-slot="reui-data-grid-row-expand-button"]'
const ROW_SELECT = '[data-slot="reui-data-grid-row-select"]'
const TRIGGER = '[data-slot="dropdown-menu-trigger"]'
const MIN_WIDTH = 40
const STEP = 10

export default class extends Controller {
  static events = [
    "selection-change", "expanded-change", "column-order-change", "column-pin-change",
    "column-visibility-change", "column-resize", "page-size-change"
  ]

  #booted = false
  #morphing = false
  // What a person changed, applied again after a morph.
  #layout = null
  #widths = new Map()
  #opened = new Map()
  #pending = null
  #drag = null
  #observer = null

  connect() {
    const scope = scopeOf(this)
    scope.listen(document, "poetry:menu:select", (event) => this.#menuSelect(event))
    scope.listen(this.element, "poetry:menu:closed", () => this.#runPending())
    scope.listen(this.element, "turbo:morph-element", () => this.#morphed())
    this.#booted = true
    this.#placePins()
  }

  disconnect() {
    this.#booted = false
    this.#observer?.disconnect()
    this.#observer = null
    teardown(this)
  }

  // --- commands ---

  // A button's command (commandfor: the grid's id) or a "command" event with
  // { command, value }: --pin "id:start|end|", --move "id:start|end",
  // --order "id,id,...", --show-column "id", --hide-column "id",
  // --expand-all and --collapse-all.
  command(event) {
    const name = event.command ?? event.detail?.command
    const value = String(event.source?.value ?? event.detail?.value ?? "")
    const [id, side] = value.split(":")
    switch (name) {
      case "--pin": this.#pin(id, side === "start" || side === "end" ? side : null); break
      case "--move": this.#move(id, side === "start" ? -1 : 1); break
      case "--order": this.#order(value.split(",").map((part) => part.trim()).filter(Boolean)); break
      case "--show-column": this.#visibility(value, true); break
      case "--hide-column": this.#visibility(value, false); break
      case "--expand-all": this.#all(true); break
      case "--collapse-all": this.#all(false); break
    }
  }

  // --- tree rows ---

  // A row's toggle: open or close it, and show the rows under it that can show.
  toggleRow(event) {
    const button = event.currentTarget
    const row = button.closest("tr")
    const open = button.getAttribute("aria-expanded") !== "true"
    this.#setOpen(button, open)
    if (row?.dataset.rowId !== undefined) this.#opened.set(row.dataset.rowId, open)
    this.#reveal()
    this.dispatch("expanded-change", { detail: { row: row?.dataset.rowId ?? null, expanded: open, rows: this.#openRows() } })
  }

  #all(open) {
    for (const button of this.#expandButtons()) {
      const id = button.closest("tr")?.dataset.rowId
      this.#setOpen(button, open)
      if (id !== undefined) this.#opened.set(id, open)
    }
    this.#reveal()
    this.dispatch("expanded-change", { detail: { row: null, expanded: open, rows: this.#openRows() } })
  }

  #setOpen(button, open) {
    if (button.getAttribute("aria-expanded") === String(open)) return
    button.setAttribute("aria-expanded", String(open))
    const label = open ? button.dataset.collapseLabel : button.dataset.expandLabel
    if (label) button.setAttribute("aria-label", label)
  }

  // A row shows when its parent shows and is open; a detail row when its row does.
  #reveal() {
    const open = new Map()
    for (const row of this.#bodyRows()) {
      const parent = row.dataset.parentRowId
      const shown = parent === undefined ? true : open.get(parent) === true
      if (row.hidden === shown) row.hidden = !shown
      const id = row.dataset.rowId
      if (id === undefined) continue
      const button = row.querySelector(EXPAND)
      open.set(id, shown && button?.getAttribute("aria-expanded") === "true")
    }
  }

  #openRows() {
    return this.#expandButtons()
      .filter((button) => button.getAttribute("aria-expanded") === "true")
      .map((button) => button.closest("tr")?.dataset.rowId)
      .filter((id) => id !== undefined)
  }

  #expandButtons() {
    return this.#bodyRows().map((row) => row.querySelector(EXPAND)).filter(Boolean)
  }

  #bodyRows() {
    const table = this.#table()
    return table ? Array.from(table.tBodies).flatMap((body) => Array.from(body.rows)) : []
  }

  // --- selection ---

  // Poetry's checkbox group answered a box: report the selected rows.
  selectionChanged() {
    const ids = Array.from(this.element.querySelectorAll(`${ROW_SELECT}[aria-checked="true"]`))
      .filter((box) => box.closest("[data-controller~='community--reui-data-grid']") === this.element)
      .map((box) => box.dataset.rowId)
    this.dispatch("selection-change", { detail: { count: ids.length, ids } })
  }

  // --- the page size ---

  // The rows-per-page select's pick: follow its link, unless a listener
  // cancels page-size-change.
  pageSize(event) {
    const value = event.detail?.value
    let urls = {}
    try {
      urls = JSON.parse(event.currentTarget.dataset.urls || "{}")
    } catch {
      urls = {}
    }
    const url = urls?.[value]
    if (!url) return
    const change = this.dispatch("page-size-change", { detail: { pageSize: Number(value), url }, cancelable: true })
    if (change.defaultPrevented) return
    // A link's click, so Turbo (and a frame round the grid) takes the visit.
    const link = document.createElement("a")
    link.href = url
    link.hidden = true
    this.element.append(link)
    link.click()
    link.remove()
  }

  // --- the column menus ---

  // A menu item of this grid's (the menu portals to the body while open):
  // its action runs once the menu has closed, so the header that holds the
  // menu moves only after focus has gone back to its trigger.
  #menuSelect(event) {
    const item = event.detail?.item
    const action = item?.getAttribute?.("data-reui-data-grid-action")
    if (!action || !this.#owns(item) || item.getAttribute("aria-disabled") === "true") return
    const id = item.getAttribute("data-reui-data-grid-column")
    this.#pending = { action, id }
    setTimeout(() => this.#runPending(), 400)
  }

  #runPending() {
    const pending = this.#pending
    if (!pending || !this.#booted) return
    this.#pending = null
    const pinned = this.#head(pending.id)?.dataset.pinned ?? null
    switch (pending.action) {
      case "pin-start": this.#pin(pending.id, pinned === "start" ? null : "start"); break
      case "pin-end": this.#pin(pending.id, pinned === "end" ? null : "end"); break
      case "move-start": this.#move(pending.id, -1); break
      case "move-end": this.#move(pending.id, 1); break
    }
  }

  // A header's unpin button: unpin, and give its menu button the focus.
  unpin(event) {
    const id = event.currentTarget.getAttribute("data-reui-data-grid-column")
    this.#pin(id, null)
    this.#head(id)?.querySelector(TRIGGER)?.focus()
  }

  // Whether a menu item belongs to this grid: its menu's trigger sits here.
  #owns(item) {
    if (this.element.contains(item)) return true
    const menu = item.closest('[role="menu"]')
    const trigger = menu ? document.getElementById(menu.getAttribute("aria-labelledby") || "") : null
    return Boolean(trigger && this.element.contains(trigger))
  }

  // --- column order, pins and visibility ---

  // The layout as drawn: the column order (pins aside, so an unpinned
  // column goes back to its place), the pins in the order they were made,
  // and the hidden columns.
  #layoutNow() {
    const heads = this.#heads()
    const place = (head, index) => Number(head.dataset.columnOrder ?? index)
    return {
      order: heads.map((head, index) => [ head, place(head, index) ]).sort((a, b) => a[1] - b[1]).map(([ head ]) => head.dataset.columnId),
      pins: new Map(heads.filter((head) => head.dataset.pinned).map((head) => [ head.dataset.columnId, head.dataset.pinned ])),
      hidden: new Set(heads.filter((head) => head.hidden).map((head) => head.dataset.columnId))
    }
  }

  #pin(id, side) {
    const layout = this.#layoutNow()
    if (!layout.order.includes(id) || (layout.pins.get(id) ?? null) === side) return
    if (side) {
      layout.pins.delete(id)
      layout.pins.set(id, side)
    } else {
      layout.pins.delete(id)
    }
    this.#apply(layout)
    this.dispatch("column-pin-change", { detail: { column: id, pinned: side } })
  }

  #move(id, step) {
    const layout = this.#layoutNow()
    if (layout.pins.has(id)) return
    const peers = layout.order.filter((other) => !layout.pins.has(other) && !layout.hidden.has(other))
    const at = peers.indexOf(id)
    const neighbour = peers[at + step]
    if (at === -1 || neighbour === undefined) return
    const order = layout.order.filter((other) => other !== id)
    const anchor = order.indexOf(neighbour)
    order.splice(step < 0 ? anchor : anchor + 1, 0, id)
    layout.order = order
    this.#apply(layout)
    this.dispatch("column-order-change", { detail: { order: this.#layoutNow().order } })
  }

  #order(ids) {
    const layout = this.#layoutNow()
    const known = ids.filter((id) => layout.order.includes(id))
    layout.order = [ ...known, ...layout.order.filter((id) => !known.includes(id)) ]
    this.#apply(layout)
    this.dispatch("column-order-change", { detail: { order: this.#layoutNow().order } })
  }

  #visibility(id, visible) {
    const layout = this.#layoutNow()
    if (!layout.order.includes(id) || layout.hidden.has(id) === !visible) return
    if (visible) layout.hidden.delete(id)
    else layout.hidden.add(id)
    this.#apply(layout)
    this.dispatch("column-visibility-change", { detail: { column: id, visible } })
  }

  // Draws a layout: every row's cells in the new order (pinned to the start
  // first, pinned to the end last, the filler between), the pin and edge
  // marks, the menus' items, and the pinned offsets. Focus inside the grid
  // stays where it was.
  #apply(layout) {
    const table = this.#table()
    if (!table) return
    const focused = this.element.contains(document.activeElement) ? document.activeElement : null
    const starts = [ ...layout.pins ].filter(([, side]) => side === "start").map(([ id ]) => id)
    const ends = [ ...layout.pins ].filter(([, side]) => side === "end").map(([ id ]) => id)
    const center = layout.order.filter((id) => !layout.pins.has(id))
    const drawn = [ ...starts, ...center, ...ends ]
    const lastCenter = [ ...starts, ...center ].filter((id) => !layout.hidden.has(id)).at(-1)
    const last = drawn.filter((id) => !layout.hidden.has(id)).at(-1)
    const rows = [ table.querySelector("colgroup"), ...table.rows ].filter(Boolean)

    for (const row of rows) {
      const cells = new Map()
      for (const cell of row.children) if (cell.dataset.columnId) cells.set(cell.dataset.columnId, cell)
      if (!cells.size) continue
      const filler = Array.from(row.children).find((cell) => cell.hasAttribute("data-fill"))
      const ordered = drawn.map((id) => cells.get(id)).filter(Boolean)
      if (filler) ordered.splice(ordered.filter((cell) => layout.pins.get(cell.dataset.columnId) !== "end").length, 0, filler)
      for (const cell of row.children) if (!ordered.includes(cell)) ordered.push(cell)
      row.append(...ordered)

      ordered.forEach((cell) => {
        const id = cell.dataset.columnId
        if (!id) return
        const side = layout.pins.get(id)
        this.#mark(cell, "data-pinned", side ?? null)
        this.#mark(cell, "data-last-col", side === "start" && id === starts.at(-1) ? "start" : side === "end" && id === ends[0] ? "end" : null)
        this.#mark(cell, "data-last", id === last ? "" : null)
        this.#mark(cell, "data-last-center", id === lastCenter ? "" : null)
        if (cell.localName === "col" || cell.localName === "th" || cell.localName === "td") {
          if (cell.hidden !== layout.hidden.has(id)) cell.hidden = layout.hidden.has(id)
        }
        if (cell.dataset.columnIndex !== undefined) cell.dataset.columnIndex = String(drawn.indexOf(id))
        if (cell.dataset.columnOrder !== undefined) cell.dataset.columnOrder = String(layout.order.indexOf(id))
        if (!side) {
          cell.style.removeProperty("inset-inline-start")
          cell.style.removeProperty("inset-inline-end")
        }
      })
    }

    this.#layout = { order: [ ...layout.order ], pins: new Map(layout.pins), hidden: new Set(layout.hidden) }
    this.#syncMenus()
    this.#placePins()
    if (focused && !this.element.contains(document.activeElement)) focused.focus()
  }

  #mark(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  // The menus' Pin items show a check on the column's side, and Move items
  // are disabled where the column cannot go.
  #syncMenus() {
    const layout = this.#layoutNow()
    const peers = layout.order.filter((id) => !layout.pins.has(id) && !layout.hidden.has(id))
    const items = Array.from(document.querySelectorAll("[data-reui-data-grid-action]")).filter((item) => this.#owns(item))
    for (const item of items) {
      const id = item.getAttribute("data-reui-data-grid-column")
      const action = item.getAttribute("data-reui-data-grid-action")
      if (action.startsWith("pin-")) {
        this.#mark(item, "data-pin-active", layout.pins.get(id) === action.slice(4) ? "" : null)
      } else {
        const at = peers.indexOf(id)
        const blocked = layout.pins.has(id) || at === -1 || (action === "move-start" ? at === 0 : at === peers.length - 1)
        this.#mark(item, "aria-disabled", blocked ? "true" : null)
        this.#mark(item, "data-disabled", blocked ? "" : null)
      }
    }
  }

  // Each pinned column's offset from its edge: the drawn widths of the
  // pinned columns before it.
  #placePins() {
    const heads = this.#heads().filter((head) => !head.hidden)
    const pinned = heads.filter((head) => head.dataset.pinned)
    if (pinned.length && !this.#observer && typeof ResizeObserver !== "undefined") {
      this.#observer = new ResizeObserver(() => this.#placePins())
      const table = this.#table()
      if (table) this.#observer.observe(table)
    }
    if (!pinned.length) return
    const offsets = new Map()
    let start = 0
    for (const head of heads.filter((head) => head.dataset.pinned === "start")) {
      offsets.set(head.dataset.columnId, [ "inset-inline-start", start ])
      start += head.getBoundingClientRect().width
    }
    let end = 0
    for (const head of heads.filter((head) => head.dataset.pinned === "end").reverse()) {
      offsets.set(head.dataset.columnId, [ "inset-inline-end", end ])
      end += head.getBoundingClientRect().width
    }
    const table = this.#table()
    for (const cell of table.querySelectorAll("th[data-pinned], td[data-pinned]")) {
      const offset = offsets.get(cell.dataset.columnId)
      if (!offset) continue
      const [ property, value ] = offset
      const other = property === "inset-inline-start" ? "inset-inline-end" : "inset-inline-start"
      if (cell.style.getPropertyValue(property) !== `${value}px`) cell.style.setProperty(property, `${value}px`)
      cell.style.removeProperty(other)
    }
  }

  // --- resizing ---

  resizeStart(event) {
    if (event.button !== 0) return
    const handle = event.currentTarget
    const head = handle.closest("th")
    if (!head) return
    event.preventDefault()
    event.stopPropagation()
    const pointer = event.pointerId
    try {
      handle.setPointerCapture(pointer)
    } catch {
      // A pointer that is gone cannot be captured; the drag still follows it.
    }
    this.#drag = { handle, id: handle.dataset.columnId, x: event.clientX, width: head.getBoundingClientRect().width, sign: this.#sign(head) }
    handle.setAttribute("data-resizing", "")
    const move = (moved) => this.#resizeMove(moved)
    const end = () => {
      handle.removeEventListener("pointermove", move)
      handle.removeEventListener("pointerup", end)
      handle.removeEventListener("pointercancel", end)
      handle.removeEventListener("lostpointercapture", end)
      this.#resizeEnd()
    }
    handle.addEventListener("pointermove", move)
    handle.addEventListener("pointerup", end)
    handle.addEventListener("pointercancel", end)
    handle.addEventListener("lostpointercapture", end)
  }

  #resizeMove(event) {
    const drag = this.#drag
    if (!drag) return
    this.#size(drag.handle, drag.width + ((event.clientX - drag.x) * drag.sign))
  }

  #resizeEnd() {
    const drag = this.#drag
    if (!drag) return
    this.#drag = null
    drag.handle.removeAttribute("data-resizing")
    this.#resized(drag.handle)
  }

  // The arrow keys narrow or widen the column by 10px (50px with Shift);
  // Home goes back to the server's width.
  resizeKey(event) {
    const handle = event.currentTarget
    const head = handle.closest("th")
    if (!head) return
    const step = event.shiftKey ? STEP * 5 : STEP
    const sign = this.#sign(head)
    let width
    if (event.key === "ArrowRight") width = head.getBoundingClientRect().width + (step * sign)
    else if (event.key === "ArrowLeft") width = head.getBoundingClientRect().width - (step * sign)
    else if (event.key === "Home") width = Number(handle.dataset.defaultSize)
    else return
    event.preventDefault()
    this.#size(handle, width)
    this.#resized(handle)
  }

  // A double click puts the server's width back.
  resizeReset(event) {
    const handle = event.currentTarget
    this.#size(handle, Number(handle.dataset.defaultSize))
    this.#resized(handle)
  }

  #size(handle, width) {
    const id = handle.dataset.columnId
    const size = Math.max(MIN_WIDTH, Math.round(width))
    const col = this.#table()?.querySelector(`col[data-column-id="${CSS.escape(id)}"]`)
    if (col && col.getAttribute("width") !== String(size)) col.setAttribute("width", String(size))
    handle.setAttribute("aria-valuenow", String(size))
    this.#widths.set(id, size)
    this.#placePins()
  }

  #resized(handle) {
    this.dispatch("column-resize", { detail: { column: handle.dataset.columnId, size: Number(handle.getAttribute("aria-valuenow")) } })
  }

  // An end-pinned column grows from its start edge, and a right-to-left one
  // mirrors the pointer.
  #sign(head) {
    const rtl = getComputedStyle(head).direction === "rtl"
    return (rtl !== (head.dataset.pinned === "end")) ? -1 : 1
  }

  // --- morphs ---

  #morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.#booted) return
      if (this.#layout) this.#apply({ order: this.#layout.order, pins: this.#layout.pins, hidden: this.#layout.hidden })
      for (const [ id, size ] of this.#widths) {
        const handle = this.element.querySelector(`[data-slot="reui-data-grid-resize-handle"][data-column-id="${CSS.escape(id)}"]`)
        if (handle) this.#size(handle, size)
      }
      for (const button of this.#expandButtons()) {
        const id = button.closest("tr")?.dataset.rowId
        if (this.#opened.has(id)) this.#setOpen(button, this.#opened.get(id))
      }
      if (this.#opened.size) this.#reveal()
      this.#placePins()
    })
  }

  // --- lookups ---

  #table() {
    return Array.from(this.element.querySelectorAll(TABLE)).find((table) => this.#mine(table)) ?? null
  }

  #heads() {
    const table = this.#table()
    return table ? Array.from(table.querySelectorAll(`:scope > thead > tr > ${HEAD}`)) : []
  }

  #head(id) {
    return this.#heads().find((head) => head.dataset.columnId === id) ?? null
  }

  // Whether an element is this grid's own, not a grid nested in a cell.
  #mine(element) {
    return element.closest("[data-controller~='community--reui-data-grid']") === this.element
  }
}
