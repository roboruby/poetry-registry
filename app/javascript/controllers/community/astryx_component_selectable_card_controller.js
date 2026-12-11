// The input of a selectable card, laid over the whole card. A click on the
// card and Space toggle it natively; this controller adds what the original
// adds to its input:
//
//  - Enter toggles too (a radio only selects, as a second click on it does);
//  - a disabled card, which keeps its tab stop through aria-disabled,
//    refuses clicks, Space and Enter;
//  - each change dispatches community--astryx-component-selectable-card:change
//    with { selected, value } beside the input's native change event.
//
// Adapted from Astryx's SelectableCard (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/SelectableCard/SelectableCard.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  /**
   * A click on a disabled card, by pointer, Space or Enter, changes nothing.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    if (this.#disabled()) event.preventDefault()
  }

  /**
   * Enter toggles the card as Space does; a disabled card takes neither.
   *
   * @param {KeyboardEvent} event
   */
  key(event) {
    if (event.isComposing || event.keyCode === 229) return
    if (event.key !== "Enter" && event.key !== " ") return
    if (this.#disabled()) {
      event.preventDefault()
      return
    }
    if (event.key !== "Enter") return

    event.preventDefault()
    if (this.element.type === "radio" && this.element.checked) return
    this.element.click()
  }

  /** Tells the page the card's selection changed. */
  changed() {
    this.dispatch("change", {
      detail: { selected: this.element.checked, value: this.element.getAttribute("value") }
    })
  }

  /**
   * Whether the card is disabled.
   *
   * @returns {boolean}
   */
  #disabled() {
    return this.element.getAttribute("aria-disabled") === "true"
  }
}
