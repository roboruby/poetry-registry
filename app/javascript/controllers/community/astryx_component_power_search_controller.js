// Power search: a field holding filters as tokens before a search input,
// the fields in a list under it and an editor under the field.
//
// - Focus or a click in the input lists every field (ungrouped first,
//   then by group). Typing filters them by label and aliases, adds
//   "Field operator" rows, value matches ("Title contains "foo"",
//   "Status is Open") and, with a content field, a first row searching it
//   for the text; at most maxSearchResults rows, the first highlighted,
//   and says how many match or that none do. Focus stays in the input,
//   which names the highlighted row; the arrows move it, Enter or a click
//   chooses, Escape and Tab close.
// - Choosing a row that carries a value, or a field whose operator takes
//   none, adds the filter at once. Any other field opens the editor: Poetry's
//   popover under the field, holding the Field and Operator selectors and
//   the value's editor, copied from the server's templates, then Cancel
//   and Apply (Delete too when a token is edited). Apply stays disabled
//   until there is a value; an enum or relative date saves as it is
//   chosen; Enter applies, Escape cancels, and focus returns to the input.
// - A click on a token (or Enter on it) edits that filter. A token's X,
//   Delete, Backspace in the empty input and Clear all remove filters;
//   read-only filters stay.
// - Each change rewrites the hidden JSON field (with a change event a form
//   hears), dispatches community--astryx-component-power-search:change
//   with { filters, changeType, index } and is said politely.
//
// Adapted from Astryx's PowerSearch (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: packages/core/src/
// PowerSearch/ (PowerSearch.tsx, PowerSearchEditPopover.tsx,
// usePowerSearchSource.ts, formatTokenValue.ts) at v0.7.22, the field from
// Tokenizer/Tokenizer.tsx. The original's onChange is the change event.
import { Controller } from "@hotwired/stimulus"
import { acquire, announce, release } from "@poetry/controllers/helpers/announce"

const TOKEN = '[data-slot="astryx-component-token"]'
const TOKEN_LABEL = '[data-slot="astryx-component-token-label"]'
const TOKEN_CONTROL = '[data-slot="astryx-component-token-control"]'
const TOKEN_REMOVE = '[data-slot="astryx-component-token-remove"]'
const TOKEN_LABEL_VALUE = "data-community--astryx-component-token-label-value"
const TEXT_LABEL = '[data-slot="astryx-component-power-search-token-label"]'
const TEXT_VALUE = '[data-slot="astryx-component-power-search-token-value"]'
const ROW = '[data-slot="astryx-component-power-search-option"]'
const ROW_START = '[data-slot="astryx-component-power-search-item-start"]'
const ROW_LABEL = '[data-slot="astryx-component-power-search-item-label"]'
const ROW_DESCRIPTION = '[data-slot="astryx-component-power-search-item-description"]'
const CELL = '[data-slot="astryx-component-power-search-cell"]'
const KEEPS_FOCUS = '[data-slot="astryx-component-power-search-end-content"], [data-slot="astryx-component-power-search-status"]'
const COMMAND = "data-astryx-component-power-search-command"
const RESERVE = "--astryx-component-power-search-reserve"
const POPOVER = "poetry--core--popover"
const DISMISS = "poetry--core--dismissable:dismiss"
const INTERACT_OUTSIDE = "poetry--core--dismissable:interact-outside"
const MOUNT_FOCUS = "poetry--core--focus-scope:mount-auto-focus"
const UNMOUNT_FOCUS = "poetry--core--focus-scope:unmount-auto-focus"
const EDITOR_EVENTS = [
  "community--astryx-component-selector:change",
  "community--astryx-component-text-input:change",
  "community--astryx-component-number-input:change",
  "community--astryx-component-time-input:change",
  "community--astryx-component-date-input:change",
  "community--astryx-component-date-range-input:change",
  "community--astryx-component-tokenizer:change"
]
const TYPE_ICONS = {
  date_absolute: "calendar", date_range: "calendar", date_relative: "calendar", time: "clock", enum: "menu", enum_list: "menu"
}
const SAVES_ON_CHOICE = new Set(["enum", "date_relative"])
// The end lane's inset from the box's inline-end border, in px.
const LANE_INSET = 8
// The most fields the list shows with no query.
const BROWSE_LIMIT = 1000
const DAY = new Intl.DateTimeFormat("en-US", { year: "numeric", month: "short", day: "numeric", timeZone: "UTC" })
const LIST = new Intl.ListFormat("en", { type: "conjunction", style: "narrow" })

export default class extends Controller {
  static targets = ["box", "input", "end", "count", "clear", "value", "templates", "editor", "menu", "list", "empty"]
  static values = {
    config: Object,
    filters: Array,
    disabled: Boolean,
    maxSearchResults: { type: Number, default: 10 },
    maxTokenLength: { type: Number, default: 40 },
    placeholder: String,
    words: Object
  }
  static events = ["change"]

  #filters = []
  #snapshots = new Map()
  #results = []
  #isOpen = false
  #row = null
  #pointer = null
  #focused = false
  #quiet = false
  #added = 0
  #count = null
  #observer = null
  #draft = null
  #panel = null
  #popover = null
  #innerEscape = false
  #listeners = []

  /** Takes the live region, reads the filters, measures the end lane and wires the editor. */
  connect() {
    acquire()
    this.#focused = this.element.contains(document.activeElement)
    this.#load()
    this.#sync()
    this.#reserve()
    this.#count = this.hasCountTarget ? this.countTarget.textContent : null
    this.#observer = new ResizeObserver(() => this.#reserve())
    this.#observer.observe(this.boxTarget)
    if (this.hasEndTarget) this.#observer.observe(this.endTarget)
    this.#wireEditor()
  }

