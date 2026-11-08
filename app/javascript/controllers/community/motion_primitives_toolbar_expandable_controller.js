// Toolbar expandable: a row of icon buttons whose panel grows up out of
// the toolbar. Pressing a button opens the panel on its content; another
// button swaps the content while the panel eases to the new height; the
// same button again, Escape or a press outside shrinks the panel shut and
// fades it out. The height runs as a CSS transition from a measured pixel
// value and rests at auto once it settles, so content that grows later is
// never clipped. Reduced motion opens and closes at once; the Turbo cache
// gets the closed toolbar and a morph gets back what this controller wrote.
//
// Adapted from motion-primitives/toolbar-expandable (MIT, Copyright (c)
// 2024 ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useEscape } from "@poetry/controllers/behaviors/escape"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"
import { setState } from "@poetry/controllers/helpers/state"
import { prefersReducedMotion } from "@poetry/motion/policy"

// The original's spring (bounce 0.1, 0.25 s) settles inside this window;
// a fallback in case the transitionend never arrives.
const SETTLE = 400

export default class extends Controller {
  static targets = ["panel", "inner", "content", "trigger"]
  static events = ["open", "close"]

  #active = -1
  #moving = false
  #generation = 0
  #timer = null

  connect() {
    this.#active = this.panelTarget.hidden ? -1 : this.contentTargets.findIndex((content) => !content.hidden)
    this.#reflect()
    useEscape(this, (event) => {
      if (this.#active < 0) return
      event.preventDefault()
      const trigger = this.triggerTargets[this.#active]
      this.close()
      trigger?.focus({ preventScroll: true })
    })
    useListen(this, document, "pointerdown", (event) => this.#pressed(event))
    useListen(this, this.element, "turbo:morph-element", () => queueMicrotask(() => this.#reflect()))
    useBeforeCache(this, () => this.#rest())
  }

  disconnect() {
    this.#rest()
    teardown(this)
  }

  /**
   * Opens the pressed button's panel, or closes it when it is already open.
   *
   * @param {Event} event
   */
  toggle(event) {
    const index = this.triggerTargets.indexOf(event.currentTarget)
    if (index < 0) return
    if (index === this.#active) this.close()
    else this.#show(index)
  }

  /** Shrinks the panel shut. */
  close() {
    if (this.#active < 0) return

    const from = this.panelTarget.getBoundingClientRect().height
    this.#active = -1
    this.#moving = true
    this.panelTarget.setAttribute("data-ending-style", "")
    this.#reflectTriggers()
    this.dispatch("close")
    this.#animate(from, 0)
  }

  #show(index) {
    const panel = this.panelTarget
    const wasOpen = this.#active >= 0
    const from = panel.hidden ? 0 : panel.getBoundingClientRect().height
    this.#active = index
    this.#moving = true
    panel.removeAttribute("data-ending-style")
    panel.hidden = false
    this.#reflect()
    if (!wasOpen) this.dispatch("open")
    this.#animate(from, this.innerTarget.offsetHeight)
  }

  // Transitions the panel's height from `from` to `to` pixels, then rests.
  #animate(from, to) {
    const panel = this.panelTarget
    const generation = ++this.#generation
    clearTimeout(this.#timer)
    if (prefersReducedMotion() || from === to) return this.#settle(generation)

    panel.style.height = `${from}px`
    void panel.offsetHeight
    panel.style.height = `${to}px`

    const done = (event) => {
      if (event && (event.target !== panel || event.propertyName !== "height")) return
      panel.removeEventListener("transitionend", done)
      this.#settle(generation)
    }
    panel.addEventListener("transitionend", done)
    this.#timer = setTimeout(done, SETTLE)
  }

  #settle(generation) {
    if (generation !== this.#generation) return

    clearTimeout(this.#timer)
    this.#moving = false
    this.panelTarget.style.height = ""
    this.panelTarget.removeAttribute("data-ending-style")
    this.#reflect()
  }

  #pressed(event) {
    if (this.#active < 0 || event.button > 0 || this.element.contains(event.target)) return
    this.close()
  }

  // Ends any change and closes at once: what the Turbo cache keeps.
  #rest() {
    this.#generation++
    clearTimeout(this.#timer)
    this.#active = -1
    this.#moving = false
    this.panelTarget.style.height = ""
    this.panelTarget.removeAttribute("data-ending-style")
    this.#reflect()
  }

  // Writes the state; a closing panel keeps its content until it is shut.
  #reflect() {
    const open = this.#active >= 0
    setState(this.element, open ? "open" : "closed")
    if (open || !this.#moving) {
      this.panelTarget.hidden = !open
      this.contentTargets.forEach((content, index) => { content.hidden = index !== this.#active })
    }
    this.#reflectTriggers()
  }

  #reflectTriggers() {
    this.triggerTargets.forEach((trigger, index) => {
      trigger.setAttribute("aria-expanded", String(index === this.#active))
    })
  }
}
