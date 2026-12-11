// The toolbar's one Tab stop, its arrow keys and its hint. The row's
// buttons, inputs, links and elements with a tabindex are its items, except
// those inside a nested toolbar or popover, or hidden inside the row.
// Exactly one item holds tabindex="0": the enabled one that holds it now,
// else the first enabled one; a row whose items are all disabled keeps one
// on the one that holds it, or the first. The stop moves only with the keys:
// Left and Right (Up and Down when vertical) move focus and the stop to the
// next or previous enabled item across the lanes and wrap, Home and End go
// to the ends. A key a control inside has already handled (a segmented
// control's arrows, an open list's) is left alone, and so is a caret key in
// a text input until the caret reaches its edge.
//
// On the first keyboard entry from outside the row, a hint below the
// focused item shows the arrow keys "to navigate". It follows focus inside
// the row and closes for good on the first arrow, on Escape, or when focus
// leaves the row.
//
// The roving engine is this controller's own, not Poetry's roving-focus
// controller: that one moves only over items marked as a collection's,
// leaves out the items of a nested group (a segmented control's segments,
// which this row reaches), and gives no stop to disabled items.
//
// Adapted from Astryx's Toolbar (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx, packages/core/src/Toolbar/Toolbar.tsx
// at v0.7.22, with its focus order from hooks/useListFocus.ts (and
// oneTabStopAmong) and its hint from hooks/useKeyboardHint.tsx.
import { Controller } from "@hotwired/stimulus"
import { directionOf } from "@poetry/controllers/helpers/direction"

// What the keys move between, and what ends the row's reach.
const ITEMS = "button, input:not([type='hidden']), a[href], [tabindex]"
const BOUNDARY = "[role='toolbar'], [popover]"
// The anchor the hint is placed below; the row scopes the name.
const ANCHOR = "--astryx-component-toolbar-hint"
const ARROWS = ["ArrowLeft", "ArrowRight", "ArrowUp", "ArrowDown"]
// Text inputs whose caret keeps the arrows until it reaches an edge.
const TEXT_TYPES = ["text", "search", "url", "tel", "email", "password", "number"]

export default class extends Controller {
  static targets = ["hint"]
  static values = { orientation: { type: String, default: "horizontal" } }

  #observer = null
  #morphing = false
  #hintSpent = false
  #anchor = null

