// Combobox: Poetry's Combobox with the original's controlled state. A
// person's pick dispatches change with { value }, and opening or closing
// the list dispatches toggle with { open }. A write to the value or open
// value from outside moves the combobox with no event, as a controlled
// prop does.
//
// With a create label, the list keeps a create row, built once from one of
// its entries and the server's template of a plus and words. While the
// query matches no entry the row reads Create new <type>: "<query>" and is
// an option of the list (the only one, so it is highlighted and Enter
// takes it); otherwise it is hidden and no option at all. Choosing it
// dispatches create with { value }, adds the entry to the list and to the
// form's select in the page, picks it (change) and closes the list.
//
// A field anywhere on the page that names the combobox's trigger
// (data-kibo-ui-combobox-for: its id) moves the combobox as a person
// changes it, and shows each value a person picks.
//
// Adapted from Kibo UI's combobox (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { scoreItem } from "@poetry/controllers/helpers/filter_rank"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const FOR = "data-kibo-ui-combobox-for"
const COMBOBOX = "poetry--core--combobox"
const CREATE = "data-kibo-ui-combobox-create"
const ITEM_SLOT = "combobox-item"
// The create row's slot while it is no option: hidden, and out of the list's count.
const IDLE_SLOT = "kibo-ui-combobox-create-row"
const FIELD = "input, select, textarea"
// What an entry cloned for the create row or a created entry leaves behind.
const STATE = ["data-selected", "data-highlighted", "hidden", "data-hidden", "data-text-value", "data-keywords",
  "data-disabled", "aria-disabled"]

export default class extends Controller {
  static targets = ["create"]
  static events = ["change", "toggle", "create"]

  static values = {
    // The chosen entry's value; "" for none.
    value: String,
    // Whether the list is open.
    open: Boolean,
    // The create row's words, with %{query} for the query; none without create.
    createLabel: String
  }

  #booted = false
  #made = 0

