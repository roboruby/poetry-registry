// The toggle button group's shared value over Poetry's toggles. Each toggle
// flips its own aria-pressed and data-pressed on click; this controller reads
// the result after that. In single mode it releases the other toggles when one
// becomes pressed (pressing the pressed one again leaves none pressed), and in
// both modes it announces the new value with a change event on the group.
//
// Adapted from Astryx's ToggleButtonGroup (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/ToggleButton/ToggleButtonGroup.tsx at v0.7.22
// (the single value clears on a second press, the multiple value is a set).
import { Controller } from "@hotwired/stimulus"
import { setState } from "@poetry/controllers/helpers/state"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// A member of this group.
const MEMBER = '[data-slot="toggle"]'

export default class extends Controller {
  /** Listens for a member's click, after the toggle's own flip has run. */
  connect() {
    scopeOf(this).listen(this.element, "click", (event) => this.#pressed(event))
  }

  /** Removes the click listener. */
  disconnect() {
    teardown(this)
  }

  /**
   * A click reached the group: the clicked member has already flipped. In
   * single mode the other members are released when it is now pressed; the
   * group's value is then announced.
   *
   * @param {MouseEvent} event
   */
  #pressed(event) {
    const member = event.target instanceof Element ? event.target.closest(MEMBER) : null
    if (!member || !this.#owns(member) || member.hasAttribute("disabled")) return

    if (this.#single() && member.getAttribute("aria-pressed") === "true") {
      for (const other of this.#members()) {
        if (other !== member && other.getAttribute("aria-pressed") === "true") this.#release(other)
      }
    }
    this.dispatch("change", { detail: { value: this.#value() } })
  }

  /**
   * The group's value: a string or null in single mode, an array of the
   * pressed members' values in multiple.
   *
   * @returns {string | string[] | null}
   */
  #value() {
    const values = this.#members().filter((member) => member.getAttribute("aria-pressed") === "true").map((member) => member.dataset.value)
    return this.#single() ? (values[0] ?? null) : values
  }

  /**
   * Releases a member the way the toggle itself does: aria-pressed and the
   * data-pressed presence attribute together.
   *
   * @param {Element} member
   */
  #release(member) {
    member.setAttribute("aria-pressed", "false")
    setState(member, "unpressed")
  }

  /** @returns {boolean} Whether the group holds one value at a time. */
  #single() {
    return this.element.dataset.type !== "multiple"
  }

  /** @returns {HTMLElement[]} The group's own members. */
  #members() {
    return Array.from(this.element.querySelectorAll(MEMBER)).filter((member) => this.#owns(member))
  }

  /**
   * Whether a member belongs to this group and not to one inside it.
   *
   * @param {Element} member
   * @returns {boolean}
   */
  #owns(member) {
    return member.closest('[role="group"]') === this.element
  }
}
