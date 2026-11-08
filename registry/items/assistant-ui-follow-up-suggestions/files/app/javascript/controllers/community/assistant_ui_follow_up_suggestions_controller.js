// The follow-up row's edge fades: while chips are hidden past the left or
// right edge, data-fade-left / data-fade-right is set on the scroller and
// the item's stylesheet masks that edge. Updates on scroll, when the
// scroller or its row resizes, and after a Turbo morph puts the server's
// attributes back. Right to left aware (scrollLeft runs 0 to -max there).
//
// Adapted from assistant-ui's follow-up-suggestions (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.rtl = null
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.rtl = null
        this.observe()
        this.update()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.observe()
    this.update()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    this.observer?.disconnect()
    this.observer = null
  }

  update() {
    const el = this.element
    const max = el.scrollWidth - el.clientWidth
    const fromStart = Math.abs(el.scrollLeft)
    // Direction is stable; read it once rather than restyling on every scroll.
    if (this.rtl === null) this.rtl = getComputedStyle(el).direction === "rtl"
    const [left, right] = this.rtl ? [max - fromStart, fromStart] : [fromStart, max - fromStart]
    this.mark("fadeLeft", left > 1)
    this.mark("fadeRight", right > 1)
  }

  observe() {
    this.observer?.disconnect()
    if (typeof ResizeObserver === "undefined") return
    this.observer = new ResizeObserver(() => this.update())
    this.observer.observe(this.element)
    if (this.element.firstElementChild) this.observer.observe(this.element.firstElementChild)
  }

  mark(key, on) {
    if (on) this.element.dataset[key] = "true"
    else delete this.element.dataset[key]
  }
}
