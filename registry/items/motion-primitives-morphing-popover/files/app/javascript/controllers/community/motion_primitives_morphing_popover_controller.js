// Morphing popover: a trigger that morphs into its panel. Opening shows
// the panel (centred over the trigger) and grows it out of the trigger's
// box by translate and scale while it fades in, as the original's shared
// layoutId does; closing shrinks it back into the trigger before it hides.
// A piece the trigger and the panel both mark as shared (the same
// data-slot) travels between its two places meanwhile, as the original
// demo's second shared piece takes the trigger's words to the placeholder: a
// copy flies over both, fixed to the viewport, while the two wait hidden.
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
const SETTLE = 2000
const FOCUSABLE = "[autofocus], textarea, input:not([type=hidden]), select, button, [href], [tabindex]:not([tabindex='-1'])"

export default class extends Controller {
  static targets = ["trigger", "control", "content", "shared"]
  static events = ["open", "close"]

  #isOpen = false
  #morph = null
  #refocus = false
  #returning = 0
  #flights = []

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
    this.#returning++

    const from = this.#box(this.triggerTarget)
    this.#isOpen = true
    this.#stop()
    this.#reflect()
    this.dispatch("open")
    const flights = this.#pairs(this.triggerTarget, this.contentTarget)
    this.#animate(from, null)
    this.#fly(flights)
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
    const flights = this.#pairs(this.contentTarget, this.triggerTarget)
    this.#animate(null, this.#box(this.triggerTarget))
    this.#fly(flights)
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

  // Focuses the trigger on the first frame it is visible again: its
  // visibility transitions with the morph, so a focus() while it still
  // computes hidden does nothing. Gives up when the popover opens again,
  // when focus went elsewhere outside the panel, or after SETTLE.
  #returnFocus() {
    if (!this.#refocus) return
    this.#refocus = false
    this.#reflect()
    const turn = ++this.#returning
    const until = performance.now() + SETTLE
    const step = () => {
      if (turn !== this.#returning || this.#isOpen || !this.hasControlTarget || performance.now() > until) return
      const trigger = this.controlTarget
      const active = document.activeElement
      if (active === trigger || (active && active !== document.body && !this.contentTarget.contains(active))) return
      if (trigger.checkVisibility({ visibilityProperty: true })) {
        trigger.focus({ preventScroll: true })
        return
      }
      requestAnimationFrame(step)
    }
    requestAnimationFrame(step)
  }

  // Each shared piece of `from` with its match in `to`, and where each is
  // now: the panel at rest, before its morph moves it.
  #pairs(from, to) {
    if (prefersReducedMotion()) return []
    return this.sharedTargets.filter((piece) => from.contains(piece)).flatMap((piece) => {
      const match = this.sharedTargets.find((other) => to.contains(other) && other.dataset.slot === piece.dataset.slot)
      return match ? [{ from: piece, to: match, start: this.#box(piece), end: this.#box(match) }] : []
    })
  }

  // Flies a copy of each piece from its place to its match's, on the
  // morph's timing, its colour turning to the match's; both real pieces
  // wait hidden until it lands.
  #fly(pairs) {
    this.#flights = pairs.map(({ from, to, start, end }) => {
      const look = getComputedStyle(from)
      const copy = from.cloneNode(true)
      copy.removeAttribute("data-slot")
      copy.removeAttribute(`data-${this.identifier}-target`)
      copy.setAttribute("aria-hidden", "true")
      Object.assign(copy.style, {
        position: "fixed", left: `${start.left}px`, top: `${start.top}px`, width: `${start.width}px`,
        height: `${start.height}px`, margin: "0", zIndex: "60", pointerEvents: "none", whiteSpace: "nowrap",
        fontFamily: look.fontFamily, fontSize: look.fontSize, fontWeight: look.fontWeight,
        lineHeight: look.lineHeight, letterSpacing: look.letterSpacing, color: look.color
      })
      document.body.append(copy)
      from.style.visibility = "hidden"
      to.style.visibility = "hidden"
      const flight = useAnimate(this, copy, {
        transformOrigin: ["0 0", "0 0"],
        translate: ["0px 0px", `${end.left - start.left}px ${end.top - start.top}px`],
        scale: ["1 1", `${start.width ? end.width / start.width : 1} ${start.height ? end.height / start.height : 1}`],
        color: [look.color, getComputedStyle(to).color]
      }, { duration: DURATION, easing: "emphasized" })
      return { copy, from, to, flight }
    })
    const flights = this.#flights
    Promise.all(flights.map(({ flight }) => flight.finished)).finally(() => {
      if (this.#flights === flights) this.#land()
    })
  }

  // Ends the flights: the copies go and the real pieces show.
  #land() {
    const flights = this.#flights
    this.#flights = []
    for (const { copy, from, to, flight } of flights) {
      flight.stop()
      copy.remove()
      from.style.visibility = ""
      to.style.visibility = ""
    }
  }

  #stop() {
    this.#land()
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
