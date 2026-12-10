// Chat composer drawer: the toggle row (a pointer, Enter or Space) flips the
// drawer between expanded and collapsed at once. It writes aria-expanded and
// the toggle's name, the root's data-collapsed and the content's inert, and
// dispatches toggle with { collapsed }. The server renders the first state;
// a morph puts it back, so the state is kept and written again.
//
// Adapted from Astryx's ChatComposerDrawer (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/Chat/ChatComposerDrawer.tsx at v0.7.22. The original's
// onCollapsedChange callback is the toggle event.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle", "content"]
  static values = { expandLabel: String, collapseLabel: String }
  static events = ["toggle"]

  #collapsed = false

  connect() {
    this.#collapsed = this.element.hasAttribute("data-collapsed")
    this.element.addEventListener("turbo:morph-element", this.#morphed)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#morphed)
  }

  /** A click on the toggle row. */
  toggle() {
    this.#collapsed = !this.#collapsed
    this.#apply()
    this.dispatch("toggle", { detail: { collapsed: this.#collapsed } })
  }

  /** Enter and Space press the row; the page does not scroll for Space. */
  press(event) {
    if (event.key !== "Enter" && event.key !== " ") return
    event.preventDefault()
    this.toggle()
  }

  #morphed = () => {
    requestAnimationFrame(() => this.#apply())
  }

  // Writes only what differs, so a write never wakes another observer.
  #apply() {
    const collapsed = this.#collapsed
    if (this.element.hasAttribute("data-collapsed") !== collapsed) this.element.toggleAttribute("data-collapsed", collapsed)
    if (!this.hasToggleTarget || !this.hasContentTarget) return

    this.#set(this.toggleTarget, "aria-expanded", String(!collapsed))
    this.#set(this.toggleTarget, "aria-label", collapsed ? this.expandLabelValue : this.collapseLabelValue)
    if (this.contentTarget.inert !== collapsed) this.contentTarget.inert = collapsed
  }

  #set(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }
}
