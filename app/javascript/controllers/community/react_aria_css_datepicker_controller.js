// React Aria's DatePicker glue: the segmented date field and the calendar
// in the popover stay in step. A complete typed date re-selects and
// re-months the calendar; a picked day fills the field's native input
// (the form value), rebuilds the segments from it and closes the popover.
//
// Adapted from React Aria/css-datepicker (Apache-2.0, Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const CALENDAR = "poetry--core--calendar"
const POPOVER = "poetry--core--popover"

export default class extends Controller {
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

  #panel() {
    const trigger = this.element.querySelector("[aria-haspopup][aria-controls]")
    return trigger && document.getElementById(trigger.getAttribute("aria-controls"))
  }

  #controllerIn(scope, identifier) {
    const element = scope?.querySelector(`[data-controller~="${identifier}"]`)
    return element && this.application.getControllerForElementAndIdentifier(element, identifier)
  }
}
