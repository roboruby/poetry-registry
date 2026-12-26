// React Aria's DatePicker glue: the segmented date field and the calendar
// in the popover stay in step. A complete typed date re-selects and
// re-months the calendar; a picked day fills the field's native input
// (the form value), rebuilds the segments from it and closes the popover.
// When the calendar opens, focus goes to its day (the selected one, else
// today, else the month's first open day), as the original's does, not to
// the first button in the panel. Alt with ArrowDown or ArrowUp in the
// field's row, on a segment or on the button, opens the calendar, as the
// original's group does. With a time granularity the field is a
// date-and-time field: the calendar follows its day, and a picked day
// keeps the time the field holds (midnight when it holds none, as the
// original's does).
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
// The segmented field, a date field or a date-and-time field, and its native input.
const FIELD = '[data-slot="date-field"], [data-slot="date-time-field"]'
const INPUT = '[data-slot="date-field-input"], [data-slot="date-time-field-input"]'

export default class extends Controller {
  connect() {
    this.onMountFocus = (event) => this.#focusDay(event)
    document.addEventListener(MOUNT_FOCUS, this.onMountFocus)
    this.onKeydown = (event) => this.#openOnChord(event)
    this.element.addEventListener("keydown", this.onKeydown)
  }

  disconnect() {
    document.removeEventListener(MOUNT_FOCUS, this.onMountFocus)
    this.element.removeEventListener("keydown", this.onKeydown)
  }

  // The field's change action: a complete date moves the calendar to its day.
  typed(event) {
    const iso = event.detail?.value
    const calendar = this.#controllerIn(this.#panel(), CALENDAR)
    if (!iso || !calendar) return

    calendar.monthValue = iso.slice(0, 7)
    calendar.selectedValue = iso.slice(0, 10)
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

    const field = this.element.querySelector(FIELD)
    const input = field?.querySelector(INPUT)
    if (!input) return

    const next = input.type === "datetime-local" ? `${iso}T${input.value.split("T")[1] || "00:00"}` : iso
    if (input.value !== next) {
      input.value = next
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

  // Alt with ArrowDown or ArrowUp opens the calendar. Poetry's date field
  // leaves a chord alone, so the key arrives here from a segment as it
  // does from the button; a key from inside the open panel is the
  // calendar's own.
  #openOnChord(event) {
    if (!event.altKey || (event.key !== "ArrowDown" && event.key !== "ArrowUp")) return

    const trigger = this.element.querySelector("[aria-haspopup][aria-controls]")
    if (!trigger || trigger.disabled || this.#panel()?.contains(event.target)) return

    event.preventDefault()
    this.#controllerIn(this.element, POPOVER)?.open()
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
