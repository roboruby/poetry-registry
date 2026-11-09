// Receipt focus for the recommendation card: remembers the element focused inside
// the card, and when the server swaps the buttons for the receipt chip (a
// Turbo Stream, a morph or any DOM replacement) while focus has fallen to the
// body, focuses the receipt without scrolling. A Turbo Stream that replaces
// the whole card by its id hands the pending focus to the new card.
//
// Adapted from @assistant-ui/elements-recommendation-card and
// @assistant-ui/elements-receipt-focus (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui; same hook as the
// permission grant controller, with this item's own selector.
import { Controller } from "@hotwired/stimulus"

const RECEIPT = '[data-slot="assistant-ui-elements-recommendation-card-receipt"]'
const pending = new Set()

export default class extends Controller {
  connect() {
    this.focused = null
    this.onFocusIn = (event) => { this.focused = event.target }
    // Chrome fires focusout while it removes the focused node, still connected:
    // decide once the removal has settled.
    this.onFocusOut = (event) => {
      const target = event.target
      setTimeout(() => {
        if (this.focused === target && target.isConnected && !this.element.contains(document.activeElement)) this.focused = null
      }, 0)
    }
    this.element.addEventListener("focusin", this.onFocusIn, true)
    this.element.addEventListener("focusout", this.onFocusOut, true)
    this.observer = new MutationObserver(() => this.settle())
    this.observer.observe(this.element, { childList: true, subtree: true })
    if (this.element.id && pending.delete(this.element.id) && this.#focusFell()) this.#focusReceipt()
  }

  disconnect() {
    this.observer?.disconnect()
    this.element.removeEventListener("focusin", this.onFocusIn, true)
    this.element.removeEventListener("focusout", this.onFocusOut, true)
    if (this.element.id && this.focused && this.element.contains(this.focused)) pending.add(this.element.id)
    this.focused = null
  }

  morphed() { this.settle() }

  settle() {
    const focused = this.focused
    if (!focused || focused.isConnected) return
    this.focused = null
    if (this.#focusFell()) this.#focusReceipt()
  }

  #focusFell() { return !document.activeElement || document.activeElement === document.body }

  #focusReceipt() { this.element.querySelector(RECEIPT)?.focus({ preventScroll: true }) }
}
