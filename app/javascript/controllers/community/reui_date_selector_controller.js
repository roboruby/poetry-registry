// Date selector: an operator over a period, picked from calendars or
// grids. The server renders the value: the chosen tabs, the field's text,
// two of Poetry's Calendars on the start date's month and the grids with
// the chosen buttons marked. This controller keeps a draft of the
// selection and repaints what it changes.
//
// Operator and period tabs: a change empties the selection (the original's
// rule). Day view: a click picks a day; under "between" the first click
// starts the range and the next ends it (an earlier day swaps the ends),
// and while it waits for its end the range follows the pointer. The
// calendars run their own click and keyboard handling first; this
// controller then writes its selection into both, keeps their months one
// apart (the arrows and Today turn them; a keyboard move into another
// month turns both) and paints the days. Grids: a click picks a month,
// quarter, half-year or year, two make a range under "between". The
// field, with input_hint, reads a year, a quarter ("Q4", "Q1 2025") or a
// day in one of the day formats as it is typed, and shows the value again
// when it loses focus.
//
// Every person's change is committed at once and dispatches change with
// { value }, unless apply is set: then the draft waits for a button's
// "--apply" command (commandfor: this element's id), which commits it,
// and "--cancel" puts the committed value back; both close the Popover or
// Dialog around the selector, and closing it any other way puts the
// committed value back too. "--clear" empties the selection. Elements
// naming this selector (data-reui-date-selector-for) show the committed
// value, hidden inputs carry it, and a value written by a script or a
// morph repaints with no event.
//
// Adapted from ReUI's date selector (MIT, Copyright (c) 2025 Keenthemes
// Inc), https://github.com/keenthemes/reui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const CALENDAR = "poetry--core--calendar"
const TABS = "poetry--core--tabs"
const POPOVER = "poetry--core--popover"
const DIALOG = "poetry--core--dialog"
const DAY = '[data-slot="calendar-day"]'
const CELL = "button[data-year]"
const FOR = "data-reui-date-selector-for"
const KEYS = [ "period", "operator", "start_date", "end_date", "year", "month", "quarter", "half_year", "range_start", "range_end" ]
const GRID_FIELD = { month: "month", quarter: "quarter", "half-year": "half_year" }
const GRID_LABELS = { month: "months_short", quarter: "quarters", "half-year": "half_years" }

export default class extends Controller {
  static targets = [ "operators", "periods", "input", "clear", "nav", "today", "previous", "next", "days", "calendar", "view", "field" ]
  static events = [ "change" ]

  static values = {
    // The committed value: { period, operator, start_date, ... }.
    value: Object,
    // Today as ISO, from the server.
    today: String,
    // Whether "between" makes ranges.
    allowRange: { type: Boolean, default: true },
    // The fixed operator, when there is one.
    presetMode: String,
    // Whether picks wait for an --apply command.
    apply: Boolean,
    // The field's placeholder while it has focus; set, the field is typeable.
    inputHint: String,
    // The field's placeholder.
    placeholder: String,
    // How a day is written, strftime (%d, %-d, %m, %-m, %Y).
    dayFormat: { type: String, default: "%m/%d/%Y" },
    // The formats a typed day is read in, in order.
    dayFormats: Array,
    // The short month, quarter and half-year names.
    labels: Object
  }

  #booted = false
  #draft = null
  #committed = ""
  #month = ""
  #hover = ""
  #typing = false
  #morphing = false

