// Selector: a trigger that opens a list of options to choose one from.
//
// - The list is a manual popover in the top layer, placed by this
//   controller: over the trigger with the chosen row (else the first) on
//   the trigger's line, or, with search or a placement, under (or over)
//   the trigger. It follows the trigger while the page scrolls.
// - Focus stays on the trigger, which names the highlighted row with
//   aria-activedescendant; with search the search field takes focus and
//   that role. The arrows, Home, End, Page Up and Page Down move the
//   highlight, Enter or Space (or a click) choose, Escape and Tab close,
//   and a press outside closes. A highlight set by a key is ringed.
// - A letter jumps to the next row that starts with it; with the list
//   shut it chooses that row, as a native select does, and says so.
// - The search field filters by label, hides a section none of whose
//   rows match and every divider, says how many rows match, and shows the
//   empty text when none do.
// - A choice writes the hidden field (with a change event a form hears),
//   shows the label and the row's icon in the trigger (and the row's
//   description, when the trigger shows the chosen row stacked or
//   inline), marks the row and dispatches
//   community--astryx-component-selector:change with { value, label }.
//   The icon is copied from the row, Lucide or the host's markup alike.
//   A row with value_content: carries a template of what the trigger
//   shows for it; the trigger copies that in place of the icon and the
//   label. The browser never builds either: the server drew them, and a
//   copy loses its ids, so none is on the page twice.
//   The clear button, or Delete or Backspace on the shut trigger, empties
//   it (value and label null).
// - A host sets the value from outside with a button's command "--value"
//   (commandfor the trigger, its value the option's) or by writing the
//   value attribute: the hidden field, the trigger and the chosen row
//   follow, and nothing is dispatched, as a value a host gives. A value
//   no option has, or "", empties it. The attribute follows every choice,
//   so a host can always write it back.
//
// Adapted from Astryx's Selector (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/Selector/
// Selector.tsx and hooks.ts at v0.7.22. The original's onChange is the
// change event.
import { Controller } from "@hotwired/stimulus"
import { createTypeahead } from "@poetry/controllers/helpers/typeahead"

const ROW = '[data-slot="astryx-component-selector-option"]'
const SECTION = '[data-slot="astryx-component-selector-section"]'
const RULE = '[data-slot="astryx-component-selector-list"] > [data-slot="separator"]'
const ROW_ICON = '[data-slot="astryx-component-selector-option-icon"]'
const ROW_DESCRIPTION = '[data-slot="astryx-component-selector-option-description"]'
const ROW_VALUE = ':scope > template[data-slot="astryx-component-selector-option-value"]'
const OWN_CONTROLS = '[data-slot="astryx-component-selector-clear"], [data-slot="astryx-component-selector-status"]'
const GUTTER = 8
const GAP = 4

export default class extends Controller {
  static targets = [
    "box", "trigger", "valueIcon", "valueText", "valueLabel", "valueDescription", "valueContent", "value", "clear", "panel",
    "search", "searchClear", "list", "empty", "live"
  ]
  static values = {
    disabled: Boolean,
    readOnly: Boolean,
    search: Boolean,
    clearable: Boolean,
    loading: Boolean,
    placement: { type: String, default: "overlay" },
    defaultOpen: Boolean,
    placeholder: String,
    emptyText: { type: String, default: "No options" },
    emptySearchText: { type: String, default: "No results found" },
    resultText: { type: String, default: "%{count} result" },
    resultsText: { type: String, default: "%{count} results" },
    value: String
  }
  static events = ["change"]

  #isOpen = false
  #row = null
  #offset = null
  #typeahead = createTypeahead()
  #booted = false

