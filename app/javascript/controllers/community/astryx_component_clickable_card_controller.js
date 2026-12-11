// The control of a clickable card that has no destination. A press on the
// card (the control's layer covers it) dispatches
// community--astryx-component-clickable-card:click from the control, and a
// disabled card, which keeps its tab stop, dispatches nothing.
//
// Adapted from Astryx's ClickableCard (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/ClickableCard/ClickableCard.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  /** Tells the page the card was pressed. */
  press(event) {
    if (this.element.getAttribute("aria-disabled") === "true") return
    this.dispatch("click", { detail: { label: this.element.getAttribute("aria-label") }, cancelable: false })
  }
}
