// Cursor: moves this fixed layer to follow the mouse (--cursor-x,
// --cursor-y), exactly or on a poetry-motion spring, and hides the system
// cursor where it stands in. Page-wide it hides the body's cursor and
// stays visible; with attach it shows (data-visible) only while the mouse
// is over the parent element and hides that element's cursor. Each move
// dispatches community--motion-primitives-cursor:move with { x, y }, the
// original's onPositionChange. Touch is ignored and coarse pointers keep
// their own cursor. A Turbo morph puts back the server's attributes, so
// what the mouse last said is written again.
//
// Adapted from motion-primitives/cursor (MIT),
// https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { teardown } from "@poetry/controllers/helpers/scope"
import { useSpring } from "@poetry/motion/behaviors/spring"

const FINE_POINTER_QUERY = "(any-hover: hover) and (any-pointer: fine)"

export default class extends Controller {
  static values = { attach: Boolean, spring: String }

  connect() {
    if (!window.matchMedia(FINE_POINTER_QUERY).matches) return
    this.running = true
    this.area = this.attachValue ? this.element.parentElement : document.body
    this.inside = false
    this.last = { x: window.innerWidth / 2, y: window.innerHeight / 2 }
    this.#place(this.last.x, this.last.y)
    if (this.springValue) {
      const options = { unit: "px", spring: this.springValue }
      this.springX = useSpring(this, this.element, "--cursor-x", options)
      this.springY = useSpring(this, this.element, "--cursor-y", options)
    }

    this.onMove = (event) => this.#follow(event)
    this.onEnter = (event) => {
      if (event.pointerType === "touch") return
      this.inside = true
      this.#reflect()
    }
    this.onLeave = () => {
      this.inside = false
      this.#reflect()
    }
    this.onMorph = () => queueMicrotask(() => this.#restore())

    document.addEventListener("pointermove", this.onMove, { passive: true })
    if (this.attachValue && this.area) {
      this.area.addEventListener("pointerenter", this.onEnter)
      this.area.addEventListener("pointerleave", this.onLeave)
    }
    document.addEventListener("turbo:morph", this.onMorph)
    document.addEventListener("turbo:morph-element", this.onMorph)
    this.#reflect()
  }

  disconnect() {
    if (!this.running) return
    this.running = false
    document.removeEventListener("pointermove", this.onMove)
    if (this.attachValue && this.area) {
      this.area.removeEventListener("pointerenter", this.onEnter)
      this.area.removeEventListener("pointerleave", this.onLeave)
    }
    document.removeEventListener("turbo:morph", this.onMorph)
    document.removeEventListener("turbo:morph-element", this.onMorph)
    teardown(this)
    if (this.area) this.area.style.cursor = ""
    this.area = null
  }

  #follow(event) {
    if (event.pointerType === "touch") return
    const x = event.clientX
    const y = event.clientY
    this.last = { x, y }
    if (this.springX) {
      this.springX.set(x)
      this.springY.set(y)
    } else {
      this.#place(x, y)
    }
    this.dispatch("move", { detail: { x, y } })
  }

  #place(x, y) {
    this.element.style.setProperty("--cursor-x", `${x}px`)
    this.element.style.setProperty("--cursor-y", `${y}px`)
  }

  // Page-wide the cursor always shows; attached, only while the mouse is
  // over the parent, which then loses its own cursor.
  #reflect() {
    if (!this.area) return
    const visible = !this.attachValue || this.inside
    this.element.toggleAttribute("data-visible", visible)
    this.area.style.cursor = visible ? "none" : ""
  }

  #restore() {
    if (!this.running) return
    if (!this.element.style.getPropertyValue("--cursor-x")) this.#place(this.last.x, this.last.y)
    this.#reflect()
  }
}
