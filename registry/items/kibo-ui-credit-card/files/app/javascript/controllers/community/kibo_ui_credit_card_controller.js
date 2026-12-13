// Credit card: the flipper turns over on a tap where the device has no
// hover. Where a pointer can hover, the card turns by hover and on keyboard
// focus in CSS alone, and a click does nothing here. The turn is the
// flipper's data-flipped, which the server never sets, so a morph that puts
// the attributes back is followed by the state being written again.
//
// Adapted from Kibo UI's credit-card (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  #flipped = false

  connect() {
    scopeOf(this).listen(this.element, "turbo:morph-element", (event) => {
      if (event.target === this.element) this.#reflect()
    })
    this.#reflect()
  }

  disconnect() {
    teardown(this)
  }

  // A tap on the card turns it over, or back, on a device without hover.
  tap() {
    if (window.matchMedia("(hover: hover)").matches) return
    this.#flipped = !this.#flipped
    this.#reflect()
  }

  #reflect() {
    this.element.toggleAttribute("data-flipped", this.#flipped)
  }
}
