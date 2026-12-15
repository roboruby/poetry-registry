// Multi selector: a trigger that opens a list of rows with checkboxes to
// choose several values from.
//
// - The list is a manual popover in the top layer, placed by this
//   controller under the trigger (over it when there is no room below),
//   at least as wide as the trigger. It follows the trigger while the page
//   scrolls. Each opening lists the chosen rows first in their run or
//   section, as the original does.
// - Focus stays on the trigger, which names the highlighted row with
//   aria-activedescendant; with search the search field takes focus and
//   that role. The arrows, Home, End, Page Up and Page Down move the
//   highlight, Enter or Space (or a click) toggle the row and keep the
//   list open, Escape and Tab close, and a press outside closes. A
//   highlight set by a key is ringed. A letter jumps to the next row that
//   starts with it, opening the list.
// - The select-all row chooses every enabled row the search shows, or
//   drops them once all are chosen; its box is mixed while some are.
// - The search field filters by label, hides a section none of whose rows
//   match and every divider, says how many rows match, and shows the
//   empty text when none do. With create, a query that names no row
//   offers a first row, Create "<query>", which adds a chosen row for it.
// - A change rewrites the trigger (the count, the labels, the host's
//   value_format: or the badges),
//   the hidden name[] fields (with a change event a form hears), each
//   row's box, says the count politely and dispatches
//   community--astryx-component-multi-selector:change with { value }, and
//   change: { type: "create", query } for a created row. The clear button,
//   or Delete or Backspace on the shut trigger, empties the choice.
//
// Adapted from Astryx's MultiSelector (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: packages/core/src/
// MultiSelector/MultiSelector.tsx and hooks.ts at v0.7.22. The original's
// onChange is the change event.
import { Controller } from "@hotwired/stimulus"
import { createTypeahead } from "@poetry/controllers/helpers/typeahead"

const ROW = '[data-slot="astryx-component-multi-selector-option"]'
const SECTION = '[data-slot="astryx-component-multi-selector-section"]'
const RULE = '[data-slot="astryx-component-multi-selector-list"] > [data-slot="separator"]'
const BOX = '[data-slot="astryx-component-checkbox-indicator"]'
const LABEL = '[data-slot="astryx-component-multi-selector-option-label"]'
const BADGE_LABEL = ".astryx-component-badge-label"
const TEMPLATE = '[data-slot="astryx-component-multi-selector-row-template"]'
const OWN_CONTROLS = '[data-slot="astryx-component-multi-selector-clear"], [data-slot="astryx-component-multi-selector-status"]'
const SHOWN_LABELS = 3
const GUTTER = 8
const GAP = 4

export default class extends Controller {
  static targets = [
    "box", "trigger", "valueText", "badges", "badge", "values", "clear", "panel", "search", "searchClear", "list", "empty", "live"
  ]
  static values = {
    selection: Array,
    disabled: Boolean,
    readOnly: Boolean,
    search: Boolean,
    creatable: Boolean,
    clearable: Boolean,
    loading: Boolean,
    defaultOpen: Boolean,
    display: { type: String, default: "count" },
    maxBadges: { type: Number, default: 3 },
    placeholder: String,
    name: String,
    emptyText: { type: String, default: "No options" },
    emptySearchText: { type: String, default: "No results found" },
    words: Object
  }
  static events = ["change"]

  #chosen = []
  #isOpen = false
  #row = null
  #created = 0
#typeahead = createTypeahead()
#holding = false
#waiting = null
#pointer = null