  /**
   * Shows a value attribute that was written before the controller connected
   * (it differs from what the server rendered), as a later write does, with
   * no change event; opens the list a frame after load when the server asks.
   */
  connect() {
    if (this.hasValueValue) this.#set(this.valueValue)
    if (this.defaultOpenValue && this.#canOpen()) requestAnimationFrame(() => this.#show({ from: "start" }))
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    this.#hide({ restore: false })
    this.#typeahead.reset()
  }

  // --- the value from outside ---

  /** A host's new value attribute shows at once, with no change event. */
  valueValueChanged() {
    if (this.#booted) this.#set(this.valueValue)
  }

  /**
   * A button's command (commandfor the trigger): "--value" sets the value
   * to the button's value, with no change event.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command !== "--value") return

    this.#set(event.source?.value ?? "")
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
        else if (this.#row) this.#choose(this.#row)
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
        if (!this.#isOpen && this.clearableValue && this.#hasValue()) {
          event.preventDefault()
          this.#unchoose()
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
   * Empties the value; a keyboard activation hands focus to the trigger
   * first, since the button hides.
   *
   * @param {MouseEvent} event
   */
  clear(event) {
    if (this.disabledValue || this.readOnlyValue) return

    if (event.detail === 0) this.triggerTarget.focus({ preventScroll: true })
    this.#unchoose()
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
   * the highlight (Home and End stay with the caret), Enter chooses,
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
      case "Enter":
        if (!fromInput) return
        event.preventDefault()
        if (this.#row) this.#choose(this.#row)
        break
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
   * The pointer highlights the row it enters (no ring); a row the keys
   * highlighted keeps its ring while the pointer rests on it.
   *
   * @param {PointerEvent} event
   */
  point(event) {
    const row = this.#rowAt(event.target)
    if (!row || row === this.#row || row.hasAttribute("data-disabled")) return

    this.#highlight(row, { keyboard: false })
  }

  /**
   * A click chooses its row.
   *
   * @param {MouseEvent} event
   */
  pick(event) {
    const row = this.#rowAt(event.target)
    if (row && !row.hasAttribute("data-disabled")) this.#choose(row)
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

  /** A morph puts the server's shut list back: forget the open one. */
  morphed() {
    if (this.#isOpen && this.hasPanelTarget && this.panelTarget.hidden) this.#forget()
  }

  // --- opening and closing ---

  #canOpen() {
    return !this.disabledValue && !this.readOnlyValue && this.hasPanelTarget
  }

  // Shows the list, highlights its opening row (the chosen one, else the
  // first or last that can be chosen; none with from null), places it and
  // listens for a press outside and for scrolling.
  #show({ from = "start", keyboard = false } = {}) {
    if (this.#isOpen || !this.#canOpen()) return

    this.#isOpen = true
    const panel = this.panelTarget
    panel.hidden = false
    panel.removeAttribute("data-closed")
    if (typeof panel.showPopover === "function" && !panel.matches(":popover-open")) panel.showPopover()
    panel.toggleAttribute("data-keyboard", keyboard)
    this.#expanded(true)
    this.#syncEmpty()
    this.#highlight(from ? this.#openingRow(from === "end") : null, { keyboard, reveal: true })
    this.#place(true)
    panel.setAttribute("data-open", "")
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
  // a hidden element drops focus to the body.
  #hide({ restore = true } = {}) {
    if (!this.#isOpen || !this.hasPanelTarget) return

    const panel = this.panelTarget
    if (restore && panel.contains(document.activeElement)) this.triggerTarget.focus({ preventScroll: true })
    if (typeof panel.hidePopover === "function" && panel.matches(":popover-open")) panel.hidePopover()
    panel.hidden = true
    panel.removeAttribute("data-open")
    panel.setAttribute("data-closed", "")
    this.#forget()
    if (this.searchValue && this.searchTarget.value !== "") {
      this.searchTarget.value = ""
      this.#query("")
    }
  }

  // The open state's bookkeeping, without touching the panel.
  #forget() {
    this.#isOpen = false
    this.#offset = null
    this.#expanded(false)
    this.#highlight(null)
    this.#typeahead.reset()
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

    this.#place(false)
  }

  // --- placing ---

  // At least as wide as the box, inside the window. Over the trigger, the
  // row whose line it shares is centred on the box (1px higher, as the
  // original's optical offset), clamped to the window, and that offset
  // is kept while the page scrolls; beside it, under the box (or over it
  // with placement above), on the side with room.
  #place(fresh) {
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
    let top

    if (this.placementValue === "overlay") {
      if (fresh || this.#offset === null) {
        const center = this.#lineCenter()
        top = clamp(box.top + box.height / 2 - center - 1, GUTTER, viewportHeight - GUTTER - height)
        this.#offset = top - box.top
        panel.style.setProperty("--astryx-component-selector-origin", `50% ${Math.round(center)}px`)
      } else {
        top = box.top + this.#offset
      }
    } else {
      const roomBelow = viewportHeight - GUTTER - box.bottom - GAP
      const roomAbove = box.top - GAP - GUTTER
      let side = this.placementValue === "above" ? "top" : "bottom"
      if (side === "bottom" && height > roomBelow && roomAbove > roomBelow) side = "top"
      else if (side === "top" && height > roomAbove && roomBelow > roomAbove) side = "bottom"
      top = side === "bottom" ? box.bottom + GAP : box.top - GAP - height
      if (panel.dataset.side !== side) panel.dataset.side = side
    }

    panel.style.left = `${Math.round(left)}px`
    panel.style.top = `${Math.round(top)}px`
  }

  // The middle of the chosen row (else the first) from the panel's top,
  // read from layout offsets, which the entrance's scale does not move.
  #lineCenter() {
    const list = this.listTarget
    const row = this.#chosenRow() ?? this.#shown()[0]
    if (!row) return list.offsetTop + list.offsetHeight / 2

    return list.offsetTop + row.offsetTop - list.scrollTop + row.offsetHeight / 2
  }

  // --- the highlight ---

  #openingRow(fromEnd) {
    const chosen = this.#chosenRow()
    if (chosen && !chosen.hidden && !chosen.hasAttribute("data-disabled")) return chosen

    const rows = this.#enabled()
    return fromEnd ? rows[rows.length - 1] ?? null : rows[0] ?? null
  }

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

  #highlight(row, { keyboard = false, reveal = false } = {}) {
    const previous = this.#row
    if (previous && previous !== row) {
      previous.removeAttribute("data-highlighted")
      previous.removeAttribute("data-keyboard")
    }
    this.#row = row
    const owner = this.searchValue ? (this.hasSearchTarget ? this.searchTarget : null) : this.triggerTarget
    if (!row) {
      owner?.removeAttribute("aria-activedescendant")
      return
    }

    if (!row.hasAttribute("data-highlighted")) row.setAttribute("data-highlighted", "")
    row.toggleAttribute("data-keyboard", keyboard)
    if (this.#isOpen && owner && owner.getAttribute("aria-activedescendant") !== row.id) {
      owner.setAttribute("aria-activedescendant", row.id)
    }
    if (reveal) this.#reveal(row)
  }

  // Scrolls the list, and nothing round it, to show a row.
  #reveal(row) {
    const list = this.listTarget
    const top = row.offsetTop
    if (top < list.scrollTop) list.scrollTop = top
    else if (top + row.offsetHeight > list.scrollTop + list.clientHeight) {
      list.scrollTop = top + row.offsetHeight - list.clientHeight
    }
  }

  // --- type-to-select ---

  // A printable key (Space only while a search is pending) walks the
  // rows by label: open, the highlight moves; shut, the row is chosen
  // and said.
  #typeaheadKey(event) {
    const key = event.key
    if (key.length !== 1 || event.ctrlKey || event.metaKey || event.altKey) return false
    if (key === " " && !this.#typeahead.pending()) return false

    event.preventDefault()
    const rows = this.#rows().filter((row) => !row.hasAttribute("data-disabled"))
    const active = this.#isOpen ? this.#row : this.#chosenRow()
    const match = this.#typeahead.search(key, rows, { active, labelOf: (row) => row.dataset.label ?? "" })
    if (!match) return true

    if (this.#isOpen) this.#highlight(match, { keyboard: true, reveal: true })
    else if (match !== this.#chosenRow()) {
      this.#choose(match, { close: false })
      this.#announce(match.dataset.label ?? "")
    }
    return true
  }

  // With search, the trigger's keys open the list, and a printable key
  // opens it with that key in the query.
  #searchTriggerKey(event) {
    const key = event.key
    if (key === "ArrowDown" || key === "ArrowUp" || key === "Enter") {
      event.preventDefault()
      if (!this.#isOpen) this.#show({ from: key === "Enter" ? null : key === "ArrowDown" ? "start" : "end", keyboard: true })
      return
    }
    if (key === "Escape" && this.#isOpen) {
      event.preventDefault()
      this.#hide()
      return
    }
    if (key === "Tab" && this.#isOpen) {
      this.#hide({ restore: false })
      return
    }
    if (key.length === 1 && !event.ctrlKey && !event.metaKey && !event.altKey) {
      event.preventDefault()
      if (!this.#isOpen) this.#show({ from: null, keyboard: true })
      this.searchTarget.value += key
      this.#query(this.searchTarget.value, { announce: true })
    }
  }

  // --- search ---

  // Filters the rows by label, case-blind; a section none of whose rows
  // match hides, every divider hides while searching, and a new query
  // drops the highlight. Says the count, or the empty text.
  #query(text, { announce = false } = {}) {
    const query = text.toLowerCase()
    for (const row of this.#rows()) {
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
    this.#highlight(null)
    this.#syncEmpty()
    if (this.#isOpen) this.#place(true)
    if (!announce) return

    if (query === "" || this.loadingValue) {
      this.#announce("")
      return
    }
    const count = this.#shown().length
    if (count === 0) this.#announce(this.emptyTarget.textContent.trim())
    else this.#announce((count === 1 ? this.resultTextValue : this.resultsTextValue).replace("%{count}", String(count)))
  }

  // The empty text shows while no row does (never while loading), and
  // says which kind of empty it is.
  #syncEmpty() {
    if (!this.hasEmptyTarget) return

    const searching = this.hasSearchTarget && this.searchTarget.value !== ""
    const text = searching ? this.emptySearchTextValue : this.emptyTextValue
    if (this.emptyTarget.textContent !== text) this.emptyTarget.textContent = text
    const hide = this.loadingValue || this.#shown().length > 0
    if (this.emptyTarget.hidden !== hide) this.emptyTarget.hidden = hide
  }

  // --- the value ---

  #choose(row, { close = true } = {}) {
    if (this.disabledValue || this.readOnlyValue || row.hasAttribute("data-disabled")) return

    this.#mark(row)
    this.#post(row.dataset.value ?? "", row.dataset.label ?? "")
    if (close) this.#hide()
  }

  #unchoose() {
    this.#mark(null)
    this.#typeahead.reset()
    this.#post(null, null)
  }

  // A value a host gives: the row that has it, or none, shown with no
  // event. A read-only selector has no rows to read a label from, and
  // keeps the server's.
  #set(value) {
    if (!this.hasListTarget) return

    const wanted = String(value ?? "")
    const row = wanted === "" ? null : this.#rows().find((each) => each.dataset.value === wanted) ?? null
    if (row === this.#chosenRow() && this.#held() === (row?.dataset.value ?? "")) return

    this.#mark(row)
    if (!row) this.#typeahead.reset()
  }

  // The row chosen (or none): aria-selected, the trigger, the root's
  // state, the hidden field and the value attribute.
  #mark(row) {
    for (const each of this.#rows()) {
      const state = String(each === row)
      if (each.getAttribute("aria-selected") !== state) each.setAttribute("aria-selected", state)
    }
    this.#display(row ? row.dataset.label ?? "" : this.placeholderValue, row)
    this.element.toggleAttribute("data-has-value", row !== null)
    const value = row?.dataset.value ?? ""
    if (this.hasValueTarget && this.valueTarget.value !== value) this.valueTarget.value = value
    if (this.valueValue !== value) this.valueValue = value
  }

