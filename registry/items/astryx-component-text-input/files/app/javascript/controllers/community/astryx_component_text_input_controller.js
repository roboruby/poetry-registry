// Text input: the server renders the field with its text; this controller
// keeps what the original's TextInput does in the browser:
//
// - each keystroke dispatches community--astryx-component-text-input:change
//   with { value }, and the clear button shows only while text is set;
// - Enter dispatches :enter, except while an input method is composing;
// - the clear button empties the input, dispatches :change with "" and
//   focuses the input (at once from the keyboard, inside the press from a
//   pointer, without scrolling);
// - a disabled field keeps its tab stop, takes no typing, and Enter submits
//   nothing; focus inside its box opens the reason's tooltip;
// - a field that is busy announces its start once, politely.
//
// Adapted from Astryx's TextInput (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/TextInput/TextInput.tsx at v0.7.22, with
// utils/ime.ts's composing check. The original's onChange is the change
// event and its onEnter the enter event.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "box", "input", "clear", "announcement" ]
  static values = {
    disabled: Boolean,
    loading: Boolean,
    loadingText: { type: String, default: "Loading" }
  }
  static events = [ "change", "enter" ]

  /** Shows the clear button for the server's text and announces a busy start. */
  connect() {
    this.#flag()
    if (this.loadingValue) this.#say(this.loadingTextValue)
  }

  /** Each keystroke: the text is the value, and the clear button follows it. */
  typed() {
    if (this.disabledValue) return

    this.#flag()
    this.dispatch("change", { detail: { value: this.inputTarget.value } })
  }

  /**
   * Enter dispatches enter unless an input method is composing; a disabled
   * field takes no key and submits nothing on Enter.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (this.disabledValue) {
      if (event.key === "Enter") event.preventDefault()
      return
    }
    if (event.key !== "Enter" || event.isComposing || event.keyCode === 229) return

    this.dispatch("enter", { detail: { value: this.inputTarget.value } })
  }

  /**
   * A press on the box outside the input and its buttons focuses the input.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    if (this.disabledValue || event.target === this.inputTarget) return
    if (event.target instanceof Element && event.target.closest("button")) return

    this.inputTarget.focus()
  }

  /**
   * The clear button's pointerdown: focus stays where it is.
   *
   * @param {PointerEvent} event
   */
  hold(event) {
    if (event.pointerType !== "touch") event.preventDefault()
  }

  /**
   * Empties the input as typing would (an input event, so the change event
   * and every listener see it), then focuses it.
   *
   * @param {MouseEvent} event
   */
  clear(event) {
    const input = this.inputTarget
    if (input.value !== "") {
      input.value = ""
      input.dispatchEvent(new Event("input", { bubbles: true }))
    }
    if (!event || event.detail === 0) input.focus()
    else input.focus({ preventScroll: true })
  }

  /**
   * Focus inside a disabled box opens its tooltip, as focus on the box would.
   *
   * @param {FocusEvent} event
   */
  reveal(event) {
    if (event.target !== this.boxTarget) this.boxTarget.dispatchEvent(new FocusEvent("focus"))
  }

  /**
   * Focus that leaves a disabled box shuts its tooltip.
   *
   * @param {FocusEvent} event
   */
  conceal(event) {
    if (event.relatedTarget instanceof Node && this.boxTarget.contains(event.relatedTarget)) return

    this.boxTarget.dispatchEvent(new FocusEvent("blur"))
  }

  #flag() {
    const on = this.inputTarget.value !== ""
    if (this.element.hasAttribute("data-has-value") !== on) this.element.toggleAttribute("data-has-value", on)
  }

  /**
   * The words for the announcement region: cleared at once and written a
   * frame later, so a repeat is heard again.
   *
   * @param {string} text
   */
  #say(text) {
    if (!this.hasAnnouncementTarget) return

    const region = this.announcementTarget
    region.textContent = ""
    requestAnimationFrame(() => {
      region.textContent = text
    })
  }
}
