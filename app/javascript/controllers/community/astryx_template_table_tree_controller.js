// The repository tree's browser work. The server draws every entry of the
// tree as a row of the table, depth first, the rows under a closed folder
// hidden, each folder's message and date taken from the newest commit
// beneath it. This controller keeps the original's state and paints it:
//
// - the open folders: a folder's chevron opens and closes it, the
//   heading's chevron opens every folder or closes them all, and the
//   chevrons carry aria-expanded and, while open, aria-controls naming
//   the rows under them (the original's disclosure pattern);
// - the sort: the table sorts its rows flat and says so with sort-change;
//   the rows are then put back in tree order, each folder's entries in
//   the order the sort gave them, so an entry never leaves its folder;
// - Go to file: a query keeps every branch with a match at or under it
//   (a folder that matches keeps all it holds), opens every folder that
//   is left and suspends the chevrons; each folder's message and date are
//   worked out again from what is left. Clearing it brings back the
//   folders that were open before. A query that finds nothing shows the
//   empty state in place of the page's content;
// - the chosen folder: a folder's name chooses it (and opens it), a crumb
//   goes back up; the header shows that folder's path, the row is washed,
//   and the README card follows when the folder has one;
// - the arrow keys over the visible rows (the template's own treegrid
//   keys): Up and Down move, Right opens and then goes in, Left closes and
//   then goes to the parent, Home and End go to the ends; the row they
//   leave off at is the table's one Tab stop;
// - the column resize handles: a drag or the arrow keys move a heading's
//   end edge, the next column giving or taking the width, neither past
//   its floor; every heading is then held at its width in pixels;
// - the narrow bar's search button, which opens the field until it is
//   left empty; and the demo toasts.
//
// Adapted from Astryx's template-table-tree (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.jsx as @astryxdesign/cli 0.7.23 ships it, with
// packages/core/src/Table/plugins/tree/useTableTreeData.tsx,
// useTableTreeState.tsx and plugins/columnResize/useTableColumnResize.tsx
// at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-table-tree"
const TOAST = "poetry--core--toast"
// A resize handle's arrow step, and with Shift.
const STEP = 10
const LARGE_STEP = 50

export default class extends Controller {
  static values = { words: Object }

  #manual = new Set()
  #query = ""
  #chosen = ""
  #cursor = null
  #heldWidths = null
  #morphQueued = false
  #onMorph = null
  #observer = null

