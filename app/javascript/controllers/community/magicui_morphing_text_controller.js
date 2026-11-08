// Morphing text: two stacked phrases cross-fade through a blur; the SVG
// threshold filter on the root (set by the server) sharpens the edges.
// Same timing as the original: a morph of morphTime seconds, then a
// cooldown. The server renders the first phrase; reduced motion never
// starts the loop. The first state is restored at teardown and before
// Turbo caches the page.
//
// Adapted from Magic UI's morphing-text (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { prefersReducedMotion } from "@poetry/motion/policy"

export default class extends Controller {
  static targets = ["first", "second"]

  static values = {
    phrases: { type: Array, default: [] },
    morphTime: { type: Number, default: 1.5 },
    cooldownTime: { type: Number, default: 0.5 }
  }

  connect() {
    this.frame = null
    if (prefersReducedMotion() || this.phrasesValue.length < 2) return
    this.index = 0
    this.morph = 0
    this.cooldown = 0
    this.last = performance.now()
    this.frame = requestAnimationFrame((now) => this.#tick(now))
  }

  disconnect() {
    if (this.frame !== null) cancelAnimationFrame(this.frame)
    this.frame = null
    this.#reset()
  }

  #tick(now) {
    this.frame = requestAnimationFrame((time) => this.#tick(time))
    const dt = (now - this.last) / 1000
    this.last = now
    this.cooldown -= dt
    if (this.cooldown <= 0) this.#doMorph()
    else this.#doCooldown()
  }

  #doMorph() {
    this.morph -= this.cooldown
    this.cooldown = 0
    let fraction = this.morph / this.morphTimeValue
    if (fraction > 1) {
      this.cooldown = this.cooldownTimeValue
      fraction = 1
    }
    this.#setStyles(fraction)
    if (fraction === 1) this.index++
  }

  #doCooldown() {
    this.morph = 0
    this.secondTarget.style.filter = "none"
    this.secondTarget.style.opacity = "1"
    this.firstTarget.style.filter = "none"
    this.firstTarget.style.opacity = "0"
  }

  #setStyles(fraction) {
    const texts = this.phrasesValue
    const one = this.firstTarget
    const two = this.secondTarget
    two.style.filter = `blur(${Math.min(8 / fraction - 8, 100)}px)`
    two.style.opacity = `${Math.pow(fraction, 0.4)}`
    const inverted = 1 - fraction
    one.style.filter = `blur(${Math.min(8 / inverted - 8, 100)}px)`
    one.style.opacity = `${Math.pow(inverted, 0.4)}`
    one.textContent = texts[this.index % texts.length]
    two.textContent = texts[(this.index + 1) % texts.length]
  }

  #reset() {
    const texts = this.phrasesValue
    if (!texts.length || !this.hasFirstTarget) return
    this.firstTarget.textContent = texts[0]
    this.firstTarget.style.filter = ""
    this.firstTarget.style.opacity = ""
    this.secondTarget.textContent = texts[1] || texts[0]
    this.secondTarget.style.filter = ""
    this.secondTarget.style.opacity = "0"
  }
}
