// The checkbox input's two jobs in the browser, over Poetry's checkbox,
// which toggles itself. A click on the description toggles the checkbox,
// as a click on its label does, unless it ended a text selection. And
// while the field is read-only or loading, a click on the box, the label
// or the description goes no further: it is held at the root in the
// capture phase, before the checkbox hears it, so the state stays. Space
// on the focused checkbox arrives as a click and is held the same way.
// With a live status (the field's live_status:), a host writes the status
// and message values on the root; the field's controller stamps the message
// box, and this one follows the checkbox: aria-invalid for an error and the
// message's id in aria-describedby, right after the description's.
//
// Adapted from Astryx's CheckboxInput (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/CheckboxInput/CheckboxInput.tsx and
// Field/FieldLabel.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const FIELD_STATUS = "data-community--astryx-component-field-status-value"
const FIELD_MESSAGE = "data-community--astryx-component-field-message-value"
const STATUSES = ["error", "warning", "success"]
const HELD = "[data-read-only], [data-loading]"
const ROW_PARTS = '[data-slot="astryx-component-checkbox-input-box"], [data-slot="astryx-component-checkbox-input-text"]'

export default class extends Controller {
  static values = { live: Boolean }

  #watch = null
  #base = []

  /** Listens for clicks on the root in the capture phase, and for a live status. */
  connect() {
    const scope = scopeOf(this)

    scope.listen(this.element, "click", (event) => this.#hold(event), { capture: true })
    if (this.liveValue) {
      this.#base = this.#ids().filter((id) => id !== this.#statusId())
      this.#watch = new MutationObserver(() => this.#reflect())
      this.#watch.observe(this.element, { attributes: true, attributeFilter: [FIELD_STATUS, FIELD_MESSAGE] })
      scope.listen(this.element, "turbo:morph-element", (event) => {
        if (event.target === this.element) queueMicrotask(() => this.#reflect())
      })
    }
  }

  /** Removes the listeners. */
  disconnect() {
    teardown(this)
    this.#watch?.disconnect()
    this.#watch = null
  }

  /**
   * click on the description: toggles the checkbox, unless the click ended
   * a text selection inside the field.
   *
   * @param {MouseEvent} event
   */
  forward(event) {
    const selection = window.getSelection()

    if (selection && !selection.isCollapsed && event.currentTarget.contains(selection.anchorNode)) return

    this.element.querySelector('[role="checkbox"]')?.click()
  }

  // The host's status as the root's values name it: the checkbox invalid for
  // an error, and described by the message box (named after the description)
  // while one shows.
  #reflect() {
    const written = this.element.getAttribute(FIELD_STATUS) ?? ""
    const type = STATUSES.includes(written) ? written : ""
    const text = type ? (this.element.getAttribute(FIELD_MESSAGE) ?? "").trim() : ""
    const box = this.#checkbox()
    if (!box) return

    this.#write(box, "aria-invalid", type === "error" ? "true" : null)
    const ids = [...this.#base]
    if (text) ids.splice(ids.indexOf(`${this.#id()}-description`) + 1, 0, this.#statusId())
    this.#write(box, "aria-describedby", ids.join(" ") || null)
  }

  #checkbox() {
    return this.element.querySelector('[role="checkbox"]')
  }

  #id() {
    return this.#checkbox()?.id
  }

  #statusId() {
    return `${this.#id()}-status`
  }

  #ids() {
    return (this.#checkbox()?.getAttribute("aria-describedby") ?? "").split(/\s+/).filter(Boolean)
  }

  #write(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  // A read-only or loading field keeps its state: the click is cancelled,
  // so a label does not pass it on, and stopped, so the checkbox never
  // hears it.
  #hold(event) {
    if (!this.element.matches(HELD)) return
    if (!event.target.closest?.(ROW_PARTS)) return

    event.preventDefault()
    event.stopPropagation()
  }
}
