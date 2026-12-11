// Feature sticky section: the browser half. The server renders the list with
// the active trigger marked; this keeps the mark on the panel most in view as
// the page scrolls. An observer reads each panel's visible ratio (thresholds
// 0, 0.1 ... 1), keeps the last one it saw for each, and marks the panel with
// the highest ratio above zero. A click on a trigger marks its section at
// once, scrolls its panel to the top of the window (smoothly, at once under
// reduced motion) and keeps the observer from choosing for 800 ms so the mark
// does not hop through the sections on the way (it goes on reading the ratios). Each change dispatches
// change with the index.
//
// Adapted from cult-ui's feature-sticky-section (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const HOLD = 800
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

export default class extends Controller {
  static targets = ["trigger", "panel"]
  static events = ["change"]
  static values = { value: Number }

  #active = 0
  #ratios = new Map()
  #holdUntil = 0
  #observer = null
  #reapply = (event) => {
    if (event.target === this.element) queueMicrotask(() => this.#reflect())
  }

  connect() {
    this.#active = this.valueValue
    this.#ratios.clear()
    this.#holdUntil = 0
    this.element.addEventListener("turbo:morph-element", this.#reapply)
    this.#observer = new IntersectionObserver((entries) => this.#observe(entries), {
      threshold: [0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1]
    })
    for (const panel of this.panelTargets) this.#observer.observe(panel)
  }

  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
  }

  // A trigger's click: mark its section and bring its panel to the top.
  show(event) {
    const index = this.triggerTargets.indexOf(event.currentTarget)
    const panel = this.panelTargets[index]
    if (!panel) return

    this.#set(index)
    this.#holdUntil = performance.now() + HOLD
    panel.scrollIntoView({ behavior: this.#reduced() ? "auto" : "smooth", block: "start" })
  }

  #observe(entries) {
    for (const entry of entries) {
      const index = this.panelTargets.indexOf(entry.target)
      if (index >= 0) this.#ratios.set(index, entry.intersectionRatio)
    }
    // The ratios stay current while a click holds the mark, so the choice afterwards is not made on stale ones.
    if (performance.now() < this.#holdUntil) return

    let best = 0
    let bestRatio = -1
    for (const [index, ratio] of this.#ratios) {
      if (ratio > bestRatio) {
        bestRatio = ratio
        best = index
      }
    }
    if (bestRatio > 0) this.#set(best)
  }

  #set(index) {
    if (index === this.#active) return

    this.#active = index
    this.#reflect()
    this.dispatch("change", { detail: { index } })
  }

  // Marks the active trigger and its item; writes only what changes.
  #reflect() {
    this.triggerTargets.forEach((trigger, index) => {
      const on = index === this.#active
      const state = on ? "active" : "inactive"
      if (trigger.dataset.state !== state) trigger.dataset.state = state
      if (trigger.parentElement && trigger.parentElement.dataset.state !== state) trigger.parentElement.dataset.state = state
      if (on) {
        if (trigger.getAttribute("aria-current") !== "true") trigger.setAttribute("aria-current", "true")
      } else if (trigger.hasAttribute("aria-current")) {
        trigger.removeAttribute("aria-current")
      }
    })
  }

  // The motion policy: data-motion on the page over the media query.
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
  }
}
