// Date Range Input: a button that opens Poetry's popover with preset
// ranges beside linked months of Poetry's calendar in range mode. This
// controller keeps what the original's DateRangeInput keeps on top of its
// calendar:
//
// - picking: the first day marks a start (the committed range steps aside
//   until the pick ends), the second ends the range in date order, commits
//   it and closes the panel; with a minimum span above one day, the start
//   picked again clears it. While a start is marked, the days too near or
//   too far from it for the span limits are disabled, a hovered day
//   previews the range, and Escape clears the start, the panel kept open;
// - the months: one header names them and its buttons turn them all; a
//   key that reaches a day of another month shown moves focus there, and
//   one that leaves the months shown turns them all;
// - presets, which commit their range and close the panel;
// - the clear button, which empties the range and focuses the trigger;
// - the trigger's text and name, the hidden fields and the presets'
//   current mark, which follow the range, also when a host's script writes
//   it into the value (an ISO interval, "2026-03-01/2026-03-31", or "").
//
// Each commit and clear dispatches
// community--astryx-component-date-range-input:change with { value },
// { start, end } as ISO dates or null, and a change event on each hidden
// field. Each pick is said in a polite live region.
//
// Adapted from Astryx's DateRangeInput (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/DateRangeInput/DateRangeInput.tsx and
// DateRangePresetList.tsx at v0.7.22, the picking rules from
// Calendar/calendarPicking.ts, the opening month from
// Calendar/getInitialFocusDate.ts and the linked months from
// Calendar/Calendar.tsx. The original's onChange is the change event.
import { Controller } from "@hotwired/stimulus"

const POPOVER = '[data-controller~="poetry--core--popover"]'
const CALENDAR = '[data-controller~="poetry--core--calendar"]'
const DAY = '[data-slot="calendar-day"]'
const PRESET = '[data-slot="astryx-component-date-range-input-preset"]'
const STEP_ATTRIBUTE = "data-astryx-component-date-range-input-step"
const CAPTION = '[data-slot="astryx-component-date-range-input-caption"]'
const PREVIEW = "data-astryx-component-date-range-input-preview"
const INTERACT_OUTSIDE = "poetry--core--dismissable:interact-outside"
const DISMISS = "poetry--core--dismissable:dismiss"
const MONTH_VALUE = "data-poetry--core--calendar-month-value"
const START_VALUE = "data-poetry--core--calendar-range-start-value"
const END_VALUE = "data-poetry--core--calendar-range-end-value"
const DAY_STEPS = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -7, ArrowDown: 7 }
const ISO_DATE = /^\d{4}-\d{2}-\d{2}$/
const MS_PER_DAY = 86400000

export default class extends Controller {
  static targets = ["box", "toggle", "trigger", "clear", "start", "end", "announcer"]
  static values = {
    value: String,
    min: String,
    max: String,
    minSpan: Number,
    maxSpan: Number,
    today: String,
    months: { type: Number, default: 2 },
    weekStart: Number,
    monthNames: Array,
    shortMonthNames: Array,
    messages: Object
  }
  static events = ["change"]

  // The day the first pick marked, or null.
  #start = null
  // The first month shown, "yyyy-mm".
  #first = ""
  #panel = null
  #observer = null
  #booted = false

  connect() {
    this.#first = this.#calendars()[0]?.getAttribute(MONTH_VALUE) || this.#openingMonth()
    this.#bindPanel()
    this.#booted = true
    this.#write()
  }

  disconnect() {
    this.#unbindPanel()
    this.#booted = false
  }

