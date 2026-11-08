// The transition panel's shown index. A click on a trigger (to: an index,
// "next" or "previous") shows that panel: the current one runs the exit
// keyframe out of flow and hides when it ends, the next one unhides and
// runs the entry keyframe. Going back with data-directional="true" flips
// the root's data-direction, which swaps the enter and exit offsets in
// CSS. Triggers mirror the index (data-active, aria-pressed, disabled at
// the ends). Reduced motion or animate: false swaps at once. Each change
// dispatches community--motion-primitives-transition-panel:change with
// { index }.
//
// Adapted from motion-primitives/transition-panel (MIT, Copyright (c) 2024
// ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { prefersReducedMotion } from "@poetry/motion/policy"

export default class extends Controller {
  static targets = ["trigger", "panel"]
  static values = { index: Number, animate: { type: Boolean, default: true } }

  #shown = 0
  #reapply = () => this.#reflect()

  connect() {
    this.#shown = this.indexValue
    this.element.addEventListener("turbo:morph-element", this.#reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
    for (const panel of this.panelTargets) this.#settle(panel)
  }

  show(event) {
    const trigger = event.target instanceof Element ? event.target.closest("button[data-to]") : null
    if (!trigger || !this.triggerTargets.includes(trigger) || trigger.disabled) return
    const to = trigger.dataset.to
    const last = this.panelTargets.length - 1
    const next = to === "next" ? this.#shown + 1 : to === "previous" ? this.#shown - 1 : Number(to)
    if (!Number.isInteger(next) || next < 0 || next > last || next === this.#shown) return
    this.#go(next)
  }

  #go(next) {
    const from = this.#shown
    this.#shown = next
    this.indexValue = next
    this.element.dataset.direction = next > from ? "forward" : "backward"
    const motion = this.animateValue && !prefersReducedMotion()
    for (const panel of this.panelTargets) {
      const index = Number(panel.dataset.index)
      if (index === next) this.#enter(panel, motion)
      else if (index === from && motion) this.#exit(panel)
      else { this.#settle(panel); panel.hidden = true }
    }
    this.#reflect()
    this.dispatch("change", { detail: { index: next } })
  }

  #enter(panel, motion) {
    this.#settle(panel)
    panel.hidden = false
    if (!motion) return
    panel.setAttribute("data-entering", "")
    this.#after(panel, () => panel.removeAttribute("data-entering"))
  }

  #exit(panel) {
    this.#settle(panel)
    panel.setAttribute("data-exiting", "")
    this.#after(panel, () => {
      panel.removeAttribute("data-exiting")
      if (Number(panel.dataset.index) !== this.#shown) panel.hidden = true
    })
  }

  // Runs done once the panel's keyframe ends, or at once when none runs.
  #after(panel, done) {
    const animations = panel.getAnimations ? panel.getAnimations() : []
    if (animations.length === 0) return done()
    const end = () => { panel.removeEventListener("animationend", end); panel.removeEventListener("animationcancel", end); done() }
    panel.addEventListener("animationend", end)
    panel.addEventListener("animationcancel", end)
  }

  #settle(panel) {
    panel.removeAttribute("data-entering")
    panel.removeAttribute("data-exiting")
  }

  #reflect() {
    const last = this.panelTargets.length - 1
    for (const panel of this.panelTargets) {
      if (panel.hasAttribute("data-exiting")) continue
      panel.hidden = Number(panel.dataset.index) !== this.#shown
    }
    for (const trigger of this.triggerTargets) {
      const to = trigger.dataset.to
      if (to === "next") trigger.disabled = this.#shown >= last
      else if (to === "previous") trigger.disabled = this.#shown <= 0
      else {
        const on = Number(to) === this.#shown
        trigger.dataset.active = String(on)
        trigger.setAttribute("aria-pressed", String(on))
      }
    }
  }
}
