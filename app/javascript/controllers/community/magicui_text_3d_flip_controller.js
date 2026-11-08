// Text 3D flip: on mouseenter, springs every letter box a quarter turn
// toward the direction, each starting a stagger after the last (from the
// first, last, center, a random letter or an index), then sets the boxes
// back at once, as the original does, by removing the inline transform
// the turn wrote. A hover while a flip runs is ignored. Reduced motion,
// teardown and the Turbo cache leave the text at rest.
//
// Adapted from Magic UI's text-3d-flip (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown } from "@poetry/controllers/helpers/scope"
import { loadEngine } from "@poetry/motion/load_engine"
import { prefersReducedMotion, track, release } from "@poetry/motion/policy"

const ROTATIONS = {
  top: "rotateX(90deg)",
  right: "rotateY(90deg)",
  bottom: "rotateX(-90deg)",
  left: "rotateY(-90deg)"
}

export default class extends Controller {
  static targets = ["char"]

  static values = {
    direction: { type: String, default: "right" },
    stagger: { type: Number, default: 50 },
    from: { type: String, default: "first" },
    stiffness: { type: Number, default: 300 },
    damping: { type: Number, default: 30 }
  }

  #animations = []
  #running = false

  disconnect() {
    this.#stop()
    teardown(this)
  }

  async flip() {
    if (this.#running || prefersReducedMotion()) return
    this.#running = true
    try {
      const { animate } = await loadEngine()
      if (!this.#running) return
      const chars = this.charTargets
      const rotation = ROTATIONS[this.directionValue] ?? ROTATIONS.right
      const origin = this.#origin(chars.length)
      this.#animations = chars.map((char, index) => track(animate(char, { transform: rotation }, {
        type: "spring",
        stiffness: this.stiffnessValue,
        damping: this.dampingValue,
        delay: (Math.abs(origin - index) * this.staggerValue) / 1000
      }), { element: char, properties: ["transform"] }))
      // Each tracked turn removes its inline transform when it lands.
      await Promise.all(this.#animations.map((animation) => animation.finished))
    } catch {
      // A stopped turn rejects; the text is already at rest.
    } finally {
      this.#animations = []
      this.#running = false
    }
  }

  // The index the stagger counts out from (the last counts down from it).
  #origin(total) {
    const from = this.fromValue
    if (from === "first") return 0
    if (from === "last") return total - 1
    if (from === "center") return Math.floor(total / 2)
    if (from === "random") return Math.floor(Math.random() * total)
    const index = Number.parseInt(from, 10)
    return Number.isNaN(index) ? 0 : index
  }

  #stop() {
    for (const animation of this.#animations) release(animation)
    this.#animations = []
    this.#running = false
  }
}
