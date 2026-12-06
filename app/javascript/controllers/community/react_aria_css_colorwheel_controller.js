// The colour wheel's input: a pointer pressed on the ring (or the thumb)
// sets the hue from its angle around the centre and keeps setting it while
// it drags; the arrow keys step it by 1, and Page Up / Page Down (or Shift
// with an arrow) move it to the next multiple of 15, wrapping around as the
// original does. Each change moves the thumb, refills it, updates the
// hidden range input and dispatches community--react-aria-css-colorwheel:change
// with { hue, color }.
//
// Adapted from React Aria's css-colorwheel (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const INNER = 74 / 100
const ARROWS = { ArrowRight: 1, ArrowUp: 1, ArrowLeft: -1, ArrowDown: -1 }
const PAGES = { PageUp: 1, PageDown: -1 }
const STEP = 1
const PAGE_STEP = 15

const mod = (n, m) => ((n % m) + m) % m
const roundToStep = (value, size) => Math.round(value / size) * size
// The whole number under v, or v less one when v is whole.
const roundDown = (v) => (Math.floor(v) === v ? v - 1 : Math.floor(v))

export default class extends Controller {
  static targets = ["thumb", "input"]
  static events = ["change"]

  connect() {
    this.hue = Number(this.inputTarget.value) % 360
    this.pointer = null
    this.onMorph = () => queueMicrotask(() => this.#apply(this.hue))
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  press(event) {
    if (this.#disabled() || event.button > 0) return
    const onThumb = this.thumbTarget.contains(event.target)
    const { radius, outer } = this.#polar(event)
    if (!onThumb && (radius < outer * INNER || radius > outer)) return

    event.preventDefault()
    this.pointer = event.pointerId
    try { this.element.setPointerCapture?.(event.pointerId) } catch {}
    this.inputTarget.focus({ preventScroll: true })
    this.#set(this.#polar(event).hue)
  }

  move(event) {
    if (event.pointerId !== this.pointer) return
    this.#set(this.#polar(event).hue)
  }

  release(event) {
    if (event.pointerId !== this.pointer) return
    this.pointer = null
    try {
      if (this.element.hasPointerCapture?.(event.pointerId)) this.element.releasePointerCapture(event.pointerId)
    } catch {}
  }

  step(event) {
    const direction = PAGES[event.key] ?? ARROWS[event.key]
    if (!direction || this.#disabled()) return
    event.preventDefault()
    const size = event.key in PAGES || event.shiftKey ? PAGE_STEP : STEP
    this.#set(direction > 0 ? this.#increment(size) : this.#decrement(size))
  }

  entered() {
    this.#set(Number(this.inputTarget.value))
  }

  // As the original steps the hue: a step that reaches 360 comes back to 0,
  // one down from 0 goes to the last multiple of the step under 360, and
  // every step lands on a multiple of its size (32 and Page Up gives 45).
  #increment(size) {
    const next = this.hue + size
    return roundToStep(mod(next >= 360 ? 0 : next, 360), size)
  }

  #decrement(size) {
    if (this.hue === 0) return roundDown(360 / size) * size
    return roundToStep(mod(this.hue - size, 360), size)
  }

  #polar(event) {
    const rect = this.element.getBoundingClientRect()
    const x = event.clientX - (rect.left + rect.width / 2)
    const y = event.clientY - (rect.top + rect.height / 2)
    const degrees = Math.round((Math.atan2(y, x) * 180) / Math.PI)
    return { radius: Math.hypot(x, y), outer: rect.width / 2, hue: degrees }
  }

  #set(value) {
    const hue = ((Math.round(value) % 360) + 360) % 360
    const changed = hue !== this.hue
    this.#apply(hue)
    if (changed) this.dispatch("change", { detail: { hue, color: this.#color(hue) } })
  }

  #apply(hue) {
    this.hue = hue
    this.element.style.setProperty("--react-aria-css-colorwheel-hue", `${hue}deg`)
    const thumb = this.thumbTarget.firstElementChild
    if (thumb) thumb.style.setProperty("--react-aria-css-colorthumb-color", this.#color(hue))
    this.inputTarget.value = String(hue)
    this.inputTarget.setAttribute("aria-valuetext", `${hue}°`)
  }

  #color(hue) {
    return `hsl(${hue} 100% 50%)`
  }

  #disabled() {
    return this.element.hasAttribute("data-disabled")
  }
}
