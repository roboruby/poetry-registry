// Expandable screen: a trigger that opens into a full-screen panel. The
// panel is a native modal <dialog> (the platform's focus trap, Escape and
// top layer). Expanding shows it and grows it out of the root's box: its
// clip eases from the trigger's box and corner to its own while it turns
// opaque. Collapsing shrinks it back into the trigger, fading it in the
// second half, before the dialog closes. Escape, the close button, a
// method="dialog" form and any control wired to #collapse collapse it;
// expand and collapse are dispatched as the original's onExpandChange.
// The morph runs through poetry-motion's useAnimate, so reduced motion
// opens and closes at once; the Turbo cache gets the collapsed screen and
// a morph gets back what this controller wrote.
//
// Adapted from cult-ui's expandable-screen (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { useScrollLock } from "@poetry/controllers/behaviors/scroll_lock"
import { teardown } from "@poetry/controllers/helpers/scope"
import { setState } from "@poetry/controllers/helpers/state"
import { useAnimate } from "@poetry/motion/behaviors/animate"
import { loadEngine } from "@poetry/motion/load_engine"
import { prefersReducedMotion } from "@poetry/motion/policy"

// The original's collapse runs motion's default layout transition (0.45 s)
// whatever animationDuration says; only the expand takes the duration.
const COLLAPSE_MS = 450

export default class extends Controller {
  static targets = ["trigger", "control", "content", "panel"]
  static events = ["expand", "collapse"]
  static values = {
    // Milliseconds the panel takes to grow to full screen.
    duration: { type: Number, default: 300 },
    // Whether the page behind stops scrolling while the screen is expanded.
    lockScroll: { type: Boolean, default: true }
  }

  #expanded = false
  #morph = null
  #scrollLock = null