  /**
   * Places the stop once every control inside has connected (a nested
   * group stamps its own stop first, as in the original), and watches the
   * items.
   */
  connect() {
    queueMicrotask(() => {
      if (this.element.isConnected) this.#syncStops()
    })
    this.#observer = new MutationObserver(() => this.#syncStops())
    this.#observer.observe(this.element, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ["disabled", "aria-disabled", "hidden", "inert"]
    })
  }

  /** Stops watching and closes the hint. */
  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
    this.#hideHint()
  }

  /**
   * keydown on the row: an arrow or Escape closes the hint; the arrows,
   * Home and End move focus and the stop.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.defaultPrevented) return
    if (this.#hintOpen() && (ARROWS.includes(event.key) || event.key === "Escape")) {
      this.#spendHint()
      if (event.key === "Escape") {
        event.preventDefault()
        return
      }
    }
    if (event.ctrlKey || event.metaKey || event.altKey) return
    if (!(event.target instanceof Element) || event.target.closest(BOUNDARY) !== this.element) return

    const move = this.#moveFor(event.key)
    if (move === null) return
    if (deferToCaret(event.target, event.key) || deferToCaret(document.activeElement, event.key)) return

    const items = this.#items()
    const active = document.activeElement
    const current = items.findIndex((item) => item === active || item.contains(active))
    let nextFrom = current + 1
    let prevFrom = current - 1
    if (current === -1) {
      // Focus on something in the row that is not an item: the item after it.
      const after = items.findIndex((item) => active && active.compareDocumentPosition(item) & Node.DOCUMENT_POSITION_FOLLOWING)
      nextFrom = after === -1 ? items.length : after
      prevFrom = nextFrom - 1
    }

    let target
    if (move === "first") target = find(items, 0, 1, false)
    else if (move === "last") target = find(items, items.length - 1, -1, false)
    else if (move === 1) target = find(items, nextFrom, 1, true)
    else target = find(items, prevFrom, -1, true)

    if (target !== -1) this.#focus(items, items[target])
    event.preventDefault()
  }

  /**
   * focusin on the row: keeps one stop, and on the first keyboard entry
   * from outside shows the hint below the item that took focus.
   *
   * @param {FocusEvent} event
   */
  enter(event) {
    this.#syncStops()
    const target = event.target
    if (!(target instanceof HTMLElement) || this.hasHintTarget && this.hintTarget.contains(target)) return
    if (this.#hintOpen()) {
      this.#anchorTo(target)
      return
    }
    if (this.#hintSpent || !target.matches(":focus-visible")) return
    if (event.relatedTarget instanceof Node && this.element.contains(event.relatedTarget)) return

    this.#showHint(target)
  }

  /**
   * focusout on the row: focus leaving the row closes the hint for good.
   *
   * @param {FocusEvent} event
   */
  leave(event) {
    if (!this.#hintOpen()) return
    if (event.relatedTarget instanceof Node && this.element.contains(event.relatedTarget)) return

    this.#spendHint()
  }

  /** A morph put the server's attributes back: places the stop again once it has finished. */
  morphed() {
    if (this.#morphing) return

    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      this.#syncStops()
    })
  }

  /**
   * One item holds tabindex="0", the rest -1 (the original's
   * oneTabStopAmong).
   */
  #syncStops() {
    const items = this.#items()
    const enabled = items.filter((item) => !isDisabled(item))
    const candidates = enabled.length > 0 ? enabled : items
    const stop = candidates.find((item) => item.getAttribute("tabindex") === "0") ?? candidates[0]
    for (const item of items) setTabIndex(item, item === stop ? "0" : "-1")
  }

  /**
   * Gives the stop to an item and focuses it.
   *
   * @param {HTMLElement[]} items
   * @param {HTMLElement} target
   */
  #focus(items, target) {
    for (const item of items) setTabIndex(item, item === target ? "0" : "-1")
    target.focus()
  }

  /**
   * What a key does: 1 or -1 for the next or previous item, "first" or
   * "last", or null for a key the row leaves alone. Left and Right swap
   * under dir="rtl".
   *
   * @param {string} key
   * @returns {1 | -1 | "first" | "last" | null}
   */
  #moveFor(key) {
    if (key === "Home") return "first"
    if (key === "End") return "last"
    if (this.orientationValue === "vertical") {
      if (key === "ArrowDown") return 1
      if (key === "ArrowUp") return -1
      return null
    }
    if (key !== "ArrowLeft" && key !== "ArrowRight") return null
    const rtl = directionOf(this.element) === "rtl"
    return key === (rtl ? "ArrowLeft" : "ArrowRight") ? 1 : -1
  }

  /**
   * The row's own items, in order: not inside a nested toolbar or popover,
   * not hidden inside the row.
   *
   * @returns {HTMLElement[]}
   */
  #items() {
    return Array.from(this.element.querySelectorAll(ITEMS)).filter((element) => {
      if (element.closest(BOUNDARY) !== this.element) return false
      const hidden = element.parentElement?.closest("[hidden], [inert]")
      return !hidden || hidden === this.element || !this.element.contains(hidden)
    })
  }

  #hintOpen() {
    return this.hasHintTarget && this.hintTarget.matches(":popover-open")
  }

  /**
   * Opens the hint below an item.
   *
   * @param {HTMLElement} item
   */
  #showHint(item) {
    if (!this.hasHintTarget || typeof this.hintTarget.showPopover !== "function") return

    this.#anchorTo(item)
    this.hintTarget.showPopover()
  }

  /** Closes the hint for good. */
  #spendHint() {
    this.#hintSpent = true
    this.#hideHint()
  }

  #hideHint() {
    if (this.#hintOpen()) this.hintTarget.hidePopover()
    this.#anchorTo(null)
  }

  /**
   * Names an item as the hint's anchor, beside any anchor name its own
   * rules give it, and takes the name off the item before.
   *
   * @param {HTMLElement | null} item
   */
  #anchorTo(item) {
    if (this.#anchor === item) return

    this.#anchor?.style.removeProperty("anchor-name")
    this.#anchor = item
    if (!item) return

    const own = getComputedStyle(item).getPropertyValue("anchor-name").trim()
    item.style.setProperty("anchor-name", own && own !== "none" ? `${own}, ${ANCHOR}` : ANCHOR)
  }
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
function find(items, start, step, wrap) {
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
 * Whether an item is disabled: natively or by aria-disabled.
 *
 * @param {HTMLElement} item
 * @returns {boolean}
 */
function isDisabled(item) {
  return item.getAttribute("aria-disabled") === "true" || item.disabled === true || item.hasAttribute("disabled")
}

/**
 * Writes an item's tabindex when it differs.
 *
 * @param {HTMLElement} item
 * @param {string} value
 */
function setTabIndex(item, value) {
  if (item.getAttribute("tabindex") !== value) item.setAttribute("tabindex", value)
}

/**
 * Whether a key belongs to the caret of the text control it came from: a
 * selection, a caret short of the edge in the direction of travel, an
 * editable region with text, or a number field.
 *
 * @param {EventTarget | null} target
 * @param {string} key
 * @returns {boolean}
 */
function deferToCaret(target, key) {
  if (!(target instanceof HTMLElement)) return false

  if (target.isContentEditable) {
    const selection = window.getSelection()
    if (selection && selection.rangeCount > 0 && !selection.isCollapsed) return true
    return (target.closest("[contenteditable]")?.textContent ?? target.textContent ?? "").length > 0
  }
  const text = target instanceof HTMLTextAreaElement || (target instanceof HTMLInputElement && TEXT_TYPES.includes(target.type))
  if (!text) return false

  const { selectionStart, selectionEnd, value } = target
  if (selectionStart === null || selectionStart !== selectionEnd) return true
  if (key === "ArrowLeft" || key === "ArrowUp" || key === "Home") return selectionStart > 0
  if (key === "ArrowRight" || key === "ArrowDown" || key === "End") return selectionStart < value.length
  return false
}
