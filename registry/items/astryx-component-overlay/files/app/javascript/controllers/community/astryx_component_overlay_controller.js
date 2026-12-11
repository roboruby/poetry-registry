// The two things an overlay's container does in the browser.
//
// Its radius: the container takes its first child's corner radius, so the
// scrim, which fills the container, is clipped to the media's rounded
// corners.
//
// Touch: on a device that cannot hover, a hover scrim cannot be revealed by
// the pointer, so a tap on the container toggles it. The container's
// data-reveal then reads "open" or "closed" and the scrim is inert while
// closed, as when a host forces it; on a device that hovers it is "hover"
// again. A tap on a control or link inside the container does not toggle.
//
// Adapted from Astryx's Overlay (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx, packages/core/src/Overlay/Overlay.tsx
// and useOverlay.tsx at v0.7.22, with its tap rule from
// packages/core/src/hooks/useClickableContainer.ts.
import { Controller } from "@hotwired/stimulus"

// What a tap leaves to itself instead of toggling the scrim.
const INTERACTIVE = "a[href], button, input, select, textarea, summary, label, [role='button'], [role='link'], [contenteditable]"

export default class extends Controller {
  #media = null
  #listener = null
  #touchOpen = false

  /** Copies the radius and follows whether the device can hover. */
  connect() {
    this.#media = window.matchMedia("(hover: none)")
    this.#listener = () => this.#sync()
    this.#media.addEventListener("change", this.#listener)
    this.#copyRadius()
    this.#sync()
  }

  /** Stops following the device. */
  disconnect() {
    this.#media?.removeEventListener("change", this.#listener)
    this.#media = null
  }

  /**
   * click on the container: a tap on its surface toggles a hover scrim.
   *
   * @param {MouseEvent} event
   */
  toggle(event) {
    if (!this.#touching()) return
    if (event.target.closest(INTERACTIVE)) return

    this.#touchOpen = !this.#touchOpen
    this.#sync()
  }

  /** A morph put the server's attributes back: write the state again. */
  morphed() {
    this.#copyRadius()
    this.#sync()
  }

  #touching() {
    return this.element.dataset.touchToggle === "true" && this.#media?.matches === true
  }

  // The reveal the container should show, and whether the scrim is inert.
  #sync() {
    if (this.element.dataset.touchToggle !== "true") return

    const touching = this.#touching()
    const reveal = touching ? (this.#touchOpen ? "open" : "closed") : "hover"
    if (this.element.dataset.reveal !== reveal) this.element.dataset.reveal = reveal

    const scrim = this.element.querySelector(":scope > [data-slot='astryx-component-overlay-scrim']")
    const inert = touching && !this.#touchOpen
    if (scrim && scrim.inert !== inert) scrim.inert = inert
  }

  #copyRadius() {
    const child = this.element.firstElementChild
    if (!child) return

    const radius = getComputedStyle(child).borderRadius
    if (radius && radius !== "0px" && this.element.style.borderRadius !== radius) this.element.style.borderRadius = radius
  }
}
