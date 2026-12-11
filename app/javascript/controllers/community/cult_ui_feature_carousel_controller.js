// Feature carousel: a card that steps through four features. Every three
// seconds, and on a press of the button over the card, the pills mark the
// steps before the next as done and the next as current at once; then the
// shown step's words and pictures go out (data-state="leaving", which the
// stylesheet plays) and, each part as soon as its own exit has finished,
// the next step's come in (the hidden attribute lifted, which replays
// their entrance). A press is ignored while the change the last press
// started is still coming in. Under reduced motion nothing plays, the step
// changes at once, and the timer leaves it where it is. A step a press
// brings in is read out; one the timer brings in is not. The pointer's
// place on the card is written as two custom properties for the glow
// behind it.
//
// Adapted from cult-ui's feature-carousel (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// How long a step shows before the timer moves on (ms).
const INTERVAL = 3000
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

export default class extends Controller {
  static targets = ["texts", "text", "media", "step"]

  #index = 0
  #timer = null
  #busy = false
  #turn = 0
  #pending = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "pointermove", (event) => this.#follow(event))
    // A morph puts the server's first step back: show this one again.
    scope.listen(this.element, "turbo:morph-element", () => this.#morphed())
    scope.defer(() => clearTimeout(this.#timer))
    this.#index = Math.max(0, this.stepTargets.findIndex((step) => step.getAttribute("data-state") === "current"))
    this.#busy = false
    this.#settle()
    this.#mark()
    this.#schedule()
  }

  disconnect() {
    this.#turn++
    teardown(this)
  }

  // The button over the card: the next step, and the wait starts over.
  next() {
    if (this.#busy) return
    this.#busy = true
    this.#schedule()
    this.#announce(true)
    this.#go().finally(() => {
      this.#busy = false
    })
  }

  // Waits a step's length, then moves on unless motion is reduced.
  #schedule() {
    clearTimeout(this.#timer)
    this.#timer = setTimeout(() => {
      if (!this.#reduced()) {
        this.#announce(false)
        this.#go()
      }
      this.#schedule()
    }, INTERVAL)
  }

  // Moves to the next step. Resolves once the new step's words and
  // pictures have come in, or once a later change has taken over.
  async #go() {
    const turn = ++this.#turn
    const from = this.#index
    const to = (from + 1) % this.stepTargets.length
    this.#index = to
    this.#settle(from)
    this.#mark()
    await Promise.all([this.#swap(this.textTargets, from, to, turn), this.#swap(this.mediaTargets, from, to, turn)])
  }

  // One part of the card: the shown one goes out, then the next comes in.
  async #swap(parts, from, to, turn) {
    const leaving = parts[from]
    const entering = parts[to]
    if (!leaving || !entering) return
    leaving.setAttribute("data-state", "leaving")
    await this.#played(leaving, true)
    if (turn !== this.#turn) return
    leaving.hidden = true
    leaving.removeAttribute("data-state")
    entering.hidden = false
    await this.#played(entering, false)
  }

  // Waits a frame, for the stylesheet to start what it plays, then for
  // the element's own animations (and its children's, with subtree) to end.
  async #played(element, subtree) {
    await new Promise((resolve) => requestAnimationFrame(resolve))
    if (typeof element.getAnimations !== "function") return
    await Promise.allSettled(element.getAnimations({ subtree }).map((animation) => animation.finished))
  }

  // Shows only the step +keep+ (the current one when not given): a change
  // still running ends where it was going.
  #settle(keep = this.#index) {
    for (const parts of [this.textTargets, this.mediaTargets]) {
      parts.forEach((part, index) => {
        const hidden = index !== keep
        if (part.hidden !== hidden) part.hidden = hidden
        if (part.hasAttribute("data-state")) part.removeAttribute("data-state")
      })
    }
  }

  // The pills: the steps before the current one are done.
  #mark() {
    this.stepTargets.forEach((step, index) => {
      const state = index < this.#index ? "completed" : index === this.#index ? "current" : "upcoming"
      if (step.getAttribute("data-state") !== state) step.setAttribute("data-state", state)
      if (index === this.#index) {
        if (step.getAttribute("aria-current") !== "step") step.setAttribute("aria-current", "step")
      } else if (step.hasAttribute("aria-current")) {
        step.removeAttribute("aria-current")
      }
    })
  }

  // Whether the words that come in next are read out.
  #announce(polite) {
    if (!this.hasTextsTarget) return
    const live = polite ? "polite" : "off"
    if (this.textsTarget.getAttribute("aria-live") !== live) this.textsTarget.setAttribute("aria-live", live)
  }

  // A morph's burst of elements, answered once.
  #morphed() {
    if (this.#pending) return
    this.#pending = true
    queueMicrotask(() => {
      this.#pending = false
      this.#turn++
      this.#settle()
      this.#mark()
    })
  }

  // The glow follows a mouse or a pen; a finger has no hover to show it.
  #follow(event) {
    if (event.pointerType === "touch") return
    const box = this.element.getBoundingClientRect()
    this.element.style.setProperty("--cult-ui-feature-carousel-x", `${event.clientX - box.left}px`)
    this.element.style.setProperty("--cult-ui-feature-carousel-y", `${event.clientY - box.top}px`)
  }

  // The page's motion setting: data-motion on <html> over the media query.
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
  }
}
