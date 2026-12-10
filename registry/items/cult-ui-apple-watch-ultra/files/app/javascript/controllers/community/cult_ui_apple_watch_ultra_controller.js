// Apple Watch Ultra: the watch's three controls. The server renders the
// time and every complication's reading; this controller writes which one
// the middle of the face shows (data-open and data-detail on the root,
// data-active on the reading and its complication), the screen's flash
// (data-flash) and the compass ring's turn (--cult-ui-apple-watch-ultra-turn
// on the root), and the item's stylesheet crossfades, turns and flashes
// from them.
//
// A complication shows its reading at once and the time comes back 2 s
// after the last press; the reading's key stays through the 200 ms fade
// out. The big number moves between the time's place and the reading's on
// a spring, both copies along the same path while they crossfade (not
// under reduced motion). The crown turns the ring 15 degrees a press, and
// the action button flashes the screen orange for 200 ms.
//
// Adapted from cult-ui's apple-watch-ultra (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// How long a reading stays after the last press, its fade out, and the flash.
const HOLD = 2000
const FADE = 200
const FLASH = 200
// Degrees a press of the crown turns the ring.
const STEP = 15
const TURN = "--cult-ui-apple-watch-ultra-turn"
// The number's spring (duration 0.34 and bounce 0.22: stiffness 722, damping
// 41.9), as script/spring_easing prints it.
const SPRING_DURATION = 309
const SPRING_EASING = "linear(0, 0.05, 0.166, 0.31, 0.457, 0.593, 0.709, 0.804, 0.877, 0.931, 0.968, 0.993, 1.008, 1.016, 1.02, 1.02, 1.018, 1.015, 1.012, 1.009, 1.007, 1.005, 1.003, 1.002, 1)"
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

export default class extends Controller {
  static targets = ["screen", "center", "clock", "reading", "figure", "complication"]

  #turn = 0
  #detail = null
  #open = false
  #flashing = false
  #holdTimer = null
  #fadeTimer = null
  #flashTimer = null

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    // A watch that leaves the page drops what its timers would have ended:
    // back, it shows the time and a dark screen. The ring keeps its turn.
    scope.defer(() => {
      clearTimeout(this.#holdTimer)
      clearTimeout(this.#fadeTimer)
      clearTimeout(this.#flashTimer)
      this.#open = false
      this.#detail = null
      this.#flashing = false
    })
    this.#render()
  }

  disconnect() {
    teardown(this)
  }

  // A complication's press: its reading, held 2 s from this press.
  show(event) {
    const key = event.currentTarget.getAttribute("data-complication")
    if (!key) return
    clearTimeout(this.#fadeTimer)
    clearTimeout(this.#holdTimer)
    this.#move(() => {
      this.#detail = key
      this.#open = true
    })
    this.#holdTimer = setTimeout(() => this.#close(), HOLD)
  }

  // The crown's press: the ring turns another 15 degrees.
  turn() {
    this.#turn += STEP
    this.#render()
  }

  // The action button's press: the screen flashes orange.
  flash() {
    clearTimeout(this.#flashTimer)
    this.#flashing = true
    this.#render()
    this.#flashTimer = setTimeout(() => {
      this.#flashing = false
      this.#render()
    }, FLASH)
  }

  /** The hold is over: the time comes back, and the key clears once the reading has faded. */
  #close() {
    this.#move(() => {
      this.#open = false
    })
    this.#fadeTimer = setTimeout(() => {
      this.#detail = null
      this.#render()
    }, FADE)
  }

  /**
   * Applies a change to what the middle of the face shows, and moves the
   * big number from where it was to where it lands: the one arriving
   * starts from the other's box, the one leaving goes to it.
   *
   * @param {() => void} change - the state change
   */
  #move(change) {
    const before = this.#number()
    const from = before && this.#box(before)
    change()
    this.#render()
    const after = this.#number()
    if (!before || !after || reducedMotion()) return
    const to = this.#box(after)
    if (before === after || !from.width || !to.width) return
    this.#fly(after, from, to, false)
    if (before.offsetParent) this.#fly(before, from, to, true)
  }

  /**
   * One copy of the number on the spring between two boxes, as a
   * translation and a scale about its middle.
   *
   * @param {HTMLElement} element - the copy
   * @param {{x: number, y: number, width: number, height: number}} from - where the number was
   * @param {{x: number, y: number, width: number, height: number}} to - where it lands
   * @param {boolean} leaving - whether this copy is the one leaving
   */
  #fly(element, from, to, leaving) {
    const x = from.x + from.width / 2 - (to.x + to.width / 2)
    const y = from.y + from.height / 2 - (to.y + to.height / 2)
    const away = leaving
      ? `translate(${-x}px, ${-y}px) scale(${to.width / from.width}, ${to.height / from.height})`
      : `translate(${x}px, ${y}px) scale(${from.width / to.width}, ${from.height / to.height})`
    for (const running of element.getAnimations()) running.cancel()
    const frames = leaving ? [{ transform: "none" }, { transform: away }] : [{ transform: away }, { transform: "none" }]
    element.animate(frames, { duration: SPRING_DURATION, easing: SPRING_EASING })
  }

  /**
   * The big number the middle of the face shows now: the time, or the
   * value of the reading shown.
   *
   * @returns {HTMLElement | undefined}
   */
  #number() {
    if (!this.#open || !this.#detail) return this.hasClockTarget ? this.clockTarget : undefined
    return this.figureTargets.find((figure) => figure.closest("[data-complication]")?.getAttribute("data-complication") === this.#detail)
  }

  /**
   * An element's box in the middle of the face, from its layout (offsets
   * leave out the crossfade's scale and any move still running).
   *
   * @param {HTMLElement} element - the element
   * @returns {{x: number, y: number, width: number, height: number}}
   */
  #box(element) {
    let x = 0
    let y = 0
    for (let node = element; node && node !== this.centerTarget; node = node.offsetParent) {
      x += node.offsetLeft
      y += node.offsetTop
    }
    return { x, y, width: element.offsetWidth, height: element.offsetHeight }
  }

  /** Writes the state where the stylesheet reads it, touching only what differs. */
  #render() {
    const shown = this.#open && this.#detail
    this.#write(this.element, "data-open", shown ? "" : null)
    this.#write(this.element, "data-detail", this.#detail)
    for (const element of [...this.complicationTargets, ...this.readingTargets]) {
      this.#write(element, "data-active", this.#detail && element.getAttribute("data-complication") === this.#detail ? "" : null)
    }
    if (this.hasScreenTarget) this.#write(this.screenTarget, "data-flash", this.#flashing ? "" : null)
    const turn = this.#turn ? `${this.#turn}deg` : ""
    if (this.element.style.getPropertyValue(TURN) === turn) return
    if (turn) this.element.style.setProperty(TURN, turn)
    else this.element.style.removeProperty(TURN)
  }

  /**
   * Sets an attribute to a value, or removes it for null, when it differs.
   *
   * @param {Element} element - the element
   * @param {string} name - the attribute
   * @param {string | null} value - its value, or null for none
   */
  #write(element, name, value) {
    if (value === null || value === undefined) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  /**
   * A morph puts the server's attributes back: write the state again.
   *
   * @param {Event} event - turbo:morph-element
   */
  #morphed(event) {
    if (event.target === this.element) this.#render()
  }
}

/**
 * Whether motion is reduced, as Poetry's motion policy decides it:
 * data-motion on <html> ("reduce" or "full") over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return window.matchMedia?.(REDUCE_QUERY).matches ?? false
}
