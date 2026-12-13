// Calendar: the month board's month and year, moved in the browser. The
// previous and next arrows step a month (December's next is January of
// the next year), and the month and year pickers (Poetry's Combobox) jump
// to the one picked. Each move redraws the weeks from the features this
// controller holds, cloning the cell, feature and "+N more" templates the
// server rendered, names the table by the new month, moves the pickers to
// it and dispatches community--kibo-ui-calendar:change with
// { month, year } (month 1 to 12). A write to the month or year value from
// outside redraws with no event.
//
// Adapted from Kibo UI's calendar (MIT, Copyright (c) 2023 Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"

// Poetry's combobox follows a write to its value attribute.
const COMBOBOX_VALUE = "data-poetry--core--combobox-value-value"
// A day lists this many features, then "+N more".
const SHOWN = 3

export default class extends Controller {
  static targets = ["monthPicker", "yearPicker", "grid", "body", "prototypes"]

  static values = {
    // The month shown, 1 to 12.
    month: Number,
    // The year shown.
    year: Number,
    // The first day of each week: 0 is Sunday.
    startDay: { type: Number, default: 0 },
    // The features: { id, name, end (an ISO date), status, color }.
    features: Array,
    // The months' names, January first.
    monthNames: Array,
    // The "+N more" and table name patterns.
    words: Object
  }

  #booted = false
  #shown = ""
  #byDay = null

  connect() {
    this.#shown = this.#key()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
  }

  /** The previous arrow: a month back. */
  previous() {
    this.#step(-1)
  }

  /** The next arrow: a month on. */
  next() {
    this.#step(1)
  }

  /**
   * A picker committed a month or a year: show it.
   *
   * @param {CustomEvent} event - poetry:combobox:change, with { value }
   */
  pick(event) {
    const value = Number.parseInt(event.detail?.value ?? "", 10)
    if (!Number.isInteger(value)) return

    if (this.hasMonthPickerTarget && this.monthPickerTarget.contains(event.target)) {
      if (value !== this.monthValue && value >= 1 && value <= 12) this.#change(value, this.yearValue)
    } else if (this.hasYearPickerTarget && this.yearPickerTarget.contains(event.target)) {
      if (value !== this.yearValue) this.#change(this.monthValue, value)
    }
  }

  /**
   * A morph put the server's weeks and values back: draw from the values.
   *
   * @param {Event} event - turbo:morph-element
   */
  morphed(event) {
    if (event.target !== this.element || !this.#booted) return

    this.#byDay = null
    this.#draw()
  }

  /** The month value was written: redraw. */
  monthValueChanged() {
    this.#refresh()
  }

  /** The year value was written: redraw. */
  yearValueChanged() {
    this.#refresh()
  }

  /** The features were written: redraw from them. */
  featuresValueChanged() {
    this.#byDay = null
    if (this.#booted) this.#draw()
  }

  /**
   * Moves by a number of months, across years.
   *
   * @param {number} months
   */
  #step(months) {
    const index = this.yearValue * 12 + (this.monthValue - 1) + months
    this.#change((index % 12 + 12) % 12 + 1, Math.floor(index / 12))
  }

  /**
   * A person's move: show the month, then say so.
   *
   * @param {number} month - 1 to 12
   * @param {number} year
   */
  #change(month, year) {
    this.monthValue = month
    this.yearValue = year
    this.#draw()
    this.dispatch("change", { detail: { month, year } })
  }

  /** Redraws when the values name another month than the one drawn. */
  #refresh() {
    if (this.#booted && this.#key() !== this.#shown) this.#draw()
  }

  /** Draws the month the values name: its weeks, the table's name and the pickers. */
  #draw() {
    this.#shown = this.#key()
    const month = this.monthValue
    const year = this.yearValue
    const first = new Date(year, month - 1, 1)
    const length = new Date(year, month, 0).getDate()
    const before = new Date(year, month - 1, 0).getDate()
    const lead = (first.getDay() - this.startDayValue + 7) % 7
    const days = []

