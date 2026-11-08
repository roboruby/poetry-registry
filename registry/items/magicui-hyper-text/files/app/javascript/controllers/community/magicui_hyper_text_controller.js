// Hyper text: scrambles the letters the server rendered and resolves them
// left to right into the real text. Starts after a delay or when scrolled
// into view, and again on hover. The real text is restored when the
// scramble ends, at teardown and before Turbo caches the page. Reduced
// motion never scrambles.
//
// Adapted from Magic UI's hyper-text (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { useInView } from "@poetry/controllers/behaviors/in_view"
import { prefersReducedMotion } from "@poetry/motion/policy"

export default class extends Controller {
  static targets = ["letter"]

  static values = {
    duration: { type: Number, default: 800 },
    delay: { type: Number, default: 0 },
    startOnView: { type: Boolean, default: false },
    animateOnHover: { type: Boolean, default: true },
    characters: { type: String, default: "ABCDEFGHIJKLMNOPQRSTUVWXYZ" }
  }

  connect() {
    this.final = this.letterTargets.map((letter) => letter.textContent)
    this.frame = null
    this.timer = null
    this.running = false
    if (prefersReducedMotion()) return

    if (this.startOnViewValue) {
      useInView(this, this.element, (inView) => {
        if (inView) this.timer = setTimeout(() => this.#run(), this.delayValue)
      }, { once: true, threshold: 0.1, rootMargin: "-30% 0px -30% 0px" })
    } else {
      this.timer = setTimeout(() => this.#run(), this.delayValue)
    }
  }

  disconnect() {
    this.#stop()
    this.#restore()
  }

  hover() {
    if (this.animateOnHoverValue && !this.running && !prefersReducedMotion()) this.#run()
  }

  #run() {
    this.#stop()
    this.running = true
    const set = Array.from(this.charactersValue)
    const count = this.final.length
    const start = performance.now()

    const tick = (now) => {
      const progress = Math.min((now - start) / this.durationValue, 1)
      const reached = progress * count
      this.letterTargets.forEach((letter, index) => {
        const real = this.final[index]
        if (real === " " || !set.length) return
        letter.textContent = index <= reached ? real : set[Math.floor(Math.random() * set.length)]
      })
      if (progress < 1) {
        this.frame = requestAnimationFrame(tick)
      } else {
        this.frame = null
        this.running = false
        this.#restore()
      }
    }
    this.frame = requestAnimationFrame(tick)
  }

  #stop() {
    if (this.frame !== null) cancelAnimationFrame(this.frame)
    clearTimeout(this.timer)
    this.frame = null
    this.timer = null
    this.running = false
  }

  #restore() {
    this.letterTargets.forEach((letter, index) => { letter.textContent = this.final[index] })
  }
}
