// Eases the bar to its new width when a Turbo Stream replaces the card. A
// morph keeps the fill and its width transition runs on its own; a replace
// draws a new card, so the controller starts the new fill at the width the
// card it replaced showed (remembered by the card's id, for this page) and
// lets the fill's transition carry it to the new width, as the original's
// bar does between renders. A card without an id draws at its width.
//
// Adapted from assistant-ui's elements-job-progress (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const FILL = '[data-slot="assistant-ui-elements-job-progress-fill"]'

// The widths cards showed, by id, for the page in view: a Turbo visit
// brings a new body and so starts afresh.
const pages = new WeakMap()
const shown = () => {
  let widths = pages.get(document.body)
  if (!widths) pages.set(document.body, (widths = new Map()))
  return widths
}

export default class extends Controller {
  connect() {
    const id = this.element.id
    const fill = this.#fill()
    if (!id || !fill) return
    const before = shown().get(id)
    const width = fill.style.width
    if (before && before.owner !== this && before.width && before.width !== width) {
      fill.style.width = before.width
      fill.getBoundingClientRect()
      fill.style.width = width
    }
    shown().set(id, { width, owner: this })
  }

  // The width this card ends on, unless a newer card with its id has
  // connected already.
  disconnect() {
    const id = this.element.id
    const fill = this.#fill()
    if (!id || !fill) return
    const entry = shown().get(id)
    if (!entry || entry.owner === this) shown().set(id, { width: fill.style.width, owner: this })
  }

  #fill() { return this.element.querySelector(FILL) }
}
