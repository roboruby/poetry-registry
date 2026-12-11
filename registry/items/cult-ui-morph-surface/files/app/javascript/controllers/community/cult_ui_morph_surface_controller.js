// Morph surface: a bar that morphs into a small feedback form. The server
// renders the state (data-open on the root, the bar's trigger
// aria-expanded, the bar inert under the open form), and the stylesheet
// springs the surface's size and corners and fades the form from it. This
// moves the state: a click on the closed surface (or Enter on its trigger)
// opens it and focuses the field; Escape in the field, a press that starts
// and ends outside the surface, or a send closes it, and focus that was in
// the form goes back to the trigger. A button with commandfor: the root's
// id and command "--toggle", "--open" or "--close" moves it too, and every
// such button carries aria-expanded. The dot is two elements, one in the
// bar and one in the form's corner: the one the new state shows travels in
// from where the other was drawn (FLIP, with WAAPI on translate and scale,
// on a spring), so a change mid-travel starts from the drawn dot.
//
// Cmd+Enter in the field presses the send button, so a blank field is
// refused by the form. A send dispatches submit (detail.message),
// cancelable: cancelling it keeps the post back. With a url the post goes
// (a Turbo form submission) and success follows its answer; without one
// the post is held back and success follows at once. Success closes the
// surface, shows the check in the bar's dot for 1.5 s and dispatches
// success; open and close follow every change. The field is emptied each
// time the surface opens, as the form is new each time in the original.
// The speed value divides every stiffness; when it is not 1 the springs
// are worked out here and written as the custom properties the stylesheet
// reads. Under reduced motion (the visitor's setting, or
// data-motion="reduce" on <html> unless data-motion="full") everything
// lands at once. A Turbo morph puts the server's state back, which is the
// server's word.
//
// Adapted from cult-ui's morph-surface (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// The springs at speed 1: stiffness, damping and mass.
const SURFACE = [550, 45, 0.7]
const DOT = [350, 35, 1]
const CHECK = [500, 22, 1]
// How long the check stays after a send (ms).
const SUCCESS_MS = 1500
const PROPERTY = "--cult-ui-morph-surface-"
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// Springs worked out once per page, by settings and speed.
const SPRINGS = new Map()

/**
 * Whether motion is reduced, as Poetry's motion policy decides it:
 * data-motion on <html> ("reduce" or "full") over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
}

/**
 * A spring as a CSS easing: the time it takes to settle within a
 * thousandth of its travel, and a linear() curve that follows it there.
 *
 * @param {number[]} settings - stiffness, damping and mass at speed 1
 * @param {number} speed - what the stiffness is divided by
 * @returns {{ duration: number, easing: string }} milliseconds, and the curve
 */
function spring(settings, speed) {
  const key = `${settings.join(" ")} ${speed}`
  if (!SPRINGS.has(key)) SPRINGS.set(key, settle(settings, speed))
  return SPRINGS.get(key)
}

/**
 * Works a spring out: see spring().
 *
 * @param {number[]} settings - stiffness, damping and mass at speed 1
 * @param {number} speed - what the stiffness is divided by
 * @returns {{ duration: number, easing: string }}
 */
function settle([stiffness, damping, mass], speed) {
  const tension = stiffness / speed
  const natural = Math.sqrt(tension / mass)
  const ratio = damping / (2 * Math.sqrt(tension * mass))
  const at = (seconds) => {
    if (ratio < 1) {
      const damped = natural * Math.sqrt(1 - ratio ** 2)
      return 1 - Math.exp(-ratio * natural * seconds) *
        (Math.cos(damped * seconds) + (ratio * natural / damped) * Math.sin(damped * seconds))
    }
    if (ratio === 1) return 1 - Math.exp(-natural * seconds) * (1 + natural * seconds)
    const slow = -natural * (ratio - Math.sqrt(ratio ** 2 - 1))
    const fast = -natural * (ratio + Math.sqrt(ratio ** 2 - 1))
    return 1 - (fast * Math.exp(slow * seconds) - slow * Math.exp(fast * seconds)) / (fast - slow)
  }
  const step = 0.0005
  let last = 0
  for (let tick = 0; tick <= 20000; tick++) {
    if (Math.abs(1 - at(tick * step)) > 0.001) last = tick
  }
  const settled = last * step + step
  const stops = []
  for (let index = 0; index <= 32; index++) stops.push(Math.round(at((settled * index) / 32) * 1000) / 1000)
  stops[32] = 1
  return { duration: Math.round(settled * 1000), easing: `linear(${stops.join(", ")})` }
}

