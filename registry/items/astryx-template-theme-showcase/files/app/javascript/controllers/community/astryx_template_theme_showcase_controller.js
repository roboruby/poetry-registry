// The theme showcase's browser work: Add to cart and its quantity, Pay
// now's notice, the sign-in dialog emptied on every opening, the chat's
// suggested questions and the messages a reader sends, the inventory's
// search and filters, the row menus with Delete's confirmation, and the
// demo toasts.
//
// Adapted from Astryx's template-theme-showcase (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-theme-showcase"
const COMPOSER = "poetry--core--composer"
const DIALOG = "poetry--core--dialog"
const TOAST = "poetry--core--toast"
const SELECTOR_VALUE = "data-community--astryx-component-selector-value-value"

export default class extends Controller {
  static values = { id: String, demoSignIn: Boolean, demoSend: Boolean }

  // True between a row menu's Delete and the menu closing, when the
  // confirmation opens with focus back on the menu's button.
  #asking = false

  /** The conversation opens at its end, as the original's stream scroll does. */
  connect() {
    this.#toEnd()
  }

  /**
   * A click in the block: a demo control's toast, or a suggested question
   * written into the composer.
   *
   * @param {MouseEvent} event
   */
  command(event) {
    const control = event.target.closest?.(`[${DATA}-toast], [${DATA}-suggestion]`)
    if (!control || !this.element.contains(control)) return

    if (control.hasAttribute(`${DATA}-suggestion`)) {
      this.#composer()?.setText(control.getAttribute(`${DATA}-suggestion`))
    } else {
      this.#toast(control.getAttribute(`${DATA}-toast`))
    }
  }

  /** Add to cart: the button reads Added to cart. */
  addToCart(event) {
    const card = event.currentTarget.closest(`[${DATA}-product]`)
    if (card && card.getAttribute(`${DATA}-added`) !== "true") card.setAttribute(`${DATA}-added`, "true")
  }

  /** A new quantity: the button reads Add to cart again. */
  quantity(event) {
    const card = event.currentTarget.closest(`[${DATA}-product]`)
    if (card?.hasAttribute(`${DATA}-added`)) card.removeAttribute(`${DATA}-added`)
  }

  /** Pay now: the notice that nothing is paid. */
  payNow() {
    const preview = this.element.querySelector(`[${DATA}-payment-preview]`)
    if (preview?.hidden) preview.hidden = false
  }

  /** Sign in, as the dialog opens: an empty form every time. */
  openSignIn() {
    this.element.querySelector(`[${DATA}-sign-in-form]`)?.reset()
  }

  /**
   * A form's submit, while the block has no address for it: the sign-in
   * form closes its dialog, and the composer's message joins the
   * conversation.
   *
   * @param {SubmitEvent} event
   */
  submit(event) {
    if (event.defaultPrevented) return
    const form = event.target

    if (form.hasAttribute?.(`${DATA}-sign-in-form`)) {
      if (!this.demoSignInValue) return
      event.preventDefault()
      const root = this.element.querySelector(`[${DATA}-sign-in]`)
      this.application.getControllerForElementAndIdentifier(root, DIALOG)?.close()
    } else if (form.closest?.("[data-slot='astryx-component-chat-composer']")) {
      if (!this.demoSendValue) return
      event.preventDefault()
      this.#send()
    }
  }

  /**
   * Typing in the inventory's search: the rows follow at each keystroke.
   *
   * @param {InputEvent} event
   */
  search(event) {
    if (event.target.closest?.(`[${DATA}-search-field]`)) this.#filterRows()
  }

  /** A filter chose or cleared its value: the rows follow. */
  filter(event) {
    if (event.target.closest?.(`[${DATA}-filter]`)) this.#filterRows()
  }

  /**
   * A row menu's choice (Poetry's poetry:menu:select, bridged home from the
   * open panel): its demo toast, or Delete, asked once the menu has closed.
   *
   * @param {CustomEvent} event
   */
  choose(event) {
    const item = event.detail?.item
    if (!(item instanceof Element)) return

    if (item.hasAttribute(`${DATA}-delete`)) {
      this.#asking = true
    } else if (item.hasAttribute(`${DATA}-toast`)) {
      this.#toast(item.getAttribute(`${DATA}-toast`))
    }
  }

  /** A menu closed: a Delete chosen from it opens the confirmation now. */
  closed() {
    if (!this.#asking) return
    this.#asking = false
    const root = this.element.querySelector(`[${DATA}-dialog]`)
    this.application.getControllerForElementAndIdentifier(root, DIALOG)?.open()
  }

  /**
   * The confirmation's Delete (the dialog closes itself): the demo toast.
   *
   * @param {MouseEvent} event
   */
  confirm(event) {
    if (event.target.closest?.(`[${DATA}-confirm]`)) this.#toast("row-delete")
  }

  // -- internals ---------------------------------------------------------------

  // The message in the field joins the conversation as the reader's
  // bubble, the field empties, and the conversation scrolls to it.
  #send() {
    const composer = this.#composer()
    const field = document.getElementById(`${this.idValue}-composer-input`)
    const text = field?.value.trim()
    const template = document.getElementById(`${this.idValue}-message`)
    const column = document.getElementById(`${this.idValue}-conversation-messages`)
    if (!text || !template || !column) return

    const message = template.content.cloneNode(true)
    const slot = message.querySelector(`[${DATA}-message-text]`)
    if (slot) slot.textContent = text
    column.append(message)
    composer?.setText("")
    this.#toEnd()
  }

  // The conversation scrolled to its newest message.
  #toEnd() {
    const log = this.element.querySelector(`[${DATA}-conversation]`)
    if (log && log.scrollHeight > log.clientHeight) log.scrollTop = log.scrollHeight
  }

  // Each row shows while it matches the search (its name and line) and
  // every chosen filter; the empty row shows when none does.
  #filterRows() {
    const query = this.element.querySelector(`[${DATA}-search-field] input`)?.value.trim().toLowerCase() ?? ""
    const chosen = {}
    this.element.querySelectorAll(`[${DATA}-filter]`).forEach((wrapper) => {
      const value = wrapper.querySelector(`[${SELECTOR_VALUE}]`)?.getAttribute(SELECTOR_VALUE)
      if (value) chosen[wrapper.getAttribute(`${DATA}-filter`)] = value
    })

    let shown = 0
    this.element.querySelectorAll(`tr[${DATA}-row]`).forEach((row) => {
      const values = JSON.parse(row.getAttribute(`${DATA}-row`))
      const match = (!query || values.search.includes(query)) &&
        (!chosen.category || values.category === chosen.category) &&
        (!chosen.location || values.location === chosen.location) &&
        (!chosen.tag || values.tags.includes(chosen.tag))
      if (row.hidden === match) row.hidden = !match
      if (match) shown += 1
    })
    const empty = this.element.querySelector(`tr[${DATA}-empty]`)
    if (empty && empty.hidden !== shown > 0) empty.hidden = shown > 0
  }

  /** @returns {Object | null} the chat composer's controller */
  #composer() {
    const root = this.element.querySelector(`[data-controller~="${COMPOSER}"]`)
    return root && this.application.getControllerForElementAndIdentifier(root, COMPOSER)
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(kind) {
    if (!kind) return
    const name = `${this.idValue}-${kind}`
    document.querySelectorAll(`[${DATA}-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${kind}`, toaster: null } }))
  }
}
