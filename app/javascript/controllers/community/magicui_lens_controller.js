// The lens follows the pointer: entering shows it, moving writes its
// position to the root's custom properties, leaving hides it or returns
// it to its resting place. Focus shows it, the arrow keys move it and
// Escape hides it. A static lens ignores all of this.
//
// Adapted from Magic UI's lens (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"

const STEP = 10

export default class extends Controller {
  static values = { static: Boolean, defaultX: Number, defaultY: Number, hasDefault: Boolean }

  connect() {
    this.point = this.hasDefaultValue ? { x: this.defaultXValue, y: this.defaultYValue } : null
    this.shown = this.staticValue || this.hasDefaultValue
    this.reapply = () => queueMicrotask(() => this.#apply())
    this.element.addEventListener("turbo:morph-element", this.reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.reapply)
  }

  enter(event) {
    if (this.staticValue) return
    this.shown = true
    this.move(event)
  }

  move(event) {
    if (this.staticValue) return
    const rect = this.element.getBoundingClientRect()
    this.point = { x: event.clientX - rect.left, y: event.clientY - rect.top }
    this.#apply()
  }

  leave() {
    if (this.staticValue) return
    this.#rest()
  }

  focused() {
    if (this.staticValue || this.shown) return
    if (!this.point) this.point = this.#center()
    this.shown = true
    this.#apply()
  }

  key(event) {
    if (this.staticValue) return
    if (event.key === "Escape") {
      this.#rest()
      return
    }
    const delta = { ArrowLeft: [-STEP, 0], ArrowRight: [STEP, 0], ArrowUp: [0, -STEP], ArrowDown: [0, STEP] }[event.key]
    if (!delta) return
    event.preventDefault()
    const { width, height } = this.element.getBoundingClientRect()
    const from = this.point || this.#center()
    this.point = {
      x: Math.min(width, Math.max(0, from.x + delta[0])),
      y: Math.min(height, Math.max(0, from.y + delta[1]))
    }
    this.shown = true
    this.#apply()
  }

  #rest() {
    if (this.hasDefaultValue) {
      this.point = { x: this.defaultXValue, y: this.defaultYValue }
      this.shown = true
    } else {
      this.shown = false
    }
    this.#apply()
  }

  #center() {
    const { width, height } = this.element.getBoundingClientRect()
    return { x: width / 2, y: height / 2 }
  }

  #apply() {
    if (this.staticValue) return
    if (this.point) {
      this.element.style.setProperty("--magicui-lens-x", `${this.point.x}px`)
      this.element.style.setProperty("--magicui-lens-y", `${this.point.y}px`)
    }
    this.element.toggleAttribute("data-active", this.shown)
  }
}