/**
 * Sets an attribute only when it changes.
 *
 * @param {Element} element
 * @param {string} name
 * @param {string} value
 * @returns {void}
 */
function write(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}

/** The surface: its state, the dot's travel, the send and the check. */
export default class extends Controller {
  static targets = ["panel", "dock", "dot", "trigger", "form", "field", "submit", "formDot"]
  static events = ["open", "close", "submit", "success"]

  static values = {
    // Whether the surface is open; the server renders it, this keeps it.
    open: Boolean,
    // Divides every spring's stiffness.
    speed: { type: Number, default: 1 },
    // Whether the form posts to a url.
    post: Boolean
  }

  #booted = false
  #shown = false
  #success = false
  #successTimer = null
  #pressedOutside = false
  #travel = null
  #springs = null
  #morphQueued = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(document, "pointerdown", (event) => this.#press(event))
    scope.listen(document, "click", (event) => this.#release(event))
    scope.listen(document, "touchend", (event) => this.#release(event))
    scope.defer(() => this.#stop())
    this.#tune()
    this.#shown = this.openValue
    this.#apply()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  /** A script or a morph changed the state. */
  openValueChanged(open) {
    if (this.#booted && open !== this.#shown) this.#move(open)
  }

  /** A script or a morph changed the speed. */
  speedValueChanged() {
    if (this.#booted) this.#tune()
  }

  /** A click on the closed surface, its trigger's included: it opens and the field takes focus. */
  open() {
    if (!this.#shown) this.#set(true, { focus: true })
  }

  /**
   * A button's command: --toggle, --open or --close.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command === "--toggle") this.#set(!this.#shown)
    else if (event.command === "--open") this.#set(true)
    else if (event.command === "--close") this.#set(false)
  }

  /**
   * Escape closes; Cmd+Enter presses send, so a blank field is refused by
   * the form. A key another handler took, or one that ends an input
   * method's composition, is left alone.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.defaultPrevented || event.isComposing) return
    if (event.key === "Escape") {
      this.#set(false)
    } else if (event.key === "Enter" && event.metaKey) {
      event.preventDefault()
      this.submitTarget.click()
    }
  }

  /**
   * The form is sending: dispatches submit, cancelable. Without a url the
   * post is held back and the send succeeds at once.
   *
   * @param {SubmitEvent} event
   */
  submit(event) {
    const sent = this.dispatch("submit", { detail: { message: this.fieldTarget.value }, cancelable: true })
    if (sent.defaultPrevented) {
      event.preventDefault()
      return
    }
    if (this.postValue) return
    event.preventDefault()
    this.#succeed()
  }

  /**
   * The post has its answer: a successful one is a send.
   *
   * @param {CustomEvent} event - turbo:submit-end
   */
  posted(event) {
    if (event.detail?.success) this.#succeed()
  }

  /**
   * A morph put the server's attributes back, on the root or anything in
   * it: once the burst has passed, the server's state stands.
   */
  morphed() {
    if (this.#morphQueued) return
    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      if (!this.#booted) return
      this.#tune()
      if (this.openValue !== this.#shown) this.#move(this.openValue)
      else this.#apply()
    })
  }

  /**
   * Opens or closes, writing the value the page reads.
   *
   * @param {boolean} open
   * @param {{ focus?: boolean }} [options] - focus: the field takes focus
   */
  #set(open, { focus = false } = {}) {
    if (open === this.#shown) return
    this.openValue = open
    this.#move(open, { focus })
  }

  /**
   * Shows the new state: the dot travels from where it is drawn, the
   * field is emptied when it opens, and focus in the form goes back to
   * the trigger when it closes.
   *
   * @param {boolean} open
   * @param {{ focus?: boolean }} [options]
   */
  #move(open, { focus = false } = {}) {
    const returning = !open && this.formTarget.contains(document.activeElement)
    const from = this.#moving() ? this.#dotOf(this.#shown).getBoundingClientRect() : null
    this.#travel?.cancel()
    this.#travel = null
    if (open) this.fieldTarget.value = this.fieldTarget.defaultValue
    this.#shown = open
    this.#apply()
    if (from) this.#fly(from)
    if (focus) this.fieldTarget.focus({ preventScroll: true })
    if (returning) this.triggerTarget.focus({ preventScroll: true })
    this.dispatch(open ? "open" : "close")
  }

  /**
   * The dot a state shows: the form's while open, the bar's while closed.
   *
   * @param {boolean} open
   * @returns {HTMLElement}
   */
  #dotOf(open) {
    return open ? this.formDotTarget : this.dotTarget
  }

  /**
   * Moves the shown dot in from a drawn box on the dot's spring: its
   * centre from that box's, its size from that box's width.
   *
   * @param {DOMRect} from
   */
  #fly(from) {
    const dot = this.#dotOf(this.#shown)
    const to = dot.getBoundingClientRect()
    if (!from.width || !to.width) return
    const dx = from.left + from.width / 2 - (to.left + to.width / 2)
    const dy = from.top + from.height / 2 - (to.top + to.height / 2)
    const scale = from.width / to.width
    if (Math.abs(dx) < 0.5 && Math.abs(dy) < 0.5 && Math.abs(scale - 1) < 0.01) return
    const { duration, easing } = this.#springs.dot
    this.#travel = dot.animate(
      [{ translate: `${dx}px ${dy}px`, scale: String(scale) }, { translate: "0px 0px", scale: "1" }],
      { duration, easing }
    )
  }

  /** A send went: the surface closes and the check shows for 1.5 s. */
  #succeed() {
    this.#set(false)
    this.#success = true
    clearTimeout(this.#successTimer)
    this.#successTimer = setTimeout(() => {
      this.#successTimer = null
      this.#success = false
      if (this.#booted) this.#apply()
    }, SUCCESS_MS)
    this.#apply()
    this.dispatch("success")
  }

  /** Writes the state where the stylesheet and assistive technology read it. */
  #apply() {
    const open = this.#shown
    write(this.element, "data-open", String(open))
    write(this.element, "data-success", String(this.#success))
    if (this.dockTarget.inert !== open) this.dockTarget.inert = open
    write(this.triggerTarget, "aria-expanded", String(open))
    for (const button of this.#commanders()) write(button, "aria-expanded", String(open))
  }

  /**
   * The buttons that command the surface by its id.
   *
   * @returns {Element[]}
   */
  #commanders() {
    const id = this.element.id
    return id ? Array.from(document.querySelectorAll(`[commandfor="${CSS.escape(id)}"]`)) : []
  }

  /** Works out the springs for the speed, and hands the stylesheet those it reads. */
  #tune() {
    const speed = this.speedValue > 0 ? this.speedValue : 1
    this.#springs = { surface: spring(SURFACE, speed), dot: spring(DOT, speed), check: spring(CHECK, speed) }
    const style = this.element.style
    for (const name of ["surface", "check"]) {
      const { duration, easing } = this.#springs[name]
      const given = speed === 1 ? { duration: "", easing: "" } : { duration: `${duration}ms`, easing }
      for (const [key, value] of [[`${PROPERTY}${name}-duration`, given.duration], [`${PROPERTY}${name}-spring`, given.easing]]) {
        if (style.getPropertyValue(key) === value) continue
        if (value) style.setProperty(key, value)
        else style.removeProperty(key)
      }
    }
  }

  /**
   * A press anywhere: notes whether it started outside an open surface.
   *
   * @param {PointerEvent} event
   */
  #press(event) {
    this.#pressedOutside = this.#shown && this.#outside(event)
  }

  /**
   * A click or a touch's end: closes when the press started outside and
   * it ends outside too.
   *
   * @param {Event} event
   */
  #release(event) {
    if (this.#pressedOutside && this.#shown && this.#outside(event)) this.#set(false)
    this.#pressedOutside = false
  }

  /**
   * Whether an event happened outside the surface. A button that commands
   * the surface is not outside: its command moves it.
   *
   * @param {Event} event
   * @returns {boolean}
   */
  #outside(event) {
    if (!(event.target instanceof Node) || !event.target.isConnected) return false
    const path = event.composedPath()
    if (path.includes(this.panelTarget)) return false
    const id = this.element.id
    return !(id && path.some((node) => node instanceof Element && node.getAttribute("commandfor") === id))
  }

  /**
   * Whether the dot travels: motion is on and the browser animates.
   *
   * @returns {boolean}
   */
  #moving() {
    return !reducedMotion() && typeof Element.prototype.animate === "function"
  }

  /** Stops the dot and the check's timer. */
  #stop() {
    this.#travel?.cancel()
    this.#travel = null
    clearTimeout(this.#successTimer)
    this.#successTimer = null
  }
}
