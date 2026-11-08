// Holds the element hidden (data-hidden) while it is off screen and lets
// the stylesheet's transition bring it in when it enters the viewport. With
// once it stays shown after the first reveal; otherwise it hides again on
// leaving. The server renders it shown, so without JavaScript or under
// reduced motion nothing is held. A morph puts the hold back; the Turbo
// cache and a disconnect get the finished state.
//
// Adapted from Motion-Primitives' in-view (MIT, Copyright (c) 2024 ibelick),
// https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { useInView } from "@poetry/controllers/behaviors/in_view"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

export default class extends Controller {
  static values = {
    once: { type: Boolean, default: false },
    margin: { type: String, default: "0px" },
    amount: { type: Number, default: 0 }
  }

  #held = false

  connect() {
    if (window.matchMedia?.(REDUCE_QUERY).matches) return

    useInView(this, this.element, (inView) => this.#hold(!inView), {
      once: this.onceValue,
      rootMargin: this.marginValue,
      threshold: this.amountValue
    })
    useListen(this, this.element, "turbo:morph-element", () => this.#reflect())
    useBeforeCache(this, () => this.element.removeAttribute("data-hidden"))
  }

  disconnect() {
    teardown(this)
    this.#hold(false)
  }

  #hold(held) {
    this.#held = held
    this.#reflect()
  }

  #reflect() {
    this.element.toggleAttribute("data-hidden", this.#held)
  }
}
