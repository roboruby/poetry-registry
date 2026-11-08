// The date range picker's glue between its two date fields and the range
// calendar in its popover. Picking a complete range in the calendar writes
// both dates into the fields (each field's native input is its form value)
// and closes the popover; typing a complete, ordered pair into the fields
// re-selects the calendar and moves it to the start's month. Each change is
// dispatched as community--react-aria-css-daterangepicker:change with
// detail { start, end } as ISO strings. The calendar's change event reaches
// this root even while the popover is portaled to body (Poetry's portal
// bridges it home).
//
// Adapted from React Aria's css-daterangepicker (Apache-2.0, Copyright
// Adobe), https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const CALENDAR = "poetry--core--calendar"
const POPOVER = "poetry--core--popover"
const ISO = /^\d{4}-\d{2}-\d{2}$/

export default class extends Controller {
  static events = ["change"]

  // The calendar's change: a complete range fills both fields and closes.
  picked(event) {
    const { start, end } = event.detail ?? {}
    if (!start || !end) return

    this.#write("start", start)
    this.#write("end", end)
    this.#popover()?.close("item-press")
    this.dispatch("change", { detail: { start, end } })
  }

  // A date field's change: a complete, ordered pair re-selects the calendar.
  typed() {
    const start = this.#input("start")?.value ?? ""
    const end = this.#input("end")?.value ?? ""
    if (!ISO.test(start) || !ISO.test(end) || end < start) return

    const calendar = this.#calendar()
    if (calendar) {
      calendar.rangeStartValue = start
      calendar.rangeEndValue = end
      // The calendar re-renders on a month or selected write; in range mode
      // selected is otherwise unused, so it carries the pair to force one.
      calendar.selectedValue = `${start}/${end}`
      calendar.monthValue = start.slice(0, 7)
    }
    this.dispatch("change", { detail: { start, end } })
  }

  // The date field reads its native input only when it connects, and has
  // no setter: the field is swapped for a copy carrying the new value, so
  // the old controller disconnects whole (its targets still inside it) and
  // the copy connects and builds its segments from the new value.
  #write(edge, iso) {
    const input = this.#input(edge)
    if (!input || input.value === iso) return

    const root = input.closest('[data-slot="date-field"]')
    if (!root) {
      input.value = iso
      return
    }

    const copy = root.cloneNode(true)
    const copied = copy.querySelector('input[data-slot="date-field-input"]')
    copied.setAttribute("value", iso)
    copied.value = iso
    copy.removeAttribute("data-enhanced")
    copy.querySelector('[data-slot="date-field-group"]')?.replaceChildren()
    root.replaceWith(copy)
  }

  #input(edge) {
    return this.element.querySelector(`input[data-slot="date-field-input"][name$="[${edge}]"]`)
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
