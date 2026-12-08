// Sets the loop's pace without moving it: speed (pixels per second, the
// original's unit) becomes the time one copy and its gap take to pass,
// measured again when the items resize, and the hover pace applies while
// the pointer is over the items. The marquee's own CSS animation keeps
// running; only its playback rate changes, so the items carry on from
// where they are at the new pace, as the original does, instead of
// jumping to the same fraction of a longer or shorter loop.
//
// Adapted from motion-primitives' infinite-slider (MIT, Copyright (c)
// 2024 ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { teardown } from "@poetry/controllers/helpers/scope"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { useMeasure } from "@poetry/controllers/behaviors/measure"

const TRACK = '[data-slot="marquee-track"]'

export default class extends Controller {
  static values = {
    speed: Number,
    speedOnHover: Number,
    duration: { type: Number, default: 40 },
    hoverDuration: Number,
    gap: { type: Number, default: 16 },
    vertical: Boolean
  }

  connect() {
    this.hovered = false
    const viewport = this.element.querySelector('[data-slot="marquee-viewport"]')
    const track = this.element.querySelector(TRACK)
    if (!viewport || !track) return

    useListen(this, viewport, "pointerenter", (event) => this.#hover(event, true))
    useListen(this, viewport, "pointerleave", (event) => this.#hover(event, false))
    // A loop that starts later (motion turned on, the pause control) takes the pace too.
    useListen(this, this.element, "animationstart", () => this.#pace())
    useMeasure(this, track, () => this.#pace())
  }

  disconnect() {
    teardown(this)
  }

  #hover(event, over) {
    if (event.pointerType === "touch") return
    this.hovered = over
    this.#pace()
  }

  // Seconds one loop should take now: a hover pace while hovered, else
  // speed over the distance one loop travels, else duration.
  #seconds(track) {
    const distance = (this.verticalValue ? track.offsetHeight : track.offsetWidth) + this.gapValue
    if (this.hovered && this.speedOnHoverValue > 0) return distance / this.speedOnHoverValue
    if (this.hovered && this.hoverDurationValue > 0) return this.hoverDurationValue
    if (this.speedValue > 0) return distance / this.speedValue
    return this.durationValue
  }

  #pace() {
    for (const track of this.element.querySelectorAll(TRACK)) {
      const seconds = this.#seconds(track)
      for (const animation of track.getAnimations()) {
        const rate = (animation.effect?.getTiming().duration / 1000) / seconds
        if (!Number.isFinite(rate) || rate <= 0) continue
        if (Math.abs(animation.playbackRate - rate) > 0.0001) animation.updatePlaybackRate(rate)
      }
    }
  }
}