  /** Reads the server's choice, and opens the list a frame after load when asked. */
  connect() {
    this.#chosen = this.selectionValue.map(String)
    if (this.defaultOpenValue && this.#canOpen()) requestAnimationFrame(() => this.#show({ from: "start" }))
  }

  disconnect() {
    this.#hide({ restore: false })
    this.#typeahead.reset()
  }

  // --- the trigger ---

  /**
   * A press in the box toggles the list, and focuses the trigger when the
   * press landed beside it. The clear and status buttons act alone.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    if (event.target instanceof Element && event.target.closest(OWN_CONTROLS)) return
    if (!this.#canOpen()) return

    if (this.#isOpen) {
      this.#hide()
      return
    }
    if (document.activeElement !== this.triggerTarget) this.triggerTarget.focus({ preventScroll: true })
    this.#show({ from: this.searchValue ? null : "start" })
  }

  /**
   * The trigger's keys: the original's keyboard model, type-to-select
   * first.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.isComposing || event.keyCode === 229) return
    if (!this.#canOpen()) return
    if (this.searchValue) {
      this.#searchTriggerKey(event)
      return
    }
    if (this.#typeaheadKey(event)) return

    switch (event.key) {
      case "ArrowDown":
      case "ArrowUp":
        event.preventDefault()
        if (this.#isOpen) this.#step(event.key === "ArrowDown" ? 1 : -1)
        else this.#show({ from: event.key === "ArrowDown" ? "start" : "end", keyboard: true })
        break
      case "Home":
      case "PageUp":
        event.preventDefault()
        if (this.#isOpen) this.#edge(false)
        break
      case "End":
      case "PageDown":
        event.preventDefault()
        if (this.#isOpen) this.#edge(true)
        break
      case " ":
      case "Enter":
        event.preventDefault()
        if (!this.#isOpen) this.#show({ from: "start", keyboard: true })
        else if (this.#row) this.#toggle(this.#row, { keyboard: true })
        break
      case "Escape":
        if (this.#isOpen) {
          event.preventDefault()
          this.#hide()
        }
        break
      case "Tab":
        if (this.#isOpen) this.#hide({ restore: false })
        break
      case "Delete":
      case "Backspace":
        if (!this.#isOpen && this.clearableValue && this.#chosen.length > 0) {
          event.preventDefault()
          this.#change([])
        }
        break
    }
  }

  /**
   * Space on a button clicks it on release; the keydown already acted.
   *
   * @param {KeyboardEvent} event
   */
  keyup(event) {
    if (event.key === " ") event.preventDefault()
  }

  // --- the clear buttons ---

  /**
   * A pointer press on a button inside the selector leaves focus where
   * it is, and a press in the list keeps it on the trigger or the search
   * field.
   *
   * @param {PointerEvent} event
   */
  hold(event) {
    if (event.pointerType !== "touch") event.preventDefault()
  }

  /**
   * Empties the choice; a keyboard activation hands focus to the trigger
   * first, since the button hides.
   *
   * @param {MouseEvent} event
   */
  clear(event) {
    if (this.disabledValue || this.readOnlyValue) return

    if (event.detail === 0) this.triggerTarget.focus({ preventScroll: true })
    this.#change([])
  }

  /** Empties the query and gives the search field focus again. */
  clearSearch() {
    this.searchTarget.value = ""
    this.searchTarget.focus({ preventScroll: true })
    this.#query("", { announce: true })
  }

  // --- the search field ---

  /** A typed query filters the rows. */
  filter() {
    this.#query(this.searchTarget.value, { announce: true })
  }

  /**
   * The search field's keys: the arrows and Page Up and Page Down move
   * the highlight (Home, End and Space stay with the caret), Enter
   * toggles the highlighted row or, with none, creates the query's row;
   * Escape closes; Tab closes unless it moves to the query's clear button.
   *
   * @param {KeyboardEvent} event
   */
  searchKeydown(event) {
    if (event.isComposing || event.keyCode === 229) return

    const fromInput = event.target === this.searchTarget
    switch (event.key) {
      case "ArrowDown":
      case "ArrowUp":
        if (!fromInput) return
        event.preventDefault()
        this.#step(event.key === "ArrowDown" ? 1 : -1)
        break
      case "PageUp":
      case "PageDown":
        if (!fromInput) return
        event.preventDefault()
        this.#edge(event.key === "PageDown")
        break
      case "Enter": {
        if (!fromInput) return
        event.preventDefault()
        const create = this.#createRow()
        if (this.#row) this.#toggle(this.#row, { keyboard: true })
        else if (create && !create.hidden) this.#create(create.dataset.query ?? "")
        break
      }
      case "Escape":
        event.preventDefault()
        this.#hide()
        break
      case "Tab":
        if (fromInput && !event.shiftKey && this.searchTarget.value !== "") return
        if (!fromInput && event.shiftKey) return
        this.#hide()
        break
    }
  }

  // --- the rows ---

  /**
   * The pointer highlights the row it enters (no ring). While a key or an
   * opening holds the highlight, a row entered under a still pointer (one
   * that moved under it as the list redrew or scrolled) waits for the
   * pointer to move or press.
   *
   * @param {PointerEvent} event
   */
  point(event) {
    const row = this.#rowAt(event.target)
    if (!row || row.hasAttribute("data-disabled")) return
    if (this.#holding) {
      this.#waiting = row
      return
    }
    if (row !== this.#row) this.#highlight(row, { keyboard: false, pointer: true })
  }

  /**
   * A click toggles its row and keeps the list open.
   *
   * @param {MouseEvent} event
   */
  pick(event) {
    const row = this.#rowAt(event.target)
    if (row && !row.hasAttribute("data-disabled")) this.#toggle(row, { keyboard: false })
  }

  // --- a disabled selector's reason ---

  /** Focus inside a disabled box opens its tooltip, as focus on the box would. */
  reveal(event) {
    if (event.target !== this.boxTarget) this.boxTarget.dispatchEvent(new FocusEvent("focus"))
  }

  /** Focus that leaves a disabled box shuts its tooltip. */
  conceal(event) {
    if (event.relatedTarget instanceof Node && this.boxTarget.contains(event.relatedTarget)) return

    this.boxTarget.dispatchEvent(new FocusEvent("blur"))
  }

  /** A morph puts the server's choice and shut list back: take them. */
  morphed() {
    this.#chosen = this.selectionValue.map(String)
    if (this.#isOpen && this.hasPanelTarget && this.panelTarget.hidden) this.#forget()
  }

  // --- opening and closing ---

  #canOpen() {
    return !this.disabledValue && !this.readOnlyValue && this.hasPanelTarget
  }

  // Shows the list with the chosen rows first, highlights its opening row
  // (the first or last that can be chosen; none with from null), places
  // it under the trigger and listens for a press outside and scrolling.
  #show({ from = "start", keyboard = false } = {}) {
    if (this.#isOpen || !this.#canOpen()) return

    this.#isOpen = true
    this.#sort()
    const panel = this.panelTarget
    panel.hidden = false
    panel.removeAttribute("data-closed")
    if (typeof panel.showPopover === "function" && !panel.matches(":popover-open")) panel.showPopover()
    panel.toggleAttribute("data-keyboard", keyboard)
    this.#expanded(true)
    this.#syncSelectAll()
    this.#syncEmpty()
    const rows = this.#enabled()
    const opening = from === "start" ? rows[0] : from === "end" ? rows[rows.length - 1] : null
    this.#highlight(opening ?? null, { keyboard, reveal: true })
    this.#place()
    panel.setAttribute("data-open", "")
    if (this.hasEmptyTarget && !this.emptyTarget.hidden) this.#announce(this.emptyTarget.textContent.trim())
    if (this.searchValue) {
      requestAnimationFrame(() => {
        if (!this.#isOpen) return
        const input = this.searchTarget
        input.focus({ preventScroll: true })
        input.setSelectionRange(input.value.length, input.value.length)
      })
    }
    document.addEventListener("pointerdown", this.#outside, true)
    window.addEventListener("scroll", this.#follow, true)
    window.addEventListener("resize", this.#follow)
  }

  // Hides the list; focus inside it goes back to the trigger first, since
  // a hidden element drops focus to the body. The query is emptied.
  #hide({ restore = true } = {}) {
    if (!this.#isOpen || !this.hasPanelTarget) return

    const panel = this.panelTarget
    if (restore && panel.contains(document.activeElement)) this.triggerTarget.focus({ preventScroll: true })
    if (typeof panel.hidePopover === "function" && panel.matches(":popover-open")) panel.hidePopover()
    panel.hidden = true
    panel.removeAttribute("data-open")
    panel.setAttribute("data-closed", "")
    this.#forget()
    if (this.hasSearchTarget && this.searchTarget.value !== "") {
      this.searchTarget.value = ""
      this.#query("")
    }
    this.#announce("")
  }

  // The open state's bookkeeping, without touching the panel.
  #forget() {
    this.#isOpen = false
    this.#expanded(false)
    this.#highlight(null)
    this.#typeahead.reset()
    this.#endHold()
    document.removeEventListener("pointerdown", this.#outside, true)
    window.removeEventListener("scroll", this.#follow, true)
    window.removeEventListener("resize", this.#follow)
  }

  #expanded(open) {
    const state = String(open)
    if (this.triggerTarget.getAttribute("aria-expanded") !== state) this.triggerTarget.setAttribute("aria-expanded", state)
    if (this.hasSearchTarget) this.searchTarget.setAttribute("aria-expanded", state)
    this.element.toggleAttribute("data-open", open)
  }

  // A press outside the selector closes the list. The field's label
  // clicks the trigger, which closes it itself.
  #outside = (event) => {
    const path = event.composedPath()
    if (path.includes(this.element)) return

    const label = event.target instanceof Element ? event.target.closest("label") : null
    if (label && label.htmlFor === this.triggerTarget.id) return

    this.#hide({ restore: false })
  }

  // Scrolling the page or resizing the window moves the list with the
  // trigger; scrolling the list itself does not.
  #follow = (event) => {
    if (!this.#isOpen) return
    if (event.type === "scroll" && event.target instanceof Node && this.panelTarget.contains(event.target)) return

    this.#place()
  }

  // --- placing ---

  // At least as wide as the box, inside the window, 4px under the box at
  // its start edge, or over it when there is more room there.
  #place() {
    const panel = this.panelTarget
    const box = this.boxTarget.getBoundingClientRect()
    const viewportWidth = document.documentElement.clientWidth
    const viewportHeight = window.innerHeight
    const minWidth = `${Math.min(box.width, viewportWidth - 2 * GUTTER)}px`
    if (panel.style.minWidth !== minWidth) panel.style.minWidth = minWidth

    const width = panel.offsetWidth
    const height = panel.offsetHeight
    const rtl = getComputedStyle(this.boxTarget).direction === "rtl"
    const left = clamp(rtl ? box.right - width : box.left, GUTTER, viewportWidth - GUTTER - width)
    const roomBelow = viewportHeight - GUTTER - box.bottom - GAP
    const roomAbove = box.top - GAP - GUTTER
    const side = height > roomBelow && roomAbove > roomBelow ? "top" : "bottom"
    const top = side === "bottom" ? box.bottom + GAP : box.top - GAP - height
    if (panel.dataset.side !== side) panel.dataset.side = side
    panel.style.left = `${Math.round(left)}px`
    panel.style.top = `${Math.round(top)}px`
  }

  // --- the order ---

  // The chosen rows first in each run of rows between dividers and in
  // each section, the rest after them, each in the order given.
  #sort() {
    if (!this.hasListTarget) return

    const groups = []
    let run = []
    for (const child of this.listTarget.children) {
      if (child.matches(ROW) && this.#isOption(child)) {
        run.push(child)
        continue
      }
      if (run.length > 0) groups.push(run)
      run = []
      if (child.matches(SECTION)) groups.push([...child.querySelectorAll(ROW)])
    }
    if (run.length > 0) groups.push(run)

    const chosen = new Set(this.#chosen)
    const rank = (row) => (chosen.has(row.dataset.value) ? 0 : 1)
    for (const rows of groups) {
      const order = [...rows].sort((a, b) => rank(a) - rank(b) || Number(a.dataset.index) - Number(b.dataset.index))
      if (order.every((row, at) => row === rows[at])) continue

      const parent = rows[0].parentNode
      const anchor = rows[rows.length - 1].nextSibling
      for (const row of order) parent.insertBefore(row, anchor)
    }
  }

  // --- the highlight ---

  #step(delta) {
    const rows = this.#enabled()
    if (rows.length === 0) return

    const at = rows.indexOf(this.#row)
    const next = delta > 0 ? Math.min(at + 1, rows.length - 1) : Math.max(at - 1, 0)
    this.#highlight(rows[next], { keyboard: true, reveal: true })
  }

  #edge(last) {
    const rows = this.#enabled()
    if (rows.length > 0) this.#highlight(last ? rows[rows.length - 1] : rows[0], { keyboard: true, reveal: true })
  }

  #highlight(row, { keyboard = false, pointer = false, reveal = false } = {}) {
    const previous = this.#row
    if (previous && previous !== row) {
      previous.removeAttribute("data-highlighted")
      previous.removeAttribute("data-keyboard")
    }
    this.#row = row
    const owner = this.searchValue ? (this.hasSearchTarget ? this.searchTarget : null) : this.triggerTarget
    if (!row) {
      owner?.removeAttribute("aria-activedescendant")
      this.#waiting = null
      this.#endHold()
      return
    }

    if (!row.hasAttribute("data-highlighted")) row.setAttribute("data-highlighted", "")
    row.toggleAttribute("data-keyboard", keyboard)
    if (this.#isOpen && owner && owner.getAttribute("aria-activedescendant") !== row.id) {
      owner.setAttribute("aria-activedescendant", row.id)
    }
    if (reveal) this.#reveal(row)
    if (this.#isOpen && !pointer) this.#startHold()
  }
  
  // --- the hover hold ---
  
  #startHold() {
    this.#waiting = null
    if (this.#holding) return
  
    this.#holding = true
    document.addEventListener("pointermove", this.#holdMove, { capture: true, passive: true })
    document.addEventListener("pointerdown", this.#release, { capture: true, passive: true })
  }
  
  #endHold() {
    if (!this.#holding) return
  
    this.#holding = false
    document.removeEventListener("pointermove", this.#holdMove, { capture: true })
    document.removeEventListener("pointerdown", this.#release, { capture: true })
  }
  
  // Movement is read by screen position, kept across holds: a list that
  // redraws or scrolls moves the rows, not the pointer.
  #holdMove = (event) => {
    const last = this.#pointer
    this.#pointer = { x: event.screenX, y: event.screenY }
    if (last && last.x === event.screenX && last.y === event.screenY) return
  
    this.#release()
  }
  
  // Ends the hold and gives the highlight to the row that waited.
  #release = () => {
    this.#endHold()
    const row = this.#waiting
    this.#waiting = null
    if (row && this.#isOpen && this.#isShown(row) && row !== this.#row) this.#highlight(row, { keyboard: false, pointer: true })
  }

  // Scrolls the list's box, and nothing round it, to show a row.
  #reveal(row) {
    const scroller = this.listTarget.parentElement
    const top = row.offsetTop
    if (top < scroller.scrollTop) scroller.scrollTop = top
    else if (top + row.offsetHeight > scroller.scrollTop + scroller.clientHeight) {
      scroller.scrollTop = top + row.offsetHeight - scroller.clientHeight
    }
  }

  // --- type-to-select ---

  // A printable key (not Space) walks the rows by label and highlights
  // the match, opening the list first.
  #typeaheadKey(event) {
    const key = event.key
    if (key.length !== 1 || key === " " || event.ctrlKey || event.metaKey || event.altKey) return false

    event.preventDefault()
    const match = this.#typeahead.search(key, this.#enabled(), {
      active: this.#isOpen ? this.#row : null, labelOf: (row) => row.dataset.label ?? ""
    })
    if (!match) return true

    if (!this.#isOpen) this.#show({ from: null, keyboard: true })
    this.#highlight(match, { keyboard: true, reveal: true })
    return true
  }

  // With search, the trigger's keys open the list: the arrows on the
  // first or last row, Enter and Space on none.
  #searchTriggerKey(event) {
    const key = event.key
    if (key === "ArrowDown" || key === "ArrowUp" || key === "Enter" || key === " ") {
      event.preventDefault()
      if (!this.#isOpen) this.#show({ from: key === "ArrowDown" ? "start" : key === "ArrowUp" ? "end" : null, keyboard: true })
      return
    }
    if (key === "Escape" && this.#isOpen) {
      event.preventDefault()
      this.#hide()
      return
    }
    if (key === "Tab" && this.#isOpen) this.#hide({ restore: false })
  }

  // --- search ---

  // Filters the rows by label, case-blind; a section none of whose rows
  // match hides, every divider hides while searching, and a new query
  // drops the highlight. Offers the Create row for a query that names no
  // row. Says the count, the Create row or the empty text.
  #query(text, { announce = false } = {}) {
    const query = text.toLowerCase()
    for (const row of this.#options()) {
      const hide = query !== "" && !(row.dataset.label ?? "").toLowerCase().includes(query)
      if (row.hidden !== hide) row.hidden = hide
    }
    for (const section of this.listTarget.querySelectorAll(SECTION)) {
      const hide = !section.querySelector(`${ROW}:not([hidden])`)
      if (section.hidden !== hide) section.hidden = hide
    }
    for (const rule of this.element.querySelectorAll(RULE)) {
      if (rule.hidden !== (query !== "")) rule.hidden = query !== ""
    }
    if (this.hasSearchClearTarget) this.searchClearTarget.hidden = text === ""
    const creating = this.#offerCreate(text)
    this.#highlight(null)
    this.#syncSelectAll()
    this.#syncEmpty()
    if (this.#isOpen) this.#place()
    if (!announce) return

    if (query === "" || this.loadingValue) {
      this.#announce("")
      return
    }
    const count = this.#shownOptions().length
    if (count > 0) this.#announce(this.#say(count === 1 ? "result" : "results", { count }))
    else if (creating) this.#announce(this.#say("create", { query: creating }))
    else this.#announce(this.emptyTarget.textContent.trim())
  }

  // The Create row: shown for a trimmed query no row's label equals,
  // never while loading. Answers the query it offers, or null.
  #offerCreate(text) {
    const row = this.#createRow()
    if (!row) return null

    const query = text.trim()
    const taken = this.#options().some((option) => (option.dataset.label ?? "").toLowerCase() === query.toLowerCase())
    const offer = this.creatableValue && !this.loadingValue && query !== "" && !taken ? query : null
    row.hidden = offer === null
    if (offer === null) return null

    row.dataset.query = offer
    const words = this.#say("create", { query: offer })
    row.dataset.label = words
    const label = row.querySelector(LABEL)
    if (label && label.textContent !== words) label.textContent = words
    return offer
  }

  // The empty text shows while no row and no Create row does (never while
  // loading), and says which kind of empty it is.
  #syncEmpty() {
    if (!this.hasEmptyTarget) return

    const searching = this.hasSearchTarget && this.searchTarget.value !== ""
    const text = searching ? this.emptySearchTextValue : this.emptyTextValue
    if (this.emptyTarget.textContent !== text) this.emptyTarget.textContent = text
    const create = this.#createRow()
    const hide = this.loadingValue || this.#shownOptions().length > 0 || (create !== null && !create.hidden)
    if (this.emptyTarget.hidden !== hide) this.emptyTarget.hidden = hide
  }

  // --- the choice ---

  // A row's press: select-all chooses or drops what the search shows, the
  // Create row adds the query, any other row flips. The highlight stays
  // on the row, ringed only for a key.
  #toggle(row, { keyboard }) {
    if (this.disabledValue || this.readOnlyValue || row.hasAttribute("data-disabled")) return

    if (row.hasAttribute("data-create")) {
      this.#create(row.dataset.query ?? "")
      return
    }
    this.#highlight(row, { keyboard, pointer: !keyboard })
    if (row.hasAttribute("data-select-all")) {
      this.#selectAll()
      return
    }
    const value = row.dataset.value ?? ""
    this.#change(this.#chosen.includes(value) ? this.#chosen.filter((each) => each !== value) : [...this.#chosen, value])
  }

  // Every enabled row the search shows: chosen, unless all already are,
  // when they are dropped. A disabled row keeps its state.
  #selectAll() {
    const rows = this.#shownOptions().filter((row) => !row.hasAttribute("data-disabled"))
    const values = rows.sort((a, b) => Number(a.dataset.index) - Number(b.dataset.index)).map((row) => row.dataset.value ?? "")
    const all = values.length > 0 && values.every((value) => this.#chosen.includes(value))
    if (all) this.#change(this.#chosen.filter((value) => !values.includes(value)))
    else this.#change([...this.#chosen, ...values.filter((value) => !this.#chosen.includes(value))])
  }

  // The Create row: a chosen row for the query joins the list's end, the
  // query empties, and the change says it was a creation.
  #create(query) {
    if (query === "" || this.disabledValue) return

    if (!this.#options().some((row) => row.dataset.value === query)) this.#addRow(query)
    const next = this.#chosen.includes(query) ? this.#chosen : [...this.#chosen, query]
    this.searchTarget.value = ""
    this.#query("")
    this.#change(next, { type: "create", query }, { announce: this.#say("created", { label: query }) })
  }

  #addRow(query) {
    const template = this.element.querySelector(TEMPLATE)
    const row = template?.content.firstElementChild?.cloneNode(true)
    if (!(row instanceof HTMLElement)) return

    this.#created += 1
    row.id = `${this.listTarget.id}-created-${this.#created}`
    row.dataset.value = query
    row.dataset.label = query
    row.dataset.index = String(100000 + this.#created)
    const label = row.querySelector(LABEL)
    if (label) label.textContent = query
    this.listTarget.append(row)
  }

  // A new choice: the rows, the trigger, the posted fields, the event and
  // a polite count.
  #change(next, descriptor = null, { announce = null } = {}) {
    this.#chosen = next
    this.#sync()
    this.#post(descriptor)
    this.#announce(announce ?? this.#count())
  }

  #sync() {
    const chosen = new Set(this.#chosen)
    for (const row of this.#options()) {
      const on = chosen.has(row.dataset.value ?? "")
      setAttribute(row, "aria-selected", String(on))
      this.#mark(row, on ? "checked" : "unchecked")
    }
    this.#syncSelectAll()
    this.#display()
    this.element.toggleAttribute("data-has-value", this.#chosen.length > 0)
  }

  // The select-all row: checked when every enabled row the search shows
  // is chosen, mixed (and named so) while some are, hidden while no row
  // shows.
  #syncSelectAll() {
    const row = this.#selectAllRow()
    if (!row) return

    const shown = this.#shownOptions()
    const enabled = shown.filter((each) => !each.hasAttribute("data-disabled"))
    const picked = enabled.filter((each) => this.#chosen.includes(each.dataset.value ?? "")).length
    const state = enabled.length > 0 && picked === enabled.length ? "checked" : picked > 0 ? "indeterminate" : "unchecked"
    setAttribute(row, "aria-selected", String(state === "checked"))
    if (state === "indeterminate") setAttribute(row, "aria-label", this.#say("partially"))
    else row.removeAttribute("aria-label")
    this.#mark(row, state)
    const hide = shown.length === 0
    if (row.hidden !== hide) row.hidden = hide
  }

  #mark(row, state) {
    const box = row.querySelector(BOX)
    if (box && box.getAttribute("data-state") !== state) box.setAttribute("data-state", state)
  }

  // The trigger: the placeholder, the host's value_format:, the count, the
  // first three labels and +N, or the badges and +N.
  #display() {
    const labels = this.#chosen.map((value) => this.#labelOf(value))
    const badges = this.displayValue === "badges" && labels.length > 0
    let text = this.placeholderValue
    if (labels.length > 0 && this.displayValue !== "badges" && this.#hasFormat()) {
      text = this.#formatted(labels)
    } else if (labels.length > 0 && this.displayValue === "labels") {
      const shown = labels.slice(0, SHOWN_LABELS)
      const rest = labels.length - shown.length
      text = (rest > 0 ? [...shown, this.#say("overflow", { count: rest })] : shown).join(", ")
    } else if (labels.length > 0) {
      text = this.#say("selected", { count: labels.length })
    }
    if (this.valueTextTarget.textContent !== text) this.valueTextTarget.textContent = text
    if (this.valueTextTarget.hidden !== badges) this.valueTextTarget.hidden = badges
    if (!this.hasBadgesTarget) return

    this.badgesTarget.hidden = !badges
    const shown = labels.slice(0, Math.max(this.maxBadgesValue, 0))
    const parts = shown.map((label) => this.#badge(label))
    if (labels.length > shown.length) {
      const overflow = document.createElement("span")
      overflow.dataset.slot = "astryx-component-multi-selector-overflow"
      overflow.textContent = this.#say("overflow", { count: labels.length - shown.length })
      parts.push(overflow)
    }
    this.badgesTarget.replaceChildren(...parts)
  }

  // The host's value_format: its %{count}, %{labels}, %{first} and %{rest}
  // slots filled in one pass, so a label holding a slot is left as written.
  #hasFormat() {
    return Boolean(this.wordsValue.value_format)
  }

  #formatted(labels) {
    const one = labels.length === 1 && this.wordsValue.value_format_one
    const slots = { count: labels.length, labels: labels.join(", "), first: labels[0], rest: labels.length - 1 }
    return (one || this.wordsValue.value_format).replace(/%\{(count|labels|first|rest)\}/g, (_, slot) => String(slots[slot]))
  }

  #badge(label) {
    const badge = this.badgeTarget.content.firstElementChild.cloneNode(true)
    const text = badge.querySelector(BADGE_LABEL)
    if (text) text.textContent = label
    return badge
  }

  // The hidden fields first, a blank name[] then one per value, with a
  // change a form can hear; then the event.
  #post(descriptor) {
    if (this.hasValuesTarget && this.nameValue !== "") {
      const fields = ["", ...this.#chosen].map((value) => {
        const input = document.createElement("input")
        input.type = "hidden"
        input.name = this.nameValue
        input.value = value
        input.autocomplete = "off"
        return input
      })
      this.valuesTarget.replaceChildren(...fields)
      fields[0].dispatchEvent(new Event("change", { bubbles: true }))
    }
    const detail = { value: [...this.#chosen] }
    if (descriptor) detail.change = descriptor
    this.dispatch("change", { detail })
  }

  // The count said after each change: cleared, all, or some of all.
  #count() {
    const values = new Set(this.#options().map((row) => row.dataset.value ?? ""))
    const total = values.size
    const count = this.#chosen.filter((value) => values.has(value)).length
    if (count === 0) return this.#say("cleared")
    if (total > 0 && count === total) return this.#say("all_selected")
    return this.#say("selection", { count, total })
  }

  #labelOf(value) {
    return this.#options().find((row) => row.dataset.value === value)?.dataset.label ?? value
  }

  // --- the rows ---

  #rows() {
    return this.hasListTarget ? [...this.listTarget.querySelectorAll(ROW)] : []
  }

