// The ripple button's ripple: on click, a circle the size of the button's
// longer side grows from the pointer and fades, then removes itself. A
// keyboard click (no pointer position) ripples from the centre.
//
// Adapted from Magic UI's ripple-button (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["layer"]
  static values = { duration: { type: Number, default: 600 }, color: { type: String, default: "currentColor" } }

  ripple(event) {
    if (!this.hasLayerTarget || this.#reduced()) return

    const rect = this.element.getBoundingClientRect()
    const size = Math.max(rect.width, rect.height)
    const keyboard = event.detail === 0 && event.clientX === 0 && event.clientY === 0
    const px = keyboard ? rect.left + rect.width / 2 : event.clientX
    const py = keyboard ? rect.top + rect.height / 2 : event.clientY

    const span = document.createElement("span")
    span.dataset.slot = "magicui-ripple-button-ripple"
    span.className = "absolute rounded-full"
    span.style.width = `${size}px`
    span.style.height = `${size}px`
    span.style.left = `${px - rect.left - size / 2}px`
    span.style.top = `${py - rect.top - size / 2}px`
    span.style.backgroundColor = this.colorValue
    span.style.animation = `community-magicui-ripple-button-rippling ${this.durationValue}ms ease-out forwards`
    this.layerTarget.appendChild(span)
    setTimeout(() => span.remove(), this.durationValue)
  }

  #reduced() {
    const root = document.documentElement
    if (root.dataset.motion === "full") return false
    return root.dataset.motion === "reduce" || window.matchMedia("(prefers-reduced-motion: reduce)").matches
  }
}
