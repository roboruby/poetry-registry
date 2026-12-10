// Holds the circuit board's traces still under reduced motion. The pulses
// and dots run on SVG animation elements, which no stylesheet can stop, so
// while motion is reduced the controller pauses the board's own timeline at
// one moment (each pulse part way along its trace, each dot on its way) and
// lets it run again once motion is allowed.
//
// Adapted from cult-ui's circuit-board (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

// The moment the still board shows, in seconds of its timeline: the
// two-second pulses sit midway along their traces.
const STILL_AT = 1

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

export default class extends Controller {
  static targets = ["svg"]

  connect() {
    this.sync = () => this.hold()
    this.reduceQuery = window.matchMedia?.(REDUCE_QUERY) ?? null
    this.reduceQuery?.addEventListener?.("change", this.sync)
    this.motionObserver = new MutationObserver(this.sync)
    this.motionObserver.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
    this.element.addEventListener("turbo:morph-element", this.sync)
    this.hold()
  }

  disconnect() {
    this.reduceQuery?.removeEventListener?.("change", this.sync)
    this.motionObserver?.disconnect()
    this.element.removeEventListener("turbo:morph-element", this.sync)
  }

  // Pauses or runs the board's timeline, touching it only when that changes.
  hold() {
    if (!this.hasSvgTarget) return
    const board = this.svgTarget
    const reduced = reducedMotion()
    if (reduced === board.animationsPaused()) return
    if (reduced) {
      board.pauseAnimations()
      board.setCurrentTime(STILL_AT)
    } else {
      board.unpauseAnimations()
    }
  }
}
