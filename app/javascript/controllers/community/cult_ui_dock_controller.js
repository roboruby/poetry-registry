// The dock's cards: a click on a card, or Enter or Space on it, flips its
// aria-pressed at once, and the item's stylesheet reads that to bounce the
// card, show its open icon in place of its image and the dot under it. A
// card that closes eases back down from wherever its bounce had it, over
// half a second. A Turbo morph puts the server's closed cards back; the
// cards that were open are opened again.
//
// Adapted from cult-ui's dock (MIT, Copyright (c) 2023 Jordan-Gilliam),
// https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { prefersReducedMotion } from "@poetry/motion/policy"

// The way back to rest: half a second, easing out.
const SETTLE = { duration: 500, easing: "cubic-bezier(0, 0, 0.58, 1)" }

export default class extends Controller {
  static targets = ["card"]

  #opened = new Set()
  #settling = new Map()

  /**
   * Opens a closed card and closes an open one.
   *
   * @param {Event} event - the click on the card
   * @returns {void}
   */
  toggle(event) {
    const card = event.currentTarget
    const open = card.getAttribute("aria-pressed") !== "true"
    const lifted = open ? "none" : getComputedStyle(card).translate
    this.#settling.get(card)?.cancel()
    this.#settling.delete(card)
    this.#press(card, open)
    const index = this.cardTargets.indexOf(card)
    if (open) this.#opened.add(index)
    else this.#opened.delete(index)
    if (open || lifted === "none" || prefersReducedMotion()) return

    const settle = card.animate([ { translate: lifted }, { translate: "0 0" } ], SETTLE)
    this.#settling.set(card, settle)
    settle.finished.then(() => this.#settling.delete(card), () => {})
  }

  /**
   * Opens again, after a Turbo morph, the cards that were open.
   *
   * @returns {void}
   */
  morphed() {
    queueMicrotask(() => {
      this.cardTargets.forEach((card, index) => this.#press(card, this.#opened.has(index)))
    })
  }

  /**
   * Writes a card's pressed state when it changes.
   *
   * @param {HTMLElement} card - the card button
   * @param {boolean} open - whether it is open
   * @returns {void}
   */
  #press(card, open) {
    const value = String(open)
    if (card.getAttribute("aria-pressed") !== value) card.setAttribute("aria-pressed", value)
  }
}
