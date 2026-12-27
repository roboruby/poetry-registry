// Holds the element hidden (data-hidden) while it is off screen and lets
// the stylesheet's transition bring it in when it enters the viewport. With
// once it stays shown after the first reveal; otherwise it hides again on
// leaving. The server renders it shown, so without JavaScript or under
// reduced motion nothing is held. A morph puts the hold back; the Turbo
// cache and a disconnect get the finished state.
//
// Given the original's variants instead, the engine plays them: the
// element starts at its hidden variant, runs to its visible one when it
// enters (on the variant's own transition, else the transition value)
// and back when it leaves.
//
// Adapted from Motion-Primitives' in-view (MIT, Copyright (c) 2024 ibelick),
// https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { useInView } from "@poetry/controllers/behaviors/in_view"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"
import { loadEngine } from "@poetry/motion/load_engine"
import { track, release } from "@poetry/motion/policy"

// A transition's keys that order children rather than time this element.
const ORCHESTRATION = ["staggerChildren", "delayChildren", "staggerDirection", "when"]
// The engine's transform shorthands, which it writes into transform.
const TRANSFORMS = /^(x|y|z|scale[XYZ]?|rotate[XYZ]?|skew[XY]?|translate[XYZ]?|transformPerspective)$/

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static values = {
    once: { type: Boolean, default: false },
    margin: { type: String, default: "0px" },
    amount: { type: Number, default: 0 },
    variants: Object,
    transition: Object
  }

  #held = false
  #playing = null
  #shown = null

  connect() {
    if (reducedMotion()) return

    const variants = this.hasVariantsValue
    useInView(this, this.element, (inView) => (variants ? this.#play(inView) : this.#hold(!inView)), {
      once: this.onceValue,
      rootMargin: this.marginValue,
      threshold: this.amountValue
    })
    if (variants) return

    useListen(this, this.element, "turbo:morph-element", () => this.#reflect())
    useBeforeCache(this, () => this.element.removeAttribute("data-hidden"))
  }

  disconnect() {
    teardown(this)
    this.#hold(false)
    if (this.#playing) release(this.#playing)
    this.#playing = null
    this.#shown = null
  }

  #hold(held) {
    this.#held = held
    this.#reflect()
  }

  #reflect() {
    this.element.toggleAttribute("data-hidden", this.#held)
  }

  // Runs to the visible or hidden variant. The first time, the element
  // takes its hidden look at once (the original's initial), and runs in
  // from there if it is already on screen.
  async #play(inView) {
    const first = this.#shown === null
    if (!first && this.#shown === inView) return
    this.#shown = inView
    const { animate } = await loadEngine()
    if (this.#shown !== inView || !this.element.isConnected) return

    const { hidden = {}, visible = {} } = this.variantsValue
    if (first) this.#run(animate, this.#look(hidden), { duration: 0 })
    if (inView || !first) this.#run(animate, this.#look(inView ? visible : hidden), this.#timing(inView ? visible : hidden))
  }

  #run(animate, keyframes, transition) {
    const properties = [...new Set(Object.keys(keyframes).map((name) => (TRANSFORMS.test(name) ? "transform" : name)))]
    const previous = this.#playing
    this.#playing = track(animate(this.element, keyframes, transition), { element: this.element, properties, persist: true })
    previous?.stop()
  }

  #look({ transition, ...look }) {
    return look
  }

  // The variant's own transition, else the element's, as the original reads them.
  #timing(variant) {
    const timing = { ...(variant.transition || this.transitionValue) }
    for (const name of ORCHESTRATION) delete timing[name]
    return timing
  }
}
