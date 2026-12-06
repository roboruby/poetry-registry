// React Aria's DatePicker glue: the segmented date field and the calendar
// in the popover stay in step. A complete typed date re-selects and
// re-months the calendar; a picked day fills the field's native input
// (the form value), rebuilds the segments from it and closes the popover.
// When the calendar opens, focus goes to its day (the selected one, else
// today, else the month's first open day), as the original's does, not to
// the first button in the panel.
//
// Adapted from React Aria/css-datepicker (Apache-2.0, Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const CALENDAR = "poetry--core--calendar"
const POPOVER = "poetry--core--popover"
// The panel's focus scope asks before it focuses the first tab stop; the
// event is cancelable, and Poetry's portal bridge re-fires it from the
// panel's home when the panel sits in body.
const MOUNT_FOCUS = "poetry--core--focus-scope:mount-auto-focus"

export default class extends Controller {
  connect() {
    this.onMountFocus = (event) => this.#focusDay(event)
    document.addEventListener(MOUNT_FOCUS, this.onMountFocus)
  }

  disconnect() {
    document.removeEventListener(MOUNT_FOCUS, this.onMountFocus)
  }

  // The date field's change action: a complete date moves the calendar.
  typed(event) {
    const iso = event.detail?.value
    const calendar = this.#controllerIn(this.#panel(), CALENDAR)
    if (!iso || !calendar) return

    calendar.monthValue = iso.slice(0, 7)
    calendar.selectedValue = iso
  }

  // The calendar change action on the root. The panel portals to body
  // while open; Poetry's portal bridge stops the event there and re-fires
  // a clone from the panel's home inside this element, carrying the real
  // origin as portalTarget.
  picked(event) {
    const panel = this.#panel()
    const origin = event.portalTarget ?? event.target
    const iso = event.detail?.value
    if (!panel || !iso || !panel.contains(origin)) return

    const field = this.element.querySelector('[data-slot="date-field"]')
    const input = field?.querySelector('[data-slot="date-field-input"]')
    if (!input) return

    if (input.value !== iso) {
      input.value = iso
      input.dispatchEvent(new Event("change", { bubbles: true }))
      this.#rebuild(field)
    }
    this.#controllerIn(this.element, POPOVER)?.close("item-press")
  }

  // The date field reads its native input on connect: detach and
  // reattach it so Stimulus reconnects it and the segments rebuild from
  // the new value (removing its controller token instead makes its own
  // disconnect throw on a missing target).
  #rebuild(field) {
    const parent = field.parentNode
    if (!parent) return

    const next = field.nextSibling
    field.remove()
    parent.insertBefore(field, next)
  }

  // The calendar keeps one day as its tab stop (the selected day, else
  // today, else the first open day of the month): that day takes focus.
  #focusDay(event) {
    const panel = this.#panel()
    const origin = event.portalTarget ?? event.target
    if (!panel || origin !== panel) return

    const day = panel.querySelector('[data-slot="calendar-day"][tabindex="0"]')
    if (!day) return

    event.preventDefault()
    day.focus()
  }

  #panel() {
    const trigger = this.element.querySelector("[aria-haspopup][aria-controls]")
    return trigger && document.getElementById(trigger.getAttribute("aria-controls"))
  }

  #controllerIn(scope, identifier) {
    const element = scope?.querySelector(`[data-controller~="${identifier}"]`)
    return element && this.application.getControllerForElementAndIdentifier(element, identifier)
  }
}
