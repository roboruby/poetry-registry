// The amount input's state: minus and plus step the amount within min and
// max, a preset sets it, and pressing the amount swaps it for a text field
// (digits only, clamped as you type) until Enter or blur. Confirm
// dispatches community--manifest-amount-input:confirm with { value }. The
// server renders the first state; this only moves it.
//
// Adapted from manifest's amount-input (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["decrement", "increment", "display", "editor", "input", "preset"]
  static values = { amount: Number, min: Number, max: { type: Number, default: 10000 }, step: { type: Number, default: 10 }, symbol: String }

  #amount = 0
  #reapply = () => queueMicrotask(() => this.#reflect())

  connect() {
    this.#amount = this.amountValue
    this.element.addEventListener("turbo:morph-element", this.#reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
  }

  decrement() { this.#set(this.#amount - this.stepValue) }

  increment() { this.#set(this.#amount + this.stepValue) }

  pick(event) {
    const preset = Number(event.currentTarget.dataset.amount)
    if (!Number.isNaN(preset)) this.#set(preset, false)
  }

  edit() {
    if (!this.hasEditorTarget || !this.hasInputTarget) return
    this.inputTarget.value = String(this.#amount)
    this.displayTarget.hidden = true
    this.editorTarget.hidden = false
    this.inputTarget.focus()
    this.inputTarget.select()
  }

  type() {
    const typed = parseInt(this.inputTarget.value.replace(/[^0-9]/g, ""), 10)
    if (!Number.isNaN(typed)) this.#set(typed)
    this.inputTarget.value = String(this.#amount)
  }

  commitOnEnter(event) {
    if (event.key === "Enter" && !event.isComposing) {
      event.preventDefault()
      this.commit()
    }
  }

  commit() {
    if (!this.hasEditorTarget || this.editorTarget.hidden) return
    this.editorTarget.hidden = true
    this.displayTarget.hidden = false
    if (document.activeElement === this.inputTarget || document.activeElement === document.body) this.displayTarget.focus()
  }

  confirm() {
    this.dispatch("confirm", { detail: { value: this.#amount } })
  }

  #set(next, clamp = true) {
    this.#amount = clamp ? Math.max(this.minValue, Math.min(this.maxValue, next)) : next
    this.amountValue = this.#amount
    this.#reflect()
  }

  #reflect() {
    const amount = this.#amount
    const text = `${this.symbolValue}${amount}`
    if (this.hasDisplayTarget) {
      this.displayTarget.textContent = text
      this.displayTarget.setAttribute("aria-label", `${this.displayTarget.dataset.label ?? "Amount"}: ${text}, press to edit`)
    }
    if (this.hasDecrementTarget) this.decrementTarget.disabled = amount <= this.minValue
    if (this.hasIncrementTarget) this.incrementTarget.disabled = amount >= this.maxValue
    this.presetTargets.forEach((preset) => preset.setAttribute("aria-pressed", String(Number(preset.dataset.amount) === amount)))
  }
}