  /** The range changed, by a commit or from a host's script: the text, the fields, the calendar. */
  valueValueChanged() {
    if (!this.#booted) return

    this.#write()
    if (this.#isOpen()) this.#paint()
    else this.#rest()
  }

  /** The calendar button opens and closes the panel, as the trigger does. */
  toggle() {
    this.#popover()?.toggle()
  }

  /** The clear button: no range, and focus on the trigger. */
  clear() {
    this.#start = null
    this.#commit("", "")
    if (this.hasTriggerTarget) this.triggerTarget.focus()
  }

  /** The panel opened: the calendar button says so, and the months show the range. */
  opened(event) {
    if (!this.#ownPopover(event)) return

    this.#bindPanel()
    this.#name("close")
    this.#paint()
  }

  /** The panel closed: a marked start is dropped and the months go back to the range's. */
  closed(event) {
    if (!this.#ownPopover(event)) return

    this.#name("open")
    this.#rest()
  }

  /** A morph rebuilt the markup: the state goes back on. */
  morphed() {
    this.#unbindPanel()
    this.#bindPanel()
    this.#write()
    if (this.#isOpen()) this.#paint()
    else this.#rest()
  }

  // --- the panel's events, bound on the panel (it is portaled on open) ---

  // A preset, a month button or a day. The day's own calendar ran first;
  // its pick is replaced by the original's rules across all the months.
  #click = (event) => {
    const target = event.target instanceof Element ? event.target : null
    if (!target) return

    const preset = target.closest(PRESET)
    if (preset) return this.#choose(preset)
    const step = target.closest(`[${STEP_ATTRIBUTE}]`)
    if (step) return this.#turn(step)
    const day = target.closest(DAY)
    if (day && !day.disabled && !day.hasAttribute("data-outside")) this.#pick(day)
  }

  // A key that reaches a day of another month shown moves focus there,
  // before the day's own calendar would turn to that month.
  #keydownFirst = (event) => {
    if (event.defaultPrevented || event.isComposing || this.monthsValue < 2) return
    const day = event.target instanceof Element ? event.target.closest(DAY) : null
    if (!day) return

    const target = this.#keyTarget(event.key, day.dataset.date)
    if (!target || this.#outOfBounds(target)) return
    const own = day.closest(CALENDAR)
    const other = this.#calendars().find((calendar) => calendar !== own && calendar.getAttribute(MONTH_VALUE) === target.slice(0, 7))
    if (!other) return

    event.preventDefault()
    event.stopPropagation()
    const button = other.querySelector(`${DAY}[data-date="${target}"]:not([data-outside])`)
    if (!button || button.disabled) return
    for (const each of other.querySelectorAll(DAY)) {
      const stop = each === button ? 0 : -1
      if (each.tabIndex !== stop) each.tabIndex = stop
    }
    button.focus()
  }

  // After a key: a calendar that turned on its own takes the others along.
  #keydownAfter = (event) => {
    if (event.target instanceof Element && event.target.closest(DAY)) this.#follow()
  }

  // Escape while a start is marked clears it, and the panel stays open:
  // the layer's dismiss event, which Escape dispatches on the panel, is
  // caught on its way down and goes no further.
  #escape = (event) => {
    const original = event.detail?.originalEvent
    if (event.target !== this.#panel || original?.type !== "keydown" || this.#start === null) return

    event.stopImmediatePropagation()
    original.preventDefault()
    this.#start = null
    this.#paint()
  }

  // A hovered day previews the range from the marked start.
  #hover = (event) => {
    if (this.#start === null) return
    const day = event.target instanceof Element ? event.target.closest(DAY) : null
    this.#preview(day && !day.disabled && !day.hasAttribute("data-outside") ? day.dataset.date : null)
  }

  #leave = () => {
    this.#preview(null)
  }

  // A press on the field or its label is not outside: it would close the
  // panel and open it again.
  #outside = (event) => {
    const origin = event.detail?.originalEvent?.target
    if (!(origin instanceof Node)) return
    const labels = this.hasTriggerTarget ? Array.from(this.triggerTarget.labels ?? []) : []
    if ((this.hasBoxTarget && this.boxTarget.contains(origin)) || labels.some((label) => label.contains(origin))) {
      event.preventDefault()
    }
  }

  // --- picking ---

  #pick(day) {
    const iso = day.dataset.date
    const messages = this.messagesValue
    if (this.#start === null) {
      this.#start = iso
      this.#paint()
      this.#announce(messages.startPicked, { date: this.#dayName(iso) })
      return
    }
    if (iso === this.#start && this.minSpanValue > 1) {
      this.#start = null
      this.#paint()
      this.#announce(messages.startCleared, { date: this.#dayName(iso) })
      return
    }
    const [start, end] = iso < this.#start ? [iso, this.#start] : [this.#start, iso]
    this.#start = null
    this.#announce(messages.rangePicked, { start: this.#dayName(start), end: this.#dayName(end) })
    this.#commit(start, end)
    this.#popover()?.close()
  }

  #choose(preset) {
    if (preset.getAttribute("aria-disabled") === "true") return

