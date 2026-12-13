// The library's browser work: the search narrows the cards as a person
// types, the category toggles show one category's section (or every
// section under All), and the sort menu orders the cards inside each
// section and relabels its button. The server draws every card once, in
// its category's section, A-Z; this controller hides, shows and reorders
// them, hides a section left with no card, and shows "No results found."
// in place of the sections when nothing matches.
//
// The toggles are one toggle button group: its own controller presses one
// at a time and says so with community--astryx-component-toggle-button-group:change.
// A second press on the pressed toggle clears that value, which this page
// reads as All again. A row of the overflow menu presses the toggle it
// names, and the menu's button reads how many toggles the row hides
// (written as an attribute its words are drawn from, and as its name, so
// the block's text is the same at every width). Everything is read back from the page (the pressed toggle, the
// field's text, the sort value), so after a Turbo morph puts the server's
// markup back the cards follow it again.
//
// Adapted from Astryx's template-library (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-library"
// A category toggle.
const TOGGLE = '[data-slot="toggle"]'
// One toggle's box in the filter row's overflow list.
const ITEM = '[data-slot="astryx-component-overflow-list-item"]'
// The overflow menu's button.
const TRIGGER = '[data-slot="dropdown-menu-trigger"]'

export default class extends Controller {
  static targets = ["search", "filters", "count", "sortLabel", "empty", "results", "section", "grid", "card"]
  static values = { all: String, sort: String, more: String }

  /** Shows what the page holds: a field the browser refilled, or markup a morph put back. */
  connect() {
    this.#apply()
    this.#count()
  }

  /**
   * The filter row hid or showed toggles: the overflow button reads the
   * hidden count.
   *
   * @param {CustomEvent} event - community--astryx-component-overflow-list:overflow-change
   */
  overflowed(event) {
    if (!this.hasFiltersTarget || !this.filtersTarget.contains(event.target)) return

    this.#count()
  }

  /**
   * The search field's text changed: the cards follow it at once.
   *
   * @param {InputEvent} event
   */
  search(event) {
    if (!this.hasSearchTarget || !this.searchTarget.contains(event.target)) return

    this.#apply()
  }

  /**
   * The category toggles' value changed. A cleared value (the pressed
   * toggle pressed again) is All again, as the original's `v ?? 'All'`.
   *
   * @param {CustomEvent} event - community--astryx-component-toggle-button-group:change
   */
  filter(event) {
    if (!this.hasFiltersTarget || event.target !== this.filtersTarget) return

    if (event.detail?.value == null) {
      this.#press(this.allValue)
      return
    }
    this.#apply()
  }

  /**
   * A menu row of this block was chosen (Poetry's select, bridged home
   * from the open panel): a sort order relabels the sort button and
   * reorders the cards; a category from the overflow menu presses its
   * toggle.
   *
   * @param {CustomEvent} event - poetry:menu:select
   */
  choose(event) {
    const row = event.detail?.item
    if (!(row instanceof Element)) return

    const order = row.getAttribute(`${DATA}-sort`)
    if (order) {
      if (this.sortValue !== order) this.sortValue = order
      if (this.hasSortLabelTarget && this.sortLabelTarget.textContent !== order) this.sortLabelTarget.textContent = order
      this.#apply()
      return
    }
    const category = row.getAttribute(`${DATA}-category`)
    if (category) this.#press(category)
  }

