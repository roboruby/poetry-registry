// The original's useScrollLock: while the reasoning panel opens or closes
// (its height eases over 200ms), the scrolling thread around it holds its
// scroll position, so the conversation does not jump under the reader.
//
// Adapted from assistant-ui's reasoning (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const TRIGGER = '[data-slot="assistant-ui-elements-reasoning-trigger"]'
const DURATION = 200

export default class extends Controller {
  disconnect() {
    this.unlock?.()
  }

  /** A click on the panel's trigger: pin the nearest scrolling ancestor for the animation. */
  lock(event) {
    if (!event.target.closest?.(TRIGGER)) return

    const viewport = this.#scroller()
    if (!viewport) return

    this.unlock?.()
    const top = viewport.scrollTop
    const width = viewport.style.scrollbarWidth
    const hold = () => { viewport.scrollTop = top }
    viewport.style.scrollbarWidth = "none"
    viewport.addEventListener("scroll", hold)
    const timer = setTimeout(() => this.unlock?.(), DURATION)
    this.unlock = () => {
      clearTimeout(timer)
      viewport.removeEventListener("scroll", hold)
      viewport.style.scrollbarWidth = width
      this.unlock = null
    }
  }

  #scroller() {
    for (let node = this.element.parentElement; node && node !== document.body; node = node.parentElement) {
      const overflow = getComputedStyle(node).overflowY
      if ((overflow === "auto" || overflow === "scroll") && node.scrollHeight > node.clientHeight) return node
    }
    return null
  }
}