    this.#start = null
    this.#commit(preset.dataset.start, preset.dataset.end)
    this.#popover()?.close()
  }

  #turn(button) {
    if (button.getAttribute("aria-disabled") === "true") return

    this.#first = addMonths(this.#first, Number(button.getAttribute(STEP_ATTRIBUTE)))
    this.#paint()
  }

  #commit(start, end) {
    const next = start && end ? `${start}/${end}` : ""
    if (next === this.valueValue) return

    this.valueValue = next
    this.#write()
    for (const field of [this.hasStartTarget && this.startTarget, this.hasEndTarget && this.endTarget]) {
      if (field) field.dispatchEvent(new Event("change", { bubbles: true }))
    }
    this.dispatch("change", { detail: { value: next ? { start, end } : null } })
  }

  // --- what the range shows ---

  // The trigger's text and name, the hidden fields, the presets' mark.
  #write() {
    const range = this.#range()
    this.#property(this.hasStartTarget && this.startTarget, "value", range?.start ?? "")
    this.#property(this.hasEndTarget && this.endTarget, "value", range?.end ?? "")
    this.element.toggleAttribute("data-has-value", !!range)
    const shown = range ? this.#text(range) : (this.messagesValue.placeholder ?? "")
    if (this.hasTriggerTarget) {
      this.#property(this.triggerTarget, "textContent", shown)
      const template = this.messagesValue.trigger
      if (template) this.#attribute(this.triggerTarget, "aria-label", fill(template, { value: shown }))
    }
    for (const preset of this.#presets()) {
      const current = !!range && preset.dataset.start === range.start && preset.dataset.end === range.end
      this.#attribute(preset, "aria-current", current ? "true" : null)
    }
  }

  // The short month and day of each end, with the year unless both fall
  // in today's year: "Mar 1 – Mar 10", "Dec 28, 2026 – Jan 3, 2027".
  #text({ start, end }) {
    const year = this.#today().slice(0, 4)
    const bare = start.slice(0, 4) === end.slice(0, 4) && start.slice(0, 4) === year
    const short = (iso) => {
      const [y, m, d] = iso.split("-").map(Number)
      const text = `${this.shortMonthNamesValue[m - 1] ?? m} ${d}`
      return bare ? text : `${text}, ${y}`
    }
    return fill(this.messagesValue.range ?? "{start} – {end}", { start: short(start), end: short(end) })
  }

  #range() {
    const [start, end] = (this.valueValue || "").split("/")
    return ISO_DATE.test(start ?? "") && ISO_DATE.test(end ?? "") ? { start, end } : null
  }

  // --- the months ---

  // The months shown with the range (or the marked start) in them, the
  // span limits, the header's names and its buttons.
  #paint() {
    const range = this.#start ? { start: this.#start, end: "" } : (this.#range() ?? { start: "", end: "" })
    this.#calendars().forEach((calendar, index) => {
      this.#attribute(calendar, MONTH_VALUE, addMonths(this.#first, index))
      this.#attribute(calendar, START_VALUE, range.start)
      this.#attribute(calendar, END_VALUE, range.end)
      this.#redraw(calendar)
    })
    this.#constrain()
    this.#preview(null)
    this.#caption()
    this.#steps()
  }

  // Back to rest: no marked start, the months the panel opens on.
  #rest() {
    this.#start = null
    this.#first = this.#openingMonth()
    this.#paint()
  }

  // The calendar redraws its grid from its values when its month callback
  // runs; a pick changes no month, so the callback is called here.
  #redraw(calendar) {
    this.application.getControllerForElementAndIdentifier(calendar, "poetry--core--calendar")?.monthValueChanged()
  }

  // A calendar that turned on its own (a key past its month) takes the
  // others along, so the months stay one after another.
  #follow() {
    const months = this.#calendars().map((calendar) => calendar.getAttribute(MONTH_VALUE))
    const moved = months.findIndex((month, index) => month !== addMonths(this.#first, index))
    if (moved === -1) return

    this.#first = addMonths(months[moved], -moved)
    this.#paint()
  }

  // Days outside the bounds, and while a start is marked the days too
  // near or too far from it, are disabled. Runs again after each redraw.
  #constrain = () => {
    for (const day of this.#days()) {
      const iso = day.dataset.date
      const off = day.hasAttribute("data-outside") || this.#outOfBounds(iso) || this.#beyondSpan(iso)
      if (day.disabled === off) continue

      day.disabled = off
      this.#attribute(day, "aria-disabled", off ? "true" : null)
    }
  }

  #beyondSpan(iso) {
    const start = this.#start
    if (start === null || iso === start) return false

    const span = Math.abs(dayNumber(iso) - dayNumber(start)) + 1
    if (this.maxSpanValue > 0 && span > this.maxSpanValue) return true
    return this.minSpanValue > 1 && span < this.minSpanValue
  }

  #outOfBounds(iso) {
    return (!!this.minValue && iso < this.minValue) || (!!this.maxValue && iso > this.maxValue)
  }

  // The hover preview: each day of a month shown between the marked start
  // and the hovered day, its ends marked.
  #preview(hovered) {
    const start = this.#start
    const ends = start !== null && hovered && hovered !== start ? [start, hovered].sort() : null
    for (const day of this.#days()) {
      const iso = day.dataset.date
      let state = null
      if (ends && !day.hasAttribute("data-outside") && iso >= ends[0] && iso <= ends[1]) {
        state = iso === ends[0] ? "start" : iso === ends[1] ? "end" : ""
      }
      this.#attribute(day.parentElement, PREVIEW, state)
    }
  }

  // "March 2026 – April 2026", or one month's name.
  #caption() {
    const caption = this.#panelElement()?.querySelector(CAPTION)
    if (!caption) return

    const names = this.#calendars().map((_, index) => {
      const [year, month] = addMonths(this.#first, index).split("-").map(Number)
      return `${this.monthNamesValue[month - 1] ?? month} ${year}`
    })
    const text = names.length > 1 ? fill(this.messagesValue.months ?? "{first} – {second}", { first: names[0], second: names.at(-1) }) : names[0] ?? ""
    this.#property(caption, "textContent", text)
  }

  // A month button is aria-disabled while no day between the bounds lies that way.
  #steps() {
    const last = addMonths(this.#first, Math.max(0, this.#calendars().length - 1))
    for (const button of this.#panelElement()?.querySelectorAll(`[${STEP_ATTRIBUTE}]`) ?? []) {
      const back = Number(button.getAttribute(STEP_ATTRIBUTE)) < 0
      const blocked = back ? !!this.minValue && this.minValue >= `${this.#first}-01` : !!this.maxValue && this.maxValue <= lastDay(last)
      this.#attribute(button, "aria-disabled", blocked ? "true" : null)
    }
  }

  // The first month shown: the range's start, else today kept between the
  // bounds, moved back so the last month shown does not pass max.
  #openingMonth() {
    const range = this.#range()
    const today = this.#today()
    const offset = Math.max(0, this.monthsValue - 1)
    if (range) return this.#keepLastMonth(range.start)
    if (this.minValue && today < this.minValue) return this.minValue.slice(0, 7)
    if (this.maxValue && today > this.maxValue) {
      const shifted = addMonths(this.maxValue.slice(0, 7), -offset)
      return this.minValue && shifted < this.minValue.slice(0, 7) ? this.minValue.slice(0, 7) : shifted
    }
    return this.#keepLastMonth(today)
  }

  #keepLastMonth(iso) {
    const month = iso.slice(0, 7)
    const offset = Math.max(0, this.monthsValue - 1)
    if (!this.maxValue || offset === 0) return month

    const maxMonth = this.maxValue.slice(0, 7)
    const latest = addMonths(maxMonth, -offset)
    if (month <= latest || month > maxMonth) return month
    if (!this.minValue) return latest
    const minMonth = this.minValue.slice(0, 7)
    if (latest >= minMonth) return latest
    return month > minMonth ? minMonth : month
  }

  // The day a key moves focus to, as the calendar reckons it.
  #keyTarget(key, iso) {
    const date = parseDate(iso)
    if (key in DAY_STEPS) return isoDate(addDays(date, DAY_STEPS[key]))

    const column = (date.getUTCDay() - this.weekStartValue + 7) % 7
    if (key === "Home") return isoDate(addDays(date, -column))
    if (key === "End") return isoDate(addDays(date, 6 - column))
    if (key !== "PageUp" && key !== "PageDown") return null

    const [year, month] = addMonths(iso.slice(0, 7), key === "PageUp" ? -1 : 1).split("-").map(Number)
    const length = new Date(Date.UTC(year, month, 0)).getUTCDate()
    let target = isoDate(new Date(Date.UTC(year, month - 1, Math.min(date.getUTCDate(), length))))
    if (this.minValue && target < this.minValue) target = this.minValue
    if (this.maxValue && target > this.maxValue) target = this.maxValue
    return target
  }

  // --- the parts ---

  // A day's full name from its button ("Sunday, March 1, 2026"), else its
  // month name, day and year.
  #dayName(iso) {
    const button = this.#panelElement()?.querySelector(`${DAY}[data-date="${iso}"]:not([data-outside])`)
    const label = button?.getAttribute("aria-label")
    if (label) return label

    const [year, month, day] = iso.split("-").map(Number)
    return `${this.monthNamesValue[month - 1] ?? month} ${day}, ${year}`
  }

  #announce(template, values) {
    if (!template || !this.hasAnnouncerTarget) return

    const region = this.announcerTarget
    region.textContent = ""
    requestAnimationFrame(() => {
      region.textContent = fill(template, values)
    })
  }

  #name(state) {
    const label = this.messagesValue[state]
    if (label && this.hasToggleTarget) this.#attribute(this.toggleTarget, "aria-label", label)
  }

  #today() {
    if (this.todayValue) return this.todayValue

    const now = new Date()
    const pad = (number) => String(number).padStart(2, "0")
    return `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())}`
  }

  #calendars() {
    return Array.from(this.#panelElement()?.querySelectorAll(CALENDAR) ?? [])
  }

  #days() {
    return Array.from(this.#panelElement()?.querySelectorAll(DAY) ?? [])
  }

  #presets() {
    return Array.from(this.#panelElement()?.querySelectorAll(PRESET) ?? [])
  }

  #isOpen() {
    return this.hasTriggerTarget && this.triggerTarget.getAttribute("aria-expanded") === "true"
  }

  #ownPopover(event) {
    return event.target === this.element.querySelector(POPOVER)
  }

  #popover() {
    const root = this.element.querySelector(POPOVER)
    return root ? this.application.getControllerForElementAndIdentifier(root, "poetry--core--popover") : null
  }

  #panelElement() {
    if (this.#panel?.isConnected) return this.#panel
    const id = this.hasTriggerTarget ? this.triggerTarget.getAttribute("aria-controls") : null
    return id ? document.getElementById(id) : null
  }

  #bindPanel() {
    const panel = this.#panelElement()
    if (!panel || panel === this.#panel) return

    this.#unbindPanel()
    this.#panel = panel
    panel.addEventListener("click", this.#click)
    panel.addEventListener("keydown", this.#keydownFirst, true)
    panel.addEventListener("keydown", this.#keydownAfter)
    panel.addEventListener("pointerover", this.#hover)
    panel.addEventListener("pointerleave", this.#leave)
    panel.addEventListener(INTERACT_OUTSIDE, this.#outside)
    panel.addEventListener(DISMISS, this.#escape, true)
    this.#observer = new MutationObserver(this.#constrain)
    this.#observer.observe(panel, { subtree: true, attributes: true, attributeFilter: ["disabled", "data-date"] })
  }

  #unbindPanel() {
    const panel = this.#panel
    if (!panel) return

    panel.removeEventListener("click", this.#click)
    panel.removeEventListener("keydown", this.#keydownFirst, true)
    panel.removeEventListener("keydown", this.#keydownAfter)
    panel.removeEventListener("pointerover", this.#hover)
    panel.removeEventListener("pointerleave", this.#leave)
    panel.removeEventListener(INTERACT_OUTSIDE, this.#outside)
    panel.removeEventListener(DISMISS, this.#escape, true)
    this.#observer?.disconnect()
    this.#observer = null
    this.#panel = null
  }

  // Writes an attribute only when it changes; null removes it.
  #attribute(element, name, value) {
    if (!element || element.getAttribute(name) === value) return
    if (value === null) element.removeAttribute(name)
    else element.setAttribute(name, value)
  }

  // Writes a property only when it changes.
  #property(element, name, value) {
    if (element && element[name] !== value) element[name] = value
  }
}

// "{name}" placeholders filled from values.
function fill(template, values) {
  return String(template).replace(/\{(\w+)\}/g, (match, key) => (key in values ? String(values[key]) : match))
}

// "yyyy-mm" moved by a number of months.
function addMonths(month, by) {
  const [year, number] = month.split("-").map(Number)
  const date = new Date(Date.UTC(year, number - 1 + by, 1))
  return date.toISOString().slice(0, 7)
}

// The last day of "yyyy-mm", as ISO.
function lastDay(month) {
  const [year, number] = month.split("-").map(Number)
  return new Date(Date.UTC(year, number, 0)).toISOString().slice(0, 10)
}

function parseDate(iso) {
  const [year, month, day] = iso.split("-").map(Number)
  return new Date(Date.UTC(year, month - 1, day))
}

function addDays(date, days) {
  return new Date(date.getTime() + days * MS_PER_DAY)
}

function isoDate(date) {
  return date.toISOString().slice(0, 10)
}

function dayNumber(iso) {
  return Math.round(parseDate(iso).getTime() / MS_PER_DAY)
}