  connect() {
    if (this.#draft === null) this.#load(this.valueValue)
    const scope = scopeOf(this)
    scope.listen(document, "poetry:popover:closed", (event) => this.#popoverClosed(event))
    const dialog = this.element.closest("dialog")
    if (dialog) scope.listen(dialog, "close", () => this.#containerClosed())
    this.#booted = true
    this.#paint()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  // A script or a morph wrote the value: show it, and say nothing.
  valueValueChanged() {
    if (!this.#booted) return
    if (this.#key(this.#normalize(this.valueValue)) === this.#committed) return
    this.#load(this.valueValue)
    this.#paint()
  }

  // --- the person's actions ---

  clicked(event) {
    const target = event.target instanceof Element ? event.target : null
    if (!target) return
    const day = target.closest(DAY)
    if (day && this.hasDaysTarget && this.daysTarget.contains(day)) return this.#pickDay(day.dataset.date)
    const cell = target.closest(CELL)
    const view = cell && this.viewTargets.find((element) => element.contains(cell))
    if (view) return this.#pickCell(view.dataset.period, Number(cell.dataset.year), Number(cell.dataset.index))
    const button = target.closest("button")
    if (!button) return
    if (this.hasPreviousTarget && button === this.previousTarget) this.#turn(-1)
    else if (this.hasNextTarget && button === this.nextTarget) this.#turn(1)
    else if (this.hasTodayTarget && button === this.todayTarget) this.#turnTo(this.#monthOf(this.todayValue))
    else if (this.hasClearTarget && button === this.clearTarget) this.#change(this.#emptied())
  }

  // The pointer over a day previews the range that day would end.
  hovered(event) {
    const day = event.target instanceof Element ? event.target.closest(DAY) : null
    const next = day && this.hasDaysTarget && this.daysTarget.contains(day) ? day.dataset.date : ""
    if (next === this.#hover) return
    this.#hover = next
    if (this.#waiting()) this.#paintDays()
  }

  left() {
    if (this.#hover === "") return
    this.#hover = ""
    if (this.#waiting()) this.#paintDays()
  }

  // A calendar's keyboard may have turned its month: turn the other with it.
  keyed(event) {
    if (!(event.target instanceof Element) || !event.target.closest(DAY)) return
    const months = this.calendarTargets.map((calendar) => calendar.getAttribute(`data-${CALENDAR}-month-value`))
    if (months[0] && months[0] !== this.#month) this.#month = months[0]
    else if (months[1] && months[1] !== this.#shift(this.#month, 1)) this.#month = this.#shift(months[1], -1)
    else return
    this.#paintDays()
    this.#paintToday()
  }

  typed(event) {
    if (!this.#isInput(event.target) || !this.inputHintValue) return
    this.#paintClear()
    const parsed = this.#parse(event.target.value)
    if (!parsed) return
    if (parsed.start_date) this.#month = this.#monthOf(parsed.start_date)
    this.#change(parsed)
  }

  focused(event) {
    if (!this.#isInput(event.target)) return
    this.#typing = true
    if (this.inputHintValue) this.#write(event.target, "placeholder", this.inputHintValue)
  }

  blurred(event) {
    if (!this.#isInput(event.target)) return
    this.#typing = false
    this.#paintField()
  }

  // A tab list changed: the operator or the period, each emptying the
  // selection.
  tabbed(event) {
    const value = event.detail?.value
    if (this.hasOperatorsTarget && event.target === this.operatorsTarget) {
      if (this.presetModeValue || value === this.#draft.operator) return
      this.#change({ period: this.#draft.period, operator: value })
    } else if (this.hasPeriodsTarget && event.target === this.periodsTarget) {
      if (value === this.#draft.period) return
      this.#change({ period: value, operator: this.#draft.operator })
      this.viewTargets.forEach((view) => view.querySelector('[data-slot="scroll-area-viewport"]')?.scrollTo?.(0, 0))
    }
  }

  // A button's command, commandfor this selector.
  command(event) {
    if (event.command === "--apply") {
      this.#commit()
      this.#close()
    } else if (event.command === "--cancel") {
      this.#load(this.#parseKey(this.#committed))
      this.#paint()
      this.#close()
    } else if (event.command === "--clear") {
      this.#change(this.#emptied())
    }
  }

  // A morph puts the server's attributes back: once it is done, show the
  // selection again.
  morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (this.#booted) this.#paint()
    })
  }

  // --- the selection ---

  #pickDay(iso) {
    if (!iso) return
    const next = { ...this.#draft }
    if (this.#ranged()) {
      if (!next.start_date || next.end_date) {
        next.start_date = iso
        delete next.end_date
      } else if (iso < next.start_date) {
        next.end_date = next.start_date
        next.start_date = iso
      } else {
        next.end_date = iso
      }
    } else {
      next.start_date = iso
      delete next.end_date
    }
    this.#change(next)
  }

  #pickCell(period, year, index) {
    const next = { ...this.#draft }
    const start = next.range_start
    const fresh = !start || next.range_end
    if (period === "year") {
      if (this.#ranged()) {
        if (fresh) {
          next.range_start = { year, value: 0 }
          delete next.range_end
          next.year = year
        } else if (year < start.year) {
          next.range_end = start
          next.range_start = { year, value: 0 }
        } else {
          next.range_end = { year, value: 0 }
        }
      } else {
        next.year = year
        delete next.range_start
        delete next.range_end
      }
    } else if (this.#ranged()) {
      if (fresh) {
        next.range_start = { year, value: index }
        delete next.range_end
        next.year = year
        next[GRID_FIELD[period]] = index
      } else if (year * 100 + index < start.year * 100 + start.value) {
        next.range_end = start
        next.range_start = { year, value: index }
      } else {
        next.range_end = { year, value: index }
      }
    } else {
      next.year = year
      next[GRID_FIELD[period]] = index
      delete next.range_start
      delete next.range_end
    }
    this.#change(next)
  }

  // The period and operator with nothing chosen.
  #emptied() {
    return { period: this.#draft.period, operator: this.#draft.operator }
  }

  // A person's change: the draft takes it, and it is committed at once
  // unless picks wait for Apply.
  #change(next) {
    this.#draft = this.#normalize(next)
    this.#hover = ""
    if (!this.applyValue) this.#commit()
    this.#paint()
  }

  // The draft becomes the value; change is dispatched when it differs.
  #commit() {
    const key = this.#key(this.#draft)
    if (key === this.#committed) return
    this.#committed = key
    this.valueValue = this.#parseKey(key)
    this.#paintFields()
    this.#paintReadouts()
    this.dispatch("change", { detail: { value: this.#parseKey(key) } })
  }

  // A value becomes both the draft and the committed value, its month shown.
  #load(value) {
    this.#draft = this.#normalize(value)
    this.#committed = this.#key(this.#draft)
    this.#month = this.#monthOf(this.#draft.start_date || this.todayValue)
    this.#hover = ""
  }

  // The Popover or Dialog around the selector closed: start again from
  // the committed value next time.
  #popoverClosed(event) {
    const trigger = event.target instanceof Element ? event.target.querySelector('[data-slot="popover-trigger"]') : null
    const id = trigger?.getAttribute("aria-controls")
    const content = id ? document.getElementById(id) : null
    if (content && content.contains(this.element)) this.#containerClosed()
  }

  #containerClosed() {
    this.#load(this.#parseKey(this.#committed))
    if (this.#booted) this.#paint()
  }

  // Closes the Popover or Dialog the selector sits in.
  #close() {
    const content = this.element.closest('[data-slot="popover-content"]')
    if (content?.id) {
      const root = document.querySelector(`[aria-controls="${CSS.escape(content.id)}"]`)?.closest(`[data-controller~="${POPOVER}"]`)
      if (root) this.application.getControllerForElementAndIdentifier(root, POPOVER)?.close()
      return
    }
    const root = this.element.closest("dialog")?.closest(`[data-controller~="${DIALOG}"]`)
    if (root) this.application.getControllerForElementAndIdentifier(root, DIALOG)?.close()
  }

  #turn(by) {
    this.#turnTo(this.#shift(this.#month, by))
  }

  #turnTo(month) {
    if (month === this.#month) return
    this.#month = month
    this.#paintDays()
    this.#paintToday()
  }

  #ranged() {
    return this.#draft.operator === "between" && this.allowRangeValue
  }

  // A range has its start and waits for its end.
  #waiting() {
    return this.#ranged() && Boolean(this.#draft.start_date) && !this.#draft.end_date
  }

  // --- painting ---

  #paint() {
    this.#paintTabs()
    this.#paintField()
    for (const element of [ this.hasNavTarget && this.navTarget, this.hasDaysTarget && this.daysTarget ]) {
      if (element) this.#show(element, this.#draft.period === "day")
    }
    if (this.hasDaysTarget) this.#toggle(this.daysTarget, "data-range", this.#ranged())
    this.viewTargets.forEach((view) => this.#show(view, view.dataset.period === this.#draft.period))
    this.#paintDays()
    this.#paintToday()
    this.#paintGrids()
    this.#paintFields()
  }

  // The tabs show the draft's operator and period (a tab list announces
  // the change it is told of; tabbed() reads it as no change).
  #paintTabs() {
    const pairs = [ [ this.hasOperatorsTarget && this.operatorsTarget, this.#draft.operator ],
                    [ this.hasPeriodsTarget && this.periodsTarget, this.#draft.period ] ]
    for (const [ tabs, value ] of pairs) {
      if (!tabs) continue
      const active = tabs.querySelector('[data-slot="tabs-trigger"][aria-selected="true"]')?.dataset.value
      if (active !== value) this.application.getControllerForElementAndIdentifier(tabs, TABS)?.setValue(value)
    }
  }

  #paintField() {
    if (!this.hasInputTarget) return
    const input = this.inputTarget
    if (!this.#typing && input.value !== this.#text(this.#draft)) input.value = this.#text(this.#draft)
    this.#write(input, "placeholder", this.#typing && this.inputHintValue ? this.inputHintValue : this.placeholderValue)
    this.#paintClear()
  }

  #paintClear() {
    if (!this.hasClearTarget) return
    const shown = this.hasInputTarget ? this.inputTarget.value : this.#text(this.#draft)
    this.#show(this.clearTarget, shown !== "")
  }

  // The calendars: their months, their mode and selection written as their
  // own values, and the days painted (with the pointer's range preview).
  #paintDays() {
    const ranged = this.#ranged()
    const start = this.#draft.start_date || ""
    const end = this.#draft.end_date || ""
    this.calendarTargets.forEach((calendar, index) => {
      this.#write(calendar, `data-${CALENDAR}-month-value`, this.#shift(this.#month, index))
      this.#write(calendar, `data-${CALENDAR}-mode-value`, ranged ? "range" : "single")
      this.#write(calendar, `data-${CALENDAR}-selected-value`, ranged ? "" : start)
      this.#write(calendar, `data-${CALENDAR}-range-start-value`, ranged ? start : "")
      this.#write(calendar, `data-${CALENDAR}-range-end-value`, ranged ? end : "")
    })
    let low = start
    let high = end
    if (ranged && start && !end && this.#hover) [ low, high ] = [ start, this.#hover ].sort()
    const complete = ranged && low !== "" && high !== ""
    for (const day of this.#days()) {
      const iso = day.dataset.date
      this.#toggle(day, "data-selected", ranged ? !complete && iso === start && start !== "" : iso === start && start !== "")
      this.#toggle(day, "data-range-start", complete && iso === low)
      this.#toggle(day, "data-range-end", complete && iso === high)
      this.#toggle(day, "data-range-middle", complete && iso > low && iso < high)
      const chosen = ranged ? (end ? iso >= start && iso <= end : iso === start) : iso === start
      day.closest('[role="gridcell"]')?.setAttribute("aria-selected", String(chosen && start !== ""))
    }
  }

  // Today shows while another month is shown, pointing back towards it.
  #paintToday() {
    if (!this.hasTodayTarget) return
    const today = this.#monthOf(this.todayValue)
    this.#show(this.todayTarget, this.#month !== today)
    for (const icon of this.todayTarget.querySelectorAll("svg[data-direction]")) {
      this.#show(icon, (icon.getAttribute("data-direction") === "future") === (this.#month > today))
    }
  }

  #paintGrids() {
    const draft = this.#draft
    const start = draft.range_start
    const end = draft.range_end
    for (const view of this.viewTargets) {
      const period = view.dataset.period
      for (const cell of view.querySelectorAll(CELL)) {
        const year = Number(cell.dataset.year)
        const index = Number(cell.dataset.index)
        let chosen = false
        let inside = false
        if (period === draft.period && period === "year") {
          chosen = (draft.year === year && !start && !end) || start?.year === year || end?.year === year
          inside = Boolean(start && end) && year >= start.year && year <= end.year
        } else if (period === draft.period) {
          const key = year * 100 + index
          chosen = (draft.year === year && draft[GRID_FIELD[period]] === index) ||
            (start?.year === year && start?.value === index) || (end?.year === year && end?.value === index)
          inside = Boolean(start && end) && key >= start.year * 100 + start.value && key <= end.year * 100 + end.value
        }
        this.#toggle(cell, "data-selected", chosen)
        this.#toggle(cell, "data-in-range", inside && !chosen)
        this.#write(cell, "aria-pressed", String(chosen))
      }
    }
  }

  #paintFields() {
    const value = this.#parseKey(this.#committed)
    for (const field of this.fieldTargets) {
      const [ key, sub ] = (field.dataset.key || "").split(".")
      const held = sub ? value[key]?.[sub] : value[key]
      const text = held === undefined || held === null ? "" : String(held)
      if (field.value !== text) field.value = text
    }
  }

  #paintReadouts() {
    if (!this.element.id) return
    const value = this.#parseKey(this.#committed)
    for (const readout of document.querySelectorAll(`[${FOR}="${CSS.escape(this.element.id)}"]`)) {
      const text = readout.getAttribute("data-reui-date-selector-show") === "json"
        ? JSON.stringify(value, null, 2)
        : this.#text(value) || readout.getAttribute("data-reui-date-selector-empty") || ""
      if (readout.textContent !== text) readout.textContent = text
    }
  }

  // --- text ---

  // The original's formatDateValue.
  #text(value) {
    const labels = this.labelsValue || {}
    const pair = (names, end) => `${names?.[end.value] ?? ""} ${end.year}`
    switch (value.period) {
      case "day":
        if (value.start_date && value.end_date) return `${this.#formatDay(value.start_date)} - ${this.#formatDay(value.end_date)}`
        return value.start_date ? this.#formatDay(value.start_date) : ""
      case "year":
        if (value.range_start && value.range_end) return `${value.range_start.year} - ${value.range_end.year}`
        return value.year === undefined ? "" : String(value.year)
      default: {
        const names = labels[GRID_LABELS[value.period]]
        if (value.range_start && value.range_end) return `${pair(names, value.range_start)} - ${pair(names, value.range_end)}`
        const index = value[GRID_FIELD[value.period]]
        return value.year !== undefined && index !== undefined ? `${names?.[index] ?? ""} ${value.year}` : ""
      }
    }
  }

  #formatDay(iso) {
    const [ year, month, day ] = iso.split("-")
    const values = { "%d": day, "%-d": String(Number(day)), "%m": month, "%-m": String(Number(month)), "%Y": year, "%%": "%" }
    return this.dayFormatValue.replace(/%-?[dmY%]/g, (directive) => values[directive] ?? directive)
  }

  // The original's parse: a year, a quarter, or a day in one of the formats.
  #parse(text) {
    const trimmed = (text || "").trim()
    if (!trimmed) return null
    const operator = this.presetModeValue || this.#draft.operator
    if (/^\d{4}$/.test(trimmed)) {
      const year = Number(trimmed)
      if (year >= 1900 && year <= 2100) return { period: "year", operator, year }
    }
    const quarter = trimmed.match(/^Q([1-4])(?:\s+(\d{4}))?$/i)
    if (quarter) {
      const year = quarter[2] ? Number(quarter[2]) : Number(this.todayValue.slice(0, 4))
      if (year >= 1900 && year <= 2100) return { period: "quarter", operator, year, quarter: Number(quarter[1]) - 1 }
    }
    const formats = this.dayFormatsValue.length ? this.dayFormatsValue : [ this.dayFormatValue ]
    for (const format of formats) {
      const iso = this.#readDay(trimmed, format)
      if (iso) return { period: "day", operator, start_date: iso }
    }
    return null
  }

  // A day written in a strftime format, as ISO, or null.
  #readDay(text, format) {
    const order = []
    const pattern = format.replace(/%-?[dmY%]|[^%]+/g, (part) => {
      if (part === "%%") return "%"
      if (part === "%Y") { order.push("year"); return "(\\d{4})" }
      if (part === "%d" || part === "%-d") { order.push("day"); return "(\\d{1,2})" }
      if (part === "%m" || part === "%-m") { order.push("month"); return "(\\d{1,2})" }
      return part.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")
    })
    const match = text.match(new RegExp(`^${pattern}$`))
    if (!match || order.length !== 3) return null
    const parts = {}
    order.forEach((name, index) => { parts[name] = Number(match[index + 1]) })
    const date = new Date(Date.UTC(parts.year, parts.month - 1, parts.day))
    if (date.getUTCMonth() !== parts.month - 1 || date.getUTCDate() !== parts.day) return null
    return date.toISOString().slice(0, 10)
  }

  // --- values ---

  // A value in the original's key order, with only what is set.
  #normalize(value) {
    const given = value || {}
    const out = { period: given.period || "day", operator: this.presetModeValue || given.operator || "is" }
    for (const key of KEYS.slice(2)) {
      const held = given[key]
      if (held === undefined || held === null || held === "") continue
      if (key === "start_date" || key === "end_date") out[key] = String(held).slice(0, 10)
      else if (key === "range_start" || key === "range_end") out[key] = { year: Number(held.year), value: Number(held.value ?? 0) }
      else out[key] = Number(held)
    }
    return out
  }

  #key(value) {
    return JSON.stringify(value)
  }

  #parseKey(key) {
    return key ? JSON.parse(key) : { period: "day", operator: "is" }
  }

  // --- helpers ---

  #days() {
    return this.calendarTargets.flatMap((calendar) => [ ...calendar.querySelectorAll(DAY) ])
  }

  #isInput(element) {
    return this.hasInputTarget && element === this.inputTarget
  }

  #monthOf(iso) {
    return String(iso || "").slice(0, 7)
  }

  #shift(month, by) {
    const [ year, number ] = month.split("-").map(Number)
    const date = new Date(Date.UTC(year, number - 1 + by, 1))
    return date.toISOString().slice(0, 7)
  }

  // The hidden attribute, not the property: an svg has no hidden property.
  #show(element, shown) {
    this.#toggle(element, "hidden", !shown)
  }

  #toggle(element, name, on) {
    if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
  }

  #write(element, name, text) {
    if (element.getAttribute(name) !== text) element.setAttribute(name, text)
  }
}
