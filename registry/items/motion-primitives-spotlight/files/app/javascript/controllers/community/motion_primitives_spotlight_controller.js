import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useSpring } from "@poetry/motion/behaviors/spring"
import { prefersReducedMotion } from "@poetry/motion/policy"

/**
 * Spotlight: while a fine pointer is over the element's parent, the light
 * shows (data-active) and springs after the pointer, written to
 * --spotlight-x and --spotlight-y in pixels from the parent's top left. The
 * parent becomes relative and overflow-hidden if it was neither, as in the
 * original. Touch and reduced motion leave the light hidden.
 */
export default class MotionPrimitivesSpotlightController extends Controller {
  static values = { spring: { type: String, default: "gentle" } }

  /**
   * Starts following the pointer over the parent.
   *
   * @returns {void}
   */
  connect() {
    const parent = this.element.parentElement
    if (!parent || prefersReducedMotion()) return

    this.#contain(parent)
    const springX = useSpring(this, this.element, "--spotlight-x", { unit: "px", spring: this.springValue })
    const springY = useSpring(this, this.element, "--spotlight-y", { unit: "px", spring: this.springValue })

    const move = (event) => {
      if (event.pointerType === "touch") return
      const { left, top } = parent.getBoundingClientRect()
      springX.set(event.clientX - left)
      springY.set(event.clientY - top)
      this.element.dataset.active = "true"
    }
    const enter = (event) => {
      if (event.pointerType === "touch") return
      this.element.dataset.active = "true"
    }
    const leave = () => { delete this.element.dataset.active }

    // A morph of the parent erases the inline position and overflow.
    const morphed = (event) => { if (event.target.contains(this.element)) this.#contain(parent) }

    parent.addEventListener("pointermove", move)
    document.addEventListener("turbo:morph-element", morphed)
    parent.addEventListener("pointerenter", enter)
    parent.addEventListener("pointerleave", leave)
    scopeOf(this).defer(() => {
      parent.removeEventListener("pointermove", move)
      parent.removeEventListener("pointerenter", enter)
      parent.removeEventListener("pointerleave", leave)
      document.removeEventListener("turbo:morph-element", morphed)
      leave()
    })
  }

  /**
   * Stops following and hides the light.
   *
   * @returns {void}
   */
  disconnect() {
    teardown(this)
  }

  #contain(parent) {
    const computed = getComputedStyle(parent)
    if (computed.position === "static") parent.style.position = "relative"
    if (computed.overflow === "visible") parent.style.overflow = "hidden"
  }
}
