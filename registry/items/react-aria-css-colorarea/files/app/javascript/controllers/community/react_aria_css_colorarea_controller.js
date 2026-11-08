// Colour area: press or drag anywhere on the square to move the thumb to
// that point; the thumb's two range inputs take the keys (arrows step 1,
// Shift with an arrow, Page Up/Down and Home/End step 10). Each move
// repaints the thumb and the background and dispatches change; release
// dispatches change-end. The server renders the starting state; a Turbo
// morph that brings a new value adopts it, otherwise the moved value is
// written back.
//
// Adapted from React Aria's css-colorarea (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const PAGE = 10

export default class extends Controller {
  static targets = ["thumb", "xInput", "yInput"]
  static events = ["change", "change-end"]

  static values = {
    // hsb or hsl: what the y axis means.
    space: { type: String, default: "hsb" },
    // The hue, in degrees, and x and y from 0 to 100, as the server rendered them.
    hue: Number,
    x: Number,
    y: Number
  }

  #color = { hue: 0, x: 0, y: 0 }
  #server = null
  #pointer = null

  connect() {
    this.#adopt()
    scopeOf(this).listen(this.element, "turbo:morph-element", () => this.#morphed())
  }

  disconnect() {
    this.#pointer = null
    teardown(this)
  }

  press(event) {
    if (this.#disabled() || event.button !== 0) return
    event.preventDefault()
    this.#pointer = event.pointerId
    try {
      this.element.setPointerCapture(event.pointerId)
    } catch (_error) {
      // the browser no longer tracks this pointer; the drag goes on without capture
    }
    this.xInputTarget.focus({ preventScroll: true })
    this.#moveTo(event)
  }

  drag(event) {
    if (this.#pointer === null || event.pointerId !== this.#pointer) return
    this.#moveTo(event)
  }

  release(event) {
    if (this.#pointer === null || event.pointerId !== this.#pointer) return
    this.#pointer = null
    try {
      this.element.releasePointerCapture(event.pointerId)
    } catch (_error) {
      // already released
    }
    this.dispatch("change-end", { detail: this.#detail() })
  }

  key(event) {
    if (this.#disabled()) return
    const step = event.shiftKey ? PAGE : 1
    const moves = {
      ArrowRight: ["x", step], ArrowLeft: ["x", -step], End: ["x", PAGE], Home: ["x", -PAGE],
      ArrowUp: ["y", step], ArrowDown: ["y", -step], PageUp: ["y", PAGE], PageDown: ["y", -PAGE]
    }
    const move = moves[event.key]
    if (!move) return
    event.preventDefault()
    const [axis, by] = move
    const rtl = axis === "x" && getComputedStyle(this.element).direction === "rtl" ? -1 : 1
    const next = { ...this.#color, [axis]: this.#snap(this.#color[axis] + by * rtl) }
    ;(axis === "x" ? this.xInputTarget : this.yInputTarget).focus({ preventScroll: true })
    if (this.#set(next)) this.dispatch("change-end", { detail: this.#detail() })
  }

  // An assistive technology set an input's value directly.
  input(event) {
    const axis = event.target === this.yInputTarget ? "y" : "x"
    if (this.#set({ ...this.#color, [axis]: this.#snap(Number(event.target.value)) })) {
      this.dispatch("change-end", { detail: this.#detail() })
    }
  }

  #moveTo(event) {
    const box = this.element.getBoundingClientRect()
    if (!box.width || !box.height) return
    let x = ((event.clientX - box.left) / box.width) * 100
    if (getComputedStyle(this.element).direction === "rtl") x = 100 - x
    const y = 100 - ((event.clientY - box.top) / box.height) * 100
    this.#set({ ...this.#color, x: this.#snap(x), y: this.#snap(y) })
  }

  // Applies a colour; returns true when it changed (and dispatches change).
  #set(color) {
    if (color.x === this.#color.x && color.y === this.#color.y && color.hue === this.#color.hue) return false
    this.#color = color
    this.#paint()
    this.dispatch("change", { detail: this.#detail() })
    return true
  }

  #paint() {
    const { hue, x, y } = this.#color
    this.element.style.setProperty("--react-aria-css-colorarea-hue", String(hue))
    this.element.style.setProperty("--react-aria-css-colorarea-x", `${x}%`)
    this.element.style.setProperty("--react-aria-css-colorarea-y", `${100 - y}%`)
    if (this.hasThumbTarget) this.thumbTarget.style.setProperty("--react-aria-css-colorthumb-color", this.#hex())
    const text = `${this.xInputTarget.getAttribute("aria-label")} ${Math.round(x)}%, ${this.yInputTarget.getAttribute("aria-label")} ${Math.round(y)}%`
    for (const [input, value] of [[this.xInputTarget, x], [this.yInputTarget, y]]) {
      input.value = String(Math.round(value))
      input.setAttribute("aria-valuetext", text)
    }
  }

  // A morph brings the server's markup back: a new server value wins,
  // otherwise the value the viewer moved to is written again.
  #morphed() {
    const server = this.#serverValue()
    if (this.#server && ["hue", "x", "y"].some((key) => server[key] !== this.#server[key])) {
      this.#adopt()
    } else {
      this.#paint()
    }
  }

  #adopt() {
    this.#server = this.#serverValue()
    this.#color = { ...this.#server }
  }

  #serverValue() {
    return { hue: this.hueValue, x: this.xValue, y: this.yValue }
  }

  #disabled() {
    return this.element.hasAttribute("data-disabled")
  }

  #snap(value) {
    return Math.min(100, Math.max(0, Math.round(value)))
  }

  // Saturation and brightness from 0 to 1, from the area's space.
  #hsb() {
    const { x, y } = this.#color
    const s = x / 100
    const third = y / 100
    if (this.spaceValue !== "hsl") return [s, third]
    const v = third + s * Math.min(third, 1 - third)
    return [v === 0 ? 0 : 2 * (1 - third / v), v]
  }

  #hex() {
    const [s, v] = this.#hsb()
    const h = this.#color.hue
    const f = (n) => {
      const k = (n + h / 60) % 6
      return v - v * s * Math.max(0, Math.min(k, 4 - k, 1))
    }
    return `#${[5, 3, 1].map((n) => Math.round(f(n) * 255).toString(16).padStart(2, "0")).join("")}`
  }

  #detail() {
    const { hue, x, y } = this.#color
    const third = this.spaceValue === "hsl" ? "lightness" : "brightness"
    return {
      hue, x, y, space: this.spaceValue,
      value: `${this.spaceValue}(${hue}, ${x}%, ${y}%)`,
      saturation: x, [third]: y,
      hex: this.#hex()
    }
  }
}
