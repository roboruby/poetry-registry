// The elicitation form's browser work: a pill or the toggle switches at
// once (the hidden input beside it carries the value the form posts), Send
// stays disabled while a required field is blank, and the receipt focus.
//
// Receipt focus remembers the element focused inside the form; when the
// server swaps Decline and Send for the receipt (a Turbo Stream replace, a
// morph or any DOM replacement) while focus has fallen to the body, it
// focuses the receipt without scrolling. A replace of the whole form by its
// id hands the pending focus to the new copy through a module-level record.
//
// Adapted from @assistant-ui/elements-elicitation-form and
// @assistant-ui/elements-receipt-focus (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const ELICITATION_SLOT = "assistant-ui-elements-elicitation-form"
const ELICITATION_RECEIPT = `[data-slot="${ELICITATION_SLOT}-receipt"]`
const elicitationPending = new Set()

export default class extends Controller {
  connect() {
    this.focused = null
    this.onFocusIn = (event) => { this.focused = event.target }
    // Chrome fires focusout while it removes the focused node, still
    // connected: decide once the removal has settled.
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
    this.refresh()
    if (this.element.id && elicitationPending.delete(this.element.id) && this.#focusFell()) this.#focusReceipt()
  }

  disconnect() {
    this.observer?.disconnect()
    this.element.removeEventListener("focusin", this.onFocusIn, true)
    this.element.removeEventListener("focusout", this.onFocusOut, true)
    if (this.element.id && this.focused && this.element.contains(this.focused)) elicitationPending.add(this.element.id)
    this.focused = null
  }

  pressed(event) {
    const pill = event.target.closest(`button[data-slot="${ELICITATION_SLOT}-choice"]`)
    if (pill && this.element.contains(pill)) return this.#choose(pill)
    const toggle = event.target.closest(`button[data-slot="${ELICITATION_SLOT}-toggle"]`)
    if (toggle && this.element.contains(toggle)) this.#flip(toggle)
  }

  typed() { this.refresh() }

  morphed() {
    this.refresh()
    this.settle()
  }

  // Send is disabled exactly while a required, non-toggle field is blank.
  refresh() {
    const send = this.element.querySelector(`button[type="submit"][data-slot="${ELICITATION_SLOT}-send"]`)
    if (!send) return
    const missing = [...this.element.querySelectorAll(`[data-slot="${ELICITATION_SLOT}-field"][data-required="true"]`)]
      .filter((field) => field.dataset.kind !== "toggle")
      .some((field) => (field.querySelector("input:not([type=button])")?.value ?? "").trim() === "")
    if (send.disabled !== missing) send.disabled = missing
  }

  settle() {
    const focused = this.focused
    if (!focused || focused.isConnected) return
    this.focused = null
    if (this.#focusFell()) this.#focusReceipt()
  }

  #choose(pill) {
    const group = pill.closest(`[data-slot="${ELICITATION_SLOT}-field"]`)
    group.querySelectorAll(`[data-slot="${ELICITATION_SLOT}-choice"]`).forEach((option) => {
      const chosen = String(option === pill)
      if (option.getAttribute("aria-pressed") !== chosen) option.setAttribute("aria-pressed", chosen)
      if (option.dataset.chosen !== chosen) option.dataset.chosen = chosen
    })
    const input = group.querySelector('input[type="hidden"]')
    if (input) input.value = pill.dataset.value ?? pill.textContent.trim()
    this.refresh()
  }

  #flip(toggle) {
    const on = String(toggle.getAttribute("aria-checked") !== "true")
    toggle.setAttribute("aria-checked", on)
    toggle.dataset.checked = on
    const input = toggle.closest(`[data-slot="${ELICITATION_SLOT}-field"]`)?.querySelector('input[type="hidden"]')
    if (input) input.value = on
  }

  #focusFell() { return !document.activeElement || document.activeElement === document.body }

  #focusReceipt() { this.element.querySelector(ELICITATION_RECEIPT)?.focus({ preventScroll: true }) }
}
