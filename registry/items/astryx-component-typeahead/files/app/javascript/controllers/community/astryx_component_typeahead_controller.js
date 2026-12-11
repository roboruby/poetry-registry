// Typeahead: the chosen item over Poetry's autocomplete. The autocomplete
// controller on the same element filters the rows as the person types,
// opens and shuts the menu, moves the highlight and commits a row; this
// controller keeps what the original's Typeahead keeps on top of its
// search engine:
//
// - the chosen item: a commit writes its id into the hidden field, shows
//   its label as the token, marks its row chosen, empties the input and
//   dispatches community--astryx-component-typeahead:change; the token
//   then takes focus, a frame later;
// - the clear button and Backspace or Delete on the token, which empty
//   the value (and say so politely);
// - edit mode: a press on the token puts its label back in the input,
//   selected, with its matches open; leaving the field, or Escape once
//   the menu is shut, puts the token back;
// - the menu: it shows in the top layer while open, holds at most
//   maxMenuItems rows, hides a group none of whose rows match, highlights
//   its first row, and stays shut for a query shorter than
//   minQueryLength (or an empty one unless entriesOnFocus);
// - a disabled field with a reason: the box is the tooltip's trigger, and
//   focus inside it opens the tooltip as focus on the box would.
//
// Adapted from Astryx's Typeahead and BaseTypeahead (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/Typeahead/Typeahead.tsx and BaseTypeahead.tsx at
// v0.7.22. The original's onChange is the change event.
import { Controller } from "@hotwired/stimulus"

const OPTION = '[data-slot="autocomplete-item"]'
const GROUP = '[data-slot="astryx-component-typeahead-group"]'
const TOKEN = '[data-slot="astryx-component-typeahead-lane"] > [data-slot="astryx-component-token"]'
const TOKEN_LABEL = '[data-slot="astryx-component-token-label"]'
const TOKEN_CONTROL = '[data-slot="astryx-component-token-control"]'
const ITEM_LABEL = '[data-slot="astryx-component-typeahead-item-label"]'
const OWN_CONTROLS = '[data-slot="astryx-component-typeahead-clear"], [data-slot="astryx-component-typeahead-status"]'

export default class extends Controller {
  static targets = ["box", "input", "menu", "list", "empty", "value", "valueName", "clear", "live"]
  static values = {
    maxMenuItems: { type: Number, default: 10 },
    minQueryLength: { type: Number, default: 1 },
    entriesOnFocus: Boolean,
    clearable: { type: Boolean, default: true },
    disabled: Boolean,
    clearedText: { type: String, default: "Cleared %{label}" }
  }
  static events = ["change"]

  #committing = false

