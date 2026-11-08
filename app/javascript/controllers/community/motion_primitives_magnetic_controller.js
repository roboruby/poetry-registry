import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useSpring } from "@poetry/motion/behaviors/spring"
import { prefersReducedMotion } from "@poetry/motion/policy"

/**
 * Magnetic: while the pointer is active (over the element, over its parent,
 * or anywhere on the page) and within `range` pixels of the element's center,
 * the element is pulled toward it by `intensity` times the distance, scaled
 * down to nothing at the edge of the range, and springs home otherwise.
 * Written to --magnet-x and --magnet-y. Fine pointers only; reduced motion
 * leaves the element still.
 */
export default class MotionPrimitivesMagneticController extends Controller {
  static values = {
    intensity: { type: Number, default: 0.6 },
    range: { type: Number, default: 100 },
    area: { type: String, default: "self" },
    spring: { type: String, default: "bouncy" }
  }

  /**
   * Starts listening for the pointer.
   *
   * @returns {void}
   */
  connect() {
    if (prefersReducedMotion()) return

    this.springX = useSpring(this, this.element, "--magnet-x", { unit: "px", spring: this.springValue })
    this.springY = useSpring(this, this.element, "--magnet-y", { unit: "px", spring: this.springValue })
    this.active = this.areaValue === "global"

    const scope = scopeOf(this)
    const move = (event) => this.#follow(event)
    document.addEventListener("pointermove", move)
    scope.defer(() => document.removeEventListener("pointermove", move))

    const zone = this.areaValue === "parent" ? this.element.parentElement : this.element
    if (this.areaValue !== "global" && zone) {
      const enter = () => { this.active = true }
      const leave = () => { this.active = false; this.#home() }
      zone.addEventListener("mouseenter", enter)
      zone.addEventListener("mouseleave", leave)
      scope.defer(() => {
        zone.removeEventListener("mouseenter", enter)
        zone.removeEventListener("mouseleave", leave)
      })
    }
  }

  /**
   * Puts the element home.
   *
   * @returns {void}
   */
  disconnect() {
    teardown(this)
  }

  #home() {
    this.springX.set(0)
    this.springY.set(0)
  }

  #follow(event) {
    if (event.pointerType === "touch") return
    const rect = this.element.getBoundingClientRect()
    const dx = event.clientX - (rect.left + rect.width / 2)
    const dy = event.clientY - (rect.top + rect.height / 2)
    const distance = Math.hypot(dx, dy)

    if (this.active && distance <= this.rangeValue) {
      const scale = 1 - distance / this.rangeValue
      this.springX.set(dx * this.intensityValue * scale)
      this.springY.set(dy * this.intensityValue * scale)
    } else {
      this.#home()
    }
  }
}
