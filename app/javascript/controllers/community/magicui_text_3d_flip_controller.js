// Text 3D flip: on mouseenter, springs every letter box a quarter turn
// toward the direction, each starting a stagger after the last (from the
// first, last, center, a random letter or an index). Every turned letter
// holds its second face until the last turn lands; then all the boxes are
// set back at once, as the original does, by removing the inline
// transform the turns wrote. A hover while a flip runs is ignored.
// Reduced motion, teardown and the Turbo cache leave the text at rest.
//
// Adapted from Magic UI's text-3d-flip (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { loadEngine } from "@poetry/motion/load_engine"
import { onReducedMotionChange, prefersReducedMotion, track, release } from "@poetry/motion/policy"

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
  // Counts flips started and stopped, so a flip that #stop ended leaves
  // the letters to whatever runs after it.
  #generation = 0

  connect() {
    // Letters holding their turned face while the page is cached, or when
    // motion is reduced, are set back at once.
    const scope = scopeOf(this)
    scope.listen(document, "turbo:before-cache", () => this.#stop())
    scope.defer(onReducedMotionChange((reduced) => {
      if (reduced) this.#stop()
    }))
  }

  disconnect() {
    this.#stop()
    teardown(this)
  }

  async flip() {
    if (this.#running || prefersReducedMotion()) return
    this.#running = true
    const generation = ++this.#generation
    try {
      const { animate } = await loadEngine()
      if (generation !== this.#generation) return
      const chars = this.charTargets
      const rotation = ROTATIONS[this.directionValue] ?? ROTATIONS.right
      const origin = this.#origin(chars.length)
      // Each turn keeps its end on the letter when it lands (persist), so
      // the letter holds its second face until every turn has landed.
      this.#animations = chars.map((char, index) => track(animate(char, { transform: rotation }, {
        type: "spring",
        stiffness: this.stiffnessValue,
        damping: this.dampingValue,
        delay: (Math.abs(origin - index) * this.staggerValue) / 1000
      }), { element: char, properties: ["transform"], persist: true }))
      await Promise.all(this.#animations.map((animation) => animation.finished))
    } catch {
      // A stopped turn rejects; #stop has set the text at rest.
    } finally {
      if (generation === this.#generation) {
        this.#rest()
        this.#animations = []
        this.#running = false
      }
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

  // Every letter box back to its stylesheet geometry, together.
  #rest() {
    for (const char of this.charTargets) char.style.removeProperty("transform")
  }

  #stop() {
    this.#generation++
    for (const animation of this.#animations) release(animation)
    this.#rest()
    this.#animations = []
    this.#running = false
  }
}
