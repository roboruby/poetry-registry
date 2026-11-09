// The settings panel's local state: a pressed model, a flipped switch and the
// temperature readout change at once on submit/input; a failed submit puts the
// last server state back. Writes only on change.
//
// Adapted from @assistant-ui/elements-settings-panel (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-settings-panel"

export default class extends Controller {
  connect() {
    this.saved = this.snapshot()
    this.onMorph = () => { this.saved = this.snapshot() }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  pick(event) {
    const chosen = event.submitter
    if (!chosen) return
    this.models().forEach((button) => this.attr(button, "aria-pressed", String(button === chosen)))
  }

  flip(event) {
    const button = event.submitter
    if (!button) return
    this.attr(button, "aria-checked", String(button.getAttribute("aria-checked") !== "true"))
  }

  readout(event) {
    const el = this.element.querySelector(`[data-slot="${SLOT}-temperature-value"]`)
    const text = Number(event.target.value).toFixed(1)
    if (el && el.textContent !== text) el.textContent = text
  }

  submitField(event) {
    const form = event.target.form
    if (form) form.requestSubmit()
  }

  settled(event) {
    if (event.detail && event.detail.success === false) this.restore()
    else this.saved = this.snapshot()
  }

  models() { return Array.from(this.element.querySelectorAll(`button[data-slot="${SLOT}-model"]`)) }
  switches() { return Array.from(this.element.querySelectorAll(`button[data-slot="${SLOT}-switch"]`)) }
  range() { return this.element.querySelector(`input[data-slot="${SLOT}-temperature"]`) }

  snapshot() {
    const range = this.range()
    return {
      models: this.models().map((b) => b.getAttribute("aria-pressed")),
      switches: this.switches().map((b) => b.getAttribute("aria-checked")),
      range: range ? range.value : null
    }
  }

  restore() {
    this.models().forEach((b, i) => this.attr(b, "aria-pressed", this.saved.models[i]))
    this.switches().forEach((b, i) => this.attr(b, "aria-checked", this.saved.switches[i]))
    const range = this.range()
    if (range && this.saved.range !== null && range.value !== this.saved.range) {
      range.value = this.saved.range
      this.readout({ target: range })
    }
  }

  attr(el, name, value) {
    if (value != null && el.getAttribute(name) !== value) el.setAttribute(name, value)
  }
}
