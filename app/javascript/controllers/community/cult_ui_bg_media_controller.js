// The Pause/Play button of a background video: it pauses or plays the
// video, and its label (Pause or Play) and name (Pause video or Play
// video), as the server wrote them, follow what the video is really doing, so a pause the browser
// makes shows too. Under reduced motion the video starts paused.
//
// Adapted from cult-ui's bg-media (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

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
  static targets = ["video", "toggle"]

  connect() {
    this.refresh = () => queueMicrotask(() => this.sync())
    document.addEventListener("turbo:morph-element", this.refresh)
    if (this.hasVideoTarget && reducedMotion()) this.videoTarget.pause()
    this.sync()
  }

  disconnect() {
    document.removeEventListener("turbo:morph-element", this.refresh)
  }

  toggle(event) {
    event?.preventDefault()
    if (!this.hasVideoTarget) return
    const video = this.videoTarget
    if (video.paused) {
      video.play().catch(() => {})
    } else {
      video.pause()
    }
  }

  // Shows the video's state on the button, writing only what changed.
  sync() {
    if (!this.hasVideoTarget || !this.hasToggleTarget) return
    const playing = !this.videoTarget.paused
    const button = this.toggleTarget
    const words = button.dataset
    const label = (playing ? words.cultUiBgMediaPause : words.cultUiBgMediaPlay) ?? ""
    const name = (playing ? words.cultUiBgMediaPauseVideo : words.cultUiBgMediaPlayVideo) ?? ""
    if (button.textContent !== label) button.textContent = label
    if (button.getAttribute("aria-label") !== name) button.setAttribute("aria-label", name)
  }
}
