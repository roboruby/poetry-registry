// Chat composer: a click on the body's empty space puts the caret in the
// field, and focus that reaches the field from the keyboard rings the whole
// body (data-keyboard-focus) where a pointer's focus does not. The last
// input on the page decides: a key press makes it the keyboard, a press of
// the pointer the pointer, and before either it counts as the keyboard.
//
// Adapted from Astryx's ChatComposer (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/Chat/ChatComposer.tsx and utils/interactionModality.ts
// at v0.7.22.
import { Controller } from "@hotwired/stimulus"

// What counts as the field: Poetry's textarea, or an editable in its place.
const EDITOR = 'textarea, [contenteditable="true"], [role="textbox"], input:not([type]), input[type="text"], input[type="search"]'
// A click on one of these does its own work and keeps its own focus.
const OWN_CLICK = 'button, a, [role="button"], [role="option"], [contenteditable="true"], textarea, input, select, label'

export default class extends Controller {
  static targets = ["body"]

  #keyboard = true
  #ringed = false

  connect() {
    document.addEventListener("keydown", this.#keyPressed, true)
    document.addEventListener("pointerdown", this.#pointerPressed, true)
    if (!this.hasBodyTarget) return

    const body = this.bodyTarget
    body.addEventListener("click", this.#clicked)
    body.addEventListener("pointerdown", this.#bodyPressed, true)
    body.addEventListener("focusin", this.#focusEntered, true)
    body.addEventListener("focusout", this.#focusLeft, true)
    body.addEventListener("turbo:morph-element", this.#morphed)
  }

  disconnect() {
    document.removeEventListener("keydown", this.#keyPressed, true)
    document.removeEventListener("pointerdown", this.#pointerPressed, true)
    if (!this.hasBodyTarget) return

    const body = this.bodyTarget
    body.removeEventListener("click", this.#clicked)
    body.removeEventListener("pointerdown", this.#bodyPressed, true)
    body.removeEventListener("focusin", this.#focusEntered, true)
    body.removeEventListener("focusout", this.#focusLeft, true)
    body.removeEventListener("turbo:morph-element", this.#morphed)
  }

  // A key with no command modifier is the keyboard; a shortcut says nothing.
  #keyPressed = (event) => {
    if (event.metaKey || event.altKey || event.ctrlKey) return
    this.#keyboard = true
  }

  #pointerPressed = () => {
    this.#keyboard = false
  }

  // A press inside the body takes the ring away before focus moves.
  #bodyPressed = () => this.#ring(false)

  // Focus reaching the field from the keyboard rings the body; focus on
  // anything else in it (a header button rings itself) does not.
  #focusEntered = (event) => {
    const target = event.target
    this.#ring(this.#keyboard && target instanceof Element && target.matches(EDITOR))
  }

  #focusLeft = (event) => {
    if (!this.bodyTarget.contains(event.relatedTarget)) this.#ring(false)
  }

  // A click on empty space (the padding, a row's gap) puts the caret in
  // the field; a control, an option or the field itself keeps the click.
  #clicked = (event) => {
    const target = event.target
    if (!(target instanceof Element) || target.closest(OWN_CLICK)) return
    if (target.closest('[data-slot="composer-menu"]')) return

    const field = this.bodyTarget.querySelector('[data-slot="input-group-control"]') ||
      this.bodyTarget.querySelector('[contenteditable="true"], textarea')
    if (field && !field.disabled && document.activeElement !== field) field.focus()
  }

  // A morph puts the server's attributes back; the ring is the client's.
  #morphed = (event) => {
    if (event.target === this.bodyTarget) this.#reflect()
  }

  #ring(on) {
    if (this.#ringed === on) return
    this.#ringed = on
    this.#reflect()
  }

  #reflect() {
    const body = this.bodyTarget
    if (body.hasAttribute("data-keyboard-focus") !== this.#ringed) {
      body.toggleAttribute("data-keyboard-focus", this.#ringed)
    }
  }
}
