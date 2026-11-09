// The option list in the browser. In multiple mode it owns the selection:
// toggling, the max cap, the count, whether confirm is enabled, and the
// hidden ids[] inputs the form posts, all read back from the server's markup
// on connect. On submit it shows pending at once (data-state="pending",
// aria-busy, every row and the confirm locked, a spinner on the picked row
// or the confirm) and refuses a second commit; a failed submission unlocks.
//
// Receipt focus: remembers the element focused inside the list, and when the
// server swaps the open list for the receipt (a Turbo Stream replace by the
// root's id, a morph or any DOM replacement) while focus has fallen to the
// body, focuses the receipt root without scrolling.
//
// Adapted from @assistant-ui/elements-option-list and
// @assistant-ui/elements-receipt-focus (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const OPTION = '[data-slot="assistant-ui-elements-option-list-option"]'
const SPINNER = '[data-slot="assistant-ui-elements-option-list-spinner"]'
const CONFIRM = '[data-slot="assistant-ui-elements-option-list-confirm"]'
const COUNT = '[data-slot="assistant-ui-elements-option-list-count"]'
const ERROR = '[data-slot="assistant-ui-elements-option-list-error"]'
const pendingFocus = new Set()

export default class extends Controller {
  static values = { mode: String, min: Number, max: Number }

  connect() {
    this.focused = null
    this.locked = false
    this.onFocusIn = (event) => { this.focused = event.target }
    // Chrome fires focusout while it removes the focused node, still connected:
    // decide once the removal has settled (the observer runs first).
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
    this.#read()
    if (this.element.id && pendingFocus.delete(this.element.id) && this.#focusFell()) this.#focusReceipt()
  }

  disconnect() {
    this.observer?.disconnect()
    this.element.removeEventListener("focusin", this.onFocusIn, true)
    this.element.removeEventListener("focusout", this.onFocusOut, true)
    if (this.element.id && this.focused && this.element.contains(this.focused)) pendingFocus.add(this.element.id)
    this.focused = null
  }

  // A morph puts back the server's markup: read the state from it again.
  morphed() {
    this.locked = false
    this.#read()
    this.settle()
  }

  settle() {
    const focused = this.focused
    if (!focused || focused.isConnected) return
    this.focused = null
    if (this.#focusFell()) this.#focusReceipt()
  }

  toggle(event) {
    if (this.locked || !this.#multiple()) return
    const option = event.currentTarget
    if (option.getAttribute("data-unavailable") === "true") return
    const selected = option.getAttribute("data-selected") === "true"
    this.#write(option, "data-selected", String(!selected))
    this.#sync()
  }

  commit(event) {
    if (!this.#open()) return
    const submitter = event.submitter
    const blocked = this.locked ||
      (this.#multiple() ? !this.#canConfirm() : !submitter || submitter.getAttribute("data-unavailable") === "true")
    if (blocked) {
      event.preventDefault()
      return
    }
    this.locked = true
    this.#write(this.element, "data-state", "pending")
    this.#write(this.element, "aria-busy", "true")
    this.element.querySelector(ERROR)?.setAttribute("hidden", "")
    if (this.#multiple()) {
      this.#sync()
      this.#confirm()?.querySelector(SPINNER)?.removeAttribute("hidden")
    } else {
      for (const option of this.#options()) {
        this.#write(option, "data-selected", String(option === submitter))
        this.#write(option, "aria-disabled", "true")
      }
      submitter.querySelector(SPINNER)?.removeAttribute("hidden")
    }
  }

  // A submission the server refused, or that never reached it, reopens the list.
  ended(event) {
    if (!this.locked || event.detail?.success !== false) return
    this.locked = false
    this.#write(this.element, "data-state", "open")
    this.element.removeAttribute("aria-busy")
    for (const spinner of this.element.querySelectorAll(SPINNER)) spinner.setAttribute("hidden", "")
    if (!this.#multiple()) {
      for (const option of this.#options()) this.#write(option, "data-selected", String(this.startSelection.includes(option)))
    }
    this.#sync()
  }

  #read() {
    this.startSelection = this.#options().filter((option) => option.getAttribute("data-selected") === "true")
    if (this.#open()) this.#sync()
  }

  // Brings every row, the hidden inputs, the count and the confirm in step
  // with the selection held in data-selected.
  #sync() {
    const options = this.#options()
    if (!this.#multiple()) {
      for (const option of options) {
        const unavailable = option.disabled
        this.#write(option, "data-unavailable", String(unavailable))
        this.#write(option, "aria-disabled", unavailable || this.locked ? "true" : null)
      }
      return
    }
    const selected = options.filter((option) => option.getAttribute("data-selected") === "true")
    const count = selected.length
    for (const option of options) {
      const isSelected = selected.includes(option)
      const unavailable = option.disabled || (!isSelected && count >= this.maxValue)
      this.#write(option, "aria-checked", String(isSelected))
      this.#write(option, "data-unavailable", String(unavailable))
      this.#write(option, "aria-disabled", unavailable || this.locked ? "true" : null)
    }
    this.#syncInputs(selected.map((option) => option.getAttribute("data-option-id")))
    const countElement = this.element.querySelector(COUNT)
    const text = `${count} of ${this.maxValue}`
    if (countElement && countElement.textContent !== text) countElement.textContent = text
    const confirm = this.#confirm()
    if (confirm) this.#write(confirm, "aria-disabled", this.#canConfirm() ? null : "true")
  }

  #syncInputs(ids) {
    const form = this.element.querySelector("form")
    if (!form) return
    const inputs = [...form.querySelectorAll('input[type="hidden"][name="ids[]"]')]
    if (inputs.map((input) => input.value).join("\n") === ids.join("\n")) return
    for (const input of inputs) input.remove()
    const anchor = this.#confirm()?.parentElement ?? null
    for (const id of ids) {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = "ids[]"
      input.value = id
      form.insertBefore(input, anchor && anchor.parentElement === form ? anchor : null)
    }
  }

  #canConfirm() {
    if (this.locked) return false
    const count = this.#options().filter((option) => option.getAttribute("data-selected") === "true").length
    return count >= this.minValue && count <= this.maxValue
  }

  #write(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  #options() { return [...this.element.querySelectorAll(OPTION)] }

  #confirm() { return this.element.querySelector(CONFIRM) }

  #multiple() { return this.modeValue === "multiple" }

  #open() { return this.element.getAttribute("data-state") === "open" || this.element.getAttribute("data-state") === "pending" }

  #focusFell() { return !document.activeElement || document.activeElement === document.body }

  #focusReceipt() {
    if (this.element.getAttribute("data-state") === "receipt") this.element.focus({ preventScroll: true })
  }
}
