// Banner: the dismiss button removes the banner and hands focus back to
// the element it came from before it entered the banner, so a keyboard
// reader keeps their place; dismiss is dispatched first. Poetry's state
// controller opens and closes the content area; when it flips the
// banner's state, the chevron's name and its tooltip follow (Expand while
// closed, Collapse while open) and toggle is dispatched with { open }.
//
// Adapted from Astryx's Banner (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx, packages/core/src/Banner/Banner.tsx
// at v0.7.22: its onDismiss and onOpenChange callbacks are these events.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle", "tip"]
  static values = {
    // The chevron's name and tooltip while the content is closed, and open.
    expandLabel: String,
    collapseLabel: String
  }
  static events = ["dismiss", "toggle"]

  #origin = null
  #tip = null

  connect() {
    // The tooltip moves its bubble to the body while it shows: hold on to
    // the text inside it from here, where it rests.
    this.#tip = this.hasTipTarget ? this.tipTarget : null
    this.element.addEventListener("focusin", this.#focusEntered, true)
    this.element.addEventListener("pointerdown", this.#pointerPressed, true)
    this.element.addEventListener("poetry:state-change", this.#stateChanged)
  }

  disconnect() {
    this.element.removeEventListener("focusin", this.#focusEntered, true)
    this.element.removeEventListener("pointerdown", this.#pointerPressed, true)
    this.element.removeEventListener("poetry:state-change", this.#stateChanged)
  }

  /** Removes the banner, focus first moved back to where it came from. */
  dismiss() {
    const origin = this.#origin
    this.dispatch("dismiss")
    if (origin?.isConnected) origin.focus()
    this.element.remove()
  }

  // Focus entering the banner names the element it left.
  #focusEntered = (event) => this.#remember(event.relatedTarget)

  // A press comes before focus moves, so the focused element is the origin.
  #pointerPressed = () => this.#remember(document.activeElement)

  #remember(candidate) {
    if (candidate instanceof HTMLElement && candidate !== document.body && !this.element.contains(candidate)) {
      this.#origin = candidate
    }
  }

  // Only the banner's own open and closed states, not those of a tooltip
  // or anything else inside it.
  #stateChanged = (event) => {
    if (event.target !== this.element) return
    const state = event.detail?.state
    if (state !== "open" && state !== "closed") return

    const open = state === "open"
    const label = open ? this.collapseLabelValue : this.expandLabelValue
    if (this.hasToggleTarget && this.toggleTarget.getAttribute("aria-label") !== label) {
      this.toggleTarget.setAttribute("aria-label", label)
    }
    const tip = this.hasTipTarget ? this.tipTarget : this.#tip
    if (tip && tip.textContent !== label) tip.textContent = label
    this.dispatch("toggle", { detail: { open } })
  }
}
