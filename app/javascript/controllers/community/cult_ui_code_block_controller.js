// Code block: the frame round Poetry's Tabs and CodeBlock. Poetry's tabs
// controller switches the panel; on its change event this one springs the
// underline from the tab left (or from where the line was, mid-slide) to
// the tab chosen, and marks the root with the direction so the new code
// slides in from that side. A copy (Poetry's clipboard controller on each
// Copy button) holds data-copied on the root for two seconds, which swaps
// the button's Copy for Copied and its icon for a check. The stylesheet
// drops the slides under reduced motion.
//
// Adapted from cult-ui's code-block (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const TRIGGER = '[data-slot="tabs-trigger"]'
// The mark that starts the underline's slide on the tab it slides to.
const SLIDE = "data-cult-ui-code-block-slide"
const UNDERLINE = "community-cult-ui-code-block-underline"
const ENTER = "community-cult-ui-code-block-enter"
const COPIED_MS = 2000

export default class extends Controller {
  #active = null
  #timer = null

  connect() {
    this.#active = this.#current()
  }

  disconnect() {
    clearTimeout(this.#timer)
  }

  /**
   * Poetry's tabs changed: the code slides in from the side of the new tab
   * and the underline springs to it.
   *
   * @param {CustomEvent} event - poetry:tabs:change, with the tab's value
   */
  change(event) {
    const next = this.#triggers().find((trigger) => trigger.dataset.value === String(event.detail?.value))
    const previous = this.#active
    if (!next || next === previous) return

    this.#active = next
    if (!previous || !previous.isConnected) return

    const triggers = this.#triggers()
    this.element.dataset.direction = triggers.indexOf(next) > triggers.indexOf(previous) ? "forward" : "backward"
    this.#slide(previous, next)
  }

  /** A copy landed: Copied shows for two seconds. */
  copied() {
    this.element.setAttribute("data-copied", "")
    clearTimeout(this.#timer)
    this.#timer = setTimeout(() => this.element.removeAttribute("data-copied"), COPIED_MS)
  }

  /**
   * A slide finished: drop its mark, so the next change starts a new one.
   *
   * @param {AnimationEvent} event
   */
  settle(event) {
    if (event.animationName === ENTER) delete this.element.dataset.direction
    if (event.animationName === UNDERLINE) event.target.removeAttribute(SLIDE)
  }

  /**
   * A morph put the server's tab back: follow it.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target === this.element) this.#active = this.#current()
  }

  /**
   * Starts the underline of the tab chosen where the line is drawn now,
   * by its offset and its width relative to the new tab's.
   *
   * @param {HTMLElement} from - the tab left
   * @param {HTMLElement} to - the tab chosen
   */
  #slide(from, to) {
    const start = from.getBoundingClientRect()
    let left = start.left
    let width = start.width
    if (from.hasAttribute(SLIDE)) {
      const line = getComputedStyle(from, "::after")
      left += parseFloat(line.translate) || 0
      width *= parseFloat(line.scale) || 1
    }

    for (const trigger of this.#triggers()) trigger.removeAttribute(SLIDE)
    const end = to.getBoundingClientRect()
    if (!end.width) return

    to.style.setProperty("--cult-ui-code-block-from-x", `${left - end.left}px`)
    to.style.setProperty("--cult-ui-code-block-from-width", `${width / end.width}`)
    void to.offsetWidth
    to.setAttribute(SLIDE, "")
  }

  /** @returns {HTMLElement | null} the active tab */
  #current() {
    return this.#triggers().find((trigger) => trigger.hasAttribute("data-active")) ?? null
  }

  /** @returns {HTMLElement[]} the tabs, in order */
  #triggers() {
    return [...this.element.querySelectorAll(TRIGGER)]
  }
}
