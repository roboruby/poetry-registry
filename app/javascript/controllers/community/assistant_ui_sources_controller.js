// The source chip's browser work: a favicon that fails to load is replaced
// by the domain's letter, rendered by the server in a <template> beside it.
// An image that already failed before the controller connected never fires
// error, so connect checks it too (complete with no natural width).
//
// Adapted from assistant-ui's sources (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["icon", "fallback"]

  connect() {
    this.iconTargets.forEach((icon) => {
      if (icon.complete && icon.naturalWidth === 0) this.replace(icon)
    })
  }

  failed(event) {
    this.replace(event.target)
  }

  replace(icon) {
    if (!icon.isConnected || !this.hasFallbackTarget) return
    icon.replaceWith(this.fallbackTarget.content.cloneNode(true))
  }
}
