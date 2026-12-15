// Tokenizer: a field holding the chosen items as tokens before a search
// input, with the matches in a list under it.
//
// - Typing filters the server's rows by label and keywords, case-blind,
//   leaving out the chosen items and showing at most maxMenuItems. The
//   list opens under the field (Poetry's popper places it) with its first
//   row highlighted, and says how many rows match, or shows and says the
//   empty text. A query shorter than minQueryLength searches nothing. With
//   entriesOnFocus the list opens on focus before any typing, and stays
//   open after a pick.
// - Focus stays in the input, which names the highlighted row with
//   aria-activedescendant. The arrows move the highlight round the rows,
//   Enter or a click adds the row as a token, empties the query and keeps
//   focus in the input; Escape and Tab close, the query kept.
// - With creatable, a trimmed query that no row, token id or token label
//   equals offers a last row, Create "query", which adds a token for it.
// - Backspace in an empty input removes the last token; a token's X
//   removes it and gives the input focus; Clear all removes every token.
//   At maxEntries the input hides and the list shuts.
// - Each change rewrites the hidden name[] fields (with a change event a
//   form hears), dispatches community--astryx-component-tokenizer:change
//   with { value, change: { type, item, query } } and is said politely
//   through Poetry's shared live region.
// - A token the browser adds is a copy of the server's token template,
//   in the colour of the row it came from (its data-color).
// - A host sets the whole value from outside by writing the value
//   attribute (a JSON array of ids, or { id, label, color } objects for
//   values no row holds) or with a button's command "--value"
//   (commandfor the input, its value the same JSON). The tokens, the
//   hidden fields and the field's state follow; nothing is dispatched or
//   said, as a value a host gives. A token already in the field keeps its
//   place in the new order, its label and its colour. The attribute is
//   written after every change a person makes, so a host can read it and
//   write it back; a value written before connect also shows.
// - The end lane sits at the first row's end, out of flow; its width is
//   written on the box as --astryx-component-tokenizer-reserve, which the
//   token rows and the input keep clear of.
// - With overflow "unfocused-inline" an unfocused field keeps to one
//   line: the tokens that fit, then "+N more"; focus shows them all.
//
// Adapted from Astryx's Tokenizer (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/Tokenizer/
// Tokenizer.tsx and useEndLaneReserve.ts, and Typeahead/BaseTypeahead.tsx
// at v0.7.22. The original's onChange is the change event.
import { Controller } from "@hotwired/stimulus"
import { acquire, announce, release } from "@poetry/controllers/helpers/announce"

const TOKEN = '[data-slot="astryx-component-token"]'
const TOKEN_LABEL = '[data-slot="astryx-component-token-label"]'
const TOKEN_REMOVE = '[data-slot="astryx-component-token-remove"]'
const TOKEN_LABEL_VALUE = "data-community--astryx-component-token-label-value"
const ROW = '[data-slot="astryx-component-tokenizer-option"]'
const ROW_LABEL = '[data-slot="astryx-component-tokenizer-item-label"]'
const START = '[data-slot="astryx-component-tokenizer-start"]'
const KEEPS_FOCUS = '[data-slot="astryx-component-tokenizer-end-content"], [data-slot="astryx-component-tokenizer-status"]'
const RESERVE = "--astryx-component-tokenizer-reserve"
const VALUE = "data-community--astryx-component-tokenizer-value-value"
// The colours a token takes; any other reads as the default.
const COLORS = ["default", "red", "orange", "yellow", "green", "teal", "cyan", "blue", "purple", "pink", "gray"]
// The end lane's inset from the box's inline-end border, in px.
const LANE_INSET = 8
const RTL_LETTER = /[֐-ࣿיִ-﷿ﹰ-﻿]/u
const LETTER = /\p{L}/u

