// The switch's two jobs in the browser, over Poetry's switch, which toggles
// itself. A click on the description toggles the switch, as a click on its
// label does, unless it ended a text selection. And while the field is
// loading, a click on the switch, the label or the description goes no
// further: it is held at the root in the capture phase, before the switch
// hears it, so the state stays. Space on the focused switch arrives as a
// click and is held the same way.
//
// Adapted from Astryx's Switch (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx,
// packages/core/src/Switch/Switch.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const HELD = "[data-loading]"
const ROW_PARTS = '[data-slot="astryx-component-switch-box"], [data-slot="astryx-component-switch-text"]'

export default class extends Controller {
  /** Listens for clicks on the root in the capture phase. */
  connect() {
    scopeOf(this).listen(this.element, "click", (event) => this.#hold(event), { capture: true })
  }

  /** Removes the listener. */
  disconnect() {
    teardown(this)
  }

  /**
   * click on the description: toggles the switch, unless the click ended a
   * text selection inside the field.
   *
   * @param {MouseEvent} event
   */
  forward(event) {
    const selection = window.getSelection()

    if (selection && !selection.isCollapsed && event.currentTarget.contains(selection.anchorNode)) return

    this.element.querySelector('[role="switch"]')?.click()
  }

  // A loading field keeps its state: the click is cancelled, so a label
  // does not pass it on, and stopped, so the switch never hears it.
  #hold(event) {
    if (!this.element.matches(HELD)) return
    if (!event.target.closest?.(ROW_PARTS)) return

    event.preventDefault()
    event.stopPropagation()
  }
}
