import { Controller } from "@hotwired/stimulus"

/**
 * The text effect's way out, and back in. The entrance is CSS and needs
 * no script. When shown turns false (a Turbo morph of trigger:, a host's
 * script writing the value, or a button's command) the pieces leave last
 * first, each to its preset's hidden look, and the element is hidden once
 * they have gone; when it turns true the element shows again and the
 * entrance plays over. Under reduced motion it hides and shows at once.
 * A button's command (commandfor this element) is --show, --hide or
 * --toggle. Each change dispatches
 * community--motion-primitives-text-effect:start and :complete with
 * { shown }.
 *
 * Adapted from motion-primitives/text-effect (MIT, Copyright (c) 2024 ibelick).
 */
export default class extends Controller {
  static values = { shown: { type: Boolean, default: true } }

  #change = 0

  disconnect() {
    this.#change += 1
  }

  /**
   * Plays the way out or the way in. The first call is for what the server rendered.
   *
   * @param {boolean} shown
   * @param {boolean | undefined} was
   * @returns {void}
   */
  shownValueChanged(shown, was) {
    if (was === undefined) return

    this.element.dataset.state = shown ? "shown" : "leaving"
    if (shown) this.element.hidden = false
    this.dispatch("start", { detail: { shown } })
    this.#settled().then((current) => {
      if (!current) return

      if (!shown) {
        this.element.hidden = true
        this.element.dataset.state = "hidden"
      }
      this.dispatch("complete", { detail: { shown } })
    })
  }

  /**
   * A button's command (commandfor this element): --show, --hide or --toggle.
   *
   * @param {CommandEvent} event
   * @returns {void}
   */
  command(event) {
    if (event.command === "--show") this.shownValue = true
    else if (event.command === "--hide") this.shownValue = false
    else if (event.command === "--toggle") this.shownValue = !this.shownValue
  }

  // Resolves once the pieces' animations have run, with whether this is
  // still the latest change. The animations start with the next frame.
  async #settled() {
    const change = ++this.#change
    await new Promise((resolve) => requestAnimationFrame(resolve))
    await Promise.allSettled(this.element.getAnimations({ subtree: true }).map((animation) => animation.finished))
    return change === this.#change
  }
}
