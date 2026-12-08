import { Controller } from "@hotwired/stimulus"
import { loadEngine } from "@poetry/motion/load_engine"
import { prefersReducedMotion, entranceAllowed, track, release } from "@poetry/motion/policy"

// A transition's keys that order the pieces rather than time the element.
const ORCHESTRATION = ["staggerChildren", "delayChildren", "staggerDirection", "when"]
// The engine's transform shorthands, which it writes into transform.
const TRANSFORMS = /^(x|y|z|scale[XYZ]?|rotate[XYZ]?|skew[XY]?|translate[XYZ]?|transformPerspective)$/
const PIECE = '[data-slot="motion-primitives-text-effect-segment"]'

// A variant's look without its transition.
const lookOf = ({ transition, ...look } = {}) => look
// Engine keyframes from one look to another: each property the target names
// runs from the source's value, or from where it is.
const keyframesOf = (from, to) => {
  const keyframes = {}
  for (const [name, value] of Object.entries(to)) {
    keyframes[name] = from[name] === undefined || Array.isArray(value) ? value : [from[name], value]
  }
  return keyframes
}
// A transition without its ordering keys, delayed by more seconds (a per-property transition included).
const timed = (transition = {}, seconds = 0) => {
  const result = {}
  for (const [name, value] of Object.entries(transition)) {
    if (ORCHESTRATION.includes(name)) continue
    result[name] = value && typeof value === "object" && !Array.isArray(value) ? { ...value, delay: (value.delay || 0) + seconds } : value
  }
  result.delay = (transition.delay || 0) + seconds
  return result
}

/**
 * The text effect's way out, and back in. The entrance is CSS and needs
 * no script. When shown turns false (a Turbo morph of trigger:, a host's
 * script writing the value, or a button's command) the pieces leave last
 * first, each to its preset's hidden look, and the element is hidden once
 * they have gone; when it turns true the element shows again and the
 * entrance plays over. Under reduced motion it hides and shows at once.
 * A button's command (commandfor this element) is --show, --hide or
 * --toggle. Each change dispatches
 * community--motion-primitives-text-effect:start and :complete with
 * { shown }.
 *
 * With the variants value (the original's variants and transitions, merged
 * by the server) the engine plays both ways instead: the container from
 * its hidden variant to its visible one, each piece from hidden to visible
 * a stagger after the one before (delayChildren first), and on the way
 * out each piece to its exit variant, last first.
 *
 * Adapted from motion-primitives/text-effect (MIT, Copyright (c) 2024 ibelick).
 */
export default class extends Controller {
  static values = { shown: { type: Boolean, default: true }, variants: Object }

  #change = 0
  #playing = []

  connect() {
    if (this.hasVariantsValue && this.shownValue && !prefersReducedMotion() && entranceAllowed()) this.#play(true)
  }

  disconnect() {
    this.#change += 1
    this.#stop()
  }

  /**
   * Plays the way out or the way in. The first call is for what the server rendered.
   *
   * @param {boolean} shown
   * @param {boolean | undefined} was
   * @returns {void}
   */
  shownValueChanged(shown, was) {
    if (was === undefined) return

    this.element.dataset.state = shown ? "shown" : "leaving"
    if (shown) this.element.hidden = false
    this.dispatch("start", { detail: { shown } })
    const settled = this.hasVariantsValue && !prefersReducedMotion() ? this.#play(shown) : this.#settled()
    settled.then((current) => {
      if (!current) return

      if (!shown) {
        this.element.hidden = true
        this.element.dataset.state = "hidden"
      }
      this.dispatch("complete", { detail: { shown } })
    })
  }

  /**
   * A button's command (commandfor this element): --show, --hide or --toggle.
   *
   * @param {CommandEvent} event
   * @returns {void}
   */
  command(event) {
    if (event.command === "--show") this.shownValue = true
    else if (event.command === "--hide") this.shownValue = false
    else if (event.command === "--toggle") this.shownValue = !this.shownValue
  }

  // Resolves once the pieces' animations have run, with whether this is
  // still the latest change. The animations start with the next frame.
  async #settled() {
    const change = ++this.#change
    await new Promise((resolve) => requestAnimationFrame(resolve))
    await Promise.allSettled(this.element.getAnimations({ subtree: true }).map((animation) => animation.finished))
    return change === this.#change
  }

  // The variants both ways: in, the container and every piece from hidden
  // to visible; out, every piece to its exit variant (hidden when it has
  // none), last first. Resolves with whether this is still the latest change.
  async #play(shown) {
    const change = ++this.#change
    // The pieces wait at their hidden look while the engine loads.
    if (shown) this.element.style.opacity = "0"
    const { animate } = await loadEngine()
    if (change !== this.#change) return false

    this.#stop()
    this.element.style.removeProperty("opacity")
    const { container = {}, item = {} } = this.variantsValue
    const pieces = [...this.element.querySelectorAll(PIECE)]
    const run = (element, keyframes, transition) => {
      if (Object.keys(keyframes).length === 0) return
      const properties = [...new Set(Object.keys(keyframes).map((name) => (TRANSFORMS.test(name) ? "transform" : name)))]
      this.#playing.push(track(animate(element, keyframes, transition), { element, properties, persist: true }))
    }
    const order = (shown ? container.visible : container.exit)?.transition || {}
    const stagger = order.staggerChildren || 0
    const first = shown ? order.delayChildren || 0 : 0
    const backwards = (order.staggerDirection || 1) < 0
    if (shown) run(this.element, keyframesOf(lookOf(container.hidden), lookOf(container.visible)), timed(container.visible?.transition))
    else run(this.element, lookOf(container.exit), timed(container.exit?.transition))
    pieces.forEach((piece, index) => {
      const delay = first + (backwards ? pieces.length - 1 - index : index) * stagger
      if (shown) run(piece, keyframesOf(lookOf(item.hidden), lookOf(item.visible)), timed(item.visible?.transition, delay))
      else run(piece, lookOf(item.exit || item.hidden), timed((item.exit || item.visible)?.transition, delay))
    })
    await Promise.allSettled(this.#playing.map((animation) => animation.finished))
    return change === this.#change
  }

  #stop() {
    for (const animation of this.#playing) release(animation)
    this.#playing = []
  }
}
