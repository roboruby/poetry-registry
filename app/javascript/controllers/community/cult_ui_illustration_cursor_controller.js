// Illustration cursor: the drift of a collaborator's cursor. The server
// renders the cursor in place; this moves its float element along two
// slow waves, one per axis, each with its own random phase, speed and
// amplitude picked on connect. The clock is elapsed time, so the drift is
// the same speed at any frame rate.
//
// The loop runs only while the cursor is on screen, the tab is visible and
// motion is not reduced (the visitor's setting, or data-motion on <html>,
// "reduce" or "full"); it carries on from where it stopped. A cursor that
// fades in after a delay starts drifting when the fade begins. At rest the
// float sits at translate(0, 0).
//
// Adapted from cult-ui's illustration-cursor (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
const REST = "translate(0px, 0px)"

/**
 * Whether motion is reduced: data-motion on <html> ("reduce" or "full")
 * over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return window.matchMedia?.(REDUCE_QUERY).matches ?? false
}

/**
 * A random number from low up to high.
 *
 * @param {number} low
 * @param {number} high
 * @returns {number}
 */
function between(low, high) {
  return low + Math.random() * (high - low)
}

export default class extends Controller {
  static targets = ["float"]

  #wave = null
  #time = 0
  #last = null
  #frame = null
  #visible = false
  #entered = true
  #written = null

  connect() {
    this.#wave = {
      phaseX: between(0, Math.PI * 2),
      phaseY: between(0, Math.PI * 2),
      speedX: between(0.55, 0.9),
      speedY: between(0.7, 1.05),
      ampX: between(3, 8),
      ampY: between(2, 6)
    }
    this.#time = 0
    this.#last = null
    this.#visible = false
    this.#written = null
    this.#entered = !this.floatTarget.getAnimations().some((animation) => animation.animationName?.includes("reveal"))
    const scope = scopeOf(this)
    scope.listen(document, "visibilitychange", () => this.#sync())
    scope.listen(this.element, "turbo:morph-element", () => this.#restore())
    scope.listen(this.element, "animationstart", () => {
      this.#entered = true
      this.#sync()
    })
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#sync())
    const page = new MutationObserver(() => this.#sync())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
    scope.defer(() => page.disconnect())
    useInView(this, this.element, (inView) => {
      this.#visible = inView
      this.#sync()
    })
    this.#sync()
  }

  disconnect() {
    teardown(this)
    this.#stop()
  }

  // One frame: the clock moves by the time since the last frame.
  #tick = (now) => {
    if (this.#last !== null) this.#time += (now - this.#last) / 1000
    this.#last = now
    const t = this.#time
    const { phaseX, phaseY, speedX, speedY, ampX, ampY } = this.#wave
    const x = Math.sin(t * speedX + phaseX) * ampX + Math.sin(t * speedX * 1.7 + phaseX * 0.5) * ampX * 0.3
    const y = Math.sin(t * speedY + phaseY) * ampY + Math.cos(t * speedY * 1.3 + phaseY * 0.7) * ampY * 0.25
    this.#place(`translate(${x}px, ${y}px)`)
    this.#frame = requestAnimationFrame(this.#tick)
  }

  /**
   * Starts the loop when it may run and stops it, at rest, when it may
   * not. A cursor still waiting to fade in has not entered yet.
   *
   * @returns {void}
   */
  #sync() {
    if (!this.hasFloatTarget) return
    const reduced = reducedMotion()
    if (!this.#entered) this.#entered = !this.#waiting()
    const run = this.#entered && this.#visible && !document.hidden && !reduced
    if (run && this.#frame === null) {
      this.#last = null
      this.#frame = requestAnimationFrame(this.#tick)
    } else if (!run) {
      this.#stop()
      if (reduced) this.#place(REST)
    }
  }

  // Whether the float still holds its fade-in, running or not yet begun.
  #waiting() {
    return this.floatTarget.getAnimations().some((animation) => animation.animationName?.includes("reveal"))
  }

  #stop() {
    if (this.#frame !== null) cancelAnimationFrame(this.#frame)
    this.#frame = null
  }

  // A morph puts the server's attributes back: write the transform again.
  #restore() {
    this.#written = null
    if (this.#frame === null) this.#place(REST)
  }

  #place(transform) {
    if (this.#written === transform) return
    this.#written = transform
    this.floatTarget.style.transform = transform
  }
}
