// Row press for the Tailwind Table look on poetry_table. The original's
// table selects a row when the row itself is pressed, not only its
// checkbox. Put on the element that carries react-aria-tailwind-table (or
// any element around it), this turns a click on a body row into a click on
// that row's selection checkbox (a poetry_checkbox_group_item), so the
// checkbox's own controller toggles it and the row restyles from its
// state. A click on the checkbox itself or on a link, button, form control
// or label in the row is left alone, as are rows with no checkbox or a
// disabled one, and a click that ends a text selection. A data table's
// rows are its own: poetry_data_table's select_on_row_click: presses them.
//
// Adapted from React Aria's tailwind-table (Apache-2.0, Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const ROW = '[data-slot="table-body"] > [data-slot="table-row"]'
// Poetry's checkbox is a button with a hidden native input beside it: the
// button is the one to press, never the hidden store.
const CHECKBOX = '[data-slot="checkbox"]'
const INTERACTIVE = [
  "a[href]", "button", "input", "select", "textarea", "label", "summary",
  '[role="checkbox"]', '[role="button"]', '[role="link"]', '[contenteditable="true"]'
].join(", ")

export default class extends Controller {
  connect() {
    this.onClick = (event) => this.#press(event)
    this.element.addEventListener("click", this.onClick)
  }

  disconnect() {
    this.element.removeEventListener("click", this.onClick)
  }

  #press(event) {
    if (event.defaultPrevented || event.button !== 0) return

    const target = event.target
    if (!(target instanceof Element) || target.closest(INTERACTIVE)) return

    const row = target.closest(ROW)
    if (!row || !this.element.contains(row) || row.closest('[data-slot="data-table"]')) return
    if (window.getSelection()?.toString()) return

    const box = row.querySelector(CHECKBOX)
    if (!box || box.disabled || box.getAttribute("aria-disabled") === "true") return

    box.click()
  }
}