  disconnect() {
    this.#close()
    this.#observer?.disconnect()
    this.#observer = null
    for (const [target, type, listener, options] of this.#listeners) target.removeEventListener(type, listener, options)
    this.#listeners = []
    release()
  }

  // --- focus ---

  /**
   * Focus arriving from outside marks the field focused; focus that lands
   * on a token's button or X moves on to the input, so Tab reaches the
   * field in one step. The host's end content and the status button keep it.
   *
   * @param {FocusEvent} event
   */
  entered(event) {
    if (event.relatedTarget instanceof Node && this.element.contains(event.relatedTarget)) return

    this.#focused = true
    this.element.toggleAttribute("data-focused", true)
    const target = event.target
    if (!(target instanceof Element) || target === this.inputTarget || target.closest(KEEPS_FOCUS)) return
    if (this.boxTarget.contains(target)) this.inputTarget.focus({ preventScroll: true })
  }

  /**
   * Focus leaving the field shuts the list.
   *
   * @param {FocusEvent} event
   */
  left(event) {
    if (event.relatedTarget instanceof Node && this.element.contains(event.relatedTarget)) return

    this.#focused = false
    this.element.removeAttribute("data-focused")
    this.#close()
  }

  /** Focus on the input lists the fields, unless it is focus given back by the editor. */
  focused() {
    if (!this.#quiet) this.#refresh()
  }

  // --- the box ---

  /**
   * A mouse press in the box, off the input and the host's controls,
   * leaves focus where it is.
   *
   * @param {MouseEvent} event
   */
  hold(event) {
    if (event.button !== 0) return

    const target = event.target
    if (!(target instanceof Element) || target === this.inputTarget || target.closest(KEEPS_FOCUS)) return
    event.preventDefault()
  }

  /**
   * A click in the box, off the tokens, focuses the input; on the focused
   * input it reopens the list.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    if (this.disabledValue) return

    const target = event.target
    if (target instanceof Element && (target.closest(KEEPS_FOCUS) || target.closest(TOKEN_CONTROL) ||
      target.closest(TOKEN_REMOVE) || (this.hasClearTarget && this.clearTarget.contains(target)))) return
    if (document.activeElement !== this.inputTarget) {
      this.inputTarget.focus({ preventScroll: true })
      return
    }
    if (!this.#isOpen) this.#refresh()
  }

  // --- the input ---

  /** A typed query searches the fields. */
  typed() {
    this.#refresh()
  }

  /**
   * The input's keys: Backspace in an empty input removes the last
   * filter, the arrows open the list and move round it, Enter chooses the
   * highlighted row, Escape shuts the list and Tab leaves it shut.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.isComposing || event.keyCode === 229) return
    if (this.disabledValue) {
      if (event.key === "Enter") event.preventDefault()
      return
    }

    switch (event.key) {
      case "Backspace": {
        const tokens = this.#removable()
        if (this.inputTarget.value !== "" || tokens.length === 0) return
        event.preventDefault()
        this.#remove(tokens[tokens.length - 1])
        break
      }
      case "ArrowDown":
      case "ArrowUp":
        event.preventDefault()
        if (this.#isOpen) this.#step(event.key === "ArrowDown" ? 1 : -1)
        else this.#refresh()
        break
      case "Enter":
        if (!this.#isOpen) return
        event.preventDefault()
        if (this.#row) this.#choose(this.#row)
        break
      case "Escape":
        if (!this.#isOpen) return
        event.preventDefault()
        this.#close()
        break
      case "Tab":
        this.#close()
        break
    }
  }

  // --- the list ---

  /**
   * A press in the list keeps focus in the input.
   *
   * @param {MouseEvent} event
   */
  holdRow(event) {
    event.preventDefault()
  }

  /**
   * The pointer highlights the row it moves over; a pointer that has not
   * moved leaves the keyboard's highlight alone.
   *
   * @param {PointerEvent} event
   */
  point(event) {
    const last = this.#pointer
    this.#pointer = { x: event.screenX, y: event.screenY }
    if (last && last.x === event.screenX && last.y === event.screenY) return

    const row = this.#rowAt(event.target)
    if (row && row !== this.#row) this.#highlight(row)
  }

  /**
   * A click chooses its row.
   *
   * @param {MouseEvent} event
   */
  pick(event) {
    const row = this.#rowAt(event.target)
    if (row) this.#choose(row)
  }

  // --- the tokens ---

  /**
   * A click on a token edits its filter; a second click on the token being
   * edited closes the editor. A filter whose operator takes no value has
   * nothing to edit: it is committed again as it is.
   *
   * @param {MouseEvent} event
   */
  edit(event) {
    const token = event.currentTarget instanceof Element ? event.currentTarget.closest(TOKEN) : null
    if (!token || token.parentElement !== this.boxTarget || this.disabledValue) return
    if (event.target instanceof Element && event.target.closest(TOKEN_REMOVE)) return

    const index = this.#indexOf(token)
    const filter = this.#filters[index]
    if (!filter || filter.isReadOnly) return
    if (this.#draft?.uid === filter.uid) {
      this.#closeEditor()
      return
    }

    const operator = this.#operator(filter.field, filter.operator)
    if (!operator) return
    if (operator.type === "empty") {
      this.#post("edit", index)
      return
    }
    this.#openEditor({ mode: "edit", uid: filter.uid, token, field: filter.field, operator: filter.operator, value: filter.value })
  }

  /**
   * A token's X: the search takes the filter away itself, so the input
   * takes focus and the change is posted.
   *
   * @param {CustomEvent} event
   */
  removed(event) {
    const token = event.target instanceof Element ? event.target.closest(TOKEN) : null
    if (!token || token.parentElement !== this.boxTarget) return

    event.preventDefault()
    this.#remove(token)
  }

  /** Clear all: every filter that is not read only goes, and the field says so. */
  clearAll() {
    if (this.disabledValue) return

    const tokens = this.#removable()
    if (tokens.length === 0) return

    const first = this.#indexOf(tokens[0])
    this.#focusInput()
    for (const token of tokens) this.#drop(token)
    const kept = this.#filters.some((filter) => filter.isReadOnly)
    this.#changed("remove", first, this.#say(kept ? "editable_removed" : "all_removed"))
  }

  // --- the editor's own events ---

  /**
   * The editor closed on its own (Escape from outside it, a press
   * outside): the draft is dropped, and focus comes back to the input
   * unless the press put it elsewhere.
   *
   * @param {CustomEvent} event
   */
  editorClosed(event) {
    if (event.target !== this.#popover || this.#panelOpen()) return

    const draft = this.#draft
    if (!draft) return

    this.#draft = null
    this.#settle(draft)
    if (event.detail?.reason !== "outside-press") this.#focusInput()
  }

  // --- a disabled field's reason ---

  /** Focus inside a disabled box opens its tooltip, as focus on the box would. */
  reveal(event) {
    if (event.target !== this.boxTarget) this.boxTarget.dispatchEvent(new FocusEvent("focus"))
  }

  /** Focus that leaves a disabled box shuts its tooltip. */
  conceal(event) {
    if (event.relatedTarget instanceof Node && this.boxTarget.contains(event.relatedTarget)) return

    this.boxTarget.dispatchEvent(new FocusEvent("blur"))
  }

  /** A morph puts the server's tokens, filters and templates back: take them, and say a new count. */
  morphed(event) {
    if (event.target !== this.element) return

    queueMicrotask(() => {
      if (!this.element.isConnected) return

      if (this.#isOpen && this.hasMenuTarget && this.menuTarget.hidden) this.#forget()
      this.#load()
      this.#sync()
      this.#reserve()
      const count = this.hasCountTarget ? this.countTarget.textContent : null
      if (count !== this.#count && count) announce(count)
      this.#count = count
    })
  }

  // --- the list's rows ---

  // Shows the rows the query asks for and opens the list on them, or
  // shuts it when there is nothing to show.
  #refresh() {
    if (!this.hasListTarget || this.disabledValue || this.#draft) {
      this.#close()
      return
    }

    const query = this.inputTarget.value
    const searching = query.trim() !== ""
    this.#results = this.#search(query)
    this.#draw(this.#results)
    const empty = searching && this.#results.length === 0
    setHidden(this.emptyTarget, !empty)
    if (this.#results.length === 0 && !empty) {
      this.#close()
      return
    }

    this.#open()
    this.#highlight(this.#shownRows()[0] ?? null, { reveal: true })
    if (!searching) return
    if (empty) announce(this.emptyTarget.textContent.trim())
    else announce(this.#say(this.#results.length === 1 ? "result" : "results", { count: this.#results.length }))
  }

  // The rows for a query, as the original's search source builds them.
  #search(query) {
    const fields = this.configValue.fields ?? []
    const lower = query.toLowerCase().trim()
    if (lower === "") return this.#browse(fields)

    const results = []
    const seen = new Set()
    const add = (id, label, field, operator, value = null) => {
      if (seen.has(id)) return
      seen.add(id)
      results.push({ label, field: field.key, operator: operator.key, value })
    }
    for (const field of fields) {
      if (field.minQuery != null && lower.length < field.minQuery) continue

      const named = field.label.toLowerCase().includes(lower) ||
        (field.aliases ?? []).some((alias) => alias.toLowerCase().includes(lower))
      if (named) add(field.key, field.label, field, this.#defaultOperator(field))
      for (const operator of field.operators) {
        const label = `${field.label} ${operator.label}`
        if (label.toLowerCase().includes(lower)) add(`${field.key}:${operator.key}`, label, field, operator)
      }
    }
    for (const field of fields) {
      if (field.valueMatch === false) continue

      const name = field.label.toLowerCase()
      let exact = false
      const offer = (operator, raw) => {
        for (const match of valueMatches(operator, raw)) {
          const text = match.quoted ? `"${match.display}"` : match.display
          add(`${field.key}:${operator.key}:value:${match.display}`, `${field.label} ${operator.label} ${text}`, field, operator,
            match.value)
        }
      }
      for (const operator of field.operators) {
        const prefix = `${name} ${operator.label.toLowerCase()} `
        if (!lower.startsWith(prefix) || lower.length <= prefix.length) continue

        const raw = query.slice(prefix.length)
        if (valueMatches(operator, raw).length > 0) exact = true
        offer(operator, raw)
      }
      const prefix = `${name} `
      if (exact || !lower.startsWith(prefix) || lower.length <= prefix.length) continue

      const remainder = lower.slice(prefix.length)
      if (field.operators.some((operator) => operator.label.toLowerCase().startsWith(remainder))) continue
      for (const operator of field.operators) offer(operator, query.slice(prefix.length))
    }

    const content = fields.find((field) => field.key === this.configValue.contentField)
    const named = fields.some((field) => field.label.toLowerCase() === lower ||
      field.operators.some((operator) => `${field.label} ${operator.label}`.toLowerCase() === lower))
    if (content && !named) {
      results.unshift({ label: `"${query}"`, field: content.key, operator: this.#defaultOperator(content).key,
        value: { type: "string", value: query } })
    }
    return results.slice(0, this.maxSearchResultsValue)
  }

  // Every field with its default operator, the ungrouped first, then each
  // group in the order it first appears.
  #browse(fields) {
    const groups = new Map([[null, []]])
    for (const field of fields) {
      const group = field.group ?? null
      if (!groups.has(group)) groups.set(group, [])
      groups.get(group).push(field)
    }
    return [...groups.values()].flat().slice(0, BROWSE_LIMIT)
      .map((field) => ({ label: field.label, field: field.key, operator: this.#defaultOperator(field).key, value: null }))
  }

  // Draws the rows from the row template: the icon, the label and the
  // field's description.
  #draw(results) {
    const sample = this.#template("row", "")?.content.firstElementChild
    const base = this.inputTarget.id
    const rows = results.map((result, index) => {
      const row = sample.cloneNode(true)
      const field = this.#field(result.field)
      const operator = this.#operator(result.field, result.operator)
      row.id = `${base}-option-${index}`
      row.dataset.index = String(index)
      const icon = this.#template("icon", field.icon ?? TYPE_ICONS[operator?.type] ?? "search")
      const start = row.querySelector(ROW_START)
      if (icon) start.replaceChildren(icon.content.cloneNode(true))
      row.querySelector(ROW_LABEL).textContent = result.label
      const description = row.querySelector(ROW_DESCRIPTION)
      if (field.description) description.textContent = field.description
      else description.remove()
      return row
    })
    this.#highlight(null)
    this.listTarget.replaceChildren(this.emptyTarget, ...rows)
  }

  #open() {
    if (this.#isOpen || !this.hasMenuTarget) return

    this.#isOpen = true
    const menu = this.menuTarget
    menu.hidden = false
    menu.removeAttribute("data-closed")
    if (typeof menu.showPopover === "function" && !menu.matches(":popover-open")) menu.showPopover()
    menu.setAttribute("data-open", "")
    this.#expanded(true)
  }

  #close() {
    if (!this.#isOpen || !this.hasMenuTarget) return

    const menu = this.menuTarget
    if (typeof menu.hidePopover === "function" && menu.matches(":popover-open")) menu.hidePopover()
    menu.hidden = true
    menu.removeAttribute("data-open")
    menu.setAttribute("data-closed", "")
    this.#forget()
  }

  // The open state's bookkeeping, without touching the list.
  #forget() {
    this.#isOpen = false
    this.#expanded(false)
    this.#highlight(null)
  }

  #expanded(open) {
    setAttribute(this.inputTarget, "aria-expanded", String(open))
    this.element.toggleAttribute("data-open", open)
  }

  #step(delta) {
    const rows = this.#shownRows()
    if (rows.length === 0) return

    const at = rows.indexOf(this.#row)
    const next = at < 0 ? (delta > 0 ? 0 : rows.length - 1) : (at + delta + rows.length) % rows.length
    this.#highlight(rows[next], { reveal: true })
  }

  #highlight(row, { reveal = false } = {}) {
    if (this.#row && this.#row !== row) this.#row.removeAttribute("data-highlighted")
    this.#row = row
    if (!row) {
      this.inputTarget.removeAttribute("aria-activedescendant")
      return
    }

    if (!row.hasAttribute("data-highlighted")) row.setAttribute("data-highlighted", "")
    setAttribute(this.inputTarget, "aria-activedescendant", row.id)
    if (reveal) this.#reveal(row)
  }

  // Scrolls the list, and nothing round it, to show a row.
  #reveal(row) {
    const view = this.listTarget.getBoundingClientRect()
    const rect = row.getBoundingClientRect()
    if (rect.top < view.top) this.listTarget.scrollTop -= view.top - rect.top
    else if (rect.bottom > view.bottom) this.listTarget.scrollTop += rect.bottom - view.bottom
  }

  #shownRows() {
    return this.hasListTarget ? [...this.listTarget.querySelectorAll(ROW)] : []
  }

  #rowAt(target) {
    const row = target instanceof Element ? target.closest(ROW) : null
    return row && this.listTarget.contains(row) ? row : null
  }

  // A row with a value, or a field whose operator takes none, adds its
  // filter at once and the list stays open on the fields; any other row
  // opens the editor on its field and operator.
  #choose(row) {
    const result = this.#results[Number(row.dataset.index)]
    const operator = result && this.#operator(result.field, result.operator)
    if (!operator || this.disabledValue) return

    this.inputTarget.value = ""
    const value = result.value ?? (operator.type === "empty" ? { type: "empty" } : null)
    if (value) {
      this.#add({ field: result.field, operator: result.operator, value })
      this.#refresh()
      return
    }
    this.#close()
    this.#openEditor({ mode: "add", uid: null, token: null, field: result.field, operator: result.operator, value: undefined })
  }

  // --- the filters ---

  // Adds a filter as a token at the end, without an editor behind it.
  #add(filter, snapshot = null) {
    const uid = `c${(this.#added += 1)}`
    const entry = { uid, ...filter }
    const token = this.#makeToken(entry)
    if (!token) return

    this.inputTarget.before(token)
    this.#filters.push(entry)
    if (snapshot) this.#snapshots.set(uid, snapshot)
    this.#changed("add", this.#filters.length - 1, this.#say("added", { label: this.#words(entry).whole }))
  }

