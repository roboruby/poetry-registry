// Morphing dialog: a card that morphs into a dialog and back. The panel
// is a native modal <dialog> (the platform's focus trap, Escape, top layer
// and focus return). Opening runs as a view transition through
// poetry-motion's useLayout: the trigger card grows into the panel, and each
// piece the two sides mark with the same shared data-slot (image, title,
// subtitle) travels from its place in the card to its place in the panel,
// the way the original's motion layoutIds do. Closing runs it back. Escape,
// a press outside the panel and the close button close it. Reduced motion,
// a running Turbo visit or a browser without view transitions open and
// close at once; the Turbo cache gets the closed card and a morph gets back
// what this controller wrote.
//
// Adapted from motion-primitives/morphing-dialog (MIT, Copyright (c) 2024
// ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { useScrollLock } from "@poetry/controllers/behaviors/scroll_lock"
import { teardown } from "@poetry/controllers/helpers/scope"
import { setState } from "@poetry/controllers/helpers/state"
import { useLayout } from "@poetry/motion/behaviors/layout"

const PREFIX = "motion-primitives-morphing-dialog-"

export default class extends Controller {
  static targets = ["trigger", "content", "panel"]
  static values = {
    // Milliseconds the morph takes, each way.
    duration: { type: Number, default: 250 }
  }

  #open = false
  #layout = null
  #scrollLock = null

  connect() {
    this.#scrollLock = useScrollLock(this)
    this.#layout = useLayout(this, { duration: this.durationValue })
    useListen(this, this.element, "turbo:morph-element", () => this.#reapply())
    useListen(this, document, "turbo:morph", () => this.#reapply())
    useBeforeCache(this, () => this.#rest())
  }

  disconnect() {
    teardown(this)
  }

  /** Opens the dialog: the trigger card morphs into the panel. */
  open() {
    if (this.#open) return

    this.#open = true
    const done = () => this.#focusInside()
    this.#layout(() => this.#show(), (view) => this.#pair(view, this.triggerTarget, this.panelTarget)).then(done, done)
  }

  /** Closes the dialog: the panel morphs back into the trigger card. */
  close() {
    if (!this.#open) return

    this.#open = false
    this.#layout(() => this.#hide(), (view) => this.#pair(view, this.panelTarget, this.triggerTarget))
  }

  /**
   * Escape: the dialog's cancel runs the morph back instead of closing bare.
   *
   * @param {Event} event
   */
  dismiss(event) {
    event.preventDefault()
    this.close()
  }

  /**
   * A press on the frame around the panel (the original's click outside) closes it.
   *
   * @param {PointerEvent} event
   */
  outside(event) {
    if (event.target === this.contentTarget) this.close()
  }

  /** The dialog closed on its own (a second Escape): the card rests closed. */
  closed() {
    if (this.contentTarget.open) return

    this.#open = false
    this.#reflect()
    this.#scrollLock.unlock()
  }

  // Names the morph's subjects: the card and the panel, and each shared
  // piece present on both sides.
  #pair(view, from, to) {
    view.add(this.#select(from), this.#select(to))
    const shared = new Set()
    for (const element of from.querySelectorAll(`[data-slot^="${PREFIX}"]`)) shared.add(element.dataset.slot)
    for (const slot of shared) {
      const piece = `[data-slot="${slot}"]`
      if (!to.querySelector(piece)) continue
      view.add(`${this.#select(from)} ${piece}`, `${this.#select(to)} ${piece}`)
    }
  }

  #select(element) {
    return `#${CSS.escape(element.id)}`
  }

  #show() {
    const dialog = this.contentTarget
    if (dialog.open && !this.#modal(dialog)) dialog.close()
    if (!dialog.open) dialog.showModal()
    // A morph of the body drops the lock's inline overflow: take it again.
    if (document.body.style.overflow !== "hidden") this.#scrollLock.unlock()
    this.#scrollLock.lock()
    this.#reflect()
  }

  // Focus into the panel once the morph lands, as the original focuses its
  // first control (the view transition drops focus set during it).
  #focusInside() {
    const dialog = this.contentTarget
    if (!this.#open || !dialog.open || dialog.contains(document.activeElement) && document.activeElement !== this.panelTarget) return
    const first = dialog.querySelector("button, [href], input, select, textarea, [tabindex]:not([tabindex='-1'])")
    ;(first || dialog).focus({ preventScroll: true })
  }

  // The trigger shows again before the dialog closes, so the dialog hands
  // focus back to it.
  #hide() {
    this.#reflect()
    if (this.contentTarget.open) this.contentTarget.close()
    this.#scrollLock.unlock()
  }

  // Closes at once: what the Turbo cache keeps.
  #rest() {
    this.#open = false
    this.#hide()
  }

  #reapply() {
    if (this.#open) this.#show()
    else this.#reflect()
  }

  #reflect() {
    const state = this.#open ? "open" : "closed"
    for (const element of [this.element, this.triggerTarget, this.contentTarget]) setState(element, state)
    this.triggerTarget.setAttribute("aria-expanded", String(this.#open))
  }

  #modal(dialog) {
    try {
      return dialog.matches(":modal")
    } catch {
      return true
    }
  }
}
