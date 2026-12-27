// Text scramble: the server renders the finished text; on connect (when
// trigger is on) and on each scramble call, every letter shows a random
// character until the run reaches it, left to right, then settles. Spaces
// stay spaces. complete is dispatched at the end. Reduced motion, teardown
// and a run already in progress leave the finished text.
//
// Adapted from motion-primitives' text-scramble (MIT, Copyright (c) 2024
// ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static events = ["complete"]

  static values = {
    duration: { type: Number, default: 0.8 },
    speed: { type: Number, default: 0.04 },
    characters: { type: String, default: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789" },
    trigger: { type: Boolean, default: true }
  }

  connect() {
    this.finalText = this.element.textContent
    this.timer = null
    if (this.triggerValue) this.scramble()
  }

  disconnect() {
    this.stop()
    if (this.finalText != null) this.element.textContent = this.finalText
  }

  scramble() {
    if (this.timer) return
    if (reducedMotion()) return

    const text = this.finalText
    const chars = this.charactersValue
    const speed = Math.max(this.speedValue, 0.005)
    const steps = this.durationValue / speed
    let step = 0

    this.timer = setInterval(() => {
      const progress = step / steps
      let out = ""
      for (let i = 0; i < text.length; i++) {
        if (text[i] === " ") out += " "
        else if (progress * text.length > i) out += text[i]
        else out += chars[Math.floor(Math.random() * chars.length)]
      }
      this.element.textContent = out
      step++

      if (step > steps) {
        this.stop()
        this.element.textContent = text
        this.dispatch("complete")
      }
    }, speed * 1000)
  }

  stop() {
    if (this.timer) clearInterval(this.timer)
    this.timer = null
  }
}
