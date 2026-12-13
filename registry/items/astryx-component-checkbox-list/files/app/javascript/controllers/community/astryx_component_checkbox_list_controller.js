// The group's two jobs in the browser. A status a host's script sets (the
// field's live_status:) is reflected where the field cannot reach: every
// box's aria-invalid for an error and the group's aria-describedby naming the
// message box while one shows, read from the field root's status and message
// values, which the field's own controller stamps the message from.
//
// The required group's job: The browser has no required
// state for a group of checkboxes, so while no box of the list is checked
// the first box a person can check carries native required on its form
// input, and aria-required on the box; once any box is checked none does.
// A submit with nothing checked is then blocked by the browser, and the
// box takes focus. Poetry's checkbox keeps its form input hidden from
// assistive technology, so the browser's own message, anchored to that
// input, is not shown: the field's status says it.
//
// Adapted from Astryx's CheckboxList (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/CheckboxList/requiredGroup.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const BOX = '[data-slot="astryx-component-checkbox-input-box"] > [role="checkbox"]'
const INPUT = 'input[type="checkbox"][data-slot="checkbox-input"]'
const FIELD = '[data-slot="field"]'
const FIELD_STATUS = "data-community--astryx-component-field-status-value"
const FIELD_MESSAGE = "data-community--astryx-component-field-message-value"
const STATUSES = ["error", "warning", "success"]

export default class extends Controller {
  static values = { required: Boolean, live: Boolean }

  #watch = null
  #base = []

  /** Follows every toggle, a blocked submit, a form reset and a morph; with a live status, the field's values. */
  connect() {
    const scope = scopeOf(this)
    const form = this.element.closest("form")

    if (this.requiredValue) {
      scope.listen(this.element, "change", () => this.#update())
      scope.listen(this.element, "invalid", (event) => this.#invalid(event), { capture: true })
      scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#update()))
      // A reset restores the inputs after its event, and Poetry's checkbox
      // shows them a frame later.
      if (form) scope.listen(form, "reset", () => requestAnimationFrame(() => requestAnimationFrame(() => this.#update())))
      this.#update()
    }
    const field = this.liveValue ? this.element.closest(FIELD) : null
    if (field) {
      this.#base = this.#ids().filter((id) => id !== this.#statusId())
      this.#watch = new MutationObserver(() => this.#reflect(field))
      this.#watch.observe(field, { attributes: true, attributeFilter: [FIELD_STATUS, FIELD_MESSAGE] })
      scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#reflect(field)))
    }
  }

  /** Removes the listeners. */
  disconnect() {
    teardown(this)
    this.#watch?.disconnect()
    this.#watch = null
  }

  /**
   * The host's status as the field's values name it: every box
   * invalid for an error, and the group described by the message
   * box (named after the description) while one shows.
   *
   * @param {Element} field
   */
  #reflect(field) {
    const written = field.getAttribute(FIELD_STATUS) ?? ""
    const type = STATUSES.includes(written) ? written : ""
    const text = type ? (field.getAttribute(FIELD_MESSAGE) ?? "").trim() : ""

    for (const box of this.element.querySelectorAll(BOX)) this.#write(box, "aria-invalid", type === "error" ? "true" : null)

    const ids = [...this.#base]
    if (text) ids.splice(ids.indexOf(`${this.element.id}-desc`) + 1, 0, this.#statusId())
    this.#write(this.element, "aria-describedby", ids.join(" ") || null)
  }

  #statusId() {
    return `${this.element.id}-status`
  }

  #ids() {
    return (this.element.getAttribute("aria-describedby") ?? "").split(/\s+/).filter(Boolean)
  }

  #write(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  /**
   * The first box a person can check carries required while none is
   * checked; every other box carries none. Writes only what changes.
   */
  #update() {
    const boxes = [...this.element.querySelectorAll(BOX)]
    const empty = !boxes.some((box) => this.#checked(box))
    const target = empty ? boxes.find((box) => this.#input(box) && this.#enabled(box)) : null

    for (const box of boxes) {
      const on = box === target
      const input = this.#input(box)

      if (input && input.required !== on) input.required = on
      if (on && box.getAttribute("aria-required") !== "true") box.setAttribute("aria-required", "true")
      if (!on && box.hasAttribute("aria-required")) box.removeAttribute("aria-required")
    }
  }

  /**
   * A submit the browser blocked on a box's hidden input: its message is
   * held back and the box itself takes focus.
   *
   * @param {Event} event
   */
  #invalid(event) {
    if (!event.target.matches?.(INPUT)) return

    event.preventDefault()
    event.target.parentElement?.querySelector('[role="checkbox"]')?.focus()
  }

  /**
   * The box's form input, the store Poetry's checkbox writes first.
   *
   * @param {Element} box
   * @returns {HTMLInputElement | null}
   */
  #input(box) {
    return box.parentElement?.querySelector(INPUT) ?? null
  }

  /**
   * Whether the box is checked, read from its input when it has one: the
   * input changes before the box shows it.
   *
   * @param {Element} box
   * @returns {boolean}
   */
  #checked(box) {
    const input = this.#input(box)

    return input ? input.checked : box.getAttribute("aria-checked") === "true"
  }

  /**
   * Whether a person can check the box: neither disabled nor read-only.
   *
   * @param {Element} box
   * @returns {boolean}
   */
  #enabled(box) {
    return box.getAttribute("aria-disabled") !== "true" && box.getAttribute("aria-readonly") !== "true"
  }
}
