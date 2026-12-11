// Halo segmented: the browser half. The server renders the chosen option
// (Poetry's toggle group marks it data-pressed and aria-checked), and until
// this connects that option wears the thumb's look itself. On connect the
// thumb is placed under it at once and the root takes data-placed, which
// shows the thumb and lets it move: from then on a new choice slides it
// there on the original's spring (stiffness 420, damping 34), as CSS
// transitions on translate and width read from the custom properties
// written here. A resize of the track moves it with the option. Under
// reduced motion (the visitor's setting, or data-motion="reduce" on <html>
// unless data-motion="full") the stylesheet drops the transition and the
// thumb lands at once.
//
// One option is always chosen, as in the original: pressing the chosen
// one again makes the group's controller let go of it, and this presses
// it again through the group's setValue. A new choice dispatches change
// with { value } and writes the value as the text of every element whose
// data-cult-ui-halo-segmented-for names the root's id. A morph puts the
// server's attributes back; the thumb is then placed again at once.
//
// Adapted from cult-ui's halo-segmented (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const TOGGLE_GROUP = "poetry--core--toggle-group"
const GROUP = ':scope > [data-slot="toggle-group"]'
const PRESSED = ':scope > [data-slot="toggle-group-item"][data-pressed]'
const FOR = "data-cult-ui-halo-segmented-for"
const X = "--cult-ui-halo-segmented-thumb-x"
const WIDTH = "--cult-ui-halo-segmented-thumb-width"

export default class extends Controller {
  static targets = ["track", "thumb"]
  static events = ["change"]

  #chosen = null
  #restoreQueued = false

  connect() {
    this.#chosen = this.#pressed()?.dataset.value ?? null
    this.#place()

    if (typeof ResizeObserver === "function" && this.hasTrackTarget) {
      const observer = new ResizeObserver(() => this.#place())
      observer.observe(this.trackTarget)
      scopeOf(this).defer(() => observer.disconnect())
    }
  }

  disconnect() {
    teardown(this)
  }

  /**
   * The group's change: a new choice moves the thumb, is announced and is
   * shown in the bound elements; a change that left nothing pressed (the
   * chosen option pressed again) presses the chosen option again.
   *
   * @param {CustomEvent} event
   * @returns {void}
   */
  change(event) {
    const group = this.#group()
    if (!group || event.target !== group) return

    const value = event.detail?.value ?? null
    if (value === null) {
      if (this.#chosen !== null) this.application.getControllerForElementAndIdentifier(group, TOGGLE_GROUP)?.setValue(this.#chosen)
      return
    }

    this.#place()
    if (value === this.#chosen) return

    this.#chosen = value
    this.#show(value)
    this.dispatch("change", { detail: { value } })
  }

  /**
   * A morph put the server's attributes back: once its burst settles, read
   * the server's choice and place the thumb again at once.
   *
   * @returns {void}
   */
  morphed() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      this.#chosen = this.#pressed()?.dataset.value ?? null
      this.#place()
    })
  }

  /**
   * Places the thumb under the pressed option, in the track's own pixels.
   * The first placement lands at once: the place is committed before
   * data-placed turns the transition on. With no option pressed, or the
   * track not drawn, the thumb stays hidden.
   *
   * @returns {void}
   */
  #place() {
    if (!this.hasTrackTarget || !this.hasThumbTarget) return

    const item = this.#pressed()
    const track = this.trackTarget
    const box = track.getBoundingClientRect()
    const width = layoutWidth(track)
    if (!item || box.width === 0 || width === 0) {
      this.#unplace()
      return
    }

    // The drawn width over the laid-out one: an ancestor's scale (a scaled
    // preview), 1 otherwise.
    const scale = box.width / width
    const rect = item.getBoundingClientRect()
    const thumb = this.thumbTarget
    this.#write(thumb, X, `${round((rect.left - box.left) / scale)}px`)
    this.#write(thumb, WIDTH, `${round(rect.width / scale)}px`)

    if (!this.element.hasAttribute("data-placed")) {
      getComputedStyle(thumb).width
      this.element.setAttribute("data-placed", "")
    }
  }

  /**
   * Hides the thumb until the next placement.
   *
   * @returns {void}
   */
  #unplace() {
    if (this.element.hasAttribute("data-placed")) this.element.removeAttribute("data-placed")
  }

  /**
   * Sets a custom property on an element when it differs.
   *
   * @param {HTMLElement} element
   * @param {string} name
   * @param {string} value
   * @returns {void}
   */
  #write(element, name, value) {
    if (element.style.getPropertyValue(name) !== value) element.style.setProperty(name, value)
  }

  /**
   * Writes the chosen value into every element bound to the root by its id.
   *
   * @param {string} value
   * @returns {void}
   */
  #show(value) {
    const id = this.element.id
    if (!id) return

    for (const element of document.querySelectorAll(`[${FOR}]`)) {
      if (element.getAttribute(FOR) === id && element.textContent !== value) element.textContent = value
    }
  }

  /**
   * Poetry's toggle group in the track.
   *
   * @returns {Element | null}
   */
  #group() {
    return this.hasTrackTarget ? this.trackTarget.querySelector(GROUP) : null
  }

  /**
   * The pressed option, if any.
   *
   * @returns {HTMLElement | null}
   */
  #pressed() {
    return this.#group()?.querySelector(PRESSED) ?? null
  }
}

/**
 * An element's laid-out border-box width in CSS pixels, unrounded (an
 * offsetWidth is whole pixels) and untouched by an ancestor's transform.
 *
 * @param {Element} element
 * @returns {number}
 */
function layoutWidth(element) {
  const style = getComputedStyle(element)
  const width = Number.parseFloat(style.width) || 0
  if (style.boxSizing === "border-box") return width

  return ["paddingLeft", "paddingRight", "borderLeftWidth", "borderRightWidth"]
    .reduce((sum, property) => sum + (Number.parseFloat(style[property]) || 0), width)
}

/**
 * A length rounded to hundredths of a pixel.
 *
 * @param {number} value
 * @returns {number}
 */
function round(value) {
  return Math.round(value * 100) / 100
}
