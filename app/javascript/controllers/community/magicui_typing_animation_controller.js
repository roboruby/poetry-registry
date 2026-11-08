// Typing animation: clears the server-rendered text and types it back one
// character at a time, or types, pauses, deletes and moves on through a
// list of words. Starts when 30% of the text is on screen. The cursor
// leaves when a one-pass animation finishes. Reduced motion leaves the
// finished text as rendered.
//
// Adapted from Magic UI's typing-animation (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"
import { prefersReducedMotion } from "@poetry/motion/policy"

export default class extends Controller {
  static targets = ["text", "cursor"]

  static values = {
    words: Array,
    typeSpeed: { type: Number, default: 100 },
    deleteSpeed: { type: Number, default: 50 },
    delay: Number,
    pauseDelay: { type: Number, default: 1000 },
    loop: Boolean,
    startOnView: { type: Boolean, default: true }
  }

  #timer = null
  #word = 0
  #chars = 0
  #phase = "typing"

  connect() {
    if (!this.wordsValue.length || prefersReducedMotion()) return

    this.#word = 0
    this.#chars = 0
    this.#phase = "typing"
    this.textTarget.textContent = ""
    if (this.hasCursorTarget) this.cursorTarget.hidden = false

    if (this.startOnViewValue) {
      useInView(this, this.element, () => this.#schedule(true), { threshold: 0.3, once: true })
    } else {
      this.#schedule(true)
    }
  }

  disconnect() {
    clearTimeout(this.#timer)
    teardown(this)
  }

  #schedule(first = false) {
    const wait = first && this.delayValue > 0 ? this.delayValue
      : this.#phase === "typing" ? this.typeSpeedValue
      : this.#phase === "deleting" ? this.deleteSpeedValue
      : this.pauseDelayValue
    this.#timer = setTimeout(() => this.#step(), wait)
  }

  #step() {
    const words = this.wordsValue
    const chars = Array.from(words[this.#word] || "")
    const several = words.length > 1

    if (this.#phase === "typing") {
      if (this.#chars < chars.length) {
        this.#chars++
        this.textTarget.textContent = chars.slice(0, this.#chars).join("")
      } else if ((several || this.loopValue) && (this.#word < words.length - 1 || this.loopValue)) {
        this.#phase = "pause"
      }
    } else if (this.#phase === "pause") {
      this.#phase = "deleting"
    } else if (this.#chars > 0) {
      this.#chars--
      this.textTarget.textContent = chars.slice(0, this.#chars).join("")
    } else {
      this.#word = (this.#word + 1) % words.length
      this.#phase = "typing"
    }

    const last = this.#word === words.length - 1
    const done = !this.loopValue && last && this.#chars >= Array.from(words[this.#word]).length && this.#phase !== "deleting"
    if (done) {
      if (this.hasCursorTarget) this.cursorTarget.hidden = true
      return
    }
    this.#schedule()
  }
}
