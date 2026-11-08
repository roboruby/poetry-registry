// The weather card's edge glow: as the pointer nears the forecast strip
// (within 150px), a soft light follows it along the strip's edge and
// inside the glass, and fades when the pointer leaves the card. Nothing
// moves for visitors who ask for reduced motion.
//
// Adapted from tool-ui's weather-widget (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const REACH = 150

export default class extends Controller {
  static targets = ["strip"]

  connect() {
    this.glow = { x: 0, y: 0, intensity: 0 }
    this.reapply = () => this.#paint()
    this.element.addEventListener("turbo:morph-element", this.reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.reapply)
    if (this.frame) cancelAnimationFrame(this.frame)
    this.frame = null
  }

  track(event) {
    if (!this.hasStripTarget || event.pointerType === "touch") return
    if (window.matchMedia?.("(prefers-reduced-motion: reduce)").matches) return this.clear()

    const rect = this.stripTarget.getBoundingClientRect()
    if (rect.width === 0) return

    const x = Math.max(rect.left, Math.min(event.clientX, rect.right))
    const y = Math.max(rect.top, Math.min(event.clientY, rect.bottom))
    const distance = Math.hypot(event.clientX - x, event.clientY - y)
    this.glow = { x: x - rect.left, y: y - rect.top, intensity: Math.max(0, 1 - distance / REACH) }
    if (!this.frame) {
      this.frame = requestAnimationFrame(() => {
        this.frame = null
        this.#paint()
      })
    }
  }

  clear() {
    if (this.frame) cancelAnimationFrame(this.frame)
    this.frame = null
    this.glow = { ...this.glow, intensity: 0 }
    this.#paint()
  }

  #paint() {
    if (!this.hasStripTarget) return
    const style = this.stripTarget.style
    style.setProperty("--community-tool-ui-weather-widget-glow-x", `${this.glow.x}px`)
    style.setProperty("--community-tool-ui-weather-widget-glow-y", `${this.glow.y}px`)
    style.setProperty("--community-tool-ui-weather-widget-glow", String(this.glow.intensity))
  }
}
