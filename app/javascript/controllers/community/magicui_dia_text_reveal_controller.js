// The Dia text reveal's controller. The sweep is a CSS keyframe that plays
// as soon as the page paints; with startOnView a sweep that is not in view
// when the controller connects is held (data-hidden: no paint, no
// animation) until a tenth of it shows, and letting go starts the keyframe
// from the top. With once false it is held again off screen and replays on
// every entry. With repeat, each finished sweep waits repeatDelay seconds,
// moves to the next text and sweeps again; several texts animate the box's
// width to each one's measured width, or hold the widest with fixedWidth.
// Under reduced motion it does nothing and the finished text stays. A
// morph puts the current text, width and hold back; the Turbo cache gets
// the finished state.
//
// Adapted from Magic UI's dia-text-reveal (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { useInView } from "@poetry/controllers/behaviors/in_view"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"

const SWEEP = "community-magicui-dia-text-reveal-sweep"

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static values = {
    texts: { type: Array, default: [] },
    repeat: { type: Boolean, default: false },
    repeatDelay: { type: Number, default: 0.5 },
    startOnView: { type: Boolean, default: true },
    once: { type: Boolean, default: true },
    fixedWidth: { type: Boolean, default: false }
  }

  #held = false
  #index = 0
  #widths = []
  #timer = null

  connect() {
    if (reducedMotion()) return

    this.#measure()
    this.#reflect()
    if (this.startOnViewValue) {
      useInView(this, this.element, (inView) => this.#hold(!inView), { once: this.onceValue, threshold: 0.1 })
    }
    useListen(this, this.element, "animationend", (event) => this.#swept(event))
    useListen(this, this.element, "turbo:morph-element", () => this.#reflect())
    useBeforeCache(this, () => this.#settle())
  }

  disconnect() {
    teardown(this)
    clearTimeout(this.#timer)
  }

  #hold(held) {
    if (held === this.#held) return
    this.#held = held
    if (held) clearTimeout(this.#timer)
    this.#reflect()
  }

  #swept(event) {
    if (event.target !== this.element || event.animationName !== SWEEP || !this.repeatValue) return

    clearTimeout(this.#timer)
    this.#timer = setTimeout(() => {
      this.#index = (this.#index + 1) % Math.max(this.textsValue.length, 1)
      this.#reflect()
      this.#replay()
    }, this.repeatDelayValue * 1000)
  }

  // Seeks the finished sweep back to its start, delay included.
  #replay() {
    const sweep = this.element.getAnimations().find((animation) => animation.animationName === SWEEP)
    if (!sweep) return
    sweep.currentTime = 0
    sweep.play()
  }

  #reflect() {
    const texts = this.textsValue
    if (texts.length > 1 && this.element.textContent !== texts[this.#index]) {
      this.element.textContent = texts[this.#index]
    }
    const width = this.fixedWidthValue ? Math.max(0, ...this.#widths) : this.#widths[this.#index]
    if (texts.length > 1 && width) this.element.style.width = `${width}px`
    this.element.toggleAttribute("data-hidden", this.#held)
  }

  #settle() {
    clearTimeout(this.#timer)
    this.#held = false
    this.#index = 0
    this.#reflect()
  }

  // Each text's width in the element's own type, from a hidden copy that
  // carries none of its data attributes, so nothing boots on it.
  #measure() {
    const texts = this.textsValue
    if (texts.length < 2 || !this.element.parentElement) return

    const ghost = document.createElement(this.element.tagName)
    ghost.className = this.element.className
    Object.assign(ghost.style, {
      position: "absolute", visibility: "hidden", pointerEvents: "none",
      width: "auto", whiteSpace: "nowrap", animation: "none"
    })
    this.element.parentElement.appendChild(ghost)
    this.#widths = texts.map((text) => {
      ghost.textContent = text
      return ghost.getBoundingClientRect().width
    })
    ghost.remove()
  }
}
