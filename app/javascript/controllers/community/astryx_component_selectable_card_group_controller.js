// What the selectable card group does in the browser. Each card's native
// input owns the clicks, Space, the arrows and the form post, and the
// card's own controller adds Enter and holds a disabled card still; this
// controller adds the group's part:
//
//  - a choice dispatches community--astryx-component-selectable-card-group:change
//    with { value }: the chosen value for one choice, the values that are
//    on for several, the newest choice last;
//  - one choice stays one: a chosen radio the server set out of the form
//    (a disabled card shown chosen) is cleared when another card is chosen;
//  - one choice stays one Tab stop: Tab on a radio takes the group's other
//    radios out of the Tab order for that press, so Tab leaves the group.
//
// Adapted from Astryx's SelectableCardGroup (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/SelectableCardGroup/SelectableCardGroup.tsx and
// utils/radioGroupTabStop.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const INPUT = '[data-slot="astryx-component-selectable-card-input"]'

export default class extends Controller {
  /** Follows every choice, a form reset and a morph. */
  connect() {
    const scope = scopeOf(this)
    const form = this.element.closest("form")

    scope.listen(this.element, "change", (event) => this.#changed(event))
    scope.listen(this.element, "keydown", (event) => this.#tab(event))
    scope.listen(this.element, "focusout", () => this.#restore())
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#read()))
    // A reset restores the inputs after its event.
    if (form) scope.listen(form, "reset", () => requestAnimationFrame(() => this.#read()))
    this.#read()
  }

  /** Removes the listeners. */
  disconnect() {
    this.#restore()
    teardown(this)
  }

  /**
   * A card of the group was chosen, or for several, turned on or off.
   *
   * @param {Event} event
   */
  #changed(event) {
    const input = event.target
    if (!this.#inputs().includes(input)) return

    if (this.#single()) {
      if (!input.checked) return

      for (const other of this.#inputs()) if (other !== input && other.checked) other.checked = false
      this.dispatch("change", { detail: { value: input.value } })
      return
    }
    this.chosen = this.chosen.filter((value) => value !== input.value)
    if (input.checked) this.chosen.push(input.value)
    this.dispatch("change", { detail: { value: [...this.chosen] } })
  }

  /** Reads the values that are on, in the order the cards stand. */
  #read() {
    this.chosen = this.#inputs().filter((input) => input.checked).map((input) => input.value)
  }

  /**
   * Tab on a radio of this group: for this press the group's other radios
   * leave the Tab order, so Tab leaves the group.
   *
   * @param {KeyboardEvent} event
   */
  #tab(event) {
    this.#restore()
    if (event.key !== "Tab" || event.ctrlKey || event.metaKey || !this.#single()) return

    const radios = this.#inputs()
    if (!radios.includes(event.target)) return

    const others = radios.filter((radio) => radio !== event.target)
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
   * Whether the group is one choice.
   *
   * @returns {boolean}
   */
  #single() {
    return this.element.dataset.type !== "multiple"
  }

  /**
   * The inputs of this group's own cards, not those of a group nested in one.
   *
   * @returns {HTMLInputElement[]}
   */
  #inputs() {
    return [...this.element.querySelectorAll(INPUT)].filter(
      (input) => input.closest(`[data-controller~="${this.identifier}"]`) === this.element
    )
  }
}
