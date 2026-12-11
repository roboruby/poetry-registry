// A tree list's keys, presses and groups. The server renders every row,
// a shut row's group hidden, and the one Tab stop; this controller opens
// and shuts groups (aria-expanded on the row and its chevron, hidden on
// the group), moves focus over the rows that show, keeps the Tab stop on
// the row that last had focus, and says what happened:
// community--astryx-component-tree-list:toggle with { id, expanded } and
// :activate with { id } for a button row, each from the row's <li>. What a
// person opened or shut is written again after a Turbo morph.
//
// Adapted from Astryx's TreeList (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/TreeList/
// TreeList.tsx and TreeListItem.tsx, packages/core/src/hooks/useTreeFocus.ts
// and packages/core/src/utils/typeaheadMatch.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { directionOf } from "@poetry/controllers/helpers/direction"

const ITEM = '[role="treeitem"]'
const TOGGLE = '[data-slot="astryx-component-tree-list-chevron"]'
const ACTION = '[data-slot="astryx-component-tree-list-action"]'
// A press on one of these is the control's, not the row's.
const CONTROL = [
  "button", "a", "input", "select", "textarea", "summary", "label",
  '[contenteditable]:not([contenteditable="false"])', '[role="button"]', '[role="link"]',
  '[role="checkbox"]', '[role="radio"]', '[role="switch"]', '[role="tab"]', '[role="menuitem"]',
  '[role="menuitemcheckbox"]', '[role="menuitemradio"]', '[role="option"]', '[role="combobox"]',
  '[role="listbox"]', '[role="slider"]', '[role="spinbutton"]'
].join(", ")
// Typing in one of these keeps its own keys.
const TEXT = 'input, textarea, select, [contenteditable]:not([contenteditable="false"])'
const KEYS = new Set(["ArrowDown", "ArrowUp", "ArrowRight", "ArrowLeft", "Home", "End", "Enter", " "])
const TYPEAHEAD_RESET = 500
// The stroked and barred letters the typeahead reads as their plain ones.
const STROKED = { đ: "d", Đ: "d", ł: "l", Ł: "l", ø: "o", Ø: "o", ħ: "h", Ħ: "h", ŧ: "t", Ŧ: "t", ƀ: "b", Ƀ: "b", ı: "i" }
const STROKED_CHARS = /[đĐłŁøØħĦŧŦƀɃı]/g
const MARKED_CHARS = /[đĐłŁøØħĦŧŦƀɃıİ]/
const MARKS = /[̀-ͯ]/g

export default class extends Controller {
  static targets = ["tree"]

  #opened = new Map()
  #buffer = ""
  #timer = null
  #morphing = false

  /** Settles the one Tab stop on a row that shows and is not disabled. */
  connect() {
    this.#settleStop()
  }