  // Takes a filter away; the input takes focus first, since a removed
  // element that held it drops focus to the body.
  #remove(token) {
    if (!token || this.disabledValue) return

    const index = this.#indexOf(token)
    const filter = this.#filters[index]
    if (!filter || filter.isReadOnly) return

    this.#focusInput()
    const words = this.#words(filter).whole
    this.#drop(token)
    this.#changed("remove", index, this.#say("removed", { label: words }))
    if (this.#isOpen) this.#refresh()
  }

  #drop(token) {
    const index = this.#indexOf(token)
    const [filter] = this.#filters.splice(index, 1)
    if (filter) this.#snapshots.delete(filter.uid)
    if (this.#draft?.token === token) this.#closeEditor({ focus: false })
    token.remove()
  }

  // A copy of the server's token with the filter's words and id.
  #makeToken(filter) {
    const token = this.#template("token", "")?.content.firstElementChild?.cloneNode(true)
    if (!(token instanceof HTMLElement)) return null

    const { title, text, whole } = this.#words(filter)
    token.dataset.filter = filter.uid
    token.setAttribute(TOKEN_LABEL_VALUE, whole)
    setText(token.querySelector(TOKEN_LABEL), whole)
    setText(token.querySelector(TEXT_LABEL), title)
    const value = token.querySelector(TEXT_VALUE)
    if (text == null) value?.remove()
    else setText(value, text)
    for (const element of token.querySelectorAll("[aria-label]")) {
      element.setAttribute("aria-label", element.getAttribute("aria-label").replaceAll("%{label}", whole))
    }
    return token
  }

  // A new set of filters: the field's state, the posted field, the event
  // and a polite word.
  #changed(changeType, index, words = null) {
    this.#sync()
    this.#post(changeType, index)
    if (words) announce(words)
  }

  // The root's state and the input's placeholder from the tokens.
  #sync() {
    const count = this.#tokens().length
    this.element.toggleAttribute("data-has-value", count > 0)
    this.element.toggleAttribute("data-focused", this.#focused)
    setAttribute(this.inputTarget, "placeholder", count > 0 ? " " : this.placeholderValue)
  }

  // The hidden field and the remembered filters, with a change a form can
  // hear; then the event.
  #post(changeType, index) {
    const filters = this.#filters.map(({ uid, ...filter }) => filter)
    this.filtersValue = this.#filters
    if (this.hasValueTarget) {
      this.valueTarget.value = JSON.stringify(filters)
      this.valueTarget.dispatchEvent(new Event("change", { bubbles: true }))
    }
    this.dispatch("change", { detail: { filters, changeType, index } })
  }

  #load() {
    this.#filters = (this.filtersValue ?? []).map((filter) => ({ ...filter }))
    this.#snapshots.clear()
  }

  // --- the editor ---

  // Finds the popover the editor is, and listens on its panel, which
  // Poetry moves to the end of body while it is open.
  #wireEditor() {
    if (!this.hasEditorTarget) return

    const trigger = this.editorTarget.querySelector('[data-slot="popover-trigger"]')
    this.#popover = trigger?.closest(`[data-controller~="${POPOVER}"]`) ?? null
    this.#panel = document.getElementById(trigger?.getAttribute("aria-controls") ?? "")
    if (!this.#panel) return

    const panel = this.#panel
    this.#listen(panel, "click", (event) => this.#command(event))
    this.#listen(panel, "keydown", (event) => this.#panelKey(event))
    for (const type of EDITOR_EVENTS) this.#listen(panel, type, (event) => this.#editorChanged(event))
    this.#listen(panel, MOUNT_FOCUS, (event) => {
      if (event.target === panel) event.preventDefault()
    })
    this.#listen(panel, UNMOUNT_FOCUS, (event) => {
      if (event.target === panel) event.preventDefault()
    })
    this.#listen(panel, INTERACT_OUTSIDE, (event) => {
      const origin = event.detail?.originalEvent?.target
      if (event.target === panel && origin instanceof Node && this.#draft?.token?.contains(origin)) event.preventDefault()
    })
    // Escape inside the panel is the editor's to answer, after whatever
    // inside it (an open list) answers first.
    this.#listen(window, "keydown", (event) => {
      if (event.key === "Escape" && event.target instanceof Node && panel.contains(event.target)) {
        this.#innerEscape = Boolean(panel.querySelector('[aria-expanded="true"]'))
      }
    }, true)
    this.#listen(document, DISMISS, (event) => {
      const origin = event.detail?.originalEvent
      if (event.target === panel && origin?.type === "keydown" && origin.target instanceof Node && panel.contains(origin.target)) {
        event.stopImmediatePropagation()
      }
    }, true)
  }

  #listen(target, type, listener, options = false) {
    target.addEventListener(type, listener, options)
    this.#listeners.push([target, type, listener, options])
  }

  // Opens the editor on a draft: the Field and Operator selectors and the
  // value's editor copied in, the panel named, and focus put in the value.
  #openEditor(draft) {
    const popover = this.#popoverController()
    if (!popover || !this.#panel) return

    this.#close()
    if (this.#draft) this.#settle(this.#draft)
    this.#draft = { ...draft }
    const [field, operator, value] = this.#cells()
    field.replaceChildren(this.#copy("field", draft.field) ?? "")
    operator.replaceChildren(this.#copy("operator", `${draft.field}:${draft.operator}`) ?? "")
    value.replaceChildren(this.#valueCopy(this.#draft) ?? "")
    const filter = draft.mode === "edit" ? this.#filters.find((each) => each.uid === draft.uid) : null
    const words = filter ? this.#words(filter).whole : this.#title(draft.field, draft.operator)
    this.#panel.setAttribute("aria-label", words)
    const remove = this.#panel.querySelector(`[${COMMAND}="delete"]`)
    if (remove) remove.hidden = draft.mode !== "edit"
    this.#updateApply()
    if (draft.token) setAttribute(draft.token.querySelector(TOKEN_CONTROL), "aria-expanded", "true")
    this.element.toggleAttribute("data-editing", true)
    popover.open()
    this.#focusValue()
  }

  // Closes the editor: the draft is dropped, focus goes back to the input
  // (before the panel hides, so nothing restores it elsewhere).
  #closeEditor({ focus = true } = {}) {
    const draft = this.#draft
    this.#draft = null
    if (draft) this.#settle(draft)
    if (focus) this.#focusInput()
    this.#popoverController()?.close("none")
  }

  // The marks a draft leaves on the field once it is gone.
  #settle(draft) {
    if (draft.token) setAttribute(draft.token.querySelector(TOKEN_CONTROL), "aria-expanded", "false")
    this.element.removeAttribute("data-editing")
  }

  // The panel's buttons: Apply, Cancel, Delete.
  #command(event) {
    const button = event.target instanceof Element ? event.target.closest(`[${COMMAND}]`) : null
    if (!button || button.disabled || !this.#draft) return

    const command = button.getAttribute(COMMAND)
    if (command === "apply") this.#apply()
    else if (command === "cancel") this.#closeEditor()
    else if (command === "delete") this.#delete()
  }

  // Enter applies unless something inside took it (a list, a button);
  // Escape cancels unless something inside it was open.
  #panelKey(event) {
    if (event.isComposing || event.keyCode === 229 || !this.#draft) return

    if (event.key === "Enter") {
      if (event.target instanceof HTMLButtonElement || event.defaultPrevented || !this.#canApply()) return
      event.preventDefault()
      this.#apply()
    } else if (event.key === "Escape") {
      const inner = this.#innerEscape
      this.#innerEscape = false
      if (event.defaultPrevented || inner) return
      event.preventDefault()
      this.#closeEditor()
    }
  }

  // A change inside the editor: the field and operator swap the cells
  // after them; the value becomes the draft's, and an enum or relative
  // date saves at once.
  #editorChanged(event) {
    const cell = event.target instanceof Element ? event.target.closest(CELL) : null
    if (!cell || !this.#draft) return

    const kind = cell.dataset.cell
    const detail = event.detail ?? {}
    if (kind === "field") {
      queueMicrotask(() => this.#changeField(detail.value))
    } else if (kind === "operator") {
      queueMicrotask(() => this.#changeOperator(detail.value))
    } else if (kind === "value") {
      const operator = this.#operator(this.#draft.field, this.#draft.operator)
      if (!operator) return

      this.#draft.value = this.#valueOf(operator, detail)
      this.#updateApply()
      if (SAVES_ON_CHOICE.has(operator.type) && this.#draft.value) queueMicrotask(() => this.#apply())
    }
  }

  #changeField(key) {
    const draft = this.#draft
    const field = key && this.#field(key)
    if (!draft || !field || key === draft.field) return

    const operator = this.#defaultOperator(field)
    draft.field = key
    draft.operator = operator.key
    draft.value = undefined
    const [, operatorCell, valueCell] = this.#cells()
    operatorCell.replaceChildren(this.#copy("operator", `${key}:${operator.key}`) ?? "")
    valueCell.replaceChildren(this.#copy("editor", `${key}:${operator.key}`) ?? "")
    this.#swapped(operator)
  }

  #changeOperator(key) {
    const draft = this.#draft
    if (!draft || !key || key === draft.operator) return

    const before = this.#operator(draft.field, draft.operator)
    const operator = this.#operator(draft.field, key)
    if (!operator) return

    draft.operator = key
    if (before?.type === operator.type) {
      this.#updateApply()
      this.#focusValue()
      return
    }
    draft.value = undefined
    this.#cells()[2].replaceChildren(this.#copy("editor", `${draft.field}:${key}`) ?? "")
    this.#swapped(operator)
  }

  // After a swap: an operator that takes no value saves; any other puts
  // focus in its editor.
  #swapped(operator) {
    if (operator.type === "empty") {
      this.#draft.value = { type: "empty" }
      queueMicrotask(() => this.#apply())
      return
    }
    this.#updateApply()
    this.#focusValue()
  }

  #canApply() {
    return Boolean(this.#draft?.operator && this.#draft?.value)
  }

  #updateApply() {
    const apply = this.#panel?.querySelector(`[${COMMAND}="apply"]`)
    if (apply) apply.disabled = !this.#canApply()
  }

  // Apply: a new filter becomes a token at the end, an edited one is
  // rewritten in place; the value's editor is kept to open it again.
  #apply() {
    const draft = this.#draft
    if (!draft || !this.#canApply()) return

    const filter = { field: draft.field, operator: draft.operator, value: draft.value }
    const snapshot = this.#snapshot()
    if (draft.mode === "add") {
      this.#closeEditor()
      this.#add(filter, snapshot)
      return
    }

    const index = this.#filters.findIndex((each) => each.uid === draft.uid)
    const token = draft.token
    this.#closeEditor()
    if (index < 0 || !token?.isConnected) return

    const entry = { uid: draft.uid, ...filter }
    const next = this.#makeToken(entry)
    if (!next) return

    token.replaceWith(next)
    this.#filters[index] = entry
    if (snapshot) this.#snapshots.set(entry.uid, snapshot)
    else this.#snapshots.delete(entry.uid)
    this.#changed("edit", index)
  }

  // Delete: the edited filter goes.
  #delete() {
    const draft = this.#draft
    if (!draft || draft.mode !== "edit" || !draft.token) return

    const token = draft.token
    this.#closeEditor()
    this.#remove(token)
  }

  // The value's editor as it stands, to be copied in when the filter is
  // edited again.
  #snapshot() {
    const cell = this.#cells()[2]
    if (!cell || cell.childElementCount === 0) return null

    const copy = document.createDocumentFragment()
    for (const child of cell.children) copy.append(child.cloneNode(true))
    return copy
  }

  // The value's editor for a draft: the filter's own when it is edited
  // (as last applied, or as loaded), else the operator's empty one,
  // filled with the draft's value when it has one.
  #valueCopy(draft) {
    if (draft.mode === "edit") {
      const kept = this.#snapshots.get(draft.uid)
      if (kept) return kept.cloneNode(true)
      const loaded = this.#copy("filter", draft.uid)
      if (loaded) return loaded
    }
    const copy = this.#copy("editor", `${draft.field}:${draft.operator}`)
    const operator = this.#operator(draft.field, draft.operator)
    if (copy && operator && draft.value) fill(copy, operator, draft.value)
    return copy
  }

  // The filter value a value editor's change event stands for.
  #valueOf(operator, detail) {
    const value = detail.value
    switch (operator.type) {
      case "string":
        return { type: "string", value: value ?? "" }
      case "integer":
      case "float":
        return value == null || value === "" || Number.isNaN(Number(value)) ? undefined : { type: operator.type, value: Number(value) }
      case "time":
      case "enum":
      case "date_relative":
        return value ? { type: operator.type, value } : undefined
      case "date_absolute":
        return value ? { type: "date_absolute", unixSeconds: seconds(value) } : undefined
      case "date_range":
        return value?.start && value?.end
          ? { type: "date_range", value: { start: { type: "ABSOLUTE", unixSeconds: seconds(value.start) },
            end: { type: "ABSOLUTE", unixSeconds: seconds(value.end) } } }
          : undefined
      case "enum_list":
      case "string_list":
        return { type: operator.type, value: [...(value ?? [])] }
      case "entity_list":
        return { type: "entity_list", value: (value ?? []).map((id) => ({ id, label: choiceLabel(operator, id) })) }
      default:
        return undefined
    }
  }

  #cells() {
    return this.#panel ? [...this.#panel.querySelectorAll(CELL)] : []
  }

  // Puts focus in the value's editor once the panel shows: its input,
  // else its first button.
  #focusValue() {
    requestAnimationFrame(() => {
      const cell = this.#cells()[2]
      if (!cell || !this.#draft) return

      const target = [...cell.querySelectorAll('input:not([type="hidden"]), button, [tabindex="0"]')]
        .find((element) => !element.disabled && element.getClientRects().length > 0)
      target?.focus({ preventScroll: true })
    })
  }

  #panelOpen() {
    return Boolean(this.#panel && !this.#panel.hidden && this.#panel.hasAttribute("data-open"))
  }

  #popoverController() {
    return this.#popover ? this.application.getControllerForElementAndIdentifier(this.#popover, POPOVER) : null
  }

  // Focus back in the input without listing the fields, as the original
  // does when its editor closes.
  #focusInput() {
    if (document.activeElement === this.inputTarget) return

    this.#quiet = true
    this.inputTarget.focus({ preventScroll: true })
    this.#quiet = false
  }

  // --- the end lane ---

  // The lane's inset and width, which the token rows and the input keep
  // clear of; nothing for an empty lane.
  #reserve() {
    if (!this.hasEndTarget) return

    const width = this.endTarget.offsetWidth
    const reserve = width > 0 ? `${LANE_INSET + width}px` : ""
    if (this.boxTarget.style.getPropertyValue(RESERVE) === reserve) return

    if (reserve) this.boxTarget.style.setProperty(RESERVE, reserve)
    else this.boxTarget.style.removeProperty(RESERVE)
  }

  // --- reading the config and the field ---

  #tokens() {
    return [...this.boxTarget.children].filter((child) => child.matches(TOKEN))
  }

  #indexOf(token) {
    return this.#tokens().indexOf(token)
  }

  #removable() {
    return this.#tokens().filter((token) => {
      const filter = this.#filters[this.#indexOf(token)]
      return filter && !filter.isReadOnly && token.querySelector(TOKEN_REMOVE)
    })
  }

  #field(key) {
    return (this.configValue.fields ?? []).find((field) => field.key === key) ?? null
  }

  #operator(fieldKey, key) {
    return this.#field(fieldKey)?.operators.find((operator) => operator.key === key) ?? null
  }

  #defaultOperator(field) {
    return field.operators.find((operator) => operator.key === field.defaultOperator) ?? field.operators[0]
  }

  #template(kind, key) {
    if (!this.hasTemplatesTarget) return null

    return [...this.templatesTarget.querySelectorAll(`template[data-kind="${kind}"]`)].find((each) => each.dataset.key === key) ?? null
  }

  #copy(kind, key) {
    return this.#template(kind, key)?.content.cloneNode(true) ?? null
  }

  #title(fieldKey, operatorKey) {
    const field = this.#field(fieldKey)
    const operator = this.#operator(fieldKey, operatorKey)
    if (!field) return ""
    if (!operator || operator.label === "") return field.label
    return this.#say("field_operator", { field: field.label, operator: operator.label })
  }

  // A filter's token words: "Field: operator", the value text (null for
  // none) and the whole, which names the token.
  #words(filter) {
    const field = this.#field(filter.field)
    const operator = this.#operator(filter.field, filter.operator)
    const title = this.#title(filter.field, filter.operator)
    const limit = Math.max(this.maxTokenLengthValue - (field?.label.length ?? 0) - (operator?.label.length ?? 0), 10)
    const text = operator ? this.#valueText(operator, filter.value, limit) : null
    return { title, text, whole: text == null ? title : this.#say("label_value", { label: title, value: text }) }
  }

  #valueText(operator, value, limit) {
    switch (value?.type) {
      case "string":
        return cut(value.value, limit)
      case "integer":
      case "float":
        return String(value.value)
      case "enum":
      case "date_relative":
        return cut(choiceLabel(operator, value.value), limit)
      case "string_list":
        return this.#listText(value.value, limit)
      case "enum_list":
        return this.#listText(value.value.map((key) => choiceLabel(operator, key)), limit)
      case "entity_list":
        return this.#listText(value.value.map((entity) => entity.label), limit)
      case "time":
        return value.value
      case "date_absolute":
        return cut(DAY.format(new Date(value.unixSeconds * 1000)), limit)
      case "date_range": {
        const { start, end } = value.value ?? {}
        if (start?.type !== "ABSOLUTE" || end?.type !== "ABSOLUTE") return this.#say("date_range")
        return DAY.formatRange(new Date(start.unixSeconds * 1000), new Date(end.unixSeconds * 1000))
      }
      default:
        return null
    }
  }

  #listText(labels, limit) {
    if (labels.length === 0) return null
    if (labels.length === 1) return cut(labels[0], limit)
    if (labels.reduce((sum, label) => sum + label.length, 0) > limit) return this.#say("items", { count: labels.length })
    return LIST.format(labels)
  }

  // A phrase from the server's words, its %{} slots filled; a count picks
  // the singular phrase for one.
  #say(key, slots = {}) {
    const name = key === "items" && slots.count === 1 ? "item" : key
    const words = this.wordsValue[name] ?? ""
    return Object.entries(slots).reduce((text, [slot, value]) => text.replaceAll(`%{${slot}}`, String(value)), words)
  }
}

