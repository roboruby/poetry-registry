// What the Tailwind grid list adds over the merged css grid list's
// selection: row actions and controls inside rows. It sits first on the
// grid, ahead of the selection controller, and keeps a press for itself
// when the press is its own.
//
// Row actions follow the original's rules for checkbox selection: with
// actions on, a click on a row or Enter performs the row's action while
// nothing is selected (or the grid selects nothing), dispatched as
// community--react-aria-tailwind-gridlist:action with detail { value }; once
// a row is selected a click toggles as before and Enter does nothing, while
// Space and the checkbox always toggle. A disabled row has no action.
//
// Controls inside a row (a button, a link, a field) keep their own clicks
// and keys: a press on one neither selects nor acts on the row. They leave
// the Tab order, so the grid stays one Tab stop; in a vertical list Right
// moves from a row into its controls and on through them, Left moves back
// and returns to the row (a horizontal list's arrows move between rows, so
// there the controls keep their Tab stops).
//
// Adapted from React Aria's tailwind-gridlist (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const ROW = '[data-slot="react-aria-css-gridlist-item"]'
const SELECTION = '[data-slot="react-aria-tailwind-gridlist-selection"]'
const CONTROL = 'a[href], button, input, select, textarea, [contenteditable], [tabindex]:not([tabindex="-1"]), [data-react-aria-tailwind-gridlist-control]'

export default class extends Controller {
  static values = { actions: Boolean, selectionMode: { type: String, default: "none" }, orientation: { type: String, default: "vertical" } }
  static events = ["action"]

  connect() {
    this.retab()
    this.morphed = () => this.retab()
    this.element.addEventListener("turbo:morph-element", this.morphed)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.morphed)
  }

  /**
   * The grid's click, ahead of the selection controller's: a click on a
   * control inside a row is the control's alone, and a click on a row with
   * an action performs it.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const row = this.rowOf(event.target)
    if (!row) return

    if (this.controlOf(event.target, row)) {
      event.stopImmediatePropagation()
      return
    }
    if (event.target.closest(SELECTION) || !this.acts(row)) return

    event.stopImmediatePropagation()
    this.focus(row)
    this.perform(row)
  }

  /**
   * The grid's keydown, ahead of the selection controller's and the
   * roving focus: Enter performs a row's action, Right and Left move into
   * and through a row's controls, and the keys a control uses stay its own.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.defaultPrevented || event.altKey || event.ctrlKey || event.metaKey) return
    const row = this.rowOf(event.target)
    if (!row) return

    const control = this.controlOf(event.target, row)
    const step = this.step(event.key)
    // A field keeps Left and Right for its caret.
    const caret = control && (control.isContentEditable || control.matches("textarea, input:not([type=button], [type=checkbox], [type=radio], [type=submit], [type=reset])"))

    if (step !== 0 && !caret && this.orientationValue === "vertical") {
      const stops = [row, ...this.controls(row)]
      const next = stops[stops.indexOf(control || row) + step]
      if (stops.length > 1) event.preventDefault()
      if (next) next.focus()
      return
    }
    if (control) {
      // The arrows along the list still move between rows (a field keeps
      // Left and Right for its caret); every other key is the control's.
      const along = this.orientationValue === "vertical" ? ["ArrowUp", "ArrowDown"] : ["ArrowLeft", "ArrowRight"]
      if (!along.includes(event.key) || (caret && step !== 0)) event.stopImmediatePropagation()
      return
    }
    // With actions on Enter is the action key alone: once a row is selected
    // it neither acts nor toggles.
    if (event.key === "Enter" && this.actionsValue && !row.hasAttribute("data-disabled")) {
      event.preventDefault()
      if (this.acts(row)) this.perform(row)
    }
  }

  /**
   * Takes every control inside a row out of the Tab order, marked so it is
   * still found as one. A horizontal list's arrows move between rows, so its
   * controls keep their Tab stops.
   */
  retab() {
    if (this.orientationValue !== "vertical") return
    for (const row of this.element.querySelectorAll(ROW)) {
      for (const control of this.controls(row)) {
        control.setAttribute("tabindex", "-1")
        control.setAttribute("data-react-aria-tailwind-gridlist-control", "")
      }
    }
  }

  /**
   * Whether a press on the row performs its action: actions are on, the row
   * is enabled, and the grid selects nothing or nothing is selected.
   *
   * @param {Element} row
   * @returns {boolean}
   */
  acts(row) {
    if (!this.actionsValue || row.hasAttribute("data-disabled")) return false
    return this.selectionModeValue === "none" || !this.element.querySelector(`${ROW}[data-selected]`)
  }

  /** @param {Element} row */
  perform(row) {
    this.dispatch("action", { detail: { value: row.dataset.value } })
  }

  /**
   * Moves the grid's one tab stop to the row and focuses it.
   *
   * @param {Element} row
   */
  focus(row) {
    for (const other of this.element.querySelectorAll(`${ROW}:not([data-disabled])`)) {
      other.setAttribute("tabindex", other === row ? "0" : "-1")
    }
    row.focus()
  }

  /**
   * The row an event came from, when it is one of this grid's.
   *
   * @param {EventTarget} target
   * @returns {Element | null}
   */
  rowOf(target) {
    const row = target instanceof Element ? target.closest(ROW) : null
    return row && this.element.contains(row) ? row : null
  }

  /**
   * The control inside the row that an event came from, if any: never the
   * row itself, never its selection checkbox.
   *
   * @param {EventTarget} target
   * @param {Element} row
   * @returns {Element | null}
   */
  controlOf(target, row) {
    const control = target.closest(CONTROL)
    if (!control || control === row || !row.contains(control) || control.closest(SELECTION)) return null
    return control
  }

  /**
   * The row's controls in order, its selection checkbox left out.
   *
   * @param {Element} row
   * @returns {Element[]}
   */
  controls(row) {
    return Array.from(row.querySelectorAll(CONTROL)).filter((control) => !control.closest(SELECTION) && !control.disabled)
  }

  /**
   * +1 for a step forward along the line (Right, or Left in a right-to-left
   * page), -1 back, 0 for any other key.
   *
   * @param {string} key
   * @returns {number}
   */
  step(key) {
    if (key !== "ArrowRight" && key !== "ArrowLeft") return 0
    const forward = getComputedStyle(this.element).direction === "rtl" ? "ArrowLeft" : "ArrowRight"
    return key === forward ? 1 : -1
  }
}
