// The info tip's pin, over Poetry's tooltip on the same root. Hover and
// keyboard focus open the tooltip as a preview, as it always does. A
// click, a tap, Enter or Space pins it: the button's aria-expanded turns
// "true", the help is announced once, and the bubble stays when the
// pointer leaves the button or the bubble. A second press closes it, and
// so do Escape, a press outside and focus moving to another element,
// which the tooltip already does; every close ends the pin.
//
// The trigger lists this controller's actions ahead of the tooltip's, so
// each can claim its event first (stopImmediatePropagation): a press on
// an open bubble does not close it, the click is the pin's alone and goes
// no further than the button (a clickable row round it does nothing), a
// pinned bubble ignores the pointer leaving the button, and focus that
// leaves for no element (a press on the bubble's own text) keeps it. A
// press on the button is never an outside press for its own bubble. After
// the help closes under the pointer, moving over the button opens nothing
// until the pointer leaves it.
//
// Adapted from Astryx's InfoTip (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx, packages/core/src/InfoTip/InfoTip.tsx
// at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { useAnnounce } from "@poetry/controllers/behaviors/announce"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const TOOLTIP = "poetry--core--tooltip"

export default class extends Controller {
  static targets = ["trigger"]

  // Whether a press pinned the help.
  #pinned = false
  // Whether the help shows, pinned or as a preview.
  #shown = false
  // Whether a mouse or pen rests on the button.
  #over = false
  // The help closed under the pointer: no preview until it leaves.
  #quiet = false
  #announce = null

  /** Listens for the pointer leaving the bubble, and writes the button's state. */
  connect() {
    this.#announce = useAnnounce(this)
    scopeOf(this).listen(document, "pointerleave", (event) => this.#holdBubble(event), { capture: true })
    this.#shown = this.triggerTarget.hasAttribute("data-popup-open")
    this.#reflect()
  }

  /** Removes the listeners. */
  disconnect() {
    teardown(this)
  }

  /**
   * pointermove on the button: after the help closed under the pointer, the
   * tooltip does not hear it until the pointer has left.
   *
   * @param {PointerEvent} event
   */
  move(event) {
    if (event.pointerType === "touch") return

    this.#over = true
    if (this.#quiet) event.stopImmediatePropagation()
  }

  /**
   * pointerleave on the button: a pinned bubble stays.
   *
   * @param {PointerEvent} event
   */
  leave(event) {
    if (event.pointerType === "touch") return

    this.#over = false
    this.#quiet = false
    if (this.#pinned) event.stopImmediatePropagation()
  }

  /**
   * pointerdown on the button: a press on a showing bubble keeps it, and its
   * click decides.
   *
   * @param {PointerEvent} event
   */
  press(event) {
    if (this.#shown) event.stopImmediatePropagation()
  }

  /**
   * click on the button (a click, a tap, Enter or Space): pins the help, or
   * closes a pinned one.
   *
   * @param {MouseEvent} event
   */
  toggle(event) {
    event.preventDefault()
    event.stopImmediatePropagation()

    this.#pinned = !this.#pinned
    this.#reflect()
    this.#setOpen(this.#pinned)
    if (this.#pinned) this.#announce(this.#helpText())
  }

  /**
   * blur of the button: focus that leaves for no element keeps a pinned
   * bubble. A press outside has closed it already; a press on its text has
   * not.
   *
   * @param {FocusEvent} event
   */
  blur(event) {
    if (this.#pinned && event.relatedTarget === null) event.stopImmediatePropagation()
  }

  /**
   * The tooltip flipped the button's popup state: every close ends the pin.
   *
   * @param {CustomEvent} event - poetry:state-change
   */
  sync(event) {
    if (event.target !== this.triggerTarget) return

    const state = event.detail?.state
    if (state === "popup-open") {
      this.#shown = true
    } else if (state === "popup-closed") {
      this.#shown = false
      this.#pinned = false
      if (this.#over) this.#quiet = true
    } else {
      return
    }
    this.#reflect()
  }

  /**
   * The bubble's dismissal layer heard a press outside it: a press on this
   * button is not one. The bubble's events reach the root from its home
   * while it is moved to the body, naming it as portalTarget.
   *
   * @param {CustomEvent} event - poetry--core--dismissable:interact-outside
   */
  keepOwnPress(event) {
    if ((event.portalTarget || event.target) !== this.#bubble()) return

    const press = event.detail?.originalEvent
    if (press?.composedPath?.().includes(this.triggerTarget)) event.preventDefault()
  }

  /** A morph put the server's attributes back: write the button's state again. */
  morphed() {
    queueMicrotask(() => this.#reflect())
  }

  /**
   * Opens or closes the tooltip through its open value.
   *
   * @param {boolean} open
   */
  #setOpen(open) {
    const tooltip = this.application.getControllerForElementAndIdentifier(this.element, TOOLTIP)
    if (tooltip && tooltip.openValue !== open) tooltip.openValue = open
  }

  /** aria-expanded while pinned, aria-controls while the bubble shows. */
  #reflect() {
    const trigger = this.triggerTarget
    const expanded = String(this.#pinned)
    if (trigger.getAttribute("aria-expanded") !== expanded) trigger.setAttribute("aria-expanded", expanded)

    const bubble = this.#bubble()
    if (this.#shown && bubble) {
      if (trigger.getAttribute("aria-controls") !== bubble.id) trigger.setAttribute("aria-controls", bubble.id)
    } else if (trigger.hasAttribute("aria-controls")) {
      trigger.removeAttribute("aria-controls")
    }
  }

  /**
   * The pointer leaving a pinned bubble does not close it.
   *
   * @param {PointerEvent} event
   */
  #holdBubble(event) {
    if (this.#pinned && event.target === this.#bubble()) event.stopPropagation()
  }

  /**
   * The bubble, found by the tooltip's id pair wherever it is in the page.
   *
   * @returns {HTMLElement | null}
   */
  #bubble() {
    const id = this.triggerTarget.id
    return id ? document.getElementById(id.replace(/-trigger$/, "-content")) : null
  }

  /**
   * The help's text, for the announcement.
   *
   * @returns {string}
   */
  #helpText() {
    return (this.#bubble()?.textContent || "").replace(/\s+/g, " ").trim()
  }
}
