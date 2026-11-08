// The animated background's active item: a click (Enter or Space on a
// button) makes an item active, or with hover the pointer or keyboard
// focus does and leaving clears it. The background inside the active item
// shows and the rest hide; the layout group around the root slides the
// shown one from the last one's box. From nothing it fades in (without a
// default value), and to nothing it fades out before it hides. Each change
// dispatches community--motion-primitives-animated-background:change with
// { value }, the id or null.
//
// Adapted from motion-primitives's animated-background (MIT, Copyright (c)
// 2024 ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { prefersReducedMotion } from "@poetry/motion/policy"

export default class extends Controller {
  static targets = ["item", "background"]
  static values = { hover: Boolean, fade: Boolean }

  #active = null
  #pending = 0
  #reapply = () => this.#reflect()

  connect() {
    const checked = this.itemTargets.find((item) => item.dataset.checked === "true")
    this.#active = checked ? checked.dataset.id : null
    this.element.addEventListener("turbo:morph-element", this.#reapply)
  }

  disconnect() {
    cancelAnimationFrame(this.#pending)
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
  }

  choose(event) {
    if (this.hoverValue) return
    const item = this.#itemFor(event.target)
    if (item) this.#set(item.dataset.id)
  }

  enter(event) {
    if (!this.hoverValue) return
    const item = this.#itemFor(event.target)
    if (item) this.#set(item.dataset.id)
  }

  leave(event) {
    if (!this.hoverValue) return
    const item = this.#itemFor(event.target)
    if (!item || (event.relatedTarget && item.contains(event.relatedTarget))) return
    this.#set(null)
  }

  #itemFor(node) {
    const item = node instanceof Element ? node.closest("[data-slot='motion-primitives-animated-background-item']") : null
    return item && this.itemTargets.includes(item) ? item : null
  }

  // Leaving one item for the next fires leave, then enter: the clear waits
  // a frame, so a move between items slides instead of fading out and in.
  #set(id) {
    if (id === this.#active) return
    const from = this.#active
    this.#active = id
    cancelAnimationFrame(this.#pending)
    if (id === null) {
      this.#pending = requestAnimationFrame(() => this.#active === null && this.#reflect())
    } else {
      this.#reflect(from)
    }
    this.dispatch("change", { detail: { value: id } })
  }

  #reflect(from = this.#active) {
    for (const item of this.itemTargets) {
      const on = item.dataset.id === this.#active
      item.dataset.checked = String(on)
      if (!this.hoverValue && item.localName === "button") item.setAttribute("aria-pressed", String(on))
    }
    const shown = this.backgroundTargets.some((bg) => !bg.hidden && !bg.hasAttribute("data-leaving"))
    for (const bg of this.backgroundTargets) {
      const item = bg.closest("[data-slot='motion-primitives-animated-background-item']")
      if (item?.dataset.id === this.#active) this.#show(bg, from === null && !shown)
      else if (this.#active === null) this.#fadeOut(bg)
      else this.#hide(bg)
    }
  }

  #show(bg, fresh) {
    bg.removeAttribute("data-leaving")
    bg.hidden = false
    if (fresh && this.fadeValue && !prefersReducedMotion()) {
      bg.setAttribute("data-entering", "")
      bg.addEventListener("animationend", () => bg.removeAttribute("data-entering"), { once: true })
    }
  }

  #fadeOut(bg) {
    if (bg.hidden || bg.hasAttribute("data-leaving")) return
    bg.removeAttribute("data-entering")
    if (prefersReducedMotion()) return this.#hide(bg)
    bg.setAttribute("data-leaving", "")
    if (bg.getAnimations().length === 0) return this.#hide(bg)
    bg.addEventListener("animationend", () => {
      if (bg.hasAttribute("data-leaving")) this.#hide(bg)
    }, { once: true })
  }

  #hide(bg) {
    bg.removeAttribute("data-entering")
    bg.removeAttribute("data-leaving")
    bg.hidden = true
  }
}