    for (let day = before - lead + 1; day <= before; day++) days.push({ number: day, outside: true })
    for (let day = 1; day <= length; day++) days.push({ number: day, date: this.#iso(year, month, day) })
    for (let day = 1; days.length % 7 !== 0; day++) days.push({ number: day, outside: true })

    const weeks = []
    for (let index = 0; index < days.length; index += 7) {
      const week = this.#clone("week")
      week.append(...days.slice(index, index + 7).map((day) => this.#cell(day)))
      weeks.push(week)
    }
    this.bodyTarget.replaceChildren(...weeks)

    const title = this.#words("title")
      .replace("%{month}", this.monthNamesValue[month - 1] ?? "")
      .replace("%{year}", String(year))
    if (this.hasGridTarget && this.gridTarget.getAttribute("aria-label") !== title) {
      this.gridTarget.setAttribute("aria-label", title)
    }
    this.#movePicker(this.hasMonthPickerTarget ? this.monthPickerTarget : null, String(month))
    this.#movePicker(this.hasYearPickerTarget ? this.yearPickerTarget : null, String(year))
  }

  /**
   * One cell: a day outside the month shows its number; a day of the
   * month lists up to three features that end on it, then "+N more".
   *
   * @param {{ number: number, outside?: boolean, date?: string }} day
   * @returns {Element}
   */
  #cell(day) {
    const cell = this.#clone(day.outside ? "outside" : "day")
    cell.querySelector('[data-slot="kibo-ui-calendar-day-number"]').textContent = String(day.number)
    if (day.outside) return cell

    cell.dataset.date = day.date
    const features = this.#endingOn(day.date)
    const list = cell.querySelector('[data-slot="kibo-ui-calendar-features"]')
    list.append(...features.slice(0, SHOWN).map((feature) => this.#item(feature)))
    if (features.length > SHOWN) {
      const more = this.#clone("more")
      more.textContent = this.#words("more").replace("%{count}", String(features.length - SHOWN))
      list.after(more)
    }
    return cell
  }

  /**
   * One feature: its dot in the status colour, named by the status, and its name.
   *
   * @param {{ id: string, name: string, status: string, color: ?string }} feature
   * @returns {Element}
   */
  #item(feature) {
    const item = this.#clone("item")
    item.dataset.id = feature.id ?? ""
    const dot = item.querySelector('[data-slot="kibo-ui-calendar-item-status"]')
    if (feature.color) dot.style.backgroundColor = feature.color
    if (feature.status) {
      dot.removeAttribute("aria-hidden")
      dot.setAttribute("role", "img")
      dot.setAttribute("aria-label", feature.status)
    }
    item.querySelector('[data-slot="kibo-ui-calendar-item-name"]').textContent = feature.name ?? ""
    return item
  }

  /**
   * Writes a picker's value when it names another: the picker shows it.
   * Its change event comes back to pick(), which finds nothing to do.
   *
   * @param {?Element} picker - the combobox's root
   * @param {string} value
   */
  #movePicker(picker, value) {
    if (picker && picker.getAttribute(COMBOBOX_VALUE) !== value) picker.setAttribute(COMBOBOX_VALUE, value)
  }

  /**
   * @param {string} date - an ISO date
   * @returns {Array<object>} the features that end on it, in the order given
   */
  #endingOn(date) {
    if (!this.#byDay) {
      this.#byDay = new Map()
      for (const feature of this.featuresValue) {
        const list = this.#byDay.get(feature.end) ?? []
        list.push(feature)
        this.#byDay.set(feature.end, list)
      }
    }
    return this.#byDay.get(date) ?? []
  }

  /**
   * @param {string} kind - week, day, outside, item or more
   * @returns {Element} a copy of the server's template for it
   */
  #clone(kind) {
    const element = this.prototypesTarget.content
      .querySelector(`[data-kibo-ui-calendar-prototype="${kind}"]`)
      .cloneNode(true)
    element.removeAttribute("data-kibo-ui-calendar-prototype")
    return element
  }

  /**
   * @param {string} name
   * @returns {string} the server's words for it
   */
  #words(name) {
    return String(this.wordsValue?.[name] ?? "")
  }

  /**
   * @param {number} year
   * @param {number} month - 1 to 12
   * @param {number} day
   * @returns {string} the ISO date
   */
  #iso(year, month, day) {
    return `${String(year).padStart(4, "0")}-${String(month).padStart(2, "0")}-${String(day).padStart(2, "0")}`
  }

  /** @returns {string} the month and year the values name */
  #key() {
    return `${this.yearValue}-${this.monthValue}`
  }
}
