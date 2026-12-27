// The text animate's start_on_view mode. The keyframes play as soon as the
// page paints; text that is not in view when the controller connects is
// held (data-hidden: its pieces hidden, no animation) until it comes into
// view, and letting go starts every piece's keyframes from the top. Unless
// once is set, leaving the view holds it again, so it plays each time it
// returns, as the original's whileInView does. Under reduced motion it
// holds nothing. A morph puts the hold back; the Turbo cache and a
// disconnect get the finished state.
//
// Adapted from Magic UI's text-animate (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { useInView } from "@poetry/controllers/behaviors/in_view"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static values = { once: { type: Boolean, default: false } }

  #held = false

  connect() {
    if (reducedMotion()) return

    useInView(this, this.element, (inView) => this.#hold(!inView), { once: this.onceValue })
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