  /** Holds the menu shut for a query it should not answer. */
  connect() {
    if (this.disabledValue) return

    this.element.addEventListener("input", this.#gate, true)
    this.element.addEventListener("focus", this.#gate, true)
    this.element.addEventListener("keydown", this.#gateKey, true)
  }

  disconnect() {
    this.element.removeEventListener("input", this.#gate, true)
    this.element.removeEventListener("focus", this.#gate, true)
    this.element.removeEventListener("keydown", this.#gateKey, true)
    this.#hideMenu()
  }

  // --- the autocomplete's events ---

  /** The menu opened: into the top layer, limited, its first row highlighted. */
  opened() {
    this.#showMenu()
    this.#settle()
  }

  /** The menu shut: out of the top layer. */
  closed() {
    this.#hideMenu()
  }

  /** A query was typed and filtered: limit the rows and highlight the first. */
  typed(event) {
    if (event.target !== this.inputTarget || this.#committing || !this.#isOpen()) return

    this.#settle()
  }

  /**
   * A row was committed (its id is the commit's value): it becomes the
   * chosen item, and the token takes focus on the next frame.
   *
   * @param {CustomEvent} event
   */
  committed(event) {
    const value = String(event.detail?.value ?? "")
    const option = this.#options().find((row) => row.dataset.value === value)
    if (!option) return

    this.#committing = true
    this.#choose(option)
    requestAnimationFrame(() => {
      this.#committing = false
      this.#tokenControl()?.focus()
    })
  }

  // --- the field ---

  /**
   * A press in the box: on the token it edits the chosen item, elsewhere
   * it focuses the input, and on an input that has focus it opens the
   * menu again for the query it holds.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    if (this.disabledValue) return
    if (event.target instanceof Element && event.target.closest(OWN_CONTROLS)) return
    if (this.#hasValue() && !this.#isEditing()) {
      this.#edit()
      return
    }

    const input = this.inputTarget
    if (document.activeElement !== input) {
      input.focus()
      return
    }
    if (!this.#isOpen() && this.#searchable(input.value)) input.dispatchEvent(new Event("input", { bubbles: true }))
  }

  /**
   * Keys after the autocomplete's own: Enter in an open menu never
   * submits, Home and End reach the first and last rows, and Escape with
   * the menu shut puts the token back while editing.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.target !== this.inputTarget || event.isComposing || event.keyCode === 229) return

    if (this.#isOpen()) {
      if (event.key === "Enter") event.preventDefault()
      if (event.key === "Home" || event.key === "End") {
        event.preventDefault()
        const rows = this.#visibleRows()
        this.#highlight(event.key === "Home" ? rows[0] : rows[rows.length - 1], { reveal: true })
      }
      return
    }

    if (event.key === "Escape" && this.#isEditing()) {
      event.preventDefault()
      this.#restore({ focusToken: true })
    }
  }

  /**
   * Backspace or Delete on the token: clears it and says so, or, without
   * the clear button, edits it.
   *
   * @param {KeyboardEvent} event
   */
  tokenKeydown(event) {
    if (event.key !== "Backspace" && event.key !== "Delete") return
    if (this.disabledValue || !this.#hasValue()) return

    event.preventDefault()
    if (!this.clearableValue) {
      this.#edit()
      return
    }

    const label = this.#chosenLabel()
    this.clear()
    this.#announce(this.clearedTextValue.replace("%{label}", label))
  }

  /** Focus that leaves the field while editing puts the token back. */
  left(event) {
    const next = event.relatedTarget
    if (next instanceof Node && this.element.contains(next)) return
    if (this.#isEditing()) this.#restore({ focusToken: false })
  }

  /** The clear button's pointerdown: focus stays where it is. */
  hold(event) {
    if (event.pointerType !== "touch") event.preventDefault()
  }

  /** Empties the value and the input, and focuses the input. */
  clear() {
    const input = this.inputTarget
    this.#unchoose()
    if (input.value !== "") {
      input.value = ""
      input.dispatchEvent(new Event("input", { bubbles: true }))
    }
    input.focus()
  }

  /** Focus inside a disabled box opens its tooltip, as focus on the box would. */
  reveal(event) {
    if (event.target !== this.boxTarget) this.boxTarget.dispatchEvent(new FocusEvent("focus"))
  }

  /** Focus that leaves a disabled box shuts its tooltip. */
  conceal(event) {
    if (event.relatedTarget instanceof Node && this.boxTarget.contains(event.relatedTarget)) return

    this.boxTarget.dispatchEvent(new FocusEvent("blur"))
  }

  // --- the gate, before the autocomplete hears the input ---

  // A query too short to search (or an empty one, unless the menu opens on
  // focus) neither filters nor opens the menu, and shuts it when open. A
  // focus that arrives with such a query opens nothing either.
  #gate = (event) => {
    if (event.target !== this.inputTarget) return
    if (event.type === "focus" && this.#committing) {
      event.stopPropagation()
      return
    }
    if (this.#searchable(this.inputTarget.value)) return

    event.stopPropagation()
    if (event.type === "input" && this.#isOpen()) this.#shut()
  }

  // With the menu shut, ArrowUp opens nothing, and ArrowDown opens it only
  // for a query it would answer.
  #gateKey = (event) => {
    if (event.target !== this.inputTarget || event.isComposing || event.keyCode === 229) return
    if (this.#isOpen()) return

    if (event.key === "ArrowUp" || (event.key === "ArrowDown" && !this.#searchable(this.inputTarget.value))) {
      event.stopPropagation()
    }
  }

  #searchable(query) {
    const length = Array.from(query).length
    if (length === 0) return this.entriesOnFocusValue

    return length >= this.minQueryLengthValue
  }

  // --- the menu ---

  #isOpen() {
    return this.hasMenuTarget && this.menuTarget.hasAttribute("data-open")
  }

  // The autocomplete shuts its menu on Escape.
  #shut() {
    this.inputTarget.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true, cancelable: true }))
  }

  #showMenu() {
    const menu = this.menuTarget
    if (typeof menu.showPopover === "function" && !menu.matches(":popover-open")) menu.showPopover()
  }

  #hideMenu() {
    if (!this.hasMenuTarget) return

    const menu = this.menuTarget
    if (typeof menu.hidePopover === "function" && menu.matches(":popover-open")) menu.hidePopover()
  }

  // The rows the filter left, at most maxMenuItems of them; a group none
  // of whose rows show hides; the first row takes the highlight.
  #settle() {
    let shown = 0
    for (const row of this.#options()) {
      if (row.hidden) continue
      if (shown >= this.maxMenuItemsValue) row.hidden = true
      else shown += 1
    }
    for (const group of this.element.querySelectorAll(GROUP)) {
      group.hidden = !group.querySelector(`${OPTION}:not([hidden])`)
    }
    this.#highlight(this.#visibleRows()[0])
  }

  #highlight(row, { reveal = false } = {}) {
    for (const option of this.#options()) option.removeAttribute("data-highlighted")
    if (!row) {
      this.inputTarget.removeAttribute("aria-activedescendant")
      return
    }

    row.setAttribute("data-highlighted", "")
    this.inputTarget.setAttribute("aria-activedescendant", row.id)
    if (reveal) this.#reveal(row)
  }

  // Scrolls the list, and nothing round it, to show a row.
  #reveal(row) {
    const list = this.listTarget
    const top = row.offsetTop - list.offsetTop
    if (top < list.scrollTop) list.scrollTop = top
    else if (top + row.offsetHeight > list.scrollTop + list.clientHeight) {
      list.scrollTop = top + row.offsetHeight - list.clientHeight
    }
  }

  #options() {
    return this.hasListTarget ? [...this.listTarget.querySelectorAll(OPTION)] : []
  }

