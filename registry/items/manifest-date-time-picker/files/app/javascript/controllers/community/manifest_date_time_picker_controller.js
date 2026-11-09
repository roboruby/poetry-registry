// The date and time picker's state: the arrows page the month (the 42 day
// cells are rewritten in place), an available day selects and reveals the
// time slots (on a phone they replace the calendar until Back), a slot
// shows Next beside it, and Next dispatches
// community--manifest-date-time-picker:next with { date, time, timezone }.
// Picking a zone in the popover's command list relabels the trigger and
// closes the popover. A now value from the server fixes today and the
// zones' clock times. The server renders the first state; this only moves it.
//
// Adapted from manifest's date-time-picker (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"

const MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
const WEEKDAYS = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]

const pad = (n) => String(n).padStart(2, "0")
const iso = (date) => `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`
const parse = (value) => {
  const [y, m, d] = value.split("-").map(Number)
  return new Date(y, m - 1, d || 1)
}
const timeIn = (zone, at) => {
  try {
    return new Intl.DateTimeFormat("en-US", { timeZone: zone, hour: "numeric", minute: "2-digit", hour12: true }).format(at).toLowerCase()
  } catch {
    return ""
  }
}

export default class extends Controller {
  static targets = ["monthLabel", "day", "zoneLabel", "dateHeader", "slot", "proceed"]
  static values = { month: String, available: Array, selected: String, time: String, offset: Number, zone: String, now: Number }
  static events = ["next"]

  #month = null
  #reapply = () => queueMicrotask(() => this.#reflect())

  connect() {
    this.#month = parse(this.monthValue || iso(this.#now()))
    this.#refreshTimes()
    this.element.addEventListener("turbo:morph-element", this.#reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
  }

  prevMonth() {
    this.#month = new Date(this.#month.getFullYear(), this.#month.getMonth() - 1, 1)
    this.#reflect()
  }

  nextMonth() {
    this.#month = new Date(this.#month.getFullYear(), this.#month.getMonth() + 1, 1)
    this.#reflect()
  }

  pickDate(event) {
    const date = event.currentTarget.dataset.date
    if (!date || !this.availableValue.includes(date)) return
    this.selectedValue = date
    this.timeValue = ""
    this.element.dataset.view = "time"
    this.#reflect()
  }

  back() {
    this.element.dataset.view = "calendar"
  }

  pickTime(event) {
    this.timeValue = event.currentTarget.dataset.time
    this.#reflect()
  }

  proceed() {
    if (!this.selectedValue || !this.timeValue) return
    this.dispatch("next", { detail: { date: this.selectedValue, time: this.timeValue, timezone: this.zoneValue } })
  }

  pickZone(event) {
    const item = event.detail?.item
    if (!item?.dataset.iana) return
    this.zoneValue = item.dataset.iana
    const name = event.detail.label || item.querySelector("[data-slot=command-item-text]")?.textContent?.trim()
    const list = item.closest("[data-slot=command]") ?? item.parentElement
    list?.querySelectorAll("[data-slot=command-item]").forEach((other) => other.toggleAttribute("data-current", other === item))
    if (this.hasZoneLabelTarget) this.zoneLabelTarget.textContent = `${name} (${timeIn(this.zoneValue, this.#now())})`
    const input = list?.querySelector("[data-slot=command-input]")
    if (input && input.value) {
      input.value = ""
      input.dispatchEvent(new Event("input", { bubbles: true }))
    }
    this.#popover()?.close("item-press")
  }

  #reflect() {
    const year = this.#month.getFullYear()
    const month = this.#month.getMonth()
    const leading = (new Date(year, month, 1).getDay() - this.offsetValue + 7) % 7
    const used = Math.ceil((leading + new Date(year, month + 1, 0).getDate()) / 7) * 7
    const today = iso(this.#now())
    const available = new Set(this.availableValue)

    if (this.hasMonthLabelTarget) this.monthLabelTarget.textContent = `${MONTHS[month]} ${year}`
    this.dayTargets.forEach((cell, index) => {
      const date = new Date(year, month, 1 - leading + index)
      const value = iso(date)
      const inMonth = date.getMonth() === month
      const kind = !inMonth ? "outside" : value === this.selectedValue ? "selected" : available.has(value) ? "available" : "unavailable"
      cell.hidden = index >= used
      cell.dataset.date = value
      cell.dataset.kind = kind
      cell.disabled = kind !== "available" && kind !== "selected"
      cell.setAttribute("aria-pressed", String(kind === "selected"))
      cell.setAttribute("aria-label", `${WEEKDAYS[date.getDay()]}, ${MONTHS[date.getMonth()]} ${date.getDate()}, ${date.getFullYear()}`)
      const number = cell.querySelector("[data-day-number]")
      if (number) number.textContent = String(date.getDate())
      const dot = cell.querySelector("[data-today-dot]")
      if (dot) dot.hidden = !(value === today && kind !== "selected")
    })

    this.element.dataset.hasDate = String(Boolean(this.selectedValue))
    if (this.hasDateHeaderTarget) {
      const picked = this.selectedValue ? parse(this.selectedValue) : null
      this.dateHeaderTarget.textContent = picked ? `${WEEKDAYS[picked.getDay()]}, ${MONTHS[picked.getMonth()]} ${picked.getDate()}` : ""
    }
    this.slotTargets.forEach((slot) => slot.setAttribute("aria-pressed", String(slot.dataset.time === this.timeValue)))
    this.proceedTargets.forEach((button) => { button.hidden = button.dataset.time !== this.timeValue || !this.timeValue })
  }

  #refreshTimes() {
    this.element.querySelectorAll("[data-slot=command-item][data-iana]").forEach((item) => {
      const shortcut = item.querySelector("[data-slot=command-shortcut]")
      if (shortcut) shortcut.textContent = timeIn(item.dataset.iana, this.#now())
    })
    if (this.hasZoneLabelTarget) {
      const current = this.element.querySelector("[data-slot=command-item][data-current]")
      const name = current?.querySelector("[data-slot=command-item-text]")?.textContent?.trim()
      if (name) this.zoneLabelTarget.textContent = `${name} (${timeIn(this.zoneValue, this.#now())})`
    }
  }

  // The host's fixed now (epoch ms) when it passes one, else the clock.
  #now() {
    return this.hasNowValue && this.nowValue ? new Date(this.nowValue) : new Date()
  }

  #popover() {
    const root = this.element.querySelector('[data-controller~="poetry--core--popover"]')
    return root && this.application.getControllerForElementAndIdentifier(root, "poetry--core--popover")
  }
}
