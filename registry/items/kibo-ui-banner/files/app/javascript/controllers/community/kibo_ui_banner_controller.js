// Banner: the server renders it shown or hidden. A press on the close
// button hides it and dispatches close; a script or a morph that writes the
// visible value shows or hides it again with no event, as a controlled
// prop would.
//
// Adapted from Kibo UI's banner (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  static events = ["close"]

  static values = {
    // Whether the banner shows.
    visible: { type: Boolean, default: true }
  }

  connect() {
    scopeOf(this).listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    this.#reflect()
  }

  disconnect() {
    teardown(this)
  }

  visibleValueChanged() {
    this.#reflect()
  }

  // A person pressed close: hide, and say so.
  close() {
    if (!this.visibleValue) return
    this.visibleValue = false
    this.dispatch("close")
  }

  #reflect() {
    const hidden = !this.visibleValue
    if (this.element.hasAttribute("hidden") !== hidden) this.element.toggleAttribute("hidden", hidden)
  }

  // A morph puts the server's attributes back.
  #morphed(event) {
    if (event.target === this.element) this.#reflect()
  }
}