  #visibleRows() {
    return this.#options().filter((row) => !row.hidden && !row.hasAttribute("data-disabled") && !row.closest("[hidden]"))
  }

  // --- the chosen item ---

  #choose(option) {
    const value = option.dataset.value ?? ""
    const label = option.querySelector(ITEM_LABEL)?.textContent.trim() ?? ""

    for (const row of this.#options()) {
      const on = row === option
      row.setAttribute("aria-selected", String(on))
      row.toggleAttribute("data-selected", on)
    }
    this.#writeLabel(label)
    this.element.setAttribute("data-has-value", "")
    this.element.removeAttribute("data-editing")
    this.inputTarget.value = ""
    this.inputTarget.setAttribute("tabindex", "-1")
    this.#unfilter()
    this.#post(value, label)
  }

  #unchoose() {
    for (const row of this.#options()) {
      row.setAttribute("aria-selected", "false")
      row.removeAttribute("data-selected")
    }
    this.element.removeAttribute("data-has-value")
    this.element.removeAttribute("data-editing")
    this.inputTarget.removeAttribute("tabindex")
    this.#unfilter()
    this.#post(null, null)
  }

  // Every row back, for the empty query the input now holds.
  #unfilter() {
    for (const row of this.#options()) row.hidden = false
    for (const group of this.element.querySelectorAll(GROUP)) group.hidden = false
    if (this.hasEmptyTarget) this.emptyTarget.hidden = true
    this.menuTarget.removeAttribute("data-empty")
  }

  // The hidden field first, with a change a form can hear, then the event.
  #post(value, label) {
    if (this.hasValueTarget) {
      this.valueTarget.value = value ?? ""
      this.valueTarget.dispatchEvent(new Event("change", { bubbles: true }))
    }
    this.dispatch("change", { detail: { value, label } })
  }

  #writeLabel(label) {
    const text = this.#token()?.querySelector(TOKEN_LABEL)
    if (text) text.textContent = label
    if (this.hasValueNameTarget) this.valueNameTarget.textContent = label
  }

  #chosenLabel() {
    return this.hasValueNameTarget ? this.valueNameTarget.textContent.trim() : ""
  }

  #hasValue() {
    return this.element.hasAttribute("data-has-value")
  }

  #isEditing() {
    return this.element.hasAttribute("data-editing")
  }

  #token() {
    return this.element.querySelector(TOKEN)
  }

  #tokenControl() {
    return this.#token()?.querySelector(TOKEN_CONTROL)
  }

  // --- edit mode ---

  // The token gives way to the input, which takes the chosen label,
  // selected, and opens the menu on its matches.
  #edit() {
    const input = this.inputTarget
    this.element.setAttribute("data-editing", "")
    input.removeAttribute("tabindex")
    input.value = this.#chosenLabel()
    input.focus()
    input.setSelectionRange(0, input.value.length)
    input.dispatchEvent(new Event("input", { bubbles: true }))
  }

  #restore({ focusToken }) {
    this.element.removeAttribute("data-editing")
    this.inputTarget.value = ""
    this.inputTarget.setAttribute("tabindex", "-1")
    if (focusToken) requestAnimationFrame(() => this.#tokenControl()?.focus())
  }

  // Polite text, cleared at once and written on the next frame, so a
  // repeat is heard again.
  #announce(text) {
    if (!this.hasLiveTarget) return

    this.liveTarget.textContent = ""
    requestAnimationFrame(() => {
      this.liveTarget.textContent = text
    })
  }
}
