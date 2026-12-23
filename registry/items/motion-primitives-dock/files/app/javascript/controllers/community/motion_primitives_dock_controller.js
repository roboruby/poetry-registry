// The dock's height: as tall as its panel at rest, and sprung taller while
// a pointer is over the panel or the keyboard focus is in it, so the items
// and their labels have room to rise. The height is a custom property the
// item's stylesheet reads; back at rest it is taken away. Touch leaves the
// dock as it is, and reduced motion changes the height at once.
//
// Adapted from Motion-Primitives' dock (MIT, Copyright (c) 2024 ibelick),
// https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useSpring } from "@poetry/motion/behaviors/spring"

const HEIGHT = "--motion-primitives-dock-height"

export default class extends Controller {
  static values = {
    // The height at rest, in pixels: the panel's.
    rest: { type: Number, default: 64 },
    // The height in use.
    raised: { type: Number, default: 128 },
    // The spring between them, "stiffness damping mass" or a token.
    spring: { type: String, default: "150 12 0.1" }
  }

  #height = null
  #over = false
  #focused = false
  #turn = 0

  connect() {
    const panel = this.element.querySelector("[data-slot='dock']")
    if (!panel) return

    this.#height = useSpring(this, this.element, HEIGHT, { spring: this.springValue, unit: "px", from: this.restValue })
    const scope = scopeOf(this)
    scope.listen(panel, "pointermove", (event) => {
      if (event.pointerType !== "touch") this.#use({ over: true })
    })
    scope.listen(panel, "pointerleave", () => this.#use({ over: false }))
    scope.listen(panel, "focusin", (event) => this.#use({ focused: event.target.matches(":focus-visible") }))
    scope.listen(panel, "focusout", (event) => this.#use({ focused: panel.contains(event.relatedTarget) && this.#focused }))
  }

  disconnect() {
    teardown(this)
    this.#over = this.#focused = false
  }

  /**
   * Raises the dock when it comes into use, and lets it down when the
   * pointer and the focus have both left.
   *
   * @param {{ over?: boolean, focused?: boolean }} change
   * @returns {Promise<void>}
   */
  async #use({ over = this.#over, focused = this.#focused }) {
    const before = this.#over || this.#focused
    this.#over = over
    this.#focused = focused
    if (before === (over || focused)) return

    const turn = ++this.#turn
    await this.#height.set(before ? this.restValue : this.raisedValue)
    // Down, and not raised again on the way: the panel's own height is enough.
    if (before && turn === this.#turn) this.element.style.removeProperty(HEIGHT)
  }
}
