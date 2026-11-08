// The dynamic toolbar: Search opens it and focuses the field; Back or a
// press outside folds it and returns focus to Search. CSS animates the
// width off the root's data-open.
//
// Adapted from motion-primitives/toolbar-dynamic (MIT, Copyright (c) 2024
// ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["search", "input", "folded", "unfolded"]

  connect() {
    this.expanded = this.element.hasAttribute("data-open")
    this.outside = (event) => {
      if (this.expanded && !event.composedPath().includes(this.element)) this.#set(false, false)
    }
    this.reapply = () => this.#reflect()
    document.addEventListener("mousedown", this.outside)
    document.addEventListener("touchstart", this.outside)
    this.element.addEventListener("turbo:morph-element", this.reapply)
  }

  disconnect() {
    document.removeEventListener("mousedown", this.outside)
    document.removeEventListener("touchstart", this.outside)
    this.element.removeEventListener("turbo:morph-element", this.reapply)
  }

  open() {
    this.#set(true, true)
  }

  close() {
    this.#set(false, true)
  }

  #set(open, moveFocus) {
    this.expanded = open
    this.#reflect()
    if (!moveFocus) return
    if (open) this.inputTarget.focus()
    else this.searchTarget.focus()
  }

  #reflect() {
    this.element.toggleAttribute("data-open", this.expanded)
    this.foldedTarget.hidden = this.expanded
    this.unfoldedTarget.hidden = !this.expanded
  }
}
