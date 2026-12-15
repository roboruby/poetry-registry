// The inbox's browser work, nothing the server owns. A tab filters the
// rows (the table hides them, so its select-all reads the tab's rows); a
// row (a click, Enter or Space on the row itself, never on a control
// inside it) opens its conversation in the reading pane and paints its
// cells; Close shuts the pane. Below 900px of block there is no room for
// both, so nothing opens by itself and an opened conversation takes the
// whole block, with a way back. The bulk band takes the tabs' place while
// rows on screen are selected and the rows are not stacked. Reply writes
// its recipients as the To field's value. The demo actions toast the
// original's words; every Delete asks first in the block's one
// confirmation.
//
// Adapted from Astryx's template-table-inbox (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-table-inbox"
const DIALOG = "poetry--core--dialog"
const TOAST = "poetry--core--toast"
const SHEET = "poetry--core--drawer"
// The tokenizer's value, as a page's script writes it.
const FIELD_VALUE = "data-community--astryx-component-tokenizer-value-value"
// Below this the block holds the list or a conversation, never both.
const SINGLE_SURFACE_BELOW = 900
// Below this much table the rows stack and the boxes go.
const STACK_ROWS_BELOW = 560
// What counts as a control inside a row: it acts, the row does not open.
const CONTROLS = 'button, input, a, label, dialog, [role="checkbox"], [role="button"], [role="menuitem"]'

export default class extends Controller {
  static values = { id: String, words: Object, subjects: Object }

  // undefined until a row is chosen, null once the pane is shut.
  #chosen = undefined
  #category = "inbox"
  #single = false
  #stacked = false
  #selected = []
  #pending = null
  #observer = null
  #draft = null
  // The copy fields asked for: "cc", "bcc".
  #copies = new Set()
  #morphing = false

