// The link preview's image fallback: a favicon that fails to load is hidden
// and the site's initial shown; an image that fails removes its frame. Also
// checks at connect, since an error can fire before the controller exists.
// Writes only on change, and re-applies on turbo:morph-element.
//
// Adapted from @assistant-ui/elements-link-preview (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-link-preview"

export default class extends Controller {
  connect() {
    this.check()
    this.onMorph = () => this.check()
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  check() {
    this.element.querySelectorAll("img").forEach((img) => {
      if (img.complete && img.naturalWidth === 0 && img.getAttribute("src")) this.fail(img)
    })
  }

  imageFailed(event) { this.fail(event.target) }
  faviconFailed(event) { this.fail(event.target) }

  fail(img) {
    if (img.dataset.slot === `${SLOT}-favicon`) {
      const initial = this.element.querySelector(`[data-slot="${SLOT}-site-initial"]`)
      if (initial && initial.hidden) initial.hidden = false
      if (!img.hidden) img.hidden = true
    } else {
      const frame = img.closest(`[data-slot="${SLOT}-image"]`)
      if (frame && !frame.hidden) frame.hidden = true
    }
  }
}
