// Image comparison: moves the split between the two images by writing
// --image-comparison-position on the frame. Pressing on the frame and
// moving drags it (pressing alone does not jump, as in the original);
// with hover it follows the mouse without pressing. The slider takes the
// arrow keys (Shift for tens), Page Up/Down, Home and End. With a spring
// the position moves on poetry-motion's useSpring, which writes at once
// under reduced motion. A Turbo morph puts back the server's position, so
// the last one is written again.
//
// Adapted from motion-primitives/image-comparison (MIT, Copyright (c) 2024 ibelick),
// https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { teardown } from "@poetry/controllers/helpers/scope"
import { useSpring } from "@poetry/motion/behaviors/spring"

const PROPERTY = "--image-comparison-position"
const STEPS = { ArrowLeft: -1, ArrowDown: -1, ArrowRight: 1, ArrowUp: 1, PageDown: -10, PageUp: 10 }

export default class extends Controller {
  static targets = ["slider"]
  static values = { position: Number, hover: Boolean, spring: String }

  connect() {
    this.current = this.positionValue
    this.dragging = false
    this.springer = this.springValue ? useSpring(this, this.element, PROPERTY, { unit: "%", spring: this.springValue }) : null
    this.onMorph = () => queueMicrotask(() => this.#write(this.current, false))
    document.addEventListener("turbo:morph", this.onMorph)
    document.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    document.removeEventListener("turbo:morph", this.onMorph)
    document.removeEventListener("turbo:morph-element", this.onMorph)
    teardown(this)
    this.springer = null
  }

  start(event) {
    if (this.hoverValue || event.button > 0) return
    this.dragging = true
  }

  stop() {
    this.dragging = false
  }

  move(event) {
    if (!this.dragging && !this.hoverValue) return
    const rect = this.element.getBoundingClientRect()
    if (!rect.width) return
    this.#set(((event.clientX - rect.left) / rect.width) * 100)
  }

  key(event) {
    let next
    if (event.key === "Home") next = 0
    else if (event.key === "End") next = 100
    else if (event.key in STEPS) next = this.current + STEPS[event.key] * (event.shiftKey ? 10 : 1)
    else return
    event.preventDefault()
    this.#set(next)
  }

  #set(value) {
    this.current = Math.min(Math.max(value, 0), 100)
    this.#write(this.current, true)
  }

  #write(value, animate) {
    if (!this.element.isConnected) return
    if (this.hasSliderTarget) this.sliderTarget.setAttribute("aria-valuenow", Math.round(value))
    if (animate && this.springer) this.springer.set(value)
    else this.element.style.setProperty(PROPERTY, `${value}%`)
  }
}
