// Side panel: a dark panel that opens in place. The server renders the
// state (data-open on the root, the content hidden and inert while
// closed), and the stylesheet moves the width, the height and the
// content's entrance from data-open. This moves the state: a button with
// commandfor: the root's id and command "--toggle", "--open" or "--close"
// opens or closes it, and every such button carries aria-expanded and
// aria-controls, so the page words the button with group-aria-expanded
// classes. The content is unhidden before the panel opens and hidden again
// once the close has played, so nothing in it loads or takes focus while
// the panel is closed. open and close are dispatched after every change.
// Under reduced motion (the visitor's setting, or data-motion="reduce" on
// <html> unless data-motion="full") the change lands at once. A Turbo
// morph puts the server's state back, which is the server's word.
//
// Adapted from cult-ui's side-panel (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// How long the close plays before the content is hidden (ms).
const CLOSE_MS = 750

/**
 * Whether motion is reduced, as Poetry's motion policy decides it:
 * data-motion on <html> ("reduce" or "full") over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
}

/**
 * Sets an attribute only when it changes.
 *
 * @param {Element} element
 * @param {string} name
 * @param {string} value
 * @returns {void}
 */
function write(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}

/** The panel: its state and the buttons that command it. */
export default class extends Controller {
  static targets = ["content", "body"]
  static events = ["open", "close"]

  static values = {
    // Whether the panel is open; the server renders it, this keeps it.
    open: Boolean
  }

  #booted = false
  #shown = false
  #timer = null
  #morphQueued = false

  connect() {
    this.#shown = this.openValue
    this.#apply()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    clearTimeout(this.#timer)
    this.#timer = null
  }

  /** A script or a morph changed the state. */
  openValueChanged(open) {
    if (this.#booted && open !== this.#shown) this.#move(open)
  }

  /**
   * A button's command: --toggle, --open or --close.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command === "--toggle") this.#set(!this.#shown)
    else if (event.command === "--open") this.#set(true)
    else if (event.command === "--close") this.#set(false)
  }

  /** A morph put the server's attributes back: once the burst has passed, the server's state stands. */
  morphed() {
    if (this.#morphQueued) return
    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      if (!this.#booted) return
      if (this.openValue !== this.#shown) this.#move(this.openValue)
      else this.#apply()
    })
  }

  /**
   * Opens or closes, writing the value the page reads.
   *
   * @param {boolean} open
   */
  #set(open) {
    if (open === this.#shown) return
    this.openValue = open
    this.#move(open)
  }

  /**
   * Shows the new state: the content is unhidden before it opens, and
   * hidden once the close has played.
   *
   * @param {boolean} open
   */
  #move(open) {
    this.#shown = open
    clearTimeout(this.#timer)
    this.#timer = null
    const body = this.bodyTarget
    if (open) {
      body.hidden = false
      // Lay the content out closed first, so the grid row grows to it.
      void this.element.offsetHeight
    } else if (reducedMotion()) {
      body.hidden = true
    } else {
      this.#timer = setTimeout(() => {
        this.#timer = null
        if (this.#booted && !this.#shown) body.hidden = true
      }, CLOSE_MS)
    }
    this.#apply()
    this.dispatch(open ? "open" : "close")
  }

  /** Writes the state where the stylesheet and assistive technology read it. */
  #apply() {
    const open = this.#shown
    write(this.element, "data-open", String(open))
    if (this.bodyTarget.inert !== !open) this.bodyTarget.inert = !open
    if (open && this.bodyTarget.hidden) this.bodyTarget.hidden = false
    for (const button of this.#commanders()) {
      write(button, "aria-expanded", String(open))
      write(button, "aria-controls", this.contentTarget.id)
    }
  }

  /**
   * The buttons that command the panel by its id.
   *
   * @returns {Element[]}
   */
  #commanders() {
    const id = this.element.id
    return id ? Array.from(document.querySelectorAll(`[commandfor="${CSS.escape(id)}"]`)) : []
  }
}
