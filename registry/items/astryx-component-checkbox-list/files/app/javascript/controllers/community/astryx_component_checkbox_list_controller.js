// The required group's one job in the browser. The browser has no required
// state for a group of checkboxes, so while no box of the list is checked
// the first box a person can check carries native required on its form
// input, and aria-required on the box; once any box is checked none does.
// A submit with nothing checked is then blocked by the browser, and the
// box takes focus. Poetry's checkbox keeps its form input hidden from
// assistive technology, so the browser's own message, anchored to that
// input, is not shown: the field's status says it.
//
// Adapted from Astryx's CheckboxList (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/CheckboxList/requiredGroup.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const BOX = '[data-slot="astryx-component-checkbox-input-box"] > [role="checkbox"]'
const INPUT = 'input[type="checkbox"][data-slot="checkbox-input"]'

export default class extends Controller {
  /** Follows every toggle, a blocked submit, a form reset and a morph. */
  connect() {
    const scope = scopeOf(this)
    const form = this.element.closest("form")

    scope.listen(this.element, "change", () => this.#update())
    scope.listen(this.element, "invalid", (event) => this.#invalid(event), { capture: true })
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#update()))
    // A reset restores the inputs after its event, and Poetry's checkbox
    // shows them a frame later.
    if (form) scope.listen(form, "reset", () => requestAnimationFrame(() => requestAnimationFrame(() => this.#update())))
    this.#update()
  }

  /** Removes the listeners. */
  disconnect() {
    teardown(this)
  }

  /**
   * The first box a person can check carries required while none is
   * checked; every other box carries none. Writes only what changes.
   */
  #update() {
    const boxes = [...this.element.querySelectorAll(BOX)]
    const empty = !boxes.some((box) => this.#checked(box))
    const target = empty ? boxes.find((box) => this.#input(box) && this.#enabled(box)) : null

    for (const box of boxes) {
      const on = box === target
      const input = this.#input(box)

      if (input && input.required !== on) input.required = on
      if (on && box.getAttribute("aria-required") !== "true") box.setAttribute("aria-required", "true")
      if (!on && box.hasAttribute("aria-required")) box.removeAttribute("aria-required")
    }
  }

  /**
   * A submit the browser blocked on a box's hidden input: its message is
   * held back and the box itself takes focus.
   *
   * @param {Event} event
   */
  #invalid(event) {
    if (!event.target.matches?.(INPUT)) return

    event.preventDefault()
    event.target.parentElement?.querySelector('[role="checkbox"]')?.focus()
  }

  /**
   * The box's form input, the store Poetry's checkbox writes first.
   *
   * @param {Element} box
   * @returns {HTMLInputElement | null}
   */
  #input(box) {
    return box.parentElement?.querySelector(INPUT) ?? null
  }

  /**
   * Whether the box is checked, read from its input when it has one: the
   * input changes before the box shows it.
   *
   * @param {Element} box
   * @returns {boolean}
   */
  #checked(box) {
    const input = this.#input(box)

    return input ? input.checked : box.getAttribute("aria-checked") === "true"
  }

  /**
   * Whether a person can check the box: neither disabled nor read-only.
   *
   * @param {Element} box
   * @returns {boolean}
   */
  #enabled(box) {
    return box.getAttribute("aria-disabled") !== "true" && box.getAttribute("aria-readonly") !== "true"
  }
}
