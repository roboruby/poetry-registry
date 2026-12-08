// Tells the host which phrase shows: each time the loop turns it
// dispatches community--motion-primitives-text-loop:change with
// { index }, the original's onIndexChange. The loop itself is
// poetry-motion's word rotate, which moves data-active from phrase to
// phrase; this watches that attribute and nothing else.
//
// Adapted from motion-primitives/text-loop (MIT, Copyright (c) 2024
// ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"

const WORD = '[data-slot="word-rotate-word"]'

export default class extends Controller {
  connect() {
    const words = [...this.element.querySelectorAll(WORD)]
    const showing = () => words.findIndex((word) => word.hasAttribute("data-active"))
    this.index = showing()
    this.observer = new MutationObserver(() => {
      const index = showing()
      if (index < 0 || index === this.index) return
      this.index = index
      this.dispatch("change", { detail: { index } })
    })
    this.observer.observe(this.element, { subtree: true, attributes: true, attributeFilter: ["data-active"] })
  }

  disconnect() {
    this.observer?.disconnect()
    this.observer = null
  }
}