  /**
   * A Turbo morph put the server's markup back on the block: the cards
   * follow the page's state again once the morph is done.
   *
   * @param {Event} event - turbo:morph-element
   */
  morphed(event) {
    if (event.target !== this.element) return

    queueMicrotask(() => this.#apply())
    // The filter row measures again a frame after the morph and says
    // nothing when its hidden set is the same, so the count is read after it.
    requestAnimationFrame(() => requestAnimationFrame(() => this.#count()))
  }

  /**
   * Writes the hidden toggles' count on the overflow button: the attribute
   * its words are drawn from, and its name. With nothing hidden the button
   * is hidden and keeps its last words.
   */
  #count() {
    if (!this.hasCountTarget || !this.hasFiltersTarget) return

    const hidden = this.filtersTarget.querySelectorAll(`${ITEM}[hidden]`).length
    if (hidden === 0) return

    const text = this.moreValue.replaceAll("%{count}", String(hidden))
    if (this.countTarget.getAttribute(`${DATA}-count`) !== text) this.countTarget.setAttribute(`${DATA}-count`, text)
    const trigger = this.countTarget.closest(TRIGGER)
    if (trigger && trigger.getAttribute("aria-label") !== text) trigger.setAttribute("aria-label", text)
  }

  /**
   * Presses the toggle of a category through the toggle itself, so the
   * group releases the others and announces the value. A pressed toggle
   * stays pressed.
   *
   * @param {string} category
   */
  #press(category) {
    const toggle = this.#toggles().find((each) => each.dataset.value === category)
    if (!toggle || toggle.getAttribute("aria-pressed") === "true") return

    toggle.click()
  }

  /** Shows the cards that match the category and the search, each section in the sort's order. */
  #apply() {
    const category = this.#category()
    const text = this.hasSearchTarget ? (this.searchTarget.querySelector("input")?.value ?? "") : ""
    const query = text.trim() ? text.toLowerCase() : null
    const compare = this.#compare()
    let found = false

    for (const section of this.sectionTargets) {
      const open = category === this.allValue || section.getAttribute(`${DATA}-category`) === category
      const cards = this.cardTargets.filter((card) => section.contains(card))
      let shown = 0
      for (const card of cards) {
        const match = open && this.#matches(card, query)
        if (card.hidden === match) card.hidden = !match
        if (match) shown += 1
      }
      const grid = this.gridTargets.find((each) => section.contains(each))
      if (grid && compare) this.#order(grid, cards, compare)
      if (section.hidden !== (shown === 0)) section.hidden = shown === 0
      if (shown > 0) found = true
    }

    if (this.hasEmptyTarget && this.emptyTarget.hidden === !found) this.emptyTarget.hidden = found
    if (this.hasResultsTarget && this.resultsTarget.hidden === found) this.resultsTarget.hidden = !found
  }

  /**
   * Whether a card's name or description holds the query, letter case
   * aside. No query matches every card.
   *
   * @param {HTMLElement} card
   * @param {string | null} query
   * @returns {boolean}
   */
  #matches(card, query) {
    if (query == null) return true

    const name = (card.getAttribute(`${DATA}-name`) ?? "").toLowerCase()
    const description = (card.getAttribute(`${DATA}-description`) ?? "").toLowerCase()
    return name.includes(query) || description.includes(query)
  }

  /**
   * Moves a section's cards into the sort's order, only when they are not
   * in it already.
   *
   * @param {HTMLElement} grid
   * @param {HTMLElement[]} cards - in the page's order
   * @param {(a: HTMLElement, b: HTMLElement) => number} compare
   */
  #order(grid, cards, compare) {
    const sorted = [...cards].sort(compare)
    if (sorted.every((card, index) => card === cards[index])) return

    for (const card of sorted) grid.append(card)
  }

  /**
   * The sort's comparison: A-Z and Z-A by name, Newest by id, highest
   * first. Null for an order it does not know.
   *
   * @returns {((a: HTMLElement, b: HTMLElement) => number) | null}
   */
  #compare() {
    const name = (card) => card.getAttribute(`${DATA}-name`) ?? ""
    const id = (card) => Number(card.getAttribute(`${DATA}-id`))
    switch (this.sortValue) {
      case "A-Z": return (a, b) => name(a).localeCompare(name(b))
      case "Z-A": return (a, b) => name(b).localeCompare(name(a))
      case "Newest": return (a, b) => id(b) - id(a)
      default: return null
    }
  }

  /** @returns {string} The pressed toggle's category, or All while none is pressed. */
  #category() {
    return this.#toggles().find((toggle) => toggle.getAttribute("aria-pressed") === "true")?.dataset.value ?? this.allValue
  }

  /** @returns {HTMLElement[]} The category toggles. */
  #toggles() {
    return this.hasFiltersTarget ? Array.from(this.filtersTarget.querySelectorAll(TOGGLE)) : []
  }
}