  #isOption(row) {
    return !row.hasAttribute("data-select-all") && !row.hasAttribute("data-create")
  }

  #options() {
    return this.#rows().filter((row) => this.#isOption(row))
  }

  #isShown(row) {
    return !row.hidden && !row.closest(SECTION)?.hidden
  }

  #shownOptions() {
    return this.#options().filter((row) => this.#isShown(row))
  }

  #enabled() {
    return this.#rows().filter((row) => this.#isShown(row) && !row.hasAttribute("data-disabled"))
  }

  #selectAllRow() {
    return this.hasListTarget ? this.listTarget.querySelector(`${ROW}[data-select-all]`) : null
  }

  #createRow() {
    return this.hasListTarget ? this.listTarget.querySelector(`${ROW}[data-create]`) : null
  }

  #rowAt(target) {
    const row = target instanceof Element ? target.closest(ROW) : null
    return row && this.listTarget.contains(row) && this.#isShown(row) ? row : null
  }

  // A phrase from the server's words, its %{} slots filled.
  #say(key, slots = {}) {
    const words = this.wordsValue[key] ?? ""
    return Object.entries(slots).reduce((text, [slot, value]) => text.replaceAll(`%{${slot}}`, String(value)), words)
  }

  // Polite text, cleared at once and written on the next frame, so a
  // repeat is heard again.
  #announce(text) {
    if (!this.hasLiveTarget) return

    this.liveTarget.textContent = ""
    if (text) requestAnimationFrame(() => { this.liveTarget.textContent = text })
  }
}

function clamp(value, min, max) {
  return Math.max(min, Math.min(value, Math.max(min, max)))
}

// Writes an attribute only when it changes.
function setAttribute(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}
