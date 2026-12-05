// Message branches: steps through the server-rendered responses at once,
// stopping at the first and the last (previous is disabled at one end,
// next at the other), updates the "i / n" counter and dispatches change
// with {index}. Writes only when a value changes; re-applies the shown
// index on turbo:morph-element.
//
// Adapted from assistant-ui's elements-message-branches (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["variant", "counter", "previous", "next"]
  static values = { index: Number }
  static events = ["change"]

  #onMorph = (event) => {
    if (this.element.contains(event.target) || event.target.contains?.(this.element)) this.#show(this.indexValue)
  }

  connect() {
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    document.addEventListener("turbo:morph-element", this.#onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
    document.removeEventListener("turbo:morph-element", this.#onMorph)
  }

  previous() {
    if (this.indexValue > 0) this.#go(this.indexValue - 1)
  }

  next() {
    if (this.indexValue < this.variantTargets.length - 1) this.#go(this.indexValue + 1)
  }

  #go(index) {
    if (index === this.indexValue) return
    this.indexValue = index
    this.#show(index)
    this.dispatch("change", { detail: { index } })
  }

  #show(index) {
    const variants = this.variantTargets
    variants.forEach((node, i) => {
      const hidden = i !== index
      if (node.hidden !== hidden) node.hidden = hidden
    })
    if (this.hasCounterTarget && variants.length) {
      const text = `${index + 1} / ${variants.length}`
      if (this.counterTarget.textContent !== text) this.counterTarget.textContent = text
    }
    if (this.hasPreviousTarget) this.#able(this.previousTarget, index <= 0)
    if (this.hasNextTarget) this.#able(this.nextTarget, index >= variants.length - 1)
  }

  #able(button, disabled) {
    if (button.disabled !== disabled) button.disabled = disabled
  }
}