// The value matches a typed value offers for an operator.
function valueMatches(operator, raw) {
  const lower = raw.toLowerCase()
  const listed = (operator.choices ?? []).filter((choice) => choice.label.toLowerCase().includes(lower))
  switch (operator.type) {
    case "string":
      return [{ display: raw, value: { type: "string", value: raw }, quoted: true }]
    case "string_list":
      return [{ display: raw, value: { type: "string_list", value: [raw] }, quoted: true }]
    case "enum":
      return listed.map((choice) => ({ display: choice.label, value: { type: "enum", value: choice.value }, quoted: false }))
    case "enum_list":
      return listed.map((choice) => ({ display: choice.label, value: { type: "enum_list", value: [choice.value] }, quoted: false }))
    default:
      return []
  }
}

// Fills an operator's empty editor with a value: the text input's text,
// the selector's chosen row, the tokenizer's tokens.
function fill(copy, operator, value) {
  switch (operator.type) {
    case "string": {
      const input = copy.querySelector('input:not([type="hidden"])')
      if (input) {
        input.setAttribute("value", value.value ?? "")
        input.value = value.value ?? ""
      }
      break
    }
    case "enum":
    case "date_relative":
      choose(copy, value.value)
      break
    case "enum_list":
    case "string_list":
    case "entity_list": {
      const items = (value.value ?? []).map((item) => typeof item === "object"
        ? { id: item.id, label: item.label }
        : { id: item, label: operator.type === "enum_list" ? choiceLabel(operator, item) : item })
      tokens(copy, items)
      break
    }
  }
}

