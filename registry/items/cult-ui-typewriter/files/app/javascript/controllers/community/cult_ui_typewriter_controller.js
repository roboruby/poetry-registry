// Typewriter: types the base text once, then loops the texts, each typing
// in, holding, deleting and holding again, one every four seconds. The
// server renders the base text and the first text finished; with motion on
// the controller types them from nothing, driven by the clock so a slow
// frame never slows the typing. Reduced motion, teardown and the Turbo
// cache show the server's text and nothing types.
//
// Adapted from cult-ui's typewriter (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { onReducedMotionChange, prefersReducedMotion } from "@poetry/motion/policy"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// The base text types over one second; the loop's ramps and holds are one second each.
const SECOND = 1000
// How many characters the loop's count climbs to; a text shorter than that is typed early in the ramp.
const REACH = 60

// A cubic Bezier easing, solved for x by bisection.
function bezier(x1, y1, x2, y2) {
  const axis = (a, b, t) => 3 * a * (1 - t) ** 2 * t + 3 * b * (1 - t) * t ** 2 + t ** 3
  return (x) => {
    if (x <= 0) return 0
    if (x >= 1) return 1
    let low = 0
    let high = 1
    for (let i = 0; i < 24; i++) {
      const mid = (low + high) / 2
      if (axis(x1, x2, mid) < x) low = mid
      else high = mid
    }
    return axis(y1, y2, (low + high) / 2)
  }
}

const typing = bezier(0.42, 0, 0.58, 1)
const climbing = bezier(0.42, 0, 1, 1)

export default class extends Controller {
  static targets = ["display"]

  static values = {
    base: String,
    texts: Array,
    delay: { type: Number, default: 1 }
  }

  #frame = null
  #origin = 0
  #shown = null
  #server = ""

  connect() {
    this.#server = this.displayTarget.textContent
    scopeOf(this).listen(document, "turbo:before-cache", () => this.#rest())
    scopeOf(this).defer(onReducedMotionChange(() => this.#sync()))
    this.#sync()
  }

  disconnect() {
    this.#rest()
    teardown(this)
  }

  #sync() {
    if (prefersReducedMotion() || this.textsValue.length === 0) return this.#rest()
    if (this.#frame !== null) return
    this.#origin = performance.now()
    this.#frame = requestAnimationFrame((now) => this.#tick(now))
  }

  #rest() {
    if (this.#frame !== null) cancelAnimationFrame(this.#frame)
    this.#frame = null
    this.#write(this.#server)
  }

  #tick(now) {
    this.#frame = null
    if (prefersReducedMotion()) return this.#rest()
    this.#write(this.#textAt(now - this.#origin))
    this.#frame = requestAnimationFrame((next) => this.#tick(next))
  }

  // The line a given number of milliseconds after the page began.
  #textAt(elapsed) {
    const start = this.delayValue * SECOND
    const base = this.baseValue
    const typed = elapsed - start
    if (typed < SECOND) return base.slice(0, Math.round(typing(typed / SECOND) * base.length))

    const loop = typed - SECOND - (this.delayValue + 1) * SECOND
    if (loop < 0) return base
    const texts = this.textsValue
    const cycle = Math.floor(loop / (4 * SECOND))
    const within = (loop % (4 * SECOND)) / SECOND
    let count = 0
    if (within < 1) count = climbing(within) * REACH
    else if (within < 2) count = REACH
    else if (within < 3) count = climbing(3 - within) * REACH
    return base + texts[cycle % texts.length].slice(0, Math.round(count))
  }

  #write(text) {
    if (text === this.#shown) return
    this.#shown = text
    this.displayTarget.textContent = text
  }
}
