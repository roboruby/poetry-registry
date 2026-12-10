// Expandable: a card that springs open to show more. A click on the card,
// or Enter or Space on its toggle, flips it between collapsed and
// expanded: the controller writes data-state on the root, the card and
// each region, and aria-expanded on the toggle, and the stylesheet springs
// the card's box and the regions to the new state. A click on a control
// inside the card (a button, a link, anything focusable) is that
// control's and leaves the card as it is. With hoverToExpand the card
// opens while the pointer or focus is in it, after expandDelay, and closes
// after collapseDelay once both have left. Where a height is left out the
// controller measures the content and hands its height to the stylesheet.
// expand and collapse are dispatched as the card starts to change.
//
// Adapted from cult-ui's expandable (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// What a click inside the card may land on and act on by itself.
const CONTROLS = [
  "a[href]", "button", "input", "select", "textarea", "summary", "label", '[role="button"]', '[role="link"]',
  '[tabindex]:not([tabindex="-1"])', '[contenteditable]:not([contenteditable="false"])'
].join(", ")
const CARD = '[data-slot="cult-ui-expandable-card"]'
const MEASURED = "--cult-ui-expandable-measured-height"
const TOGGLED = "data-cult-ui-expandable-toggled"

export default class extends Controller {
  static targets = ["card", "toggle", "body", "region"]
  static events = ["expand", "collapse"]

  static values = {
    // Whether the card is expanded; the server renders it.
    expanded: Boolean,
    // Opens the card while the pointer or focus is in it.
    hoverToExpand: Boolean,
    // With hoverToExpand, milliseconds before it opens and before it closes.
    expandDelay: { type: Number, default: 0 },
    collapseDelay: { type: Number, default: 0 },
    // Whether a height follows the content, measured here.
    measure: Boolean
  }

  #booted = false
  #timer = null
  #pending = false

  connect() {
    const scope = scopeOf(this)
    // A morph puts the server's attributes back: show this state again.
    scope.listen(this.element, "turbo:morph-element", () => this.#morphed())
    scope.defer(() => clearTimeout(this.#timer))
    if (this.measureValue && this.hasBodyTarget) {
      const observer = new ResizeObserver(() => this.#measure())
      observer.observe(this.bodyTarget)
      scope.defer(() => observer.disconnect())
    }
    this.#refresh()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  // A script or a morph changed the state.
  expandedValueChanged() {
    if (this.#booted) this.#reflect()
  }

  // A click on the card, or the toggle's Enter or Space: flips the card
  // unless the click belongs to a control inside it or to a card inside it.
  toggle(event) {
    if (event?.type === "click" && !this.#owns(event.target)) return
    this.#set(!this.expandedValue)
  }

  // Opens the card; for a control of the page's own.
  expand() {
    this.#set(true)
  }

  // Closes the card; for a control of the page's own.
  collapse() {
    this.#set(false)
  }

  // The pointer, or focus from outside, came into the card.
  enter(event) {
    if (!this.hoverToExpandValue || this.#within(event)) return
    this.#schedule(true, this.expandDelayValue)
  }

  // The pointer, or focus to outside, left the card.
  leave(event) {
    if (!this.hoverToExpandValue || this.#within(event)) return
    if (event.type === "mouseleave" && this.cardTarget.contains(document.activeElement)) return
    this.#schedule(false, this.collapseDelayValue)
  }

  // A focus move from one place in the card to another.
  #within(event) {
    return event.type.startsWith("focus") && this.cardTarget.contains(event.relatedTarget)
  }

  #schedule(open, delay) {
    clearTimeout(this.#timer)
    if (open !== this.expandedValue) this.#timer = setTimeout(() => this.#set(open), delay)
  }

  // Whether a click on +target+ is the card's to answer.
  #owns(target) {
    if (target.closest(CARD) !== this.cardTarget) return false
    const control = target.closest(CONTROLS)
    return !control || control === this.toggleTarget || !this.cardTarget.contains(control)
  }

  #set(open) {
    clearTimeout(this.#timer)
    if (open === this.expandedValue) return
    this.expandedValue = open
    for (const region of this.regionTargets) {
      if (!region.hasAttribute(TOGGLED)) region.setAttribute(TOGGLED, "")
    }
    this.#reflect()
    this.dispatch(open ? "expand" : "collapse", { detail: { expanded: open } })
  }

  // A morph's burst of elements, answered once.
  #morphed() {
    if (this.#pending) return
    this.#pending = true
    queueMicrotask(() => {
      this.#pending = false
      this.#refresh()
    })
  }
  
  #refresh() {
    this.#reflect()
    if (this.measureValue) this.#measure()
  }

  // Writes the state where the stylesheet and assistive technology read it.
  #reflect() {
    const state = this.expandedValue ? "expanded" : "collapsed"
    for (const element of [this.element, ...this.cardTargets, ...this.regionTargets]) {
      if (element.getAttribute("data-state") !== state) element.setAttribute("data-state", state)
    }
    const expanded = String(this.expandedValue)
    for (const toggle of this.toggleTargets) {
      if (toggle.getAttribute("aria-expanded") !== expanded) toggle.setAttribute("aria-expanded", expanded)
    }
  }

  // Hands the content's height to the card, for a height left out.
  #measure() {
    if (!this.hasBodyTarget || !this.hasCardTarget) return
    const height = `${this.bodyTarget.getBoundingClientRect().height}px`
    if (this.cardTarget.style.getPropertyValue(MEASURED) !== height) this.cardTarget.style.setProperty(MEASURED, height)
  }
}