  connect() {
    this.#scrollLock = useScrollLock(this)
    // default_expanded: the server rendered the dialog open, not yet modal.
    this.#expanded = this.contentTarget.open
    if (this.#expanded) this.#show()
    useListen(this, this.element, "turbo:morph-element", (event) => {
      if ([this.element, this.triggerTarget, this.contentTarget].includes(event.target)) this.#reapply()
    })
    useListen(this, document, "turbo:morph", () => this.#reapply())
    useBeforeCache(this, () => this.#rest())
    // Fetch the engine now, so the first expand starts at once.
    if (!prefersReducedMotion()) loadEngine().catch(() => {})
  }

  disconnect() {
    this.#stop()
    this.#clear()
    teardown(this)
  }

  /** Expands the screen: the panel grows out of the trigger. */
  expand() {
    if (this.#expanded) return

    // A collapse still in flight turns around from where it is.
    const from = this.#morph ? this.#current() : null
    const source = this.#source()
    this.#expanded = true
    this.#stop()
    this.#show()
    this.dispatch("expand")
    this.#animate(from ?? this.#shape(source, 0), this.#shape(null, 1), this.durationValue)
  }

  /**
   * Collapses the screen: the panel shrinks back into the trigger, then the
   * dialog closes. The dialog's cancel (Escape) lands here too.
   *
   * @param {Event} [event]
   */
  collapse(event) {
    if (event?.type === "cancel") event.preventDefault()
    if (!this.#expanded) return

    const from = this.#current()
    this.#expanded = false
    this.#stop()
    this.#reflect()
    this.dispatch("collapse")
    this.#animate(from, this.#shape(this.#source(), 0), COLLAPSE_MS)
  }

  /** The dialog closed without a collapse (a second Escape): the screen rests collapsed. */
  closed() {
    if (this.contentTarget.open || (!this.#expanded && !this.#morph)) return

    const expanded = this.#expanded
    this.#rest()
    if (expanded) this.dispatch("collapse")
  }

  /**
   * A form with method="dialog" collapses the screen instead of closing it bare.
   *
   * @param {SubmitEvent} event
   */
  submitted(event) {
    const method = event.submitter?.getAttribute("formmethod") ?? event.target.getAttribute("method")
    if (method?.toLowerCase() !== "dialog") return

    event.preventDefault()
    this.collapse()
  }

  #animate(from, to, milliseconds) {
    const panel = this.panelTarget
    if (!prefersReducedMotion()) {
      // The starting shape holds until the engine takes over.
      panel.style.clipPath = from.clip
      panel.style.opacity = String(from.opacity)
    }
    // Opaque in the first half on the way out, fading in the second half on the way back.
    const opacity = to.opacity > from.opacity
      ? [from.opacity, to.opacity, to.opacity]
      : [from.opacity, from.opacity, to.opacity]
    const morph = useAnimate(this, panel, { clipPath: [from.clip, to.clip], opacity },
      { duration: milliseconds, easing: "standard" })
    this.#morph = morph
    const done = () => this.#done(morph)
    morph.finished.then(done, done)
  }

  #done(morph) {
    if (this.#morph !== morph) return

    this.#morph = null
    this.#clear()
    if (!this.#expanded) this.#hide()
  }

  #stop() {
    this.#morph?.stop()
    this.#morph = null
  }

  #clear() {
    this.panelTarget.style.removeProperty("clip-path")
    this.panelTarget.style.removeProperty("opacity")
  }

  // Ends any morph and closes at once: what the Turbo cache keeps.
  #rest() {
    this.#stop()
    this.#clear()
    this.#expanded = false
    this.#hide()
  }

  #show() {
    const dialog = this.contentTarget
    if (dialog.open && !this.#modal(dialog)) dialog.close()
    if (!dialog.open) dialog.showModal()
    if (this.lockScrollValue) {
      // A morph of the body drops the lock's inline overflow: take it again.
      if (document.body.style.overflow !== "hidden") this.#scrollLock.unlock()
      this.#scrollLock.lock()
    }
    this.#reflect()
  }

  #hide() {
    if (this.contentTarget.open) this.contentTarget.close()
    this.#scrollLock.unlock()
    this.#reflect()
  }

  #reapply() {
    if (this.#expanded && !this.#morph) this.#show()
    else this.#reflect()
  }

  #reflect() {
    const state = this.#expanded ? "open" : "closed"
    for (const element of [this.element, this.triggerTarget, this.contentTarget]) setState(element, state)
    if (this.hasControlTarget) this.controlTarget.setAttribute("aria-expanded", String(this.#expanded))
  }

  #modal(dialog) {
    try {
      return dialog.matches(":modal")
    } catch {
      return true
    }
  }

  // The panel's shape now, mid-morph or at rest.
  #current() {
    const style = getComputedStyle(this.panelTarget)
    const clip = style.clipPath && style.clipPath !== "none" ? style.clipPath : this.#shape(null, 1).clip
    return { clip, opacity: Number(style.opacity) }
  }

  // The panel clipped to `source` (a box in the viewport and its corner),
  // or to its own box and corner when there is none.
  #shape(source, opacity) {
    const panel = this.panelTarget.getBoundingClientRect()
    if (!source) return { clip: `inset(0px round ${this.#radius(this.panelTarget, panel)}px)`, opacity }

    const top = source.top - panel.top
    const right = panel.right - source.right
    const bottom = panel.bottom - source.bottom
    const left = source.left - panel.left
    return { clip: `inset(${top}px ${right}px ${bottom}px ${left}px round ${source.radius}px)`, opacity }
  }

  // The root's box, and its corner: trigger_radius when the root has one,
  // else the trigger control's own.
  #source() {
    const box = this.element.getBoundingClientRect()
    const control = this.hasControlTarget ? this.controlTarget : this.element
    const radius = this.#radius(this.element, box) || this.#radius(control, box)
    return { top: box.top, right: box.right, bottom: box.bottom, left: box.left, radius }
  }

  // An element's top-left corner in pixels, at most half the box's shorter side.
  #radius(element, box) {
    const value = getComputedStyle(element).borderTopLeftRadius
    const amount = parseFloat(value) || 0
    const pixels = value.trim().endsWith("%") ? (amount / 100) * Math.min(box.width, box.height) : amount
    return Math.min(pixels, box.width / 2, box.height / 2)
  }
}
