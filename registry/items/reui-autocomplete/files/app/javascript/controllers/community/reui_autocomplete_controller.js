// The ReUI autocomplete over Poetry's autocomplete. Poetry's controller on
// the same root filters the rows by the typed text, opens and closes the
// list, moves the highlight and writes a picked row into the input; this
// controller adds what the original's autocomplete does on top of it:
//
// - groups: a group none of whose rows match hides;
// - auto-highlight: while filtering, the first match is highlighted, so
//   Enter picks it;
// - the clear button, shown while the input holds text, which empties it
//   and keeps focus there, and the trigger button, which opens and closes
//   the list;
// - the status line: the idle text, the count of matches, or none;
// - url: the rows come from the host for the typed text, after a pause,
//   with the loading view in the status line meanwhile and the host's
//   rows in place of the list's when they land.
//
// Adapted from ReUI's autocomplete (MIT, Copyright (c) 2025 Keenthemes
// Inc), https://github.com/keenthemes/reui.
import { Controller } from "@hotwired/stimulus"

const ITEM = '[data-slot="autocomplete-item"]'
const GROUP = '[data-slot="reui-autocomplete-group"]'
const GROUP_LABEL = '[data-slot="reui-autocomplete-group-label"]'
const LIST = '[data-slot="reui-autocomplete-list"]'
// The pause after the last key before the host is asked, as the original's.
const PAUSE = 300

/** The autocomplete's groups, auto-highlight, buttons, status line and remote rows. */
export default class extends Controller {
  static targets = ["input", "content", "list", "empty", "status", "loading", "trigger", "clear"]

  static values = {
    // Highlight the first match while filtering.
    autoHighlight: Boolean,
    // Where the rows come from for the typed text; empty keeps the server's rows.
    url: String,
    // The query parameter the url receives the typed text in.
    param: { type: String, default: "q" },
    // The status line's text while the input is empty.
    idleText: String,
    // The count of one match, with %{count}.
    foundOneText: String,
    // The count of several matches, with %{count}.
    foundOtherText: String,
    // No match, with %{query}.
    noneText: String,
    // The rows could not load.
    errorText: String
  }

  #timer = null
  #request = null
  #frame = 0

  /** Shows the clear button for the text the input holds and settles the groups and status. */
  connect() {
    this.#sync()
  }

  /** Drops a pending request and a pending status write. */
  disconnect() {
    clearTimeout(this.#timer)
    this.#request?.abort()
    this.#request = null
    cancelAnimationFrame(this.#frame)
  }

  /**
   * The input's input event, after Poetry's controller has filtered the
   * rows for it: the clear button follows the text, then the groups,
   * the status and the highlight follow the matches, or the host is asked.
   *
   * @param {InputEvent} event
   */
  typed(event) {
    if (event.target !== this.inputTarget) return

    this.#syncClear()
    if (this.urlValue) this.#search()
    else this.#settle({ highlight: true })
  }

  /**
   * A button's mousedown keeps focus in the input, so the list does not
   * close under the press.
   *
   * @param {MouseEvent} event
   */
  hold(event) {
    event.preventDefault()
  }

  /** The trigger: opens the list for the input's text, or closes it. */
  toggle() {
    const input = this.inputTarget
    if (input.disabled) return

    input.focus()
    if (this.#isOpen()) this.#dismiss()
    else input.dispatchEvent(new Event("input", { bubbles: true }))
  }

  /** The clear button: empties the input, which keeps focus, and shows every row. */
  clear() {
    const input = this.inputTarget
    if (input.disabled) return

    input.value = ""
    input.focus()
    input.dispatchEvent(new Event("input", { bubbles: true }))
    input.dispatchEvent(new Event("change", { bubbles: true }))
  }

  /** Poetry's controller opened the list. */
  opened() {
    this.#expand(true)
  }

  /** Poetry's controller closed the list. */
  closed() {
    this.#expand(false)
  }

  /**
   * A morph put the server's attributes back: the clear button, the
   * groups and the status follow the input again.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target === this.element) this.#sync()
  }

  // --- internals -----------------------------------------------------------

  /** Brings the clear button, the groups and the status in line with the input. */
  #sync() {
    this.#syncClear()
    if (!this.urlValue) this.#settle({ highlight: false })
  }

  /** The clear button shows while the input holds text. */
  #syncClear() {
    if (!this.hasClearTarget) return

    const empty = this.inputTarget.value === ""
    if (this.clearTarget.hidden !== empty) this.clearTarget.hidden = empty
  }

  /**
   * After a filter: groups with no match hide, the status counts the
   * matches, and with auto-highlight the first match is highlighted.
   *
   * @param {{ highlight: boolean }} options
   */
  #settle({ highlight }) {
    const query = this.inputTarget.value.trim()
    this.#syncGroups()
    const shown = this.#shown()
    this.#report(query, shown.length)
    if (highlight) this.#highlightFirst(query, shown)
  }

