// The button group's one Tab stop and its disabled state. Exactly one
// member holds tabindex="0" and the rest -1: the first enabled member, or
// the one the arrow keys last moved to, and in a disabled group the first
// member, so a keyboard still reaches it. The arrow keys along the group's
// orientation move focus and the stop to the next or previous enabled
// member and wrap (Left and Right swap under dir="rtl"); Home and End go to
// the first and last. A member is a button, a link or anything with a
// tabindex whose nearest group or popup is this group.
//
// A disabled group (aria-disabled="true" on the root) marks each member
// aria-disabled, so it stays focusable, and holds back every click on one
// before the member hears it: a press, Enter and Space do nothing. The
// stop is repaired when members come or go or change state, on focus, and
// after a morph puts the server's attributes back.
//
// Adapted from Astryx's ButtonGroup (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/ButtonGroup/ButtonGroup.tsx at v0.7.22, with its focus
// order from packages/core/src/hooks/useListFocus.ts (oneTabStopAmong).
import { Controller } from "@hotwired/stimulus"
import { directionOf } from "@poetry/controllers/helpers/direction"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// What can be a member.
const MEMBER = "button, a[href], [tabindex]"
// A member belongs to the nearest of these round it.
const BOUNDARY = '[role="group"], [popover]'

export default class extends Controller {
  #observer = null
  // The members this controller marked aria-disabled.
  #marked = new WeakSet()
  #morphing = false

  /** Marks a disabled group's members, places the stop and watches the members. */
  connect() {
    this.#sync()
    scopeOf(this).listen(this.element, "click", (event) => this.#hold(event), { capture: true })
    this.#observer = new MutationObserver(() => this.#sync())
    this.#observer.observe(this.element, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ["disabled", "aria-disabled", "hidden", "inert"]
    })
  }

  /** Stops watching and removes the click guard. */
  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
    teardown(this)
  }

  /**
   * keydown on the group: the arrows along its orientation, Home and End
   * move focus and the stop. A key with a modifier, or from a member of a
   * group or popup inside this one, is left alone.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.ctrlKey || event.metaKey || event.altKey) return
    if (!(event.target instanceof Element) || event.target.closest(BOUNDARY) !== this.element) return

    const move = this.#moveFor(event.key)
    if (move === null) return

    const members = this.#members()
    const active = document.activeElement
    const current = members.findIndex((member) => member === active || member.contains(active))
    let target = -1
    if (move === "first") target = this.#find(members, 0, 1, false)
    else if (move === "last") target = this.#find(members, members.length - 1, -1, false)
    else if (move === 1) target = this.#find(members, current === -1 ? 0 : current + 1, 1, true)
    else target = this.#find(members, current === -1 ? members.length - 1 : current - 1, -1, true)

    if (target !== -1) this.#focus(members, members[target])
    event.preventDefault()
  }

  /** focusin on the group: keeps one stop. */
  repair() {
    this.#syncStops(this.#members())
  }

  /** A morph put the server's attributes back: marks and places the stop again once it has finished. */
  morphed() {
    if (this.#morphing) return

    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      this.#sync()
    })
  }

  /** Marks or unmarks the members, then places the stop. */
  #sync() {
    const members = this.#members()
    this.#syncDisabled(members)
    this.#syncStops(members)
  }

  /**
   * A disabled group's members are aria-disabled; an enabled group's lose
   * the mark this controller gave them.
   *
   * @param {HTMLElement[]} members
   */
  #syncDisabled(members) {
    const disabled = this.#disabled()
    for (const member of members) {
      if (disabled && member.getAttribute("aria-disabled") !== "true") {
        member.setAttribute("aria-disabled", "true")
        this.#marked.add(member)
      } else if (!disabled && this.#marked.has(member)) {
        member.removeAttribute("aria-disabled")
        this.#marked.delete(member)
      }
    }
  }

  /**
   * One member holds tabindex="0": the enabled one that holds it now, else
   * the first enabled one; with none enabled, the one that holds it or the
   * first.
   *
   * @param {HTMLElement[]} members
   */
  #syncStops(members) {
    const enabled = members.filter((member) => !isDisabled(member))
    const candidates = enabled.length > 0 ? enabled : members
    const stop = candidates.find((member) => member.getAttribute("tabindex") === "0") ?? candidates[0]
    for (const member of members) setTabIndex(member, member === stop ? "0" : "-1")
  }

  /**
   * Gives the stop to a member and focuses it.
   *
   * @param {HTMLElement[]} members
   * @param {HTMLElement} target
   */
  #focus(members, target) {
    for (const member of members) setTabIndex(member, member === target ? "0" : "-1")
    target.focus()
  }

  /**
   * The next enabled member from `start` in the direction of `step`, or -1.
   *
   * @param {HTMLElement[]} members
   * @param {number} start
   * @param {1 | -1} step
   * @param {boolean} wrap
   * @returns {number}
   */
  #find(members, start, step, wrap) {
    const count = members.length
    let index = start
    for (let i = 0; i < count; i++) {
      if (index < 0 || index >= count) {
        if (!wrap) return -1
        index = (index + count) % count
      }
      if (!isDisabled(members[index])) return index
      index += step
    }
    return -1
  }

  /**
   * What a key does along this group's orientation: 1 or -1 for the next or
   * previous member, "first" or "last", or null for a key it leaves alone.
   *
   * @param {string} key
   * @returns {1 | -1 | "first" | "last" | null}
   */
  #moveFor(key) {
    if (key === "Home") return "first"
    if (key === "End") return "last"
    if (this.element.getAttribute("data-orientation") === "vertical") {
      if (key === "ArrowDown") return 1
      if (key === "ArrowUp") return -1
      return null
    }
    const rtl = directionOf(this.element) === "rtl"
    if (key === (rtl ? "ArrowLeft" : "ArrowRight")) return 1
    if (key === (rtl ? "ArrowRight" : "ArrowLeft")) return -1
    return null
  }

  /**
   * A click on a member of a disabled group stops here, before the member
   * or anything round it hears it.
   *
   * @param {MouseEvent} event
   */
  #hold(event) {
    if (!this.#disabled() || !(event.target instanceof Element)) return

    const member = event.target.closest(MEMBER)
    if (!member || !this.#members().includes(member)) return

    event.preventDefault()
    event.stopImmediatePropagation()
  }

  /**
   * The group's members, in order: not hidden inside it, and not a member
   * of a group or popup inside it.
   *
   * @returns {HTMLElement[]}
   */
  #members() {
    return Array.from(this.element.querySelectorAll(MEMBER)).filter((element) => {
      if (element.closest(BOUNDARY) !== this.element) return false

      const hidden = element.parentElement?.closest("[hidden], [inert]")
      return !hidden || hidden === this.element || !this.element.contains(hidden)
    })
  }

  /**
   * Whether the whole group is disabled.
   *
   * @returns {boolean}
   */
  #disabled() {
    return this.element.getAttribute("aria-disabled") === "true"
  }
}

/**
 * Whether a member is disabled: natively or by aria-disabled.
 *
 * @param {HTMLElement} member
 * @returns {boolean}
 */
function isDisabled(member) {
  return member.getAttribute("aria-disabled") === "true" || member.hasAttribute("disabled")
}

/**
 * Writes a member's tabindex when it differs.
 *
 * @param {HTMLElement} member
 * @param {string} value
 */
function setTabIndex(member, value) {
  if (member.getAttribute("tabindex") !== value) member.setAttribute("tabindex", value)
}
