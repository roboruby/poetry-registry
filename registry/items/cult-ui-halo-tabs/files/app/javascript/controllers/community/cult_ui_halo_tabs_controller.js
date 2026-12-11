// Halo tabs: the box round Poetry's Tabs. Poetry's tabs controller chooses
// the tab and shows its panel; this one measures the chosen trigger against
// the root and writes its left, top, width and height as custom properties,
// which the stylesheet places the indicator from and glides between. It
// measures on connect, on poetry:tabs:change, and when the root or a
// trigger changes size. The first placement is committed with no
// transition, then the root is marked placed.
//
// Adapted from cult-ui's halo-tabs (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const TRIGGER = '[data-slot="tabs-trigger"]'
const PREFIX = "--cult-ui-halo-tabs-"
const PLACED = "data-placed"
const SNAP = "data-snap"

export default class extends Controller {
  #observer = null
  #last = {}

  connect() {
    this.#observer = new ResizeObserver(() => this.#measure(true))
    this.#observer.observe(this.element)
    for (const trigger of this.element.querySelectorAll(TRIGGER)) this.#observer.observe(trigger)
    this.#measure(true)
  }

  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
  }

  /**
   * Poetry's tabs changed: the indicator glides to the chosen trigger.
   *
   * @param {CustomEvent} event - poetry:tabs:change, from the Tabs root
   */
  change(event) {
    if (event.target?.parentElement !== this.element) return

    this.#measure(false)
  }

  /**
   * A morph put the server's attributes back: place the indicator again.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target !== this.element) return

    this.#last = {}
    this.#measure(true)
  }

  /**
   * Writes the chosen trigger's box, measured from the root, as custom
   * properties (only the ones that changed). A resize or the first
   * placement lands at once; a tab change glides.
   *
   * @param {boolean} immediate - land with no transition
   */
  #measure(immediate) {
    const trigger = this.element.querySelector(`${TRIGGER}[data-active]`)
    if (!trigger) return

    const box = trigger.getBoundingClientRect()
    if (!box.width) return

    const root = this.element.getBoundingClientRect()
    const next = {
      left: box.left - root.left,
      top: box.top - root.top,
      width: box.width,
      height: box.height
    }
    const changed = Object.keys(next).filter((key) => this.#last[key] !== next[key])
    const first = !this.element.hasAttribute(PLACED)
    if (changed.length === 0 && !first) return

    const snap = immediate || first
    if (snap) this.element.setAttribute(SNAP, "")
    for (const key of changed) this.element.style.setProperty(`${PREFIX}${key}`, `${next[key]}px`)
    this.#last = next
    if (snap) void this.element.offsetWidth
    if (first) this.element.setAttribute(PLACED, "")
    if (snap) {
      void this.element.offsetWidth
      this.element.removeAttribute(SNAP)
    }
  }
}
