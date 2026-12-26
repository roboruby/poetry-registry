// The date range picker's glue between its two date fields and the range
// calendar in its popover. Picking a complete range in the calendar writes
// both dates into the fields (each field's native input is its form value)
// and closes the popover; typing a complete, ordered pair into the fields
// re-selects the calendar and moves it to the start's month. Each change is
// dispatched as community--react-aria-css-daterangepicker:change with
// detail { start, end } as ISO strings. With a time granularity each field
// is a date-and-time field: the calendar follows the days, a picked range
// keeps the times the fields hold (midnight where one holds none, as the
// original's does), and the detail carries the date-times. The calendar's
// change event reaches this root even while the popover is portaled to
// body (Poetry's portal bridges it home). Alt with ArrowDown or ArrowUp
// in the field's row, on a segment of either date or on the button, opens
// the calendar, as the original's group does.
//
// Adapted from React Aria's css-daterangepicker (Apache-2.0, Copyright
// Adobe), https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const CALENDAR = "poetry--core--calendar"
const POPOVER = "poetry--core--popover"
// A complete value: a date, or a date and a time.
const ISO = /^\d{4}-\d{2}-\d{2}(T\d{2}:\d{2}(:\d{2})?)?$/
// Each end's field, a date field or a date-and-time field, its segment row and its native input.
const FIELD = '[data-slot="date-field"], [data-slot="date-time-field"]'
const GROUP = '[data-slot="date-field-group"], [data-slot="date-time-field-group"]'
const INPUT = ':is([data-slot="date-field-input"], [data-slot="date-time-field-input"])'

export default class extends Controller {
  static events = ["change"]

  connect() {
    this.onKeydown = (event) => this.#openOnChord(event)
    this.element.addEventListener("keydown", this.onKeydown)
  }

  disconnect() {
    this.element.removeEventListener("keydown", this.onKeydown)
  }

  // The calendar's change: a complete range fills both fields and closes.
  picked(event) {
    const { start, end } = event.detail ?? {}
    if (!start || !end) return

    const written = { start: this.#write("start", start), end: this.#write("end", end) }
    this.#popover()?.close("item-press")
    this.dispatch("change", { detail: written })
  }

  // A date field's change: a complete, ordered pair re-selects the calendar.
  typed() {
    const start = this.#input("start")?.value ?? ""
    const end = this.#input("end")?.value ?? ""
    if (!ISO.test(start) || !ISO.test(end) || end < start) return

    const calendar = this.#calendar()
    if (calendar) {
      calendar.rangeStartValue = start.slice(0, 10)
      calendar.rangeEndValue = end.slice(0, 10)
      // The calendar re-renders on a month or selected write; in range mode
      // selected is otherwise unused, so it carries the pair to force one.
      calendar.selectedValue = `${start.slice(0, 10)}/${end.slice(0, 10)}`
      calendar.monthValue = start.slice(0, 7)
    }
    this.dispatch("change", { detail: { start, end } })
  }

  // The date field reads its native input only when it connects, and has
  // no setter: the field is swapped for a copy carrying the new value, so
  // the old controller disconnects whole (its targets still inside it) and
  // the copy connects and builds its segments from the new value. A
  // date-and-time field keeps the time it holds. Answers what it wrote.
  #write(edge, day) {
    const input = this.#input(edge)
    if (!input) return day

    const iso = input.type === "datetime-local" ? `${day}T${input.value.split("T")[1] || "00:00"}` : day
    if (input.value === iso) return iso

    const root = input.closest(FIELD)
    if (!root) {
      input.value = iso
      return iso
    }

    const copy = root.cloneNode(true)
    const copied = copy.querySelector(`input${INPUT}`)
    copied.setAttribute("value", iso)
    copied.value = iso
    copy.removeAttribute("data-enhanced")
    copy.querySelector(GROUP)?.replaceChildren()
    root.replaceWith(copy)
    return iso
  }

  // Alt with ArrowDown or ArrowUp opens the calendar. Poetry's date field
  // leaves a chord alone, so the key arrives here from a segment as it
  // does from the button; a key from inside the open panel is the
  // calendar's own.
  #openOnChord(event) {
    if (!event.altKey || (event.key !== "ArrowDown" && event.key !== "ArrowUp")) return

    const trigger = this.element.querySelector('[data-slot="popover-trigger"]')
    const panel = trigger && document.getElementById(trigger.getAttribute("aria-controls"))
    if (!trigger || trigger.disabled || panel?.contains(event.target)) return

    event.preventDefault()
    this.#popover()?.open()
  }

  #input(edge) {
    return this.element.querySelector(`input${INPUT}[name$="[${edge}]"]`)
  }

  #popover() {
    const root = this.element.querySelector(`[data-controller~="${POPOVER}"]`)
    return root && this.application.getControllerForElementAndIdentifier(root, POPOVER)
  }

  // The calendar may sit in body while the popover is open: resolve it
  // through the trigger's aria-controls pair, never by document order.
  #calendar() {
    const trigger = this.element.querySelector('[data-slot="popover-trigger"]')
    const content = trigger && document.getElementById(trigger.getAttribute("aria-controls"))
    const root = content?.querySelector(`[data-controller~="${CALENDAR}"]`)
    return root && this.application.getControllerForElementAndIdentifier(root, CALENDAR)
  }
}
