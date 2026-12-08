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
// With the variants value (the original's initial, animate and exit)
// the engine runs the content's presence: from initial to animate as the
// cursor shows (from where it is, if it was still leaving), to exit as it
// hides, on the variant's own transition or the transition value; the
// content is hidden (data-gone) once the exit has run.
//
// Adapted from motion-primitives/cursor (MIT),
// https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { teardown } from "@poetry/controllers/helpers/scope"
import { useSpring } from "@poetry/motion/behaviors/spring"
import { loadEngine } from "@poetry/motion/load_engine"
import { prefersReducedMotion, track, release } from "@poetry/motion/policy"

const FINE_POINTER_QUERY = "(any-hover: hover) and (any-pointer: fine)"
// The engine's transform shorthands, which it writes into transform.
const TRANSFORMS = /^(x|y|z|scale[XYZ]?|rotate[XYZ]?|skew[XY]?|translate[XYZ]?|transformPerspective)$/

// A variant's look without its transition.
const lookOf = ({ transition, ...look } = {}) => look

export default class extends Controller {
  static values = { attach: Boolean, spring: String, variants: Object, transition: Object }

  connect() {
    if (!window.matchMedia(FINE_POINTER_QUERY).matches) return
    this.running = true
    this.content = this.element.querySelector('[data-slot="motion-primitives-cursor-content"]')
    this.presence = null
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
    if (this.presence) release(this.presence)
    this.presence = null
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
    const was = this.element.hasAttribute("data-visible")
    this.element.toggleAttribute("data-visible", visible)
    if (this.hasVariantsValue && this.content && was !== visible) this.#present(visible)
    this.area.style.cursor = visible ? "none" : ""
  }

  // The content's way in or out, as the original's presence variants.
  async #present(visible) {
    // Shown from gone, the content takes initial's plain values at once,
    // so its first frame is not its own size and look.
    if (visible && this.element.hasAttribute("data-gone") && !prefersReducedMotion()) this.#hold(this.variantsValue.initial)
    if (visible) this.element.removeAttribute("data-gone")
    if (prefersReducedMotion()) {
      if (!visible) this.element.setAttribute("data-gone", "")
      return
    }
    const { animate } = await loadEngine()
    if (!this.running || this.element.hasAttribute("data-visible") !== visible) return

    const { initial = {}, animate: shown = {}, exit } = this.variantsValue
    const target = visible ? shown : exit || initial
    let keyframes = lookOf(target)
    // From initial, unless a way out is still running: then from where it is.
    if (visible && !this.presence) {
      const from = lookOf(initial)
      keyframes = Object.fromEntries(Object.entries(keyframes).map(([name, value]) => [name, from[name] === undefined ? value : [from[name], value]]))
    }
    const properties = [...new Set(Object.keys(keyframes).map((name) => (TRANSFORMS.test(name) ? "transform" : name)))]
    const previous = this.presence
    const animation = track(animate(this.content, keyframes, target.transition || this.transitionValue),
      { element: this.content, properties, persist: true })
    this.presence = animation
    previous?.stop()
    await Promise.resolve(animation.finished).catch(() => {})
    if (this.presence !== animation) return
    this.presence = null
    if (!visible) this.element.setAttribute("data-gone", "")
  }

  // A variant's opacity, size and filter as inline style.
  #hold(look = {}) {
    for (const name of ["opacity", "height", "width", "filter"]) {
      const value = look[name]
      if (typeof value === "number") this.content.style[name] = name === "opacity" ? String(value) : `${value}px`
      else if (typeof value === "string" && value !== "auto") this.content.style[name] = value
    }
  }

  #restore() {
    if (!this.running) return
    if (!this.element.style.getPropertyValue("--cursor-x")) this.#place(this.last.x, this.last.y)
    this.#reflect()
  }
}
