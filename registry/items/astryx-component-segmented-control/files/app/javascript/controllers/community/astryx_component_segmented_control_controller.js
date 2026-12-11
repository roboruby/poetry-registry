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
  #observer = null

  /** Installs the press guard ahead of the group's own click handling, and keeps the Tab stop on the selected segment. */
  connect() {
    scopeOf(this).listen(this.element, "click", (event) => this.#hold(event), { capture: true })
    scopeOf(this).listen(this.element, "keydown", (event) => this.#leave(event), { capture: true })
    this.#stop()
    this.#observer = new MutationObserver(() => this.#stop())
    this.#observer.observe(this.element, { attributes: true, attributeFilter: ["data-pressed"], subtree: true })
  }

  /** Removes the press guard and the Tab stop's observer. */
  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
    teardown(this)
  }

  /**
   * An arrow key on a disabled selected segment, which the group's roving
   * focus does not know as one of its items: focus and the selection move to
   * the enabled segment beside it, wrapping at the ends.
   *
   * @param {KeyboardEvent} event
   */
  #leave(event) {
    if (event.key !== "ArrowLeft" && event.key !== "ArrowRight") return

    const from = event.target instanceof Element ? event.target.closest(SEGMENT) : null
    if (!from || !this.#owns(from) || !from.hasAttribute("data-pressed") || !from.hasAttribute("data-disabled")) return
    if (this.element.hasAttribute("data-disabled")) return

    const segments = Array.from(this.element.querySelectorAll(SEGMENT)).filter((segment) => this.#owns(segment))
    const rtl = getComputedStyle(this.element).direction === "rtl"
    const forward = (event.key === "ArrowRight") !== rtl
    const here = segments.indexOf(from)
    const beyond = forward ? segments.slice(here + 1) : segments.slice(0, here).reverse()
    const wrapped = forward ? segments.slice(0, here) : segments.slice(here + 1).reverse()
    const target = [...beyond, ...wrapped].find((segment) => !segment.hasAttribute("data-disabled"))
    if (!target) return

    event.preventDefault()
    event.stopImmediatePropagation()
    target.click()
    target.focus()
  }

  /**
   * The selected segment holds the Tab stop, disabled or not. The group's
   * roving focus passes a disabled segment over and would leave the stop on
   * an enabled neighbour, so the stop is set here: 0 on the selected
   * segment, -1 on the others. With no selected segment the group's own
   * stop stays.
   */
  #stop() {
    const segments = Array.from(this.element.querySelectorAll(SEGMENT)).filter((segment) => this.#owns(segment))
    const selected = segments.find((segment) => segment.hasAttribute("data-pressed"))
    if (!selected) return

    for (const segment of segments) {
      const wanted = segment === selected ? "0" : "-1"
      if (segment.getAttribute("tabindex") !== wanted) segment.setAttribute("tabindex", wanted)
    }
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
