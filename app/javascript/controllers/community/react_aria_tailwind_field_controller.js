// Keyboard focus for the Tailwind Field look. The original draws its 2px
// ring only when focus came from the keyboard, and a text input matches
// :focus-visible on a click too. Put on the element that carries
// react-aria-tailwind-field (a form, a wrapper), this marks the focused
// control data-focus-visible="true" when focus came from the keyboard (or
// before any interaction) and "false" after a pointer press, and drops the
// mark on blur. Escape in a field focused by a click turns the ring on, as
// in the original. The stylesheet keys the ring on the mark.
//
// Adapted from React Aria's tailwind-field (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// Keys that do not make the last interaction a keyboard one on their own.
const MODIFIERS = new Set(["Control", "Shift", "Meta"])

export default class extends Controller {
  #pointer = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(document, "pointerdown", () => { this.#pointer = true }, { capture: true })
    scope.listen(document, "keydown", (event) => this.#modality(event), { capture: true })
    scope.listen(this.element, "focusin", (event) => this.#mark(event.target))
    scope.listen(this.element, "focusout", (event) => event.target.removeAttribute("data-focus-visible"))
  }

  disconnect() {
    teardown(this)
  }

  #modality(event) {
    if (event.metaKey || event.ctrlKey || MODIFIERS.has(event.key)) return
    this.#pointer = false
    if (event.key === "Escape" && this.element.contains(event.target)) this.#mark(event.target)
  }

  #mark(control) {
    if (!(control instanceof Element)) return
    const value = String(!this.#pointer)
    if (control.getAttribute("data-focus-visible") !== value) control.setAttribute("data-focus-visible", value)
  }
}
