// A collapsible group's coordination, over Poetry's collapsible on each
// item. In a single group, a collapsible that opens closes the others in
// the group, and one that closes leaves none open. A multiple group needs
// nothing. The group announces what is open after every change as
// community--astryx-component-collapsible-group:change, with the open
// values as a list in detail.value.
//
// Adapted from Astryx's CollapsibleGroup (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/Collapsible/CollapsibleGroup.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const STATE = "poetry--core--state"
const ITEM = "[data-astryx-component-collapsible-group-item]"

export default class extends Controller {
  /**
   * poetry:state-change from a collapsible of this group: one that opened
   * closes its siblings in a single group.
   *
   * @param {CustomEvent} event
   */
  changed(event) {
    const state = event.detail?.state
    if (state !== "open" && state !== "closed") return

    const item = event.target.closest?.(ITEM)
    if (!item || item !== event.target || !this.#mine(item)) return

    if (state === "open" && this.element.dataset.type !== "multiple") {
      for (const other of this.#items()) {
        if (other !== item && other.hasAttribute("data-open")) this.#close(other)
      }
    }
    this.dispatch("change", { detail: { value: this.#open() } })
  }

  /** @returns {HTMLElement[]} this group's collapsibles, not a nested group's */
  #items() {
    return [...this.element.querySelectorAll(ITEM)].filter((item) => this.#mine(item))
  }

  /**
   * @param {Element} item
   * @returns {boolean}
   */
  #mine(item) {
    return item.parentElement?.closest('[data-slot="astryx-component-collapsible-group"]') === this.element
  }

  /** @returns {string[]} the values of the open collapsibles */
  #open() {
    return this.#items().filter((item) => item.hasAttribute("data-open")).map((item) => item.dataset.value)
  }

  /** @param {HTMLElement} item */
  #close(item) {
    this.application.getControllerForElementAndIdentifier(item, STATE)?.close()
  }
}