  /** Drops the typeahead's buffer and its timer. */
  disconnect() {
    clearTimeout(this.#timer)
    this.#timer = null
    this.#buffer = ""
  }

  /**
   * keydown on the tree: arrows, Home and End move; Right and Left open,
   * shut and walk; Enter and Space act; a letter jumps by label.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.defaultPrevented || event.isComposing) return
    if (event.target.closest?.(TEXT)) return

    const items = this.#shown()
    if (items.length === 0) return

    const current = this.#itemOf(event.target)
    const index = current ? items.indexOf(current) : -1

    if (this.#typed(event)) {
      this.#typeahead(event, items, index)
      return
    }
    if (!KEYS.has(event.key)) return

    let key = event.key
    if ((key === "ArrowLeft" || key === "ArrowRight") && directionOf(this.treeTarget) === "rtl") {
      key = key === "ArrowLeft" ? "ArrowRight" : "ArrowLeft"
    }

    switch (key) {
      case "ArrowDown":
        event.preventDefault()
        this.#focusFrom(items, index < 0 ? 0 : index + 1, 1)
        break
      case "ArrowUp":
        event.preventDefault()
        this.#focusFrom(items, index < 0 ? items.length - 1 : index - 1, -1)
        break
      case "ArrowRight":
        if (!current) break
        event.preventDefault()
        if (current.getAttribute("aria-expanded") === "false") {
          this.#toggle(current)
        } else if (current.getAttribute("aria-expanded") === "true") {
          const next = items[index + 1]
          if (next && this.#level(next) > this.#level(current)) this.#focus(next)
        }
        break
      case "ArrowLeft":
        if (!current) break
        event.preventDefault()
        if (current.getAttribute("aria-expanded") === "true") {
          this.#toggle(current)
        } else {
          const parent = items.slice(0, index).reverse().find((item) => this.#level(item) < this.#level(current))
          if (parent) this.#focus(parent)
        }
        break
      case "Home":
        event.preventDefault()
        this.#focusFrom(items, 0, 1)
        break
      case "End":
        event.preventDefault()
        this.#focusFrom(items, items.length - 1, -1)
        break
      default:
        if (!current || this.#disabled(current)) break
        event.preventDefault()
        this.#activate(current)
    }
  }

  /**
   * focusin on the tree: the row that takes focus, by a click or a key,
   * becomes the Tab stop, unless it is disabled.
   *
   * @param {FocusEvent} event
   */
  focused(event) {
    const item = this.#itemOf(event.target)
    if (item && !this.#disabled(item) && this.#shows(item)) this.#moveStop(item)
  }

  /**
   * click on the tree: the chevron opens or shuts its row; a press on the
   * row follows its link, presses its button, or opens or shuts it; a
   * press on a control inside the row is the control's.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const item = this.#itemOf(event.target)
    const row = item && this.#rowOf(item)
    if (!row || !row.contains(event.target)) return

    const toggle = event.target.closest(TOGGLE)
    if (toggle && row.contains(toggle)) {
      if (!this.#disabled(item)) this.#toggle(item)
      return
    }
    if (this.#disabled(item)) return

    const action = row.querySelector(ACTION)
    const control = event.target.closest(CONTROL)
    if (control && row.contains(control)) {
      if (control === action && action.tagName === "BUTTON") this.#activated(item)
      return
    }

    if (action?.tagName === "BUTTON") {
      this.#activated(item)
    } else if (item.hasAttribute("aria-expanded")) {
      this.#toggle(item)
    } else if (action?.matches("a[href]") && !window.getSelection()?.toString()) {
      event.stopPropagation()
      this.#follow(action, event)
    }
  }

  /**
   * auxclick on the tree: a middle press on a link row outside its link
   * opens the link in a new tab, as a middle press on the link would.
   *
   * @param {MouseEvent} event
   */
  auxpress(event) {
    if (event.button !== 1) return

    const item = this.#itemOf(event.target)
    const row = item && this.#rowOf(item)
    if (!row || !row.contains(event.target) || this.#disabled(item) || item.hasAttribute("aria-expanded")) return

    const control = event.target.closest(CONTROL)
    if (control && row.contains(control)) return

    const link = row.querySelector(`${ACTION}[href]`)
    if (!link) return

    event.preventDefault()
    window.open(link.href, "_blank", "noopener")
  }

  /** turbo:morph-element: writes what a person opened or shut again once the morph is done. */
  morphed() {
    if (this.#morphing) return

    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.element.isConnected) return

      for (const [id, open] of this.#opened) {
        const item = this.#items().find((candidate) => candidate.dataset.treeId === id)
        if (item) this.#setOpen(item, open)
      }
      this.#settleStop()
    })
  }

  // --- the rows ---

  /** @returns {HTMLElement[]} this tree's rows, in document order */
  #items() {
    return [...this.treeTarget.querySelectorAll(ITEM)].filter((item) => item.closest('[role="tree"]') === this.treeTarget)
  }