  connect() {
    const list = this.element.querySelector(`[${DATA}-list]`)
    this.#measure()
    if (typeof ResizeObserver !== "undefined") {
      this.#observer = new ResizeObserver(() => this.#measure())
      this.#observer.observe(this.element)
      if (list) this.#observer.observe(list)
    }
    this.#render()
  }

  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
  }

  // -- the queue -------------------------------------------------------------

  /**
   * A tab: the rows of its category show, and the pane follows.
   *
   * @param {CustomEvent} event - community--astryx-component-tab-list:change
   */
  filter(event) {
    const value = event.detail?.value
    if (!value || value === this.#category) return
    this.#category = value
    this.#render()
  }

  /** The empty state's way out: the Inbox tab, the whole queue. */
  home() {
    this.element.querySelector(`[${DATA}-tabs] [data-value="inbox"]`)?.click()
  }

  /**
   * A morph put the server's attributes back: the rows, the pane, the band
   * and the copy fields are written again once it has finished.
   */
  morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.element.isConnected) return
      this.#render()
      this.#showCopies()
    })
  }

  /**
   * A click on a row: its conversation opens, unless the click was on a
   * control inside the row.
   *
   * @param {MouseEvent} event
   */
  open(event) {
    const row = event.currentTarget
    if (!this.#rowItself(event, row)) return
    this.#choose(row.getAttribute(`${DATA}-row`))
  }

  /**
   * Enter or Space on a focused row opens it; on a control inside, the
   * key is the control's.
   *
   * @param {KeyboardEvent} event
   */
  press(event) {
    if (event.key !== "Enter" && event.key !== " ") return
    const row = event.currentTarget
    if (!this.#rowItself(event, row)) return
    event.preventDefault()
    this.#choose(row.getAttribute(`${DATA}-row`))
  }

  /**
   * Close, or the way back to the list: the pane shuts until a row opens
   * it, and focus that was in the pane goes to the conversation's row.
   */
  close() {
    const id = this.#openId()
    const pane = id ? this.element.querySelector(`[${DATA}-pane-for="${CSS.escape(id)}"]`) : null
    const inside = !!pane?.contains(document.activeElement)
    this.#chosen = null
    this.#render()
    if (inside) this.#row(id)?.focus()
  }

  // -- actions ---------------------------------------------------------------

  /**
   * A click in the block. The tooltip buttons carry what they do as data
   * (their wiring is the tooltip's): Close shuts the pane, a row's or the
   * pane's Delete asks first and its other actions toast. The
   * confirmation's Delete toasts what it would have deleted.
   *
   * @param {MouseEvent} event
   */
  clicked(event) {
    if (event.target.closest?.(`[${DATA}-confirm]`)) {
      const pending = this.#pending
      this.#pending = null
      if (pending) this.#toast(...pending)
      return
    }
    const tool = event.target.closest?.(`button[${DATA}-compose]`)
    if (tool && this.element.contains(tool)) {
      const kind = tool.getAttribute(`${DATA}-compose`)
      if (kind === "close") this.#sheet()?.close()
      else if (kind === "discard") this.#discard()
      else this.#toast("tool", { tool: tool.getAttribute(`${DATA}-label`) ?? "" }, `compose-${kind}`)
      return
    }
    const button = event.target.closest?.(`button[${DATA}-act]`)
    if (!button || !this.element.contains(button)) return
    const action = button.getAttribute(`${DATA}-act`)
    const id = button.getAttribute(`${DATA}-conversation`)
    if (action === "close") {
      this.close()
    } else if (id) {
      const subject = this.subjectsValue[id] ?? ""
      if (action === "delete") {
        this.#ask({ title: this.#fill(this.wordsValue.deleteOne, { subject }), toast: ["deleted", { subject }, `delete-${id}`] }, button)
      } else {
        this.#toast("act", { action: button.getAttribute(`${DATA}-label`) ?? "", subject }, `${action}-${id}`)
      }
    }
  }

  /**
   * A bulk action on the selected rows on screen: Delete asks first.
   *
   * @param {MouseEvent} event
   */
  bulk(event) {
    const button = event.currentTarget
    const action = button.getAttribute(`${DATA}-bulk`)
    if (action === "delete") {
      this.#ask({ title: this.wordsValue.deleteMany, toast: ["bulkDeleted", {}, "bulk-delete"] }, button)
    } else {
      this.#toast("bulkAct", { action: button.textContent.trim() }, `bulk-${action}`)
    }
  }

  // -- the composer ----------------------------------------------------------

  /** Compose: the composer opens as it was left. */
  compose() {
    this.#openSheet()
  }

  /**
   * Reply and Reply all: the composer opens addressed from the thread, its
   * subject "Re: ...". A reply to another conversation than the draft's
   * starts clean (no Cc, no Bcc, no body), so nothing of one customer's
   * draft reaches another; to the same one it keeps what was written.
   *
   * @param {MouseEvent} event
   */
  reply(event) {
    const button = event.currentTarget
    const id = button.getAttribute(`${DATA}-reply`)
    if (!id) return
    if (this.#draft !== id) {
      this.#clearCopies()
      const body = document.getElementById(`${this.idValue}-message`)
      if (body) body.value = ""
    }
    this.#draft = id
    this.#address("to", button.getAttribute(`${DATA}-recipients`) ?? "[]")
    const subject = this.subjectsValue[id] ?? ""
    const field = document.getElementById(`${this.idValue}-subject`)
    if (field) field.value = subject.startsWith("Re:") ? subject : `Re: ${subject}`
    this.#openSheet()
  }

  /**
   * Cc or Bcc: its field joins the composer and takes focus, and the
   * button that asked for it goes.
   *
   * @param {MouseEvent} event
   */
  copy(event) {
    const kind = event.currentTarget.getAttribute(`${DATA}-copy`)
    this.#copies.add(kind)
    this.#showCopies()
    requestAnimationFrame(() => document.getElementById(`${this.idValue}-${kind}`)?.focus())
  }

  /** Send's demo toast. */
  send() {
    this.#toast("send", {}, "compose-send")
  }

  #openSheet() {
    this.#sheet()?.open()
    requestAnimationFrame(() => document.getElementById(`${this.idValue}-to`)?.focus())
  }

  // Discard: everything the draft held goes, and the composer closes.
  #discard() {
    this.#address("to", "[]")
    this.#clearCopies()
    for (const name of ["subject", "message"]) {
      const field = document.getElementById(`${this.idValue}-${name}`)
      if (field) field.value = ""
    }
    this.#draft = null
    this.#sheet()?.close()
  }

  // A recipients field's value, written as the tokenizer takes one from a
  // script (no change event), its typed query cleared first.
  #address(kind, json) {
    const input = document.getElementById(`${this.idValue}-${kind}`)
    const field = input?.closest('[data-slot="astryx-component-tokenizer"]')
    if (!field) return
    if (input.value !== "") input.value = ""
    if (field.getAttribute(FIELD_VALUE) !== json) field.setAttribute(FIELD_VALUE, json)
  }

  // Cc and Bcc empty and leave the composer.
  #clearCopies() {
    for (const kind of ["cc", "bcc"]) this.#address(kind, "[]")
    this.#copies.clear()
    this.#showCopies()
  }

  // A copy field shows once asked for, and its button goes.
  #showCopies() {
    for (const slot of this.element.querySelectorAll(`[${DATA}-copy-slot]`)) {
      const hide = !this.#copies.has(slot.getAttribute(`${DATA}-copy-slot`))
      if (slot.hidden !== hide) slot.hidden = hide
    }
    for (const button of this.element.querySelectorAll(`button[${DATA}-copy]`)) {
      const used = this.#copies.has(button.getAttribute(`${DATA}-copy`))
      if (button.hidden !== used) button.hidden = used
    }
  }

  #sheet() {
    const root = this.element.querySelector(`[${DATA}-composer]`)
    return root && this.application.getControllerForElementAndIdentifier(root, SHEET)
  }

  /** Refresh's demo toast. */
  refresh() {
    this.#toast("refresh", {}, "refresh")
  }

  /**
   * The table's selection changed: the band counts the selected rows on
   * screen.
   *
   * @param {CustomEvent} event - community--astryx-component-table:selection-change
   */
  selected(event) {
    this.#selected = (event.detail?.selected ?? []).map(String)
    this.#render()
  }

  // -- state -----------------------------------------------------------------

  #choose(id) {
    if (!id) return
    this.#chosen = id
    this.#render()
  }

  #measure() {
    const width = this.element.clientWidth
    const list = this.element.querySelector(`[${DATA}-list]`)
    const single = width > 0 && width < SINGLE_SURFACE_BELOW
    const stacked = !!list && list.clientWidth > 0 && list.clientWidth < STACK_ROWS_BELOW
    if (single === this.#single && stacked === this.#stacked) return
    this.#single = single
    this.#stacked = stacked
    this.#render()
  }

  #visible() {
    return this.#rows().filter((row) => this.#category === "inbox" || row.getAttribute(`${DATA}-category`) === this.#category)
  }

  // The conversation on screen: the one chosen while it is in the queue on
  // screen, else the top of the queue beside the list (none on a single
  // surface); none once the pane is shut.
  #openId() {
    if (this.#chosen === null) return null
    const ids = this.#visible().map((row) => row.getAttribute(`${DATA}-row`))
    if (this.#chosen !== undefined && ids.includes(this.#chosen)) return this.#chosen
    return this.#single ? null : (ids[0] ?? null)
  }

  #render() {
    const visible = this.#visible()
    const table = this.element.querySelector(`#${CSS.escape(this.idValue)}-table`)
    this.#filter(table, visible)
    const empty = this.element.querySelector(`[${DATA}-empty]`)
    if (table && table.hidden !== (visible.length === 0)) table.hidden = visible.length === 0
    if (empty && empty.hidden !== (visible.length > 0)) empty.hidden = visible.length > 0

    const openId = this.#openId()
    const chosen = openId != null && openId === this.#chosen
    const full = this.#single && openId != null
    this.#write(this.element, `${DATA}-pane`, openId == null ? "closed" : chosen ? "chosen" : "default")
    this.#write(this.element, `${DATA}-category`, this.#category)
    this.#write(this.element, `${DATA}-surface`, this.#single ? "single" : "split")
    for (const row of this.#rows()) this.#write(row, "aria-current", row.getAttribute(`${DATA}-row`) === openId ? "true" : null)
    for (const pane of this.element.querySelectorAll(`[${DATA}-pane-for]`)) {
      const hide = pane.getAttribute(`${DATA}-pane-for`) !== openId
      if (pane.hidden !== hide) pane.hidden = hide
    }
    // The pane's header: a way back and the subject under it when the
    // conversation has the whole block, else the subject and Close.
    for (const part of this.element.querySelectorAll(`[${DATA}-narrow]`)) if (part.hidden !== !full) part.hidden = !full
    for (const part of this.element.querySelectorAll(`[${DATA}-wide]`)) if (part.hidden !== full) part.hidden = full

    // The band: the selected rows on screen, while the rows carry boxes.
    const ids = new Set(visible.map((row) => row.getAttribute(`${DATA}-row`)))
    const count = this.#selected.filter((id) => ids.has(id)).length
    const banding = count > 0 && !this.#stacked && !full
    const band = this.element.querySelector(`[${DATA}-band]`)
    const tabs = this.element.querySelector(`[${DATA}-tabs]`)
    if (band && band.hidden !== !banding) band.hidden = !banding
    if (tabs && tabs.hidden !== (banding || full)) tabs.hidden = banding || full
    const counter = this.element.querySelector(`[${DATA}-count]`)
    if (counter) this.#text(counter, this.#fill(this.wordsValue.selected?.[count === 1 ? "one" : "other"], { count }))
  }

  // The table shows the tab's rows (its --filter; "" for every row) when
  // what it shows differs, after a morph too.
  #filter(table, visible) {
    if (!table) return
    const shown = new Set(visible)
    const rows = this.#rows()
    if (rows.every((row) => row.hidden === !shown.has(row))) return
    const keys = visible.length === rows.length ? "" : JSON.stringify(visible.map((row) => row.getAttribute(`${DATA}-row`)))
    table.dispatchEvent(new CustomEvent("command", { detail: { command: "--filter", value: keys } }))
  }

  // -- the confirmation and toasts -------------------------------------------

  /**
   * Opens the block's confirmation with its title; its Delete stamps the
   * toast. Focus goes back to the button that asked when it closes.
   *
   * @param {{ title: string, toast: Array }} ask
   * @param {Element} trigger
   */
  #ask({ title, toast }, trigger) {
    const root = this.element.querySelector(`[${DATA}-dialog]`)
    const dialog = root && this.application.getControllerForElementAndIdentifier(root, DIALOG)
    if (!dialog) return
    const heading = root.querySelector(`[${DATA}-dialog-title]`)
    if (heading) this.#text(heading, title)
    this.#pending = toast
    if (trigger?.isConnected && document.activeElement !== trigger) trigger.focus({ preventScroll: true })
    dialog.open()
  }

  /**
   * Stamps the toast with its words; one of each kind and conversation at a
   * time, a repeat replacing it, as the original's uniqueID does.
   *
   * @param {string} kind - the words' key
   * @param {Object} fills - the words' %{names}
   * @param {string} unique - the original's uniqueID
   */
  #toast(kind, fills, unique) {
    const template = document.getElementById(`${this.idValue}-toast`)
    const words = this.wordsValue[kind]
    if (!template || words == null) return
    const name = `${this.idValue}-${unique}`
    for (const text of template.content.querySelectorAll(`[${DATA}-toast-text]`)) text.textContent = this.#fill(words, fills)
    for (const toast of template.content.querySelectorAll(`[${DATA}-toast-key]`)) toast.setAttribute(`${DATA}-toast-key`, name)
    document.querySelectorAll(`[${DATA}-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }

  // -- helpers ---------------------------------------------------------------

  /** @returns {HTMLTableRowElement[]} the conversation rows, in their order */
  #rows() {
    return [...this.element.querySelectorAll(`tr[${DATA}-row]`)]
  }

  #row(id) {
    return this.element.querySelector(`tr[${DATA}-row="${CSS.escape(id)}"]`)
  }

  // Whether the event is the row's own, not a control's inside it.
  #rowItself(event, row) {
    const control = event.target?.closest?.(CONTROLS)
    return !control || control === row || !row.contains(control)
  }

  #fill(words, fills) {
    return String(words ?? "").replace(/%\{(\w+)\}/g, (match, name) => (name in fills ? String(fills[name]) : match))
  }

  #text(node, text) {
    if (node.textContent !== text) node.textContent = text
  }

  #write(node, name, value) {
    if (value == null) {
      if (node.hasAttribute(name)) node.removeAttribute(name)
    } else if (node.getAttribute(name) !== value) {
      node.setAttribute(name, value)
    }
  }
}