// Marks a selector's row chosen before its controller connects.
function choose(copy, key) {
  let label = null
  for (const row of copy.querySelectorAll('[data-slot="astryx-component-selector-option"]')) {
    const chosen = row.dataset.value === key
    row.setAttribute("aria-selected", String(chosen))
    if (chosen) label = row.dataset.label ?? ""
  }
  if (label == null) return

  setText(copy.querySelector('[data-slot="astryx-component-selector-value-text"]'), label)
  copy.querySelector('[data-slot="astryx-component-selector"]')?.setAttribute("data-has-value", "")
}

// Puts tokens in a tokenizer before its controller connects, copied from
// its own token template.
function tokens(copy, items) {
  const sample = copy.querySelector('template[data-slot="astryx-component-tokenizer-template"]')?.content.firstElementChild
  const input = copy.querySelector('[data-slot="astryx-component-tokenizer-input"]')
  if (!sample || !input) return

  for (const { id, label } of items) {
    const token = sample.cloneNode(true)
    token.dataset.value = id
    token.setAttribute(TOKEN_LABEL_VALUE, label)
    setText(token.querySelector(TOKEN_LABEL), label)
    for (const element of token.querySelectorAll("[aria-label]")) {
      element.setAttribute("aria-label", element.getAttribute("aria-label").replaceAll("%{label}", label))
    }
    input.before(token)
  }
}

function choiceLabel(operator, key) {
  return (operator.choices ?? []).find((choice) => choice.value === key)?.label ?? String(key)
}

// The original's cut: text past its limit (and three more) keeps the
// limit's characters and "...".
function cut(text, limit) {
  const letters = Array.from(String(text ?? ""))
  return letters.length <= limit + 3 ? String(text ?? "") : `${letters.slice(0, limit).join("")}...`
}

// Seconds at UTC midnight of an ISO day.
function seconds(day) {
  const [year, month, date] = String(day).split("-").map(Number)
  return Date.UTC(year, month - 1, date) / 1000
}

// Writes an attribute only when it changes.
function setAttribute(element, name, value) {
  if (element && element.getAttribute(name) !== value) element.setAttribute(name, value)
}

function setHidden(element, hidden) {
  if (element.hidden !== hidden) element.hidden = hidden
}

function setText(element, text) {
  if (element && element.textContent !== text) element.textContent = text
}