  /** A group hides while none of its rows show. */
  #syncGroups() {
    for (const group of this.listTarget.querySelectorAll(GROUP)) {
      const none = !group.querySelector(`${ITEM}:not([hidden])`)
      if (group.hidden !== none) group.hidden = none
    }
  }

  /**
   * With auto-highlight and some text typed, the first row that can be
   * picked takes the highlight.
   *
   * @param {string} query
   * @param {Element[]} shown
   */
  #highlightFirst(query, shown) {
    if (!this.autoHighlightValue || query === "" || !this.#isOpen()) return

    const first = shown.find((item) => !item.hasAttribute("data-disabled"))
    if (!first) return

    for (const item of this.#items()) if (item !== first) item.removeAttribute("data-highlighted")
    first.setAttribute("data-highlighted", "")
    this.inputTarget.setAttribute("aria-activedescendant", first.id)
    first.scrollIntoView({ block: "nearest" })
  }

  /**
   * The status line: the idle text while the input is empty, else the
   * count of matches or none.
   *
   * @param {string} query
   * @param {number} count
   */
  #report(query, count) {
    if (!this.hasStatusTarget) return

    let text = this.idleTextValue
    if (query !== "" && count > 0) {
      text = (count === 1 ? this.foundOneTextValue : this.foundOtherTextValue).replace("%{count}", String(count))
    } else if (query !== "") {
      text = this.noneTextValue.replace("%{query}", query)
    }
    this.#write(text)
  }

  /**
   * Writes the status line on the next frame, so a reader hears the
   * change; the same text is never written twice.
   *
   * @param {string | Node} what
   */
  #write(what) {
    if (!this.hasStatusTarget) return

    cancelAnimationFrame(this.#frame)
    this.#frame = requestAnimationFrame(() => {
      const status = this.statusTarget
      if (typeof what !== "string") status.replaceChildren(what)
      else if (status.textContent !== what || status.children.length > 0) status.textContent = what
    })
  }

  /**
   * With url: the rows the host sent last stay in view, unfiltered,
   * while the host is asked for the new text after a pause; an empty
   * input empties the list and closes it.
   */
  #search() {
    clearTimeout(this.#timer)
    this.#request?.abort()
    this.#request = null

    const query = this.inputTarget.value.trim()
    for (const item of this.#items()) if (item.hidden) item.hidden = false
    this.#syncGroups()
    if (this.hasEmptyTarget) this.emptyTarget.hidden = true

    if (query === "") {
      this.listTarget.replaceChildren()
      this.#markEmpty(true)
      this.#report("", 0)
      if (this.#isOpen()) this.#dismiss()
      return
    }

    this.#markEmpty(this.#items().length === 0)
    if (this.hasLoadingTarget) this.#write(this.loadingTarget.content.cloneNode(true))
    this.#timer = setTimeout(() => this.#fetch(query), PAUSE)
  }

  /**
   * Asks the host for the rows that match, and puts them in the list;
   * an answer for older text, or after a newer key, is dropped.
   *
   * @param {string} query
   */
  async #fetch(query) {
    const request = new AbortController()
    this.#request = request
    let rows = []
    let failed = false
    try {
      const address = new URL(this.urlValue, document.baseURI)
      address.searchParams.set(this.paramValue, query)
      const response = await fetch(address, { headers: { Accept: "text/html" }, signal: request.signal })
      if (!response.ok) throw new Error(`The rows did not load: ${response.status}`)
      rows = this.#rows(await response.text())
    } catch {
      failed = true
    }
    if (request.signal.aborted || this.#request !== request) return

    this.#request = null
    this.listTarget.replaceChildren(...rows)
    this.#number()
    const count = this.#items().length
    this.#markEmpty(count === 0)
    if (this.hasEmptyTarget) this.emptyTarget.hidden = count > 0 || failed
    if (failed) this.#write(this.errorTextValue)
    else this.#report(query, count)
    this.#highlightFirst(query, this.#items())
  }

  /**
   * The rows and groups of the list the host's page renders.
   *
   * @param {string} html
   * @returns {Element[]}
   */
  #rows(html) {
    const page = new DOMParser().parseFromString(html, "text/html")
    const list = page.querySelector(LIST) ?? page.body
    return [...list.children]
      .filter((node) => node.matches(`${ITEM}, ${GROUP}`))
      .map((node) => {
        const row = document.importNode(node, true)
        for (const script of row.querySelectorAll("script")) script.remove()
        return row
      })
  }

  /** The host's rows and group labels take ids from the input's, as the server's do. */
  #number() {
    const stem = this.inputTarget.id
    this.#items().forEach((item, index) => {
      item.id = `${stem}-item-${index}`
      item.removeAttribute("data-highlighted")
    })
    this.listTarget.querySelectorAll(GROUP).forEach((group, index) => {
      const label = group.querySelector(GROUP_LABEL)
      if (!label) return

      label.id = `${stem}-group-${index}`
      group.setAttribute("aria-labelledby", label.id)
    })
  }

  /**
   * The popup's empty mark, which hides the list.
   *
   * @param {boolean} empty
   */
  #markEmpty(empty) {
    if (this.contentTarget.hasAttribute("data-empty") !== empty) this.contentTarget.toggleAttribute("data-empty", empty)
  }

  /**
   * The trigger's expanded state follows the list.
   *
   * @param {boolean} open
   */
  #expand(open) {
    if (this.hasTriggerTarget) this.triggerTarget.setAttribute("aria-expanded", String(open))
  }

  /** Closes the list the way Escape does, through Poetry's controller. */
  #dismiss() {
    this.inputTarget.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true, cancelable: true }))
  }

  /** @returns {boolean} whether the list is open */
  #isOpen() {
    return this.contentTarget.hasAttribute("data-open")
  }

  /** @returns {Element[]} every row */
  #items() {
    return [...this.listTarget.querySelectorAll(ITEM)]
  }

  /** @returns {Element[]} the rows the filter shows */
  #shown() {
    return this.#items().filter((item) => !item.hidden)
  }
}
