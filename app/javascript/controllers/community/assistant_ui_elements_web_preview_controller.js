// Local state at once for the web preview: submitting the reload form sets
// the root's data-loading to "true" and the content's aria-hidden, so the
// shimmer shows before the server answers. A failed submit puts the server's
// state back; the host's reply (a replace or morph with loading: false) ends
// the load, and a morph re-syncs aria-hidden to data-loading.
//
// Adapted from @assistant-ui/elements-web-preview (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const RELOAD = '[data-slot="assistant-ui-elements-web-preview-reload"]'

export default class extends Controller {
  static targets = ["content"]

  submitted(event) {
    if (!this.#reloadForm(event.target)) return
    this.previous = this.element.dataset.loading
    this.#apply("true")
  }

  settled(event) {
    if (!this.#reloadForm(event.target) || this.previous === undefined) return
    const failed = event.detail && event.detail.success === false
    if (failed) this.#apply(this.previous)
    this.previous = undefined
  }

  morphed(event) {
    if (event.target !== this.element) return
    this.previous = undefined
    this.#apply(this.element.dataset.loading)
  }

  #reloadForm(node) {
    return node instanceof HTMLFormElement && node.querySelector(RELOAD) !== null
  }

  #apply(value) {
    if (this.element.dataset.loading !== value) this.element.dataset.loading = value
    if (this.hasContentTarget && this.contentTarget.getAttribute("aria-hidden") !== value) {
      this.contentTarget.setAttribute("aria-hidden", value)
    }
  }
}