  #held() {
    return this.hasValueTarget ? this.valueTarget.value : this.valueValue
  }

  // The label in the trigger, the row's description under or beside it
  // when the trigger shows the chosen row, and the row's icon; or, for a
  // row with value_content:, a copy of its template alone.
  #display(label, row) {
    const own = row?.querySelector(ROW_VALUE) ?? null
    if (this.hasValueContentTarget) {
      const seat = this.valueContentTarget
      seat.replaceChildren(...(own ? [copy(own.content)] : []))
      if (seat.hidden !== !own) seat.hidden = !own
    }
    const text = this.hasValueLabelTarget ? this.valueLabelTarget : this.valueTextTarget
    const words = own ? "" : label
    if (text.textContent !== words) text.textContent = words
    if (this.hasValueLabelTarget && this.valueLabelTarget.hidden !== Boolean(own)) this.valueLabelTarget.hidden = Boolean(own)
    if (this.hasValueDescriptionTarget) {
      const line = this.valueDescriptionTarget
      const description = own ? "" : row?.querySelector(ROW_DESCRIPTION)?.textContent ?? ""
      if (line.textContent !== description) line.textContent = description
      if (line.hidden !== (description === "")) line.hidden = description === ""
    }
    if (!this.hasValueIconTarget) return

    const icon = own || row?.dataset.valueIcon === "false" ? null : row?.querySelector(ROW_ICON)
    this.valueIconTarget.replaceChildren(...(icon ? [...copy(icon).childNodes] : []))
    this.valueIconTarget.hidden = !icon
  }

  // A person's choice, already marked: the hidden field's change a form
  // can hear, then the event.
  #post(value, label) {
    if (this.hasValueTarget) this.valueTarget.dispatchEvent(new Event("change", { bubbles: true }))
    this.dispatch("change", { detail: { value, label } })
  }

  #hasValue() {
    return this.element.hasAttribute("data-has-value")
  }

  // --- the rows ---

  #rows() {
    return this.hasListTarget ? [...this.listTarget.querySelectorAll(ROW)] : []
  }

  #shown() {
    return this.#rows().filter((row) => !row.hidden)
  }

  #enabled() {
    return this.#shown().filter((row) => !row.hasAttribute("data-disabled"))
  }

  #chosenRow() {
    return this.#rows().find((row) => row.getAttribute("aria-selected") === "true") ?? null
  }

  #rowAt(target) {
    const row = target instanceof Element ? target.closest(ROW) : null
    return row && this.listTarget.contains(row) && !row.hidden ? row : null
  }

  // Polite text, cleared at once and written on the next frame, so a
  // repeat is heard again.
  #announce(text) {
    if (!this.hasLiveTarget) return

    this.liveTarget.textContent = ""
    if (text) requestAnimationFrame(() => { this.liveTarget.textContent = text })
  }
}

// A deep copy of server-drawn markup for the trigger, without the ids that
// would then be on the page twice.
function copy(node) {
  const clone = node.cloneNode(true)
  for (const each of clone.querySelectorAll("[id]")) each.removeAttribute("id")
  return clone
}

function clamp(value, min, max) {
  return Math.max(min, Math.min(value, Math.max(min, max)))
}