  /** @returns {HTMLElement[]} the rows that show: none of their groups is shut */
  #shown() {
    return this.#items().filter((item) => this.#shows(item))
  }

  /**
   * @param {HTMLElement} item
   * @returns {boolean} whether no shut group holds the row
   */
  #shows(item) {
    return !item.closest('[role="group"][hidden]')
  }

  /**
   * @param {Node} node
   * @returns {HTMLElement | null} the row of this tree holding node
   */
  #itemOf(node) {
    const item = node?.closest?.(ITEM)
    return item && item.closest('[role="tree"]') === this.treeTarget ? item : null
  }

  /**
   * @param {HTMLElement} item
   * @returns {HTMLElement | null} the row's painted box, not its children's
   */
  #rowOf(item) {
    return item.querySelector(':scope > [data-slot="astryx-component-tree-list-row-wrapper"] > [data-slot="astryx-component-tree-list-row"]')
  }

  /**
   * @param {HTMLElement} item
   * @returns {number} the row's aria-level
   */
  #level(item) {
    return Number(item.getAttribute("aria-level")) || 1
  }

  /**
   * @param {HTMLElement} item
   * @returns {boolean} whether the row is disabled
   */
  #disabled(item) {
    return item.getAttribute("aria-disabled") === "true"
  }

  // --- open and shut ---

  /**
   * Opens a shut row or shuts an open one, keeps the choice for a morph,
   * and says so.
   *
   * @param {HTMLElement} item
   */
  #toggle(item) {
    const open = item.getAttribute("aria-expanded") !== "true"
    this.#setOpen(item, open)
    this.#opened.set(item.dataset.treeId, open)
    this.#settleStop()
    this.dispatch("toggle", { target: item, detail: { id: item.dataset.treeId, expanded: open } })
  }

  /**
   * Writes a row's state on it, its chevron and its group. Focus inside a
   * group that shuts moves to the row first, which then holds the Tab
   * stop unless it is disabled.
   *
   * @param {HTMLElement} item
   * @param {boolean} open
   */
  #setOpen(item, open) {
    const group = item.querySelector(':scope > [role="group"]')
    if (!group) return

    if (!open && group.contains(document.activeElement)) {
      if (!this.#disabled(item)) this.#moveStop(item)
      item.focus()
    }
    this.#write(item, "aria-expanded", String(open))
    const chevron = this.#rowOf(item)?.querySelector(TOGGLE)
    if (chevron) this.#write(chevron, "aria-expanded", String(open))
    if (group.hidden === open) group.hidden = !open
  }

  // --- acting ---

  /**
   * Enter or Space on a row: its own link or button (any control but the
   * chevron, first in the row), else opening or shutting it.
   *
   * @param {HTMLElement} item
   */
  #activate(item) {
    const control = [...item.querySelectorAll(`a[href], button:not(${TOGGLE})`)].find((candidate) => candidate.closest(ITEM) === item)
    if (control) {
      control.click()
    } else if (item.hasAttribute("aria-expanded")) {
      this.#toggle(item)
    }
  }

  /**
   * A button row was pressed.
   *
   * @param {HTMLElement} item
   */
  #activated(item) {
    this.dispatch("activate", { target: item, detail: { id: item.dataset.treeId } })
  }

  /**
   * Hands a press on a link row to its link, with the press's modifier
   * keys, so the browser or Turbo opens it where those keys say.
   *
   * @param {HTMLAnchorElement} link
   * @param {MouseEvent} event
   */
  #follow(link, event) {
    const { ctrlKey, shiftKey, altKey, metaKey } = event
    link.dispatchEvent(new MouseEvent("click", { bubbles: true, cancelable: true, view: window, button: 0, ctrlKey, shiftKey, altKey, metaKey }))
  }

  // --- focus and the Tab stop ---

  /**
   * Focuses the first row from start, moving by step, that is not disabled.
   * The ends hold: nothing wraps.
   *
   * @param {HTMLElement[]} items
   * @param {number} start
   * @param {1 | -1} step
   */
  #focusFrom(items, start, step) {
    for (let index = start; index >= 0 && index < items.length; index += step) {
      if (!this.#disabled(items[index])) {
        this.#focus(items[index])
        return
      }
    }
  }

  /**
   * @param {HTMLElement} item
   */
  #focus(item) {
    this.#moveStop(item)
    item.focus()
  }

  /**
   * Makes the row the one Tab stop.
   *
   * @param {HTMLElement} target
   */
  #moveStop(target) {
    for (const item of this.#items()) this.#write(item, "tabindex", item === target ? "0" : "-1")
  }

  /** Keeps one Tab stop on a row that shows and is not disabled: the one that has it, else the first. */
  #settleStop() {
    const items = this.#items()
    const enabled = items.filter((item) => this.#shows(item) && !this.#disabled(item))
    if (enabled.length === 0) return

    this.#moveStop(enabled.find((item) => item.getAttribute("tabindex") === "0") ?? enabled[0])
  }

  // --- typeahead ---

  /**
   * @param {KeyboardEvent} event
   * @returns {boolean} whether the key types a letter (AltGr counts, a shortcut does not)
   */
  #typed(event) {
    const altGraph = event.getModifierState?.("AltGraph") === true
    if (event.key.length !== 1 || KEYS.has(event.key)) return false
    if (event.metaKey || (event.ctrlKey && !altGraph)) return false
    return !event.altKey || altGraph
  }

  /**
   * Adds the key to the buffer and focuses the next row, from the current
   * one, whose label starts with it. A repeated letter moves to the next
   * such row; the buffer empties after half a second.
   *
   * @param {KeyboardEvent} event
   * @param {HTMLElement[]} items
   * @param {number} index
   */
  #typeahead(event, items, index) {
    const buffer = nextBuffer(this.#buffer, event.key)
    if (buffer === null) return

    clearTimeout(this.#timer)
    this.#buffer = buffer
    this.#timer = setTimeout(() => { this.#buffer = "" }, TYPEAHEAD_RESET)

    const start = index >= 0 ? index : 0
    const offset = index >= 0 && buffer.length === 1 ? 1 : 0
    const ordered = [...items.slice(start + offset), ...items.slice(0, start + offset)].filter((item) => !this.#disabled(item))
    const match = findMatch(ordered, (item) => this.#labelOf(item), buffer)
    if (match) {
      event.preventDefault()
      this.#focus(match)
    }
  }

  /**
   * @param {HTMLElement} item
   * @returns {string} the row's label alone, which names it
   */
  #labelOf(item) {
    const label = document.getElementById(item.getAttribute("aria-labelledby"))
    return (label?.textContent ?? item.textContent ?? "").trim()
  }

  /**
   * Writes an attribute only when it changes.
   *
   * @param {Element} element
   * @param {string} name
   * @param {string} value
   */
  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }
}