  connect() {
    const scope = scopeOf(this)
    scope.listen(document, "input", (event) => this.#follow(event))
    // Before the list's own filter pass, so the pass counts and highlights
    // the create row as an option exactly when it is one.
    scope.listen(document, "input", (event) => this.#typed(event), true)
    this.#buildCreateRow()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  /** A script or a morph changed the value: move the combobox to it. */
  valueValueChanged(value) {
    if (this.#booted) this.#move(value)
  }

  /** A script changed the open value: open or close the list. */
  openValueChanged(open) {
    if (this.#booted) this.#show(open)
  }

  /**
   * poetry:combobox:change: a person's pick, or the echo of a move, which
   * finds the value already equal and says nothing.
   *
   * @param {CustomEvent} event
   */
  changed(event) {
    const value = event.detail?.value ?? ""
    if (value === this.valueValue) return

    this.valueValue = value
    this.#publish(value)
    this.dispatch("change", { detail: { value } })
  }

  /**
   * poetry:combobox:select: the create row is taken here, not committed.
   *
   * @param {CustomEvent} event
   */
  selected(event) {
    if (!event.detail?.item?.hasAttribute?.(CREATE)) return

    event.preventDefault()
    this.#create()
  }

  /** poetry:combobox:open */
  opened() {
    this.#offer(this.#input()?.value ?? "")
    if (this.openValue) return

    this.openValue = true
    this.dispatch("toggle", { detail: { open: true } })
  }

  /** poetry:combobox:closed: the query was cleared, so the create row goes. */
  closed() {
    this.#offer("")
    if (!this.openValue) return

    this.openValue = false
    this.dispatch("toggle", { detail: { open: false } })
  }

  /**
   * A morph put the server's list back: build the create row again.
   *
   * @param {Event} event - turbo:morph-element
   */
  morphed(event) {
    if (event.target === this.element) this.#buildCreateRow()
  }

  /**
   * The search box was typed in: offer the create row or take it away.
   *
   * @param {InputEvent} event
   */
  #typed(event) {
    const input = this.#input()
    if (input && event.target === input) this.#offer(input.value)
  }

  /**
   * The create row is an option, with the query in its words, while the
   * query matches no entry.
   *
   * @param {string} raw - the search box's text
   */
  #offer(raw) {
    const row = this.#createRow()
    if (!row) return

    const query = raw.trim()
    const offered = query !== "" && !this.#entries().some((item) => scoreItem(item, query) > 0)
    if (offered) {
      const words = row.querySelector("[data-kibo-ui-combobox-create-text]")
      const text = this.createLabelValue.replace("%{query}", query)
      if (words && words.textContent !== text) words.textContent = text
    }
    const slot = offered ? ITEM_SLOT : IDLE_SLOT
    if (row.dataset.slot !== slot) row.dataset.slot = slot
    if (offered) return

    if (!row.hidden) row.hidden = true
    if (row.hasAttribute("data-highlighted")) row.removeAttribute("data-highlighted")
  }

  /** The create row: an entry's copy holding the template's plus and words. */
  #buildCreateRow() {
    if (!this.hasCreateTarget || !this.createLabelValue || this.#createRow()) return

    const list = this.#list()
    const source = this.#entries()[0]
    if (!list || !source) return

    const row = source.cloneNode(true)
    for (const name of [...STATE, "data-value", "data-kibo-ui-combobox-item"]) row.removeAttribute(name)
    row.id = `${this.#triggerId()}-create`
    row.setAttribute("aria-selected", "false")
    row.setAttribute(CREATE, "")
    row.setAttribute("data-always-render", "")
    row.setAttribute("data-filter-value", "")
    row.dataset.slot = IDLE_SLOT
    row.hidden = true
    row.querySelector('[data-slot="combobox-item-indicator"]')?.remove()
    row.querySelector('[data-slot="combobox-item-text"]')?.replaceChildren(this.createTarget.content.cloneNode(true))
    list.append(row)
  }

  /** The create row was chosen: say so, add the entry, pick it, close. */
  #create() {
    const value = (this.#input()?.value ?? "").trim()
    const combobox = this.#combobox()
    if (!value || !combobox) return

    this.dispatch("create", { detail: { value } })
    this.#add(value)
    combobox.setValue(value)
    combobox.close()
  }

  /**
   * A new entry in the list, copied from the first, and its option in the
   * form's select; none when an entry has the value already.
   *
   * @param {string} value - also its label
   */
  #add(value) {
    const list = this.#list()
    const entries = this.#entries()
    if (!list || !entries.length || entries.some((item) => item.dataset.value === value)) return

    const entry = entries[0].cloneNode(true)
    for (const name of STATE) entry.removeAttribute(name)
    this.#made += 1
    entry.id = `${this.#triggerId()}-made-${this.#made}`
    entry.dataset.value = value
    entry.dataset.keywords = value
    entry.setAttribute("aria-selected", "false")
    const text = entry.querySelector('[data-slot="combobox-item-text"]')
    if (text) text.textContent = value
    list.insertBefore(entry, this.#createRow())
    this.#native()?.add(new Option(value, value))
  }

  /**
   * The combobox takes a value; one it has no entry for is refused, and
   * the value follows what it holds.
   *
   * @param {string} value
   */
  #move(value) {
    const combobox = this.#combobox()
    if (!combobox) return

    const held = combobox.setValue(value).value
    if (held !== this.valueValue) this.valueValue = held
  }

  /**
   * @param {boolean} open
   */
  #show(open) {
    const combobox = this.#combobox()
    if (!combobox || combobox.openValue === open) return

    if (open) combobox.open()
    else combobox.close()
  }

  /**
   * A field naming this combobox was changed: take its value. The value is
   * set first, so the combobox's change echoes back equal and says nothing.
   *
   * @param {Event} event
   */
  #follow(event) {
    const id = this.#triggerId()
    const control = id && event.target.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id || !("value" in event.target)) return

    const value = String(event.target.value)
    if (value === this.valueValue) return

    this.valueValue = value
    this.#move(value)
  }

  /**
   * Shows a picked value in every field that names this combobox.
   *
   * @param {string} value
   */
  #publish(value) {
    const id = this.#triggerId()
    if (!id) return

    for (const control of document.querySelectorAll(`[${FOR}="${CSS.escape(id)}"]`)) {
      const field = control.matches(FIELD) ? control : control.querySelector(FIELD)
      if (field) {
        if (field.value !== value) field.value = value
      } else if (control.textContent !== value) {
        control.textContent = value
      }
    }
  }

  // --- Poetry's Combobox, by the ids its trigger gives its parts (the list
  // moves to the end of the page while open) ---

  #combobox() {
    const root = this.element.querySelector(`[data-controller~="${COMBOBOX}"]`)
    return root && this.application.getControllerForElementAndIdentifier(root, COMBOBOX)
  }

  #triggerId() {
    return this.element.querySelector('[data-slot="combobox-trigger"]')?.id ?? ""
  }

  #part(suffix) {
    const id = this.#triggerId()
    return id ? document.getElementById(`${id}-${suffix}`) : null
  }

  #list() {
    return this.#part("list")
  }

  #input() {
    return this.#part("input")
  }

  #native() {
    return this.#part("native")
  }

  #entries() {
    return Array.from(this.#list()?.querySelectorAll(`[data-slot="${ITEM_SLOT}"]:not([${CREATE}])`) ?? [])
  }

  #createRow() {
    return this.#list()?.querySelector(`[${CREATE}]`) ?? null
  }
}
