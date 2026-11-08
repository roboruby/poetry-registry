// Morphing popover: a trigger that morphs into its panel. Opening shows
// the panel (centred over the trigger) and grows it out of the trigger's
// box by translate and scale while it fades in, as the original's shared
// layoutId does; closing shrinks it back into the trigger before it hides.
// Escape, a press outside the panel and any control wired to #close close
// it; open and close are dispatched as the original's onOpenChange. The
// morph runs through poetry-motion's useAnimate, so reduced motion opens
// and closes at once; the Turbo cache gets the closed popover and a morph
// gets back what this controller wrote.
//
// Adapted from motion-primitives/morphing-popover (MIT, Copyright (c) 2024
// ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useEscape } from "@poetry/controllers/behaviors/escape"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"
import { setState } from "@poetry/controllers/helpers/state"
import { useAnimate } from "@poetry/motion/behaviors/animate"
import { loadEngine } from "@poetry/motion/load_engine"
import { prefersReducedMotion } from "@poetry/motion/policy"

// The original's spring (bounce 0.1, 0.4 s) as a duration and an easing.
const DURATION = 400
const FOCUSABLE = "[autofocus], textarea, input:not([type=hidden]), select, button, [href], [tabindex]:not([tabindex='-1'])"

export default class extends Controller {
  static targets = ["trigger", "control", "content"]
  static events = ["open", "close"]

  #isOpen = false
  #morph = null
  #refocus = false

  connect() {
    this.#isOpen = !this.contentTarget.hidden
    this.#reflect()
    useEscape(this, (event) => {
      if (!this.#isOpen) return
      event.preventDefault()
      this.close()
    })
    useListen(this, document, "pointerdown", (event) => this.#pressed(event))
    useListen(this, this.element, "turbo:morph-element", () => queueMicrotask(() => this.#reflect()))
    useBeforeCache(this, () => this.#rest())
    if (!prefersReducedMotion()) loadEngine().catch(() => {})
  }

  disconnect() {
    this.#stop()
    teardown(this)
  }

  /** Opens the popover: the panel grows out of the trigger. */
  open() {
    if (this.#isOpen) return
    this.#refocus = false

    const from = this.#box(this.triggerTarget)
    this.#isOpen = true
    this.#stop()
    this.#reflect()
    this.dispatch("open")
    this.#animate(from, null)
    this.#focusInside()
  }

  /**
   * Closes the popover: the panel shrinks back into the trigger, then hides.
   * Wire any control inside the panel to it.
   *
   * @param {Event} [event]
   */
  close(event) {
    if (!this.#isOpen) return

    const restore = !event || event.type !== "pointerdown"
    this.#isOpen = false
    this.#stop()
    this.dispatch("close")
    if (this.hasControlTarget) this.controlTarget.setAttribute("aria-expanded", "false")
    // The trigger stays invisible (unfocusable) until the shrink ends, so
    // focus goes back to it then.
    this.#refocus = restore && this.contentTarget.contains(document.activeElement) && this.hasControlTarget
    this.#animate(null, this.#box(this.triggerTarget))
    if (this.#morph === null) this.#returnFocus()
  }

  #pressed(event) {
    if (!this.#isOpen || this.contentTarget.contains(event.target)) return
    if (event.button > 0) return
    this.close(event)
  }

  // Animates the panel from `from` to `to`, a box in the viewport, or its
  // own box when null.
  #animate(from, to) {
    const panel = this.contentTarget
    const own = this.#box(panel)
    const shape = (box) => {
      if (!box) return { translate: "0px 0px", scale: "1 1", opacity: 1 }
      const sx = own.width ? box.width / own.width : 1
      const sy = own.height ? box.height / own.height : 1
      return { translate: `${box.left - own.left}px ${box.top - own.top}px`, scale: `${sx} ${sy}`, opacity: 0 }
    }
    const start = shape(from)
    const end = shape(to)
    // Fades in over the first half on the way out, out over the second on the way back.
    const opacity = end.opacity > start.opacity ? [start.opacity, end.opacity, end.opacity] : [start.opacity, start.opacity, end.opacity]
    const morph = useAnimate(this, panel, {
      transformOrigin: ["0 0", "0 0"], translate: [start.translate, end.translate], scale: [start.scale, end.scale], opacity
    }, { duration: DURATION, easing: "emphasized" })
    this.#morph = morph
    const done = () => this.#done(morph)
    morph.finished.then(done, done)
  }

  #done(morph) {
    if (this.#morph !== morph) return

    this.#morph = null
    if (!this.#isOpen) {
      this.#reflect()
      this.#returnFocus()
    }
  }

  #returnFocus() {
    if (!this.#refocus) return
    this.#refocus = false
    this.#reflect()
    // A frame later: the Button transitions visibility with everything
    // else, so at the instant the trigger shows it still computes hidden.
    requestAnimationFrame(() => {
      if (!this.#isOpen && this.hasControlTarget) this.controlTarget.focus({ preventScroll: true })
    })
  }

  #stop() {
    this.#morph?.stop()
    this.#morph = null
  }

  // Ends any morph and closes at once: what the Turbo cache keeps.
  #rest() {
    this.#stop()
    this.#isOpen = false
    this.#reflect()
  }

  // Writes the state; a closing panel stays shown until its morph ends.
  #reflect() {
    const shown = this.#isOpen || this.#morph !== null
    const state = shown ? "open" : "closed"
    setState(this.element, this.#isOpen ? "open" : "closed")
    setState(this.triggerTarget, state)
    setState(this.contentTarget, state)
    this.contentTarget.hidden = !shown
    if (this.hasControlTarget) this.controlTarget.setAttribute("aria-expanded", String(this.#isOpen))
  }

  #focusInside() {
    const target = this.contentTarget.querySelector(FOCUSABLE)
    if (target) target.focus({ preventScroll: true })
    else {
      this.contentTarget.tabIndex = -1
      this.contentTarget.focus({ preventScroll: true })
    }
  }

  #box(element) {
    const { left, top, width, height } = element.getBoundingClientRect()
    return { left, top, width, height }
  }
}
