// What the slider row does round Poetry's slider. A press focuses a thumb,
// and the browser counts that focus as visible, so the row marks it as the
// pointer's until a key is pressed: only keyboard focus rings the thumb and
// shows its bubble. The ticks the fill reaches take its colour, and the
// value shown as text follows each move.
// A press on a tick's label sets the nearest thumb to that tick. A disabled
// slider keeps its thumbs as tab stops, so its reason can be read by
// keyboard, and posts nothing. The bubble over a thumb is drawn by the
// stylesheet from the thumb's own value and needs nothing here.
//
// Adapted from Astryx's Slider (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx,
// packages/core/src/Slider/Slider.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const SLIDER = '[data-slot="slider"]'
const THUMB = '[data-slot="slider-thumb"]'
const INPUT = '[data-slot="slider-anchor"] > input[type="hidden"]'
const MARK = '[data-slot="astryx-component-slider-mark"]'
const MARK_LABEL = '[data-slot="astryx-component-slider-mark-label"]'
const WORDS = '[data-slot="astryx-component-slider-value"]'
const POETRY_SLIDER = "poetry--core--slider"
const POINTER = "data-astryx-component-slider-pointer"
// Keys that are only modifiers, which do not bring the ring back.
const MODIFIERS = new Set(["Shift", "Control", "Alt", "Meta"])

export default class extends Controller {
  static values = {
    // The value's words, %{value} standing for the number.
    valueFormat: { type: String, default: "%{value}" },
    // A range's words, %{start} and %{end} standing for its two values.
    rangeFormat: { type: String, default: "%{start} – %{end}" },
    // Whether the slider refuses every change.
    disabled: Boolean
  }

  /** Follows every move, each press and key, focus leaving and a morph. */
  connect() {
    const scope = scopeOf(this)

    scope.listen(this.element, "poetry:slider:change", (event) => this.#show(event.detail.value))
    scope.listen(this.element, "pointerdown", () => this.element.setAttribute(POINTER, ""), { capture: true })
    scope.listen(this.element, "keydown", (event) => this.#key(event), { capture: true })
    scope.listen(this.element, "focusout", (event) => this.#leave(event))
    scope.listen(this.element, "pointerdown", (event) => this.#press(event))
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#restore()))
    this.#restore()
  }

  /** Removes the listeners. */
  disconnect() {
    teardown(this)
  }

  /**
   * Puts back what the server's markup does not carry: a disabled thumb's
   * tab stop and its hidden input's refusal to post. Then shows the values
   * the thumbs hold.
   */
  #restore() {
    if (this.disabledValue) {
      for (const thumb of this.element.querySelectorAll(THUMB)) {
        if (thumb.getAttribute("tabindex") !== "0") thumb.setAttribute("tabindex", "0")
      }
      for (const input of this.element.querySelectorAll(INPUT)) {
        if (!input.disabled) input.disabled = true
      }
    }
    this.#show(this.#values())
  }

  /**
   * A key that is not only a modifier, pressed with no command modifier,
   * makes the focus the keyboard's again.
   *
   * @param {KeyboardEvent} event
   */
  #key(event) {
    if (MODIFIERS.has(event.key) || event.metaKey || event.altKey || event.ctrlKey) return

    if (this.element.hasAttribute(POINTER)) this.element.removeAttribute(POINTER)
  }

  /**
   * Focus leaving the row forgets the press, so the next focus is told
   * apart again; focus a press moves to the other thumb stays the press's.
   *
   * @param {FocusEvent} event
   */
  #leave(event) {
    if (this.element.contains(event.relatedTarget)) return

    this.element.removeAttribute(POINTER)
  }

  /**
   * The values the thumbs hold now.
   *
   * @returns {number[]}
   */
  #values() {
    return [...this.element.querySelectorAll(THUMB)].map((thumb) => Number(thumb.getAttribute("aria-valuenow")))
  }

  /**
   * Colours the ticks the fill reaches and writes the value's words,
   * touching only what changes.
   *
   * @param {number[]} values - one value, or a range's two
   */
  #show(values) {
    if (!Array.isArray(values) || values.length === 0) return

    const low = values.length > 1 ? values[0] : -Infinity
    const high = values[values.length - 1]

    for (const mark of this.element.querySelectorAll(MARK)) {
      const at = Number(mark.dataset.value)
      const filled = values.length > 1 ? at >= low && at <= high : at <= high

      if (filled && mark.getAttribute("data-filled") !== "true") mark.setAttribute("data-filled", "true")
      if (!filled && mark.hasAttribute("data-filled")) mark.removeAttribute("data-filled")
    }

    const words = this.element.querySelector(WORDS)

    if (words) {
      const text = values.length > 1
        ? this.rangeFormatValue.split("%{start}").join(this.#words(values[0])).split("%{end}").join(this.#words(values[1]))
        : this.#words(values[0])

      if (words.textContent !== text) words.textContent = text
    }
  }

  /**
   * A value in the slider's words.
   *
   * @param {number} value
   * @returns {string}
   */
  #words(value) {
    return this.valueFormatValue.split("%{value}").join(String(value))
  }

  /**
   * A primary press on a tick's label sets the nearest thumb (the lower one
   * on a tie) to the tick's value and gives it focus.
   *
   * @param {PointerEvent} event
   */
  #press(event) {
    const label = event.target.closest?.(MARK_LABEL)

    if (!label || !this.element.contains(label) || this.disabledValue || event.button !== 0) return

    const element = this.element.querySelector(SLIDER)
    const slider = element && this.application.getControllerForElementAndIdentifier(element, POETRY_SLIDER)

    if (!slider) return

    event.preventDefault()

    const target = Number(label.dataset.value)
    const values = this.#values()
    const index = values.length > 1 && Math.abs(target - values[1]) < Math.abs(target - values[0]) ? 1 : 0
    const next = [...values]

    next[index] = target
    slider.setValue(next)
    this.element.querySelectorAll(THUMB)[index]?.focus()
  }
}
