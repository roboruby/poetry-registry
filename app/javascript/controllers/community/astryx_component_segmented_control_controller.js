// The segmented control's two behaviours over Poetry's single toggle group.
// The arrow keys, Home and End select the segment they move to, as a radio
// group does: the group's roving focus announces the move with its
// cancelable entry event, and the segment is pressed before focus lands on
// it. A press on the selected segment, or on a disabled one, is held back
// before the group hears it, so the control never empties and a disabled
// segment is never chosen; Enter and Space reach the same guard through
// the button's click.
//
// Adapted from Astryx's SegmentedControl (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/SegmentedControl/SegmentedControl.tsx at v0.7.22
// (selection follows focus) and SegmentedControlItem.tsx (a press selects
// only an enabled segment that is not selected).
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// A segment of this control.
const SEGMENT = '[data-slot="toggle-group-item"]'

export default class extends Controller {
  /** Installs the press guard ahead of the group's own click handling. */
  connect() {
    scopeOf(this).listen(this.element, "click", (event) => this.#hold(event), { capture: true })
  }

  /** Removes the press guard. */
  disconnect() {
    teardown(this)
  }

  /**
   * The roving focus's entry: a key moved focus to a segment, which is
   * pressed so the selection follows. A disabled segment never takes the
   * entry (the roving focus skips it); the selected one is left as it is.
   *
   * @param {CustomEvent} event
   */
  follow(event) {
    const segment = event.detail?.item
    if (!(segment instanceof HTMLElement) || !this.#owns(segment)) return
    if (segment.hasAttribute("data-pressed") || this.#disabled(segment)) return

    segment.click()
  }

  /**
   * Holds back a press on the selected segment or a disabled one, so the
   * group neither empties nor chooses it.
   *
   * @param {MouseEvent} event
   */
  #hold(event) {
    const segment = event.target instanceof Element ? event.target.closest(SEGMENT) : null
    if (!segment || !this.#owns(segment)) return
    if (!segment.hasAttribute("data-pressed") && !this.#disabled(segment)) return

    event.stopPropagation()
  }

  /**
   * Whether a segment belongs to this control and not to one inside it.
   *
   * @param {Element} segment
   * @returns {boolean}
   */
  #owns(segment) {
    return segment.closest('[role="radiogroup"]') === this.element
  }

  /**
   * Whether a segment, or the whole control, is disabled.
   *
   * @param {Element} segment
   * @returns {boolean}
   */
  #disabled(segment) {
    return segment.hasAttribute("data-disabled") || this.element.hasAttribute("data-disabled")
  }
}