  /** Reads the open folders the server drew, paints, and measures the handles. */
  connect() {
    this.#manual = new Set(this.#toggles().filter((toggle) => toggle.getAttribute("aria-expanded") === "true")
      .map((toggle) => toggle.getAttribute(`${DATA}-toggle`)))
    this.#query = this.#needle(this.#input()?.value)
    this.#paint()
    this.#onMorph = () => {
      if (this.#morphQueued) return
      this.#morphQueued = true
      queueMicrotask(() => {
        this.#morphQueued = false
        if (!this.element.isConnected) return
        this.#paint({ resort: true })
        this.#restoreWidths()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    const table = this.#table()
    if (table && typeof ResizeObserver === "function") {
      this.#observer = new ResizeObserver(() => this.#measureHandles())
      this.#observer.observe(table)
    }
    this.#measureHandles()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
    this.#observer?.disconnect()
    this.#observer = null
  }

  // -- events --------------------------------------------------------------------

  /**
   * A click in the block: a chevron opens or closes its folder, the
   * heading's chevron every folder; a click elsewhere on a row makes it the
   * arrow keys' row and focuses it.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const target = event.target
    if (!(target instanceof Element)) return

    const toggle = target.closest(`[${DATA}-toggle]`)
    if (toggle && this.element.contains(toggle)) {
      this.#setOpen(toggle.getAttribute(`${DATA}-toggle`), toggle.getAttribute("aria-expanded") !== "true")
      return
    }
    if (target.closest(`[${DATA}-expand-all]`)) {
      this.#openAll()
      return
    }
    const row = target.closest("tr[data-key]")
    if (row && this.#rows().includes(row)) this.#moveTo(row.getAttribute("data-key"))
  }

  /**
   * A folder's name: it becomes the chosen folder, and opens.
   *
   * @param {MouseEvent} event
   */
  choose(event) {
    event.preventDefault()
    const folder = event.currentTarget.getAttribute(`${DATA}-folder`)
    if (folder == null) return
    this.#chosen = folder
    if (!this.#query) this.#manual.add(folder)
    this.#paint()
  }

  /**
   * A crumb: its folder becomes the chosen one ("" the repository).
   *
   * @param {MouseEvent} event
   */
  crumb(event) {
    this.#chooseCrumb(event.currentTarget.getAttribute(`${DATA}-crumb`))
  }

  /**
   * A menu row was chosen: a folded crumb, or a demo row's toast.
   *
   * @param {CustomEvent} event - poetry:menu:select
   */
  select(event) {
    const item = event.detail?.item
    if (!(item instanceof Element)) return
    if (item.hasAttribute(`${DATA}-crumb`)) {
      this.#chooseCrumb(item.getAttribute(`${DATA}-crumb`))
      return
    }
    const toast = item.getAttribute(`${DATA}-toast`)
    if (toast) this.#toast(toast)
  }

  /** A demo button: its toast. */
  toast(event) {
    const toast = event.currentTarget.getAttribute(`${DATA}-toast`)
    if (toast) this.#toast(toast)
  }

  /**
   * Each keystroke in Go to file, and its clear button.
   *
   * @param {CustomEvent} event - community--astryx-component-text-input:change
   */
  search(event) {
    if (!(event.target instanceof Element) || !event.target.contains(this.#input())) return
    const query = this.#needle(event.detail?.value)
    if (query === this.#query) return
    this.#query = query
    this.#paint()
  }

  /** The empty state's Clear search: empties the field as typing would. */
  clear() {
    const input = this.#input()
    if (!input) return
    input.value = ""
    input.dispatchEvent(new Event("input", { bubbles: true }))
  }

  /** The narrow bar's search button: the field takes its place, focused. */
  openSearch() {
    this.element.setAttribute(`${DATA}-search-open`, "")
    this.#input()?.focus()
  }

  /**
   * Focus left something: an empty field gives its place back to the
   * search button.
   *
   * @param {FocusEvent} event
   */
  left(event) {
    const input = this.#input()
    if (event.target === input && input.value === "") this.element.removeAttribute(`${DATA}-search-open`)
  }

  /** The table sorted its rows flat: back into tree order. */
  sorted() {
    this.#retree()
  }

  /**
   * The arrow keys over the visible rows, from anywhere in the table.
   *
   * @param {KeyboardEvent} event
   */
  key(event) {
    const table = this.#table()
    if (!table || event.defaultPrevented || !(event.target instanceof Node) || !table.contains(event.target)) return
    const rows = this.#rows().filter((row) => !row.hidden)
    if (rows.length === 0) return

    const index = rows.findIndex((row) => row.getAttribute("data-key") === this.#cursor)
    const current = index >= 0 ? rows[index] : null
    const toggle = current && this.#toggleOf(current)
    const open = toggle?.getAttribute("aria-expanded") === "true"
    const id = (row) => row?.getAttribute("data-key") ?? null
    let next = null
    switch (event.key) {
      case "ArrowDown":
        next = id(rows[index + 1]) ?? id(rows[0])
        break
      case "ArrowUp":
        next = index > 0 ? id(rows[index - 1]) : id(rows[0])
        break
      case "ArrowRight":
        if (!current) next = id(rows[0])
        else if (toggle && !open) this.#setOpen(id(current), true)
        else if (toggle) next = id(rows[index + 1])
        break
      case "ArrowLeft":
        if (!current) next = id(rows[0])
        else if (toggle && open) this.#setOpen(id(current), false)
        else {
          const parent = current.getAttribute(`${DATA}-parent`)
          next = rows.some((row) => id(row) === parent) ? parent : null
        }
        break
      case "Home":
        next = id(rows[0])
        break
      case "End":
        next = id(rows[rows.length - 1])
        break
      default:
        return
    }
    event.preventDefault()
    if (next != null && next !== this.#cursor) this.#moveTo(next)
  }

  // -- the tree ----------------------------------------------------------------------

  /** Opens or closes one folder; nothing while a query holds the tree open. */
  #setOpen(id, open) {
    if (this.#query || id == null) return
    if (open) this.#manual.add(id)
    else this.#manual.delete(id)
    this.#paint()
  }

  /** The heading's chevron: every folder open, or, when all are, none. */
  #openAll() {
    if (this.#query) return
    const folders = this.#rows().filter((row) => this.#isFolder(row)).map((row) => row.getAttribute("data-key"))
    const all = folders.length > 0 && folders.every((folder) => this.#manual.has(folder))
    this.#manual = all ? new Set() : new Set(folders)
    this.#paint()
  }

  #chooseCrumb(folder) {
    if (folder == null) return
    this.#chosen = folder
    this.#paint()
  }

  /**
   * Paints the state: which rows a query keeps, which folders are open,
   * which rows show, each folder's newest commit, the chevrons, the count,
   * the empty state, the chosen folder; then the order.
   *
   * @param {{ resort?: boolean }} options - resort even when no folder's values changed
   */
  #paint({ resort = false } = {}) {
    const rows = [...this.#rows()].sort((a, b) => this.#order(a) - this.#order(b))
    if (rows.length === 0) return
    const byId = new Map(rows.map((row) => [row.getAttribute("data-key"), row]))
    const children = new Map()
    for (const row of rows) {
      const parent = row.getAttribute(`${DATA}-parent`) ?? ""
      if (!children.has(parent)) children.set(parent, [])
      children.get(parent).push(row.getAttribute("data-key"))
    }

    // pruneTree: a branch stays when it matches or holds a match; a folder
    // that matches and holds none keeps everything it holds.
    const needle = this.#query
    const kept = new Set()
    if (needle) {
      const keepAll = (id) => {
        kept.add(id)
        for (const child of children.get(id) ?? []) keepAll(child)
      }
      const prune = (ids) => {
        let found = false
        for (const id of ids) {
          const self = this.#matches(byId.get(id), needle)
          const inner = children.has(id) ? prune(children.get(id)) : false
          if (!self && !inner) continue
          kept.add(id)
          found = true
          if (self && !inner) for (const child of children.get(id) ?? []) keepAll(child)
        }
        return found
      }
      prune(children.get("") ?? [])
    } else {
      for (const id of byId.keys()) kept.add(id)
    }

    // While a query holds, every folder left is open; the folders opened by
    // hand wait for it to clear.
    const keptChildren = (id) => (children.get(id) ?? []).filter((child) => kept.has(child))
    const folder = (id) => this.#isFolder(byId.get(id)) && keptChildren(id).length > 0
    const open = needle ? new Set([...kept].filter(folder)) : this.#manual
    const shown = (id) => {
      for (let parent = byId.get(id)?.getAttribute(`${DATA}-parent`); parent; parent = byId.get(parent)?.getAttribute(`${DATA}-parent`)) {
        if (!open.has(parent)) return false
      }
      return kept.has(id)
    }

    // withRollups, run again on what is left: a folder's message and date
    // come from the newest commit beneath it, the first of a tie.
    let moved = false
    const roll = (id) => {
      const inner = keptChildren(id)
      if (!this.#isFolder(byId.get(id)) || inner.length === 0) return id
      let newest = null
      for (const child of inner) {
        const leaf = roll(child)
        if (newest === null || this.#committed(byId.get(leaf)) > this.#committed(byId.get(newest))) newest = leaf
      }
      if (this.#copyCommit(byId.get(id), byId.get(newest))) moved = true
      return newest
    }
    for (const id of keptChildren("")) roll(id)

    for (const [id, row] of byId) this.#set(row, "hidden", shown(id) ? null : "")
    for (const [id, row] of byId) {
      const toggle = this.#toggleOf(row)
      if (!toggle) continue
      const opened = open.has(id) && kept.has(id)
      const controls = opened ? keptChildren(id).map((child) => byId.get(child).id).join(" ") : null
      this.#set(toggle, "aria-expanded", String(opened))
      this.#set(toggle, "aria-label", this.wordsValue[opened ? "collapseRow" : "expandRow"] ?? null)
      this.#set(toggle, "aria-controls", controls || null)
    }

    const folders = [...kept].filter(folder)
    const all = folders.length > 0 && folders.every((id) => open.has(id))
    const expandAll = this.element.querySelector(`[${DATA}-expand-all]`)
    if (expandAll) this.#set(expandAll, "aria-expanded", String(all))
    const label = expandAll && document.getElementById(expandAll.getAttribute("aria-labelledby"))
    const words = this.wordsValue[all ? "collapseAll" : "expandAll"]
    if (label && words && label.textContent !== words) label.textContent = words

    // The tally beside the field counts true matches across the whole tree.
    const count = this.element.querySelector(`[${DATA}-count]`)
    if (count) {
      const matches = needle ? rows.filter((row) => this.#matches(row, needle)).length : 0
      const text = matches > 0 ? `${matches} ${this.wordsValue[matches === 1 ? "result" : "results"]}` : ""
      if (count.textContent !== text) count.textContent = text
      this.#set(count, "hidden", text ? null : "")
    }
    const empty = needle !== "" && kept.size === 0
    this.#set(this.element, `${DATA}-empty`, empty ? "" : null)
    const emptyState = this.element.querySelector(`.astryx-template-table-tree-empty`)
    if (emptyState) this.#set(emptyState, "hidden", empty ? null : "")
    const body = this.element.querySelector(`.astryx-template-table-tree-body`)
    if (body) this.#set(body, "hidden", empty ? "" : null)

    this.#paintChosen(byId)
    if (moved || resort) this.#resort()
    else this.#retree()
    this.#paintCursor()
  }

  /**
   * The chosen folder: its row washed and aria-selected, its path in the
   * header, its README (or none).
   *
   * @param {Map<string, Element>} byId
   */
  #paintChosen(byId) {
    for (const [id, row] of byId) this.#set(row, "aria-selected", id === this.#chosen ? "true" : null)
    for (const trail of this.element.querySelectorAll(`[${DATA}-trail]`)) {
      this.#set(trail, "hidden", trail.getAttribute(`${DATA}-trail`) === this.#chosen ? null : "")
    }
    for (const card of this.element.querySelectorAll(`[${DATA}-readme]`)) {
      this.#set(card, "hidden", card.getAttribute(`${DATA}-readme`) === this.#chosen ? null : "")
    }
  }

  /**
   * Writes the newest commit's message and date onto a folder's row: the
   * words it shows and the values its columns sort by.
   *
   * @returns {boolean} whether a sort value changed
   */
  #copyCommit(row, leaf) {
    let changed = false
    for (const column of ["message", "committed"]) {
      const from = this.#cell(leaf, column)
      const to = this.#cell(row, column)
      if (!from || !to) continue
      const value = from.getAttribute("data-sort-value")
      if (value != null && to.getAttribute("data-sort-value") !== value) {
        to.setAttribute("data-sort-value", value)
        changed = true
      }
    }
    for (const part of [`${DATA}-message-text`, `${DATA}-age`]) {
      const from = leaf.querySelector(`[${part}]`)
      const to = row.querySelector(`[${part}]`)
      if (from && to && to.textContent !== from.textContent) to.textContent = from.textContent
    }
    return changed
  }

  /** The table sorts again by the values just written, then the tree order. */
  #resort() {
    const table = this.element.querySelector(`[${DATA}-table]`)
    table?.dispatchEvent(new CustomEvent("command", { detail: { command: "--resort" } }))
    this.#retree()
  }

  /**
   * Puts the rows in tree order: each folder's entries right under it, in
   * the order they stand now (the sort's, or the rows' own).
   */
  #retree() {
    const body = this.#table()?.tBodies[0]
    if (!body) return
    const rows = this.#rows()
    const children = new Map()
    for (const row of rows) {
      const parent = row.getAttribute(`${DATA}-parent`) ?? ""
      if (!children.has(parent)) children.set(parent, [])
      children.get(parent).push(row)
    }
    const order = []
    const walk = (parent) => {
      for (const row of children.get(parent) ?? []) {
        order.push(row)
        walk(row.getAttribute("data-key"))
      }
    }
    walk("")
    if (order.length !== rows.length || order.every((row, place) => row === rows[place])) return
    const move = (node) => (typeof body.moveBefore === "function" ? body.moveBefore(node, null) : body.append(node))
    for (const row of order) move(row)
  }

  // -- the arrow keys' row ----------------------------------------------------------

  /** Makes a row the arrow keys' row and the table's Tab stop, and focuses it. */
  #moveTo(id) {
    this.#cursor = id
    const row = this.#paintCursor()
    row?.focus()
  }

  /** @returns {Element | undefined} the cursor's row, the one row with tabindex 0 */
  #paintCursor() {
    let found
    for (const row of this.#rows()) {
      const here = row.getAttribute("data-key") === this.#cursor
      if (here) found = row
      this.#set(row, "tabindex", here ? "0" : "-1")
    }
    return found
  }

  // -- column resize (the original's useTableColumnResize) ----------------------

  /**
   * A key on a resize handle: the arrows move its edge 10px (50px with
   * Shift), Home takes the column to its floor.
   *
   * @param {KeyboardEvent} event
   */
  resizeKey(event) {
    const handle = event.currentTarget
    const step = event.shiftKey ? LARGE_STEP : STEP
    const columns = this.#columns()
    const index = this.#columnOf(handle, columns)
    if (index < 0) return
    let delta
    switch (event.key) {
      case "ArrowRight": delta = step * this.#rtl(handle); break
      case "ArrowLeft": delta = -step * this.#rtl(handle); break
      case "Home": delta = columns[index].min - columns[index].width; break
      default: return
    }
    event.preventDefault()
    this.#applyWidths(columns, this.#widths(columns, index, delta))
  }

  /**
   * A press on a resize handle: the edge follows the pointer until it is
   * let go.
   *
   * @param {PointerEvent} event
   */
  resizeStart(event) {
    if (event.button !== 0) return
    const handle = event.currentTarget
    const columns = this.#columns()
    const index = this.#columnOf(handle, columns)
    if (index < 0) return
    event.preventDefault()
    const start = event.clientX
    const rtl = this.#rtl(handle)
    try {
      handle.setPointerCapture(event.pointerId)
    } catch {
      // A pointer that has already gone cannot be captured; the window still hears it.
    }
    handle.setAttribute("data-resizing", "")
    const move = (moved) => this.#applyWidths(columns, this.#widths(columns, index, (moved.clientX - start) * rtl))
    const end = () => {
      handle.removeAttribute("data-resizing")
      handle.removeEventListener("pointermove", move)
      handle.removeEventListener("pointerup", end)
      handle.removeEventListener("pointercancel", end)
    }
    handle.addEventListener("pointermove", move)
    handle.addEventListener("pointerup", end)
    handle.addEventListener("pointercancel", end)
    this.#applyWidths(columns, this.#widths(columns, index, 0))
  }

  /** A press on a resize handle never sorts its heading. */
  hold(event) {
    event.preventDefault()
    event.stopPropagation()
  }

  /** @returns {{ th: Element, key: string, width: number, min: number }[]} the headings as they stand */
  #columns() {
    const row = this.#table()?.tHead?.rows[0]
    if (!row) return []
    return [...row.cells].map((th) => ({
      th,
      key: th.getAttribute("data-column-key"),
      width: th.getBoundingClientRect().width,
      min: Number(th.getAttribute(`${DATA}-min`) ?? 0)
    }))
  }

  #columnOf(handle, columns) {
    const key = handle.getAttribute(`${DATA}-resize`)
    return columns.findIndex((column) => column.key === key)
  }

  /**
   * The original's computeColumnWidths: the column takes the move from its
   * next neighbour, neither past its floor; the last column takes what the
   * table's width leaves.
   */
  #widths(columns, index, delta) {
    const widths = columns.map((column) => column.width)
    const self = columns[index]
    const neighbour = columns[index + 1]
    if (neighbour) {
      const clamped = Math.max(self.min - self.width, Math.min(delta, neighbour.width - neighbour.min))
      widths[index] = self.width + clamped
      widths[index + 1] = neighbour.width - clamped
    } else {
      widths[index] = Math.max(self.min, self.width + delta)
    }
    const last = widths.length - 1
    const total = columns.reduce((sum, column) => sum + column.width, 0)
    const others = widths.reduce((sum, width, place) => (place === last ? sum : sum + width), 0)
    widths[last] = Math.max(columns[last].min, total - others)
    return widths
  }

  /** Holds every heading at its width in pixels, and tells each handle its column's. */
  #applyWidths(columns, widths) {
    columns.forEach((column, place) => {
      const px = `${Math.round(widths[place] * 100) / 100}px`
      for (const property of ["width", "minWidth", "maxWidth"]) {
        if (column.th.style[property] !== px) column.th.style[property] = px
      }
    })
    this.#heldWidths = new Map(columns.map((column, place) => [column.key, widths[place]]))
    this.#measureHandles()
  }

  /** Puts the held widths back after a morph took the headings' styles away. */
  #restoreWidths() {
    if (!this.#heldWidths) return
    const columns = this.#columns()
    if (columns.every((column) => this.#heldWidths.has(column.key))) {
      this.#applyWidths(columns, columns.map((column) => this.#heldWidths.get(column.key)))
    }
  }

  /** Each handle's reach (down the whole table) and its value, the column's width. */
  #measureHandles() {
    const table = this.#table()
    const head = table?.tHead
    if (!table || !head) return
    const box = table.getBoundingClientRect()
    const reach = `${Math.max(0, box.bottom - head.getBoundingClientRect().top)}px`
    if (table.style.getPropertyValue("--astryx-template-table-tree-resize-height") !== reach) {
      table.style.setProperty("--astryx-template-table-tree-resize-height", reach)
    }
    for (const handle of this.element.querySelectorAll(`[${DATA}-resize]`)) {
      const th = handle.closest("th")
      if (!th) continue
      const width = Math.round(th.getBoundingClientRect().width)
      const min = Number(th.getAttribute(`${DATA}-min`) ?? 0)
      const words = this.wordsValue[width === 1 ? "widthOne" : "widthOther"] ?? "%{width}"
      this.#set(handle, "aria-valuenow", String(width))
      this.#set(handle, "aria-valuemin", String(Math.min(min, width)))
      this.#set(handle, "aria-valuemax", String(Math.max(window.innerWidth, width)))
      this.#set(handle, "aria-valuetext", words.replace("%{width}", String(width)))
    }
  }

  #rtl(element) {
    return getComputedStyle(element).direction === "rtl" ? -1 : 1
  }

  // -- toasts --------------------------------------------------------------------

  /** One toast of each kind at a time: a second replaces the first, as uniqueID does. */
  #toast(key) {
    const name = `${this.element.id}-${key}`
    document.querySelectorAll(`[${DATA}-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.element.id}-toast-${key}`, toaster: null } }))
  }

  // -- helpers -------------------------------------------------------------------

  /** @returns {HTMLTableElement | null} the file list's <table> */
  #table() {
    return this.element.querySelector(`[${DATA}-table] table`)
  }

  /** @returns {HTMLTableRowElement[]} the file list's rows, in the order they stand */
  #rows() {
    const body = this.#table()?.tBodies[0]
    return body ? [...body.rows].filter((row) => row.hasAttribute("data-key")) : []
  }

  /** @returns {HTMLButtonElement[]} every folder's chevron */
  #toggles() {
    return [...this.element.querySelectorAll(`[${DATA}-toggle]`)]
  }

  #toggleOf(row) {
    return row.querySelector(`[${DATA}-toggle]`)
  }

  #cell(row, column) {
    return [...row.cells].find((cell) => cell.getAttribute("data-column-key") === column)
  }

  #input() {
    return this.element.querySelector(`[${DATA}-search] input`)
  }

  #isFolder(row) {
    return row?.getAttribute(`${DATA}-kind`) === "folder"
  }

  #order(row) {
    return Number(row.getAttribute("data-row-order") ?? 0)
  }

  #committed(row) {
    return Number(row?.getAttribute(`${DATA}-committed`) ?? 0)
  }

  /** The original's isMatch: the name or the folder's own newest message holds the query. */
  #matches(row, needle) {
    return (row?.getAttribute(`${DATA}-name`) ?? "").includes(needle) ||
      (row?.getAttribute(`${DATA}-message`) ?? "").includes(needle)
  }

  #needle(value) {
    return String(value ?? "").trim().toLowerCase()
  }

  /** Sets an attribute, or removes it for null, only when it differs. */
  #set(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }
}