export default class extends Controller {
  static targets = ["box", "input", "more", "end", "clear", "values", "template", "menu", "list", "empty", "create"]
  static values = {
    name: String,
    disabled: Boolean,
    maxEntries: Number,
    maxMenuItems: { type: Number, default: 10 },
    minQueryLength: { type: Number, default: 1 },
    entriesOnFocus: Boolean,
    creatable: Boolean,
    overflow: { type: String, default: "none" },
    placeholder: String,
    words: Object,
    value: String
  }
  static events = ["change"]

  #isOpen = false
  #row = null
  #focused = false
  #pointer = null
  #observer = null
  #booted = false
  #fontsLoaded = () => {
    if (this.element.hasAttribute("data-truncated")) this.#fit()
  }

  /**
   * Takes the live region, shows a value attribute written before connect,
   * writes the attribute from the tokens, measures the end lane and fits a
   * truncated row.
   */
  connect() {
    acquire()
    this.#focused = this.element.contains(document.activeElement)
    if (this.hasValueValue) this.#set(parse(this.valueValue))
    this.#reflect()
    this.#booted = true
    this.#sync()
    this.#reserve()
    this.#observer = new ResizeObserver(() => this.#resized())
    this.#observer.observe(this.boxTarget)
    if (this.hasEndTarget) this.#observer.observe(this.endTarget)
    this.#truncate(!this.#focused)
    // A font that loads after the fit changes the tokens' widths, not the
    // box's, so no resize reports it.
    document.fonts?.addEventListener("loadingdone", this.#fontsLoaded)
    document.fonts?.ready.then(() => {
      if (this.element.isConnected) this.#fontsLoaded()
    })
  }

  disconnect() {
    this.#booted = false
    this.#close()
    this.#observer?.disconnect()
    this.#observer = null
    document.fonts?.removeEventListener("loadingdone", this.#fontsLoaded)
    release()
  }

  // --- the value from outside ---

  /** A host's new value attribute shows at once, with no change event. */
  valueValueChanged() {
    if (this.#booted && this.hasValueValue) this.#set(parse(this.valueValue))
  }

  /**
   * A button's command (commandfor the input): "--value" sets the value to
   * the button's value, a JSON array ("" empties the field), with no change
   * event.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command !== "--value") return

    this.#set(parse(event.source?.value ?? ""))
  }

  // --- focus ---

  /**
   * Focus arriving from outside marks the field focused and shows every
   * token; focus that lands on a token's X or the clear button moves on to
   * the input, so Tab reaches the field in one step. The host's end
   * content and the status button keep it.
   *
   * @param {FocusEvent} event
   */
  entered(event) {
    if (event.relatedTarget instanceof Node && this.element.contains(event.relatedTarget)) return

    this.#focused = true
    this.element.toggleAttribute("data-focused", true)
    this.#truncate(false)
    const target = event.target
    if (!(target instanceof Element) || target === this.inputTarget || target.closest(KEEPS_FOCUS)) return
    if (this.boxTarget.contains(target)) this.inputTarget.focus({ preventScroll: true })
  }

  /**
   * Focus leaving the field shuts the list and, with the inline overflow,
   * folds the tokens to one line.
   *
   * @param {FocusEvent} event
   */
  left(event) {
    if (event.relatedTarget instanceof Node && this.element.contains(event.relatedTarget)) return

    this.#focused = false
    this.element.removeAttribute("data-focused")
    this.#close()
    this.#truncate(true)
  }

  /** Focus on the input opens the list when entries show on focus. */
  focused() {
    if (this.entriesOnFocusValue) this.#refresh()
  }

  // --- the box ---

  /**
   * A mouse press in the box, off the input and the host's controls,
   * leaves focus where it is: on a token's X, the clear button or the
   * space between tokens.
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
   * A click in the box focuses the input; on the focused input it reopens
   * the list the query (or entries on focus) asks for.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    if (this.disabledValue) return

    const target = event.target
    if (target instanceof Element && (target.closest(KEEPS_FOCUS) || (this.hasClearTarget && this.clearTarget.contains(target)))) return
    if (document.activeElement !== this.inputTarget) {
      this.inputTarget.focus({ preventScroll: true })
      return
    }
    if (!this.#isOpen) this.#refresh()
  }

  // --- the input ---

  /** A typed query filters the rows. */
  typed() {
    this.#refresh()
  }

  /**
   * The input's keys: Backspace in an empty input removes the last token,
   * the arrows open the list and move round it, Enter adds the highlighted
   * row, Escape shuts the list and Tab leaves it shut. A disabled field
   * takes no key, and Enter submits nothing from it.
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
        if (this.#row) this.#pick(this.#row)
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
   * The pointer highlights the row it moves over. A pointer that has not
   * moved (the rows redrew or scrolled under it) leaves the keyboard's
   * highlight alone.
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
   * A click adds its row.
   *
   * @param {MouseEvent} event
   */
  pick(event) {
    const row = this.#rowAt(event.target)
    if (row) this.#pick(row)
  }

  // --- removing ---

  /**
   * A token's X: the tokenizer takes the token away itself, so the input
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

  /** Clear all: every token goes, the input takes focus and the field says so. */
  clearAll() {
    if (this.disabledValue) return

    const tokens = this.#removable()
    if (tokens.length === 0) return

    const item = this.#itemOf(tokens[tokens.length - 1])
    this.inputTarget.focus({ preventScroll: true })
    for (const token of tokens) token.remove()
    this.#changed({ type: "remove", item }, this.#say("all_removed"))
    if (this.#isOpen) this.#refresh()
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

  /** A morph puts the server's tokens, fields and shut list back: take them. */
  morphed() {
    queueMicrotask(() => {
      if (!this.element.isConnected) return

      if (this.#isOpen && this.hasMenuTarget && this.menuTarget.hidden) this.#forget()
      this.#sync()
      this.#reflect()
      this.#reserve()
      this.#truncate(!this.#focused)
    })
  }

  // --- the rows ---

  // Shows the rows the query asks for and opens the list on them, or shuts
  // it when there is nothing to show or nothing may be added.
  #refresh() {
    if (!this.hasListTarget || this.disabledValue || this.#atMax()) {
      this.#close()
      return
    }

    const query = this.inputTarget.value
    const length = [...query].length
    if (length === 0 && !this.entriesOnFocusValue) {
      this.#close()
      return
    }

    const searching = length > 0 && length >= this.minQueryLengthValue
    const chosen = this.#chosen()
    const needle = query.toLowerCase()
    let shown = 0
    for (const row of this.#options()) {
      const free = !chosen.ids.has(row.dataset.value ?? "")
      const match = free && (length === 0 || (searching && (row.dataset.label ?? "").toLowerCase().includes(needle)))
      const show = match && shown < this.maxMenuItemsValue
      if (show) shown += 1
      setHidden(row, !show)
    }
    const offer = this.#offerCreate(query, chosen)
    const empty = searching && shown === 0 && offer === null
    if (this.hasEmptyTarget) setHidden(this.emptyTarget, !empty)
    if (shown === 0 && offer === null && !empty) {
      this.#close()
      return
    }

    this.#open()
    this.#highlight(this.#shownRows()[0] ?? null, { reveal: true })
    if (!searching) return
    if (empty) announce(this.emptyTarget.textContent.trim())
    else if (shown > 0) announce(this.#say(shown === 1 ? "result" : "results", { count: shown }))
    else announce(this.#say("create", { value: offer }))
  }

  // The Create row: shown for a trimmed query that no shown row, token id
  // or token label equals. Answers the text it offers, or null.
  #offerCreate(query, chosen) {
    if (!this.hasCreateTarget) return null

    const row = this.createTarget
    const value = query.trim()
    const lower = value.toLowerCase()
    const taken = value === "" || chosen.ids.has(value) || chosen.labels.has(lower) ||
      this.#options().some((option) => !option.hidden && this.#labelOf(option).toLowerCase() === lower)
    const offer = this.creatableValue && !taken ? value : null
    setHidden(row, offer === null)
    if (offer === null) return null

    row.dataset.query = offer
    const words = this.#say("create", { value: offer })
    row.dataset.label = words
    const label = row.querySelector(ROW_LABEL)
    if (label && label.textContent !== words) label.textContent = words
    return offer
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

  // --- the tokens ---

  // A row becomes a token before the input; the query empties and focus
  // stays in the input. With entries on focus the list stays open on the
  // rows left.
  #pick(row) {
    if (this.disabledValue || this.#atMax()) return

    const chosen = this.#chosen()
    let change
    if (row.hasAttribute("data-create")) {
      const value = row.dataset.query ?? ""
      if (value === "" || chosen.ids.has(value) || chosen.labels.has(value.toLowerCase())) return
      change = { type: "create", item: { id: value, label: value }, query: value }
    } else {
      const id = row.dataset.value ?? ""
      if (chosen.ids.has(id)) return
      change = { type: "add", item: { id, label: this.#labelOf(row) } }
    }

    const token = this.#makeToken({ ...change.item, color: row.dataset.color })
    if (!token) return

    this.#insert(token)
    this.inputTarget.value = ""
    if (document.activeElement !== this.inputTarget) this.inputTarget.focus({ preventScroll: true })
    this.#changed(change, this.#say("added", { label: change.item.label }))
    if (this.entriesOnFocusValue) this.#refresh()
    else this.#close()
  }

  // Takes a token away; the input takes focus first, since a removed
  // element that held it drops focus to the body.
  #remove(token) {
    if (!token || this.disabledValue) return

    const item = this.#itemOf(token)
    if (document.activeElement !== this.inputTarget) this.inputTarget.focus({ preventScroll: true })
    token.remove()
    this.#changed({ type: "remove", item }, this.#say("removed", { label: item.label }))
    if (this.#isOpen) this.#refresh()
  }

  // A copy of the server's token with the item's id, label, colour and the
  // remove button's name.
  #makeToken({ id, label, color }) {
    const token = this.hasTemplateTarget ? this.templateTarget.content.firstElementChild?.cloneNode(true) : null
    if (!(token instanceof HTMLElement)) return null

    token.dataset.value = id
    if (color && COLORS.includes(color)) token.dataset.color = color
    if (token.hasAttribute(TOKEN_LABEL_VALUE)) token.setAttribute(TOKEN_LABEL_VALUE, label)
    const text = token.querySelector(TOKEN_LABEL)
    if (text) {
      text.textContent = label
      const direction = directionOf(label)
      if (direction) text.setAttribute("dir", direction)
      else text.removeAttribute("dir")
      text.toggleAttribute("data-directed", direction !== null)
    }
    for (const element of token.querySelectorAll("[aria-label]")) {
      element.setAttribute("aria-label", element.getAttribute("aria-label").replaceAll("%{label}", label))
    }
    return token
  }

  #insert(token) {
    const anchor = this.hasMoreTarget ? this.moreTarget : this.inputTarget
    anchor.before(token)
  }

  // A new set of tokens: the field's state, the posted fields, the event
  // and a polite word.
  #changed(change, words) {
    this.#sync()
    this.#post(change)
    this.#reflect()
    announce(words)
  }

  // A value a host gives: ids, or { id, label, color } objects for values
  // no row holds, in order. A token already there stays (moved into the
  // new order), the rest are copied from the template in their row's
  // colour, and the field follows with no event and no words.
  #set(list) {
    if (!Array.isArray(list)) return

    const wanted = []
    const ids = new Set()
    for (const raw of list) {
      const entry = this.#entryOf(raw)
      if (!entry || ids.has(entry.id)) continue
      ids.add(entry.id)
      wanted.push(entry)
    }

    const tokens = this.#tokens()
    const held = new Map(tokens.map((token) => [token.dataset.value ?? "", token]))
    const next = wanted.map((entry) => held.get(entry.id) ?? this.#makeToken(entry)).filter(Boolean)
    if (next.length === tokens.length && next.every((token, index) => token === tokens[index])) return

    for (const token of tokens) if (!next.includes(token)) token.remove()
    for (const token of next) this.#insert(token)
    this.#sync()
    this.#fields()
    this.#reflect()
    this.#truncate(!this.#focused)
    if (this.#isOpen) this.#refresh()
  }

  // One entry of a host's value: an id finds its row's label and colour;
  // an object's own label and colour win, and one no row holds names
  // itself by its id.
  #entryOf(raw) {
    const own = raw !== null && typeof raw === "object" ? raw : { id: raw }
    if (own.id === undefined || own.id === null) return null

    const id = String(own.id)
    if (id === "") return null

    const row = this.#rowOf(id)
    const label = own.label ?? (row ? this.#labelOf(row) : id)
    return { id, label: String(label), color: own.color ?? row?.dataset.color ?? null }
  }

  // The value attribute from the tokens: a row's id alone when the token
  // reads as its row does, else { id, label } and its colour. Written only
  // when it changes, so a host's write and this one settle at once.
  #reflect() {
    const value = this.#tokens().map((token) => {
      const { id, label } = this.#itemOf(token)
      const color = token.dataset.color ?? "default"
      const row = this.#rowOf(id)
      if (row && this.#labelOf(row) === label && (row.dataset.color ?? "default") === color) return id

      return color === "default" ? { id, label } : { id, label, color }
    })
    const json = JSON.stringify(value)
    if (this.element.getAttribute(VALUE) !== json) this.element.setAttribute(VALUE, json)
  }

  // The root's state and the input's placeholder from the tokens.
  #sync() {
    const count = this.#tokens().length
    const atMax = this.#atMax(count)
    this.element.toggleAttribute("data-has-value", count > 0)
    this.element.toggleAttribute("data-at-max", atMax)
    this.element.toggleAttribute("data-focused", this.#focused)
    const placeholder = count > 0 ? " " : this.placeholderValue
    if (placeholder === "") this.inputTarget.removeAttribute("placeholder")
    else setAttribute(this.inputTarget, "placeholder", placeholder)
    if (atMax) this.#close()
  }

  // The hidden fields, with a change a form can hear; then the event.
  #post(change) {
    this.#fields()?.dispatchEvent(new Event("change", { bubbles: true }))
    this.dispatch("change", { detail: { value: this.#ids(), change } })
  }

  // The hidden fields: a blank name[] then one per token. Answers the
  // first, or null when the field posts nothing.
  #fields() {
    if (!this.hasValuesTarget || this.nameValue === "") return null

    const fields = ["", ...this.#ids()].map((value) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = this.nameValue
      input.value = value
      input.autocomplete = "off"
      return input
    })
    this.valuesTarget.replaceChildren(...fields)
    return fields[0]
  }

  #ids() {
    return this.#tokens().map((token) => token.dataset.value ?? "")
  }

  // --- the end lane and the one-line row ---

  #resized() {
    this.#reserve()
    if (this.element.hasAttribute("data-truncated")) this.#fit()
  }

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

  // Folds an unfocused inline-overflow field to one line, or opens it out.
  #truncate(on) {
    const truncated = on && !this.#focused && this.overflowValue === "unfocused-inline" && this.#tokens().length > 0
    this.element.toggleAttribute("data-truncated", truncated)
    if (truncated) {
      this.#fit()
      return
    }

    for (const token of this.#tokens()) if (token.hidden) token.hidden = false
    if (this.hasMoreTarget && !this.moreTarget.hidden) this.moreTarget.hidden = true
  }

  // Shows the tokens that fit the line, then "+N more" for the rest. Every
  // token shows for one reading, in one task, so nothing paints between.
  #fit() {
    if (!this.hasMoreTarget) return

    const tokens = this.#tokens()
    const more = this.moreTarget
    const box = this.boxTarget
    const style = getComputedStyle(box)
    const gap = px(style.columnGap)
    let room = box.clientWidth - px(style.paddingLeft) - px(style.paddingRight)
    const start = [...box.children].find((child) => child.matches(START))
    if (start) {
      const startStyle = getComputedStyle(start)
      room -= start.offsetWidth + px(startStyle.marginLeft) + px(startStyle.marginRight) + gap
    }

    for (const token of tokens) if (token.hidden) token.hidden = false
    more.hidden = false
    setText(more, this.#say("more", { count: tokens.length }))
    const widths = tokens.map((token) => token.getBoundingClientRect().width)
    const indicator = more.getBoundingClientRect().width

    let used = 0
    let visible = 0
    for (const [index, width] of widths.entries()) {
      const next = used + (index > 0 ? gap : 0) + width
      const rest = index < widths.length - 1 ? gap + indicator : 0
      if (next + rest > room + 0.05) break
      used = next
      visible = index + 1
    }

    tokens.forEach((token, index) => {
      if (token.hidden !== index >= visible) token.hidden = index >= visible
    })
    const hidden = tokens.length - visible
    more.hidden = hidden === 0
    if (hidden > 0) setText(more, this.#say("more", { count: hidden }))
  }

  // --- reading the field ---

  #tokens() {
    return [...this.boxTarget.children].filter((child) => child.matches(TOKEN))
  }

  #removable() {
    return this.#tokens().filter((token) => token.querySelector(`${TOKEN_REMOVE}:not([aria-disabled="true"])`))
  }

  #chosen() {
    const tokens = this.#tokens().map((token) => this.#itemOf(token))
    return { ids: new Set(tokens.map((item) => item.id)), labels: new Set(tokens.map((item) => item.label.toLowerCase())) }
  }

  #itemOf(token) {
    return { id: token.dataset.value ?? "", label: token.querySelector(TOKEN_LABEL)?.textContent ?? "" }
  }

  #atMax(count = this.#tokens().length) {
    return this.maxEntriesValue > 0 && count >= this.maxEntriesValue
  }

  #options() {
    return this.hasListTarget ? [...this.listTarget.querySelectorAll(ROW)].filter((row) => !row.hasAttribute("data-create")) : []
  }

  #shownRows() {
    return this.hasListTarget ? [...this.listTarget.querySelectorAll(ROW)].filter((row) => !row.hidden) : []
  }

  #rowAt(target) {
    const row = target instanceof Element ? target.closest(ROW) : null
    return row && this.listTarget.contains(row) && !row.hidden ? row : null
  }

  #labelOf(row) {
    return row.querySelector(ROW_LABEL)?.textContent ?? ""
  }

  #rowOf(id) {
    return this.#options().find((row) => row.dataset.value === id) ?? null
  }

  // A phrase from the server's words, its %{} slots filled.
  #say(key, slots = {}) {
    const words = this.wordsValue[key] ?? ""
    return Object.entries(slots).reduce((text, [slot, value]) => text.replaceAll(`%{${slot}}`, String(value)), words)
  }
}

// A value a host writes: a JSON array, or "" for none. Anything else
// answers null, and nothing is set.
function parse(text) {
  const raw = String(text ?? "").trim()
  if (raw === "") return []

  try {
    const value = JSON.parse(raw)
    return Array.isArray(value) ? value : null
  } catch {
    return null
  }
}

function px(value) {
  return Number.parseFloat(value) || 0
}

// A label with no right-to-left letter reads left to right, one whose
// letters are all right-to-left reads right to left, a mixed one follows
// the page.
function directionOf(label) {
  if (!RTL_LETTER.test(label)) return "ltr"

  return [...label].some((char) => LETTER.test(char) && !RTL_LETTER.test(char)) ? null : "rtl"
}

// Writes an attribute only when it changes.
function setAttribute(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}

function setHidden(element, hidden) {
  if (element.hidden !== hidden) element.hidden = hidden
}

function setText(element, text) {
  if (element.textContent !== text) element.textContent = text
}
