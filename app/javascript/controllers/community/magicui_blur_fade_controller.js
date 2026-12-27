// The blur fade's in_view mode. The keyframes play as soon as the page
// paints; a fade that is not in view when the controller connects is held
// (data-hidden: its starting look, no animation) until it comes within the
// margin, and letting go starts the keyframes from the top. Once shown it
// stays. Under reduced motion it holds nothing. A morph puts the hold back;
// the Turbo cache and a disconnect get the finished state.
//
// Adapted from Magic UI's blur-fade (MIT, Copyright (c) Magic UI),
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
  static values = { margin: { type: String, default: "-50px" } }

  #held = false

  connect() {
    if (reducedMotion()) return

    useInView(this, this.element, (inView) => this.#hold(!inView), { once: true, rootMargin: this.marginValue })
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
