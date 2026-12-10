// Hides an avatar's photo when it fails to load, so the layer under it
// shows: the second photo, then the initials or the silhouette. Chrome
// paints a failed image's broken-image glyph and a grey border over what
// lies beneath it, so a failed photo cannot stay in place. A photo that
// failed before the controller connected is found on connect, and one a
// morph shows again is hidden again. Only an avatar with a photo is wired.
//
// Adapted from Astryx's Avatar (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: the fallback chain in
// packages/core/src/Avatar/Avatar.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.onFailure = (event) => this.hideFailed(event)
    this.onMorph = () => this.hideBroken()
    // A failed load's error event does not bubble; the capture phase sees it.
    this.element.addEventListener("error", this.onFailure, true)
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.hideBroken()
  }

  disconnect() {
    this.element.removeEventListener("error", this.onFailure, true)
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  /** Hides the photo whose load just failed. */
  hideFailed(event) {
    if (event.target instanceof HTMLImageElement) event.target.hidden = true
  }

  /** Hides each photo that has already finished loading and failed. */
  hideBroken() {
    for (const image of this.element.querySelectorAll("img")) {
      if (!image.complete || image.hidden) continue
      image.decode().catch(() => {
        if (image.complete && image.naturalWidth === 0) image.hidden = true
      })
    }
  }
}
