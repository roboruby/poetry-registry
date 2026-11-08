// The list box's selection and typeahead. Poetry's roving focus (on the
// same element) moves focus with the arrows, Home and End; this controller
// toggles the focused item on Space, Enter or a click, jumps to a matching
// label as the visitor types, and in the dropdown variant focuses the item
// under the pointer. Each change is shown at once, written to the hidden
// fields when the list has a name, and dispatched as
// community--react-aria-css-listbox:change with detail { value, values }.
//
// Adapted from React Aria's css-listbox (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"
import { createTypeahead } from "@poetry/controllers/helpers/typeahead"

const ITEM = '[data-slot="react-aria-css-listbox-item"]'

export default class extends Controller {
  static values = { selectionMode: { type: String, default: "none" }, variant: String, name: String }
  static events = ["change"]

  connect() {
    this.typeahead = createTypeahead()
    this.morphed = () => this.syncFields()
    this.element.addEventListener("turbo:morph-element", this.morphed)
  }

  disconnect() {
    this.typeahead.reset()
    this.element.removeEventListener("turbo:morph-element", this.morphed)
  }

  keydown(event) {
    if (event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey) return
    const item = event.target.closest?.(ITEM)

    if (event.key === " " && this.typeahead.pending()) {
      event.preventDefault()
      this.search(event.key, item)
    } else if (event.key === " " || event.key === "Enter") {
      if (!item) return
      event.preventDefault()
      this.toggle(item)
    } else if (event.key.length === 1) {
      this.search(event.key, item)
    }
  }

  press(event) {
    const item = event.target.closest(ITEM)
    if (!item || item.hasAttribute("data-disabled") || !this.element.contains(item)) return

    this.focus(item)
    this.toggle(item)
  }

  // Dropdown only: the highlight follows the pointer, as in a menu.
  hover(event) {
    if (this.variantValue !== "dropdown" || event.pointerType === "touch") return
    const item = event.target.closest(ITEM)
    if (item && !item.hasAttribute("data-disabled") && document.activeElement !== item) this.focus(item)
  }

  search(key, active) {
    const match = this.typeahead.search(key, this.enabledItems(), { active })
    if (match) this.focus(match)
  }

  focus(item) {
    for (const other of this.enabledItems()) other.setAttribute("tabindex", other === item ? "0" : "-1")
    item.focus({ preventScroll: false })
  }

  toggle(item) {
    const mode = this.selectionModeValue
    if (mode === "none" || item.hasAttribute("data-disabled")) return

    const on = !item.hasAttribute("data-selected")
    if (mode === "single") for (const other of this.items()) if (other !== item) this.mark(other, false)
    this.mark(item, on)
    this.syncFields()

    const values = this.items().filter((i) => i.hasAttribute("data-selected")).map((i) => i.dataset.value)
    this.dispatch("change", { detail: { value: item.dataset.value, selected: on, values } })
  }

  mark(item, on) {
    item.toggleAttribute("data-selected", on)
    item.setAttribute("aria-selected", String(on))
  }

  syncFields() {
    const holder = this.element.querySelector('[data-slot="react-aria-css-listbox-fields"]')
    if (!holder || !this.nameValue) return

    const name = this.selectionModeValue === "multiple" ? `${this.nameValue}[]` : this.nameValue
    const inputs = this.items().filter((i) => i.hasAttribute("data-selected")).map((i) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = name
      input.value = i.dataset.value
      return input
    })
    holder.replaceChildren(...inputs)
  }

  items() {
    return Array.from(this.element.querySelectorAll(ITEM))
  }

  enabledItems() {
    return this.items().filter((i) => !i.hasAttribute("data-disabled"))
  }
}
