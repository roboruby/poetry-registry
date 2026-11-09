// The diagram's zoom. The server writes the starting zoom; zoom in and out
// step it (clamped), reset returns to the server's value. Each change is
// applied at once to the canvas's transform and the percent label, then
// dispatched as community--assistant-ui-elements-diagram:zoom with {zoom}.
//
// Adapted from assistant-ui's elements-diagram (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["canvas", "label"]
  static values = { zoom: { type: Number, default: 1 }, step: { type: Number, default: 0.25 }, min: { type: Number, default: 0.25 }, max: { type: Number, default: 4 } }
  static events = ["zoom"]

  connect() {
    this.level = this.zoomValue
    this.initial = this.zoomValue
    this.onMorph = () => queueMicrotask(() => this.paint())
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  zoomIn() { this.set(this.level + this.stepValue) }
  zoomOut() { this.set(this.level - this.stepValue) }
  reset() { this.set(this.initial) }

  set(next) {
    const clamped = Math.round(Math.min(this.maxValue, Math.max(this.minValue, next)) * 10000) / 10000
    if (clamped === this.level) return
    this.level = clamped
    this.paint()
    this.dispatch("zoom", { detail: { zoom: clamped } })
  }

  paint() {
    if (this.hasCanvasTarget) {
      const transform = `scale(${this.level})`
      if (this.canvasTarget.style.transform !== transform) this.canvasTarget.style.transform = transform
    }
    if (this.hasLabelTarget) {
      const text = `${Math.round(this.level * 100)}%`
      if (this.labelTarget.textContent !== text) this.labelTarget.textContent = text
    }
  }
}
