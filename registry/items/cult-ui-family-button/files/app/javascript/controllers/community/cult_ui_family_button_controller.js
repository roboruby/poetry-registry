// Family button: a press on the toggle flips the panel between closed and
// open. The controller writes data-state on the root, the frame and the box,
// aria-expanded and the name on the toggle, and data-toggled on the root once
// a person has pressed it, so the turns of the plus and the X play only
// after a press and never at load. The stylesheet springs the box and fades
// the content in.
//
// Adapted from cult-ui's family-button (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  static targets = ["toggle", "content"]
  static events = ["expand", "collapse"]

  static values = {
    // Whether the panel is open; the server renders it.
    expanded: Boolean,
    // The toggle's names, from the server's locale.
    openLabel: String,
    closeLabel: String
  }

  #booted = false
  #pending = false

  connect() {
    // A morph puts the server's attributes back: show this state again.
    scopeOf(this).listen(this.element, "turbo:morph-element", () => this.#morphed())
    this.#reflect()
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

  // A press on the toggle.
  toggle() {
    this.element.setAttribute("data-toggled", "")
    this.expandedValue = !this.expandedValue
    this.dispatch(this.expandedValue ? "expand" : "collapse", { detail: { expanded: this.expandedValue } })
  }

  #morphed() {
    if (this.#pending) return
    this.#pending = true
    queueMicrotask(() => {
      this.#pending = false
      this.#reflect()
    })
  }

  // Writes the state where the stylesheet and assistive technology read it.
  #reflect() {
    const state = this.expandedValue ? "expanded" : "collapsed"
    for (const element of this.element.querySelectorAll('[data-state]')) {
      if (element.getAttribute("data-state") !== state) element.setAttribute("data-state", state)
    }
    if (this.element.getAttribute("data-state") !== state) this.element.setAttribute("data-state", state)
    const expanded = String(this.expandedValue)
    const name = this.expandedValue ? this.closeLabelValue : this.openLabelValue
    for (const toggle of this.toggleTargets) {
      if (toggle.getAttribute("aria-expanded") !== expanded) toggle.setAttribute("aria-expanded", expanded)
      if (name && toggle.getAttribute("aria-label") !== name) toggle.setAttribute("aria-label", name)
    }
  }
}
