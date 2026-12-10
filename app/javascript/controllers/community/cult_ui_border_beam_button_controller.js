// Border beam button: starts and stops the beam. A command button naming
// the wrapper (commandfor: its id) with command "--play", "--pause" or
// "--toggle" sets data-active; the stylesheet fades the beam in or out,
// and data-fading keeps it moving while it fades. activate or deactivate
// is dispatched when the fade ends (at once when there is no fade, as
// under reduced motion). Every command button for the wrapper that carries
// aria-pressed is kept in step. While the wrapper is off screen the beam
// holds still (data-paused).
//
// Adapted from cult-ui's border-beam-button (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui, and the beam
// from border-beam 1.4.1 (MIT, Copyright (c) 2026 Jakub Antalik),
// https://github.com/Jakubantalik/Libraries.dev.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// The custom property the fade transitions.
const OPACITY = "--bbtn-opacity"
// How far past the viewport the beam keeps moving (px).
const MARGIN = "256px"

export default class extends Controller {
  static events = ["activate", "deactivate"]

  #fade = null

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#reflect())
    scope.listen(this.element, "transitionend", (event) => {
      if (event.target === this.element && event.propertyName === OPACITY) this.#settle()
    })
    if ("IntersectionObserver" in window) {
      const observer = new IntersectionObserver((entries) => {
        const entry = entries[entries.length - 1]
        this.element.toggleAttribute("data-paused", !entry.isIntersecting)
      }, { rootMargin: MARGIN })
      observer.observe(this.element)
      scope.defer(() => observer.disconnect())
    }
    this.#reflect()
  }

  disconnect() {
    this.#settle()
    this.element.removeAttribute("data-paused")
    teardown(this)
  }

  // Whether the beam is on (or fading in).
  get active() {
    return this.element.dataset.active === "true"
  }

  command(event) {
    if (event.command === "--play") this.#set(true)
    else if (event.command === "--pause") this.#set(false)
    else if (event.command === "--toggle") this.#set(!this.active)
  }

  #set(on) {
    if (on === this.active) return this.#reflect()
    this.#settle()
    this.element.dataset.active = String(on)
    this.element.toggleAttribute("data-fading", !on)
    this.#reflect()
    const ms = this.#duration()
    const timer = setTimeout(() => this.#settle(), ms + 100)
    this.#fade = { on, timer }
    if (ms === 0) this.#settle()
  }

  // The fade ended (or was cut short): the beam rests and says so.
  #settle() {
    if (!this.#fade) return
    const { on, timer } = this.#fade
    this.#fade = null
    clearTimeout(timer)
    this.element.removeAttribute("data-fading")
    this.dispatch(on ? "activate" : "deactivate")
  }

  // The fade's length as the stylesheet sets it now (0 under reduced motion).
  #duration() {
    const style = getComputedStyle(this.element)
    const seconds = (list) => list.split(",").map((value) => parseFloat(value) * (value.trim().endsWith("ms") ? 0.001 : 1) || 0)
    const total = seconds(style.transitionDuration).map((duration, index) => duration + (seconds(style.transitionDelay)[index] || 0))
    return Math.max(0, ...total) * 1000
  }

  // The command buttons for this wrapper that carry aria-pressed follow it.
  #reflect() {
    const id = this.element.id
    if (!id) return
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(id)}"][aria-pressed]`)) {
      button.setAttribute("aria-pressed", String(this.active))
    }
  }
}
