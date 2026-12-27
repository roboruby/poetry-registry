// The highlighter's in_view mode. The mark draws in as soon as the page
// paints; a mark that is not in view when the controller connects is held
// (data-hidden: not shown, no animation) until it comes 10% into the
// viewport, and letting go draws it from the start. Once shown it stays.
// Under reduced motion it holds nothing. A morph puts the hold back; the
// Turbo cache and a disconnect get the finished mark.
//
// Adapted from Magic UI's highlighter (MIT, Copyright (c) Magic UI),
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
  #held = false

  connect() {
    if (reducedMotion()) return

    useInView(this, this.element, (inView) => this.#hold(!inView), { once: true, rootMargin: "-10%" })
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
