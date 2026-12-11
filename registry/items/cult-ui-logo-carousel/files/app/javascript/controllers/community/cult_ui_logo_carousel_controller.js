// Logo carousel: each column of the board swaps the logo it shows. The
// server renders every column's whole list with only the first logo
// showing. One clock runs for the board; a column shows logo
// floor(((time + 200 ms x its place) % (2 s x its logos)) / 2 s), so every
// column changes every two seconds and the last column goes first, each
// column before it 200 ms later. A change is in two steps: the showing
// logo leaves (data-state="leaving", which the stylesheet plays), and when
// that has finished the next one is shown, which plays its entrance. The
// clock stands still off screen, in a hidden tab and under reduced motion,
// so the columns hold the logos they show.
//
// Adapted from cult-ui's logo-carousel (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// How long a column shows a logo (ms).
const CYCLE = 2000
// How much earlier each column than the one after it changes (ms).
const STAGGER = 200
// The clock's step (ms).
const TICK = 100
// The longest a step of the clock may count, so a stalled page does not jump.
const LONGEST_STEP = 250
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

export default class extends Controller {
  static targets = ["column"]

  #time = 0
  #last = 0
  #timer = null
  #onScreen = true
  #shown = []
  #busy = []
  #pending = false

  connect() {
    this.#shown = this.columnTargets.map(() => 0)
    this.#busy = this.columnTargets.map(() => false)
    this.#time = 0
    const scope = scopeOf(this)
    scope.listen(document, "visibilitychange", () => this.#sync())
    // A morph puts the server's first logos back: show the ones this has.
    scope.listen(this.element, "turbo:morph-element", () => this.#morphed())
    if (typeof IntersectionObserver === "function") {
      const observer = new IntersectionObserver((entries) => {
        this.#onScreen = entries[entries.length - 1].isIntersecting
        this.#sync()
      })
      observer.observe(this.element)
      scope.defer(() => observer.disconnect())
    }
    scope.defer(() => this.#stop())
    this.#sync()
  }

  disconnect() {
    teardown(this)
  }

  // Runs the clock only while the board can be seen.
  #sync() {
    if (this.#onScreen && !document.hidden) this.#start()
    else this.#stop()
  }

  #start() {
    if (this.#timer) return
    this.#last = performance.now()
    this.#timer = setInterval(() => this.#tick(), TICK)
  }

  #stop() {
    clearInterval(this.#timer)
    this.#timer = null
  }

  #tick() {
    const now = performance.now()
    const step = Math.min(now - this.#last, LONGEST_STEP)
    this.#last = now
    if (this.#reduced()) return
    this.#time += step
    this.columnTargets.forEach((column, place) => {
      if (this.#busy[place]) return
      const count = column.children.length
      const index = Math.floor(((this.#time + place * STAGGER) % (CYCLE * count)) / CYCLE)
      if (index !== this.#shown[place]) this.#change(place, index)
    })
  }

  // The showing logo leaves, then the next one shows.
  async #change(place, index) {
    const logos = Array.from(this.columnTargets[place].children)
    const leaving = logos[this.#shown[place]]
    if (!leaving) return
    this.#busy[place] = true
    leaving.setAttribute("data-state", "leaving")
    await new Promise((resolve) => requestAnimationFrame(resolve))
    if (typeof leaving.getAnimations === "function") {
      await Promise.allSettled(leaving.getAnimations().map((animation) => animation.finished))
    }
    this.#busy[place] = false
    if (!this.element.isConnected) return
    this.#shown[place] = index
    this.#settle(place)
  }

  // Shows only the logo this has for a column.
  #settle(place) {
    Array.from(this.columnTargets[place].children).forEach((logo, index) => {
      const hidden = index !== this.#shown[place]
      if (logo.hidden !== hidden) logo.hidden = hidden
      if (logo.hasAttribute("data-state")) logo.removeAttribute("data-state")
    })
  }

  #morphed() {
    if (this.#pending) return
    this.#pending = true
    queueMicrotask(() => {
      this.#pending = false
      this.columnTargets.forEach((_column, place) => this.#settle(place))
    })
  }

  // The page's motion setting: data-motion on <html> over the media query.
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
  }
}
