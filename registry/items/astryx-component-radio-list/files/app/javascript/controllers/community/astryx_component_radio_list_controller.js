// What the radio list does in the browser. The native radios own the arrows,
// the single Tab stop and the form post; this controller adds the rest:
//
//  - the circle follows the radio's live state, and a choice dispatches
//    community--astryx-component-radio-list:change with { value };
//  - a radio kept focusable through aria-disabled refuses to be chosen;
//  - the group stays one Tab stop: Tab on a radio takes the group's other
//    radios out of the Tab order for that press, and when none is checked
//    a forward entry lands on the first enabled radio, a backward one on
//    the last.
//
// Adapted from Astryx's RadioList (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx, packages/core/src/RadioList/RadioList.tsx
// and utils/radioGroupTabStop.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const RADIO = 'input[type="radio"][data-slot="astryx-component-radio-list-input"]'
const INDICATOR = '[data-slot="astryx-component-radio-indicator"]'

export default class extends Controller {
  /** Follows every choice, a form reset and a morph. */
  connect() {
    const scope = scopeOf(this)
    const form = this.element.closest("form")

    scope.listen(this.element, "change", (event) => this.#changed(event))
    scope.listen(this.element, "click", (event) => this.#refuse(event), { capture: true })
    scope.listen(this.element, "keydown", (event) => this.#tab(event))
    scope.listen(this.element, "focusin", (event) => this.#entered(event))
    scope.listen(this.element, "focusout", () => this.#restore())
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#sync()))
    // A reset restores the inputs after its event.
    if (form) scope.listen(form, "reset", () => requestAnimationFrame(() => this.#sync()))
    this.#sync()
  }

  /** Removes the listeners. */
  disconnect() {
    this.#restore()
    teardown(this)
  }

  /**
   * A radio of the group became checked.
   *
   * @param {Event} event
   */
  #changed(event) {
    if (!event.target.matches?.(RADIO) || !event.target.checked) return

    this.#sync()
    this.dispatch("change", { detail: { value: event.target.value } })
  }

  /**
   * A click on a radio that only looks disabled never chooses it.
   *
   * @param {Event} event
   */
  #refuse(event) {
    if (event.target.matches?.(RADIO) && event.target.getAttribute("aria-disabled") === "true") event.preventDefault()
  }

  /** Every circle shows its radio's state. Writes only what changes. */
  #sync() {
    for (const radio of this.#radios()) {
      const state = radio.checked ? "checked" : "unchecked"
      const circle = radio.parentElement?.querySelector(INDICATOR)

      if (circle && circle.dataset.state !== state) circle.dataset.state = state
    }
  }

  /**
   * Tab on a radio of this group: for this press the group's other radios
   * leave the Tab order, so Tab leaves the group.
   *
   * @param {KeyboardEvent} event
   */
  #tab(event) {
    this.#restore()
    if (event.key !== "Tab" || event.ctrlKey || event.metaKey || !event.target.matches?.(RADIO)) return

    const others = this.#radios().filter((radio) => radio !== event.target && radio.name === event.target.name)
    if (others.length === 0) return

    this.saved = others.map((radio) => [radio, radio.getAttribute("tabindex")])
    for (const radio of others) radio.tabIndex = -1
    this.timer = setTimeout(() => this.#restore(), 0)
  }

  /** Puts the radios' own tab indexes back. */
  #restore() {
    clearTimeout(this.timer)
    for (const [radio, tabindex] of this.saved ?? []) {
      if (tabindex === null) radio.removeAttribute("tabindex")
      else radio.setAttribute("tabindex", tabindex)
    }
    this.saved = null
  }

  /**
   * Focus arriving from outside a group with nothing checked: a forward
   * entry lands on the first enabled radio, a backward one on the last.
   *
   * @param {FocusEvent} event
   */
  #entered(event) {
    if (!event.target.matches(":focus-visible") || this.#radios().some((radio) => radio.checked)) return
    if (event.relatedTarget && this.element.contains(event.relatedTarget)) return

    const enabled = this.#radios().filter((radio) => !radio.disabled)
    const at = enabled.indexOf(event.target)
    if (at === -1) return

    const intended = at === enabled.length - 1 ? enabled[at] : enabled[0]
    if (intended !== event.target) intended.focus()
  }

  /** @returns {HTMLInputElement[]} */
  #radios() {
    return [...this.element.querySelectorAll(RADIO)]
  }
}
