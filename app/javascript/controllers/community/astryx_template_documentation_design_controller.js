// The documentation design block's browser work, nothing the server owns.
// On connect it marks the block ready, which shows each code block's copy
// button: it needs script, so a page without it shows no button that does
// nothing. The three demo actions of each example card stamp their toast
// from the block's templates; a repeat stacks another, as the original's
// toast carries no unique id. A Turbo morph puts the server's markup back,
// so the mark is written again after one. The tabs, the outline and the
// code blocks are their own components' work.
//
// Adapted from Astryx's template-documentation-design (MIT, Copyright
// (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const READY = "data-astryx-template-documentation-design-ready"

export default class extends Controller {
  static values = { id: String }

  connect() {
    this.#markReady()
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#markReady()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  /** A demo action (its kind is the button's param): its toast. */
  toast(event) {
    const kind = event.params.kind
    if (!kind) return
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${kind}`, toaster: null } }))
  }

  #markReady() {
    if (!this.element.hasAttribute(READY)) this.element.setAttribute(READY, "")
  }
}