/**
 * Case, accents, stroked letters and Turkish i fold away.
 *
 * @param {string} text
 * @returns {string}
 */
function fold(text) {
  return text.normalize("NFD").replace(MARKS, "").replace(STROKED_CHARS, (char) => STROKED[char] ?? char).normalize("NFC").toLowerCase()
}

/**
 * Folds only case, Turkish i aside: a typed accent prefers its own letter.
 *
 * @param {string} text
 * @returns {string}
 */
function exactFold(text) {
  return text.normalize("NFC").replace(/I/g, "ı").replace(/İ/g, "i").toLowerCase()
}

/**
 * The buffer after a key: a repeated letter stays one letter (the next
 * match), a lone mark typed first is not a letter.
 *
 * @param {string} buffer
 * @param {string} key
 * @returns {string | null}
 */
function nextBuffer(buffer, key) {
  if (buffer.length === 0 && key !== " " && fold(key).length === 0) return null

  const repeated = buffer.length > 0 && [...buffer].every((char) => fold(char) === fold(key))
  return repeated ? key : buffer + key
}

/**
 * The first item whose label starts with the typed text; a typed accent
 * tries its exact letter first.
 *
 * @param {HTMLElement[]} items
 * @param {(item: HTMLElement) => string} labelOf
 * @param {string} typed
 * @returns {HTMLElement | undefined}
 */
function findMatch(items, labelOf, typed) {
  const marked = MARKED_CHARS.test(typed) || /[̀-ͯ]/.test(typed.normalize("NFD"))
  for (const exact of marked ? [true, false] : [false]) {
    const want = exact ? exactFold(typed) : fold(typed)
    if (want.length === 0) continue

    const match = items.find((item) => (exact ? exactFold(labelOf(item)) : fold(labelOf(item))).startsWith(want))
    if (match) return match
  }
  return undefined
}
