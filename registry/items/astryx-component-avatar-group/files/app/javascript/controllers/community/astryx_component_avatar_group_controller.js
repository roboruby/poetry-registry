// The avatar group's one Tab stop. The interactive avatars (links and
// buttons) and an overflow button carry data-astryx-component-avatar-item;
// exactly one of them holds tabindex="0" and the rest -1: the first enabled
// one, or the one the arrow keys or a click last moved to. ArrowRight and
// ArrowLeft move focus and the stop to the next or previous enabled item and
// wrap (they swap under dir="rtl"); Home and End go to the first and last. A
// group with no such item is left alone: its avatars are not tab stops.
//
// Adapted from Astryx's AvatarGroup (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/AvatarGroup/AvatarGroup.tsx at v0.7.22, with its focus
// order from packages/core/src/hooks/useListFocus.ts.
import { Controller } from "@hotwired/stimulus"
import { directionOf } from "@poetry/controllers/helpers/direction"

// What the arrow keys move between.
const ITEM = "[data-astryx-component-avatar-item]"

export default class extends Controller {
  #observer = null
  #morphing = false

  /** Places the stop and watches the items. */
  connect() {
    this.#syncStops(this.#items())
    this.#observer = new MutationObserver(() => this.#syncStops(this.#items()))
    this.#observer.observe(this.element, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ["disabled", "aria-disabled", "hidden", "inert"]
    })
  }

  /** Stops watching. */
  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
  }

  /**
   * keydown on the group: the horizontal arrows, Home and End move focus
   * and the stop. A key with a modifier is left alone.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.ctrlKey || event.metaKey || event.altKey) return

    const move = this.#moveFor(event.key)
    if (move === null) return

    const items = this.#items()
    const active = document.activeElement
    const current = items.findIndex((item) => item === active)
    if (current === -1) return

    let target
    if (move === "first") target = this.#find(items, 0, 1, false)
    else if (move === "last") target = this.#find(items, items.length - 1, -1, false)
    else if (move === 1) target = this.#find(items, current + 1, 1, true)
    else target = this.#find(items, current - 1, -1, true)

    if (target !== -1) this.#focus(items, items[target])
    event.preventDefault()
  }

  /**
   * focusin on the group: the item that took focus holds the stop.
   *
   * @param {FocusEvent} event
   */
  repair(event) {
    const items = this.#items()
    const item = event.target instanceof Element ? event.target.closest(ITEM) : null
    if (item && items.includes(item)) for (const member of items) this.#setTabIndex(member, member === item ? "0" : "-1")
    else this.#syncStops(items)
  }

  /** A morph put the server's attributes back: places the stop again once it has finished. */
  morphed() {
    if (this.#morphing) return

    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      this.#syncStops(this.#items())
    })
  }

  /**
   * One item holds tabindex="0": the enabled one that holds it now, else
   * the first enabled one; with none enabled, the one that holds it or the
   * first.
   *
   * @param {HTMLElement[]} items
   */
  #syncStops(items) {
    const enabled = items.filter((item) => !isDisabled(item))
    const candidates = enabled.length > 0 ? enabled : items
    const stop = candidates.find((item) => item.getAttribute("tabindex") === "0") ?? candidates[0]
    for (const item of items) this.#setTabIndex(item, item === stop ? "0" : "-1")
  }

  /**
   * Gives the stop to an item and focuses it.
   *
   * @param {HTMLElement[]} items
   * @param {HTMLElement} target
   */
  #focus(items, target) {
    for (const item of items) this.#setTabIndex(item, item === target ? "0" : "-1")
    target.focus()
  }

  /**
   * The next enabled item from `start` in the direction of `step`, or -1.
   *
   * @param {HTMLElement[]} items
   * @param {number} start
   * @param {1 | -1} step
   * @param {boolean} wrap
   * @returns {number}
   */
  #find(items, start, step, wrap) {
    const count = items.length
    let index = start
    for (let i = 0; i < count; i++) {
      if (index < 0 || index >= count) {
        if (!wrap) return -1
        index = (index + count) % count
      }
      if (!isDisabled(items[index])) return index
      index += step
    }
    return -1
  }

  /**
   * What a key does: 1 or -1 for the next or previous item, "first" or
   * "last", or null for a key it leaves alone.
   *
   * @param {string} key
   * @returns {1 | -1 | "first" | "last" | null}
   */
  #moveFor(key) {
    if (key === "Home") return "first"
    if (key === "End") return "last"
    const rtl = directionOf(this.element) === "rtl"
    if (key === (rtl ? "ArrowLeft" : "ArrowRight")) return 1
    if (key === (rtl ? "ArrowRight" : "ArrowLeft")) return -1
    return null
  }

  /**
   * The items, in order, but not those hidden inside the group.
   *
   * @returns {HTMLElement[]}
   */
  #items() {
    return Array.from(this.element.querySelectorAll(ITEM)).filter((element) => {
      const hidden = element.parentElement?.closest("[hidden], [inert]")
      return !hidden || !this.element.contains(hidden)
    })
  }

  /**
   * Writes an item's tabindex when it differs.
   *
   * @param {HTMLElement} item
   * @param {string} value
   */
  #setTabIndex(item, value) {
    if (item.getAttribute("tabindex") !== value) item.setAttribute("tabindex", value)
  }
}

/**
 * Whether an item is disabled: natively or by aria-disabled.
 *
 * @param {HTMLElement} item
 * @returns {boolean}
 */
function isDisabled(item) {
  return item.getAttribute("aria-disabled") === "true" || item.hasAttribute("disabled")
}
