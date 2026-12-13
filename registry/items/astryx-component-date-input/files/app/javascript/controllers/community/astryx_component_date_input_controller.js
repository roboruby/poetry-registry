// Date Input: a text field that reads typed English dates, over Poetry's
// popover holding Poetry's calendar. This controller keeps what the
// original's DateInput keeps on top of its calendar popover:
//
// - typed text: a date typing completes is reported at once (the hidden
//   field takes it, the change event fires, the open calendar turns to
//   it); Enter or leaving the input commits the text, writing the date in
//   the field's format, emptying the value for empty text, or keeping
//   text that is no date with its reason (an error edge, the error glyph,
//   a status under the field and an assertive announcement);
// - the calendar: a press in the input and ArrowDown open it with focus
//   kept in the input, the calendar button opens it with focus on its
//   day; picking a day commits it, closes the calendar and gives focus
//   back to the input; focus leaving the field closes it, and presses on
//   the field and its label leave it open;
// - the clear button, which empties the value and focuses the input.
//
// Each commit and clear dispatches
// community--astryx-component-date-input:change with { value }, the ISO
// date or null, and a change event on the hidden field. A rejection that
// starts, changes or ends dispatches
// community--astryx-component-date-input:entry-error with { error }
// ({ kind, text, value } or null). The control alone (labelled_by:) shows
// no message of its own: it marks the box and leaves the words to its host.
//
// With the field's status seam (live: the field round the box, or the
// field that composes the box alone, has live_status:), the host's status
// is the field's status and message values, read as they are written. The
// field stamps the host's message box, glyph and edge; this controller
// keeps the input's aria-invalid (and, in its own field, its
// aria-describedby) for the host's status and the rejection together, as
// the original's entry-error report decides between them for a caller
// that hears the rejections: the rejection's own message takes the place
// of a warning, a success or an error with no message, a host's error with
// a message wins over it (data-own-error says which shows), and when
// either ends the other shows. Without the seam the rejection's own
// message always shows, as the original's does for a caller that hears
// none.
//
// Adapted from Astryx's DateInput and useTypedDate (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/DateInput/DateInput.tsx and useTypedDate.ts at
// v0.7.22, the English Gregorian reading from
// utils/calendarDateParser.ts and utils/dateParser.ts. The original's
// onChange is the change event, its onEntryErrorChange the entry-error event.
import { Controller } from "@hotwired/stimulus"

const POPOVER = '[data-controller~="poetry--core--popover"]'
const CALENDAR = '[data-controller~="poetry--core--calendar"]'
const ROVING_DAY = '[data-poetry--core--calendar-target~="day"][tabindex="0"]'
const MOUNT_AUTO_FOCUS = "poetry--core--focus-scope:mount-auto-focus"
const UNMOUNT_AUTO_FOCUS = "poetry--core--focus-scope:unmount-auto-focus"
const INTERACT_OUTSIDE = "poetry--core--dismissable:interact-outside"
const CALENDAR_CHANGE = "poetry:calendar:change"
const BEHAVIOR_HOST = "[data-default-entry-error-behavior]"
const STATUS_CONTENT = '[data-slot="astryx-component-field-status-content"]'
const FIELD = '[data-controller~="community--astryx-component-field"]'
const FIELD_STATUS = "data-community--astryx-component-field-status-value"
const FIELD_MESSAGE = "data-community--astryx-component-field-message-value"
const STATUSES = ["error", "warning", "success"]

const MONTHS = ["january", "february", "march", "april", "may", "june", "july", "august", "september", "october",
  "november", "december"]
const WEEKDAYS = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
// Every month name and abbreviation the reader knows, by its month.
const MONTH_WORDS = new Map([
  ...MONTHS.map((name, index) => [name, index + 1]),
  ...MONTHS.map((name, index) => [name.slice(0, 3), index + 1])
])
// The words the reader takes, longest first: months, and weekdays, which it skips.
const VOCABULARY = [...new Set([...MONTH_WORDS.keys(), ...WEEKDAYS, ...WEEKDAYS.map((day) => day.slice(0, 3))])]
  .sort((a, b) => b.length - a.length)
const MONTH_LENGTHS = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
const LETTER = /[\p{L}\p{M}]/u
const SEPARATOR = /[\p{P}\p{S}]/u
// The fallback reader's month words, with "sept".
const NAMED_MONTHS = new Map([...MONTH_WORDS, ["sept", 9]])

const INCOMPLETE = { kind: "incomplete" }
const UNREADABLE = { kind: "unreadable" }
const REJECTIONS = ["unreadable", "incomplete", "nonexistent", "outOfRange"]

export default class extends Controller {
  static targets = ["box", "toggle", "input", "clear", "value", "alert"]
  static values = {
    value: String,
    dateFormat: { type: String, default: "date_long" },
    min: String,
    max: String,
    month: String,
    entryErrorBehavior: String,
    messages: Object,
    live: Boolean
  }
  static events = ["change", "entry-error"]

  // Typed text, or null while the input shows the committed date.
  #pending = null
  // Enter or blur kept rejected text so the person can correct it.
  #committedRejection = false
  // Rejected text whose rejection stays shown while an edit leaves the
  // entry rejected or unfinished.
  #kept = null
  // The date typing last reported, so a typing session reports it once.
  #lastFired = null
  // The next open keeps focus in the input.
  #keepFocus = false
  // A day was picked: the close gives focus back to the input.
  #picked = false
  #announced = ""
  // The rejection entry-error last reported.
  #reportedError = null
  #panel = null
  // The ids the server describes the input by, less the two messages.
  #base = []
  #watch = null

  connect() {
    this.#readBase()
    this.#bindPanel()
    const field = this.#field()
    if (field) {
      this.#watch = new MutationObserver(() => this.#reflect())
      this.#watch.observe(field, { attributes: true, attributeFilter: [FIELD_STATUS, FIELD_MESSAGE] })
    }
    this.#reflect()
  }

  disconnect() {
    this.#unbindPanel()
    this.#watch?.disconnect()
    this.#watch = null
  }

  /** The value changed, by a commit or from outside: the hidden field, the text, the calendar. */
  valueValueChanged() {
    if (this.hasValueTarget) this.valueTarget.value = this.valueValue
    this.element.toggleAttribute("data-has-value", this.valueValue !== "")
    if (this.#pending === null && this.hasInputTarget) this.inputTarget.value = this.#format(this.valueValue)
    this.#calendarValue("selected", this.valueValue)
  }

  // --- the input ---

  /** Typing: a date it completes is reported at once. */
  typed(event) {
    if (event.target !== this.inputTarget) return

    const text = this.inputTarget.value
    const result = this.#parse(text)
    const empty = !text.trim()
    const error = empty ? null : this.#error(result, false)
    // An edit that leaves the entry rejected or unfinished keeps the shown rejection.
    const shownText = this.#shown()?.text ?? null
    this.#kept = error || empty || this.#accepted(result) ? null : shownText
    this.#pending = text
    this.#committedRejection = false
    if (result.kind === "value" && result.isComplete && this.#report(result.date)) this.#turnTo(result.date)
    this.#reflect()
  }

  /**
   * ArrowDown opens the calendar with focus kept in the input; Enter
   * commits typed text and holds the form back while it waits.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.isComposing || event.keyCode === 229) return

    if (event.key === "ArrowDown" && !this.#isOpen()) {
      event.preventDefault()
      this.#open()
    } else if (event.key === "Enter" && this.#waits()) {
      event.preventDefault()
      this.#commit()
    }
  }

  /** A press in the input opens the calendar, focus staying in the input. */
  press() {
    if (!this.#isOpen()) this.#open()
  }

  /** Leaving the input commits typed text. */
  blurred() {
    this.#commit()
  }

  /** Focus leaving the field for somewhere else closes the calendar. */
  leave(event) {
    const next = event.relatedTarget
    if (!this.#isOpen() || !(next instanceof Node)) return
    if (this.boxTarget.contains(next) || this.#panel?.contains(next)) return

    this.#popover()?.close("outside-press")
  }

  /** The clear button: no date, and focus back in the input. */
  clear() {
    this.#lastFired = null
    this.#reset()
    this.#commitValue("")
    this.inputTarget.focus()
  }

  // --- the popover's events ---

  /** The calendar opened: the input says so and points at it. */
  opened(event) {
    if (!this.#ownPopover(event)) return

    this.#bindPanel()
    this.inputTarget.setAttribute("aria-expanded", "true")
    if (this.#panel?.id) this.inputTarget.setAttribute("aria-controls", this.#panel.id)
    this.#name("close")
  }

  /** The calendar closed: the input says so, and the calendar goes back to the date's month. */
  closed(event) {
    if (!this.#ownPopover(event)) return

    this.inputTarget.setAttribute("aria-expanded", "false")
    this.inputTarget.removeAttribute("aria-controls")
    this.#name("open")
    this.#keepFocus = false
    this.#calendarValue("month", (this.valueValue || "").slice(0, 7) || this.monthValue)
  }

  /** A morph rebuilt the markup: the state goes back on. */
  morphed() {
    this.#unbindPanel()
    this.#bindPanel()
    this.valueValueChanged()
    this.#readBase()
    this.#reflect()
  }

  // --- the panel's events, bound on the panel (it is portaled on open) ---

  // Opened from the input, focus stays there; from the button, it goes to
  // the calendar's day.
  #mountFocus = (event) => {
    if (event.target !== this.#panel) return

    event.preventDefault()
    if (this.#keepFocus) {
      this.#keepFocus = false
      return
    }
    const day = this.#panel.querySelector(ROVING_DAY)
    if (day) day.focus()
    else this.#panel.focus()
  }

  // After a pick, focus goes back to the input.
  #unmountFocus = (event) => {
    if (event.target !== this.#panel || !this.#picked) return

    this.#picked = false
    event.preventDefault()
    this.inputTarget.focus()
  }

  // A press on the field or its label is not outside: it would close the
  // calendar and open it again.
  #outside = (event) => {
    const origin = event.detail?.originalEvent?.target
    if (!(origin instanceof Node)) return
    const labels = Array.from(this.inputTarget.labels ?? [])
    if (this.boxTarget.contains(origin) || labels.some((label) => label.contains(origin))) event.preventDefault()
  }

  // A picked day commits, closes the calendar and gives focus back to the input.
  #pick = (event) => {
    const value = String(event.detail?.value ?? "")
    if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) return

    this.#lastFired = null
    this.#reset()
    this.#commitValue(value)
    this.#picked = true
    this.#popover()?.close()
  }

  // --- typed entry ---

  #commit() {
    if (this.#pending === null) return

    if (!this.#pending.trim()) {
      this.#reset()
      this.#commitValue("")
      return
    }
    const result = this.#parse(this.#pending)
    if (REJECTIONS.includes(result.kind)) {
      // Keep the text and show why it cannot commit.
      this.#committedRejection = true
      this.#kept = null
      this.#reflect()
      return
    }
    if (result.kind === "value") this.#report(result.date)
    this.#lastFired = null
    this.#reset()
  }

  // Typed text gives way to the committed date.
  #reset() {
    this.#pending = null
    this.#committedRejection = false
    this.#kept = null
    this.inputTarget.value = this.#format(this.valueValue)
    this.#reflect()
  }

  // Reports a typed date unless it is the value or typing already reported it.
  #report(date) {
    if (date === this.valueValue || date === this.#lastFired) return false

    this.#lastFired = date
    this.#commitValue(date)
    return true
  }

  #commitValue(iso) {
    if (iso === this.valueValue) return

    this.valueValue = iso
    if (this.hasValueTarget) this.valueTarget.dispatchEvent(new Event("change", { bubbles: true }))
    this.dispatch("change", { detail: { value: iso || null } })
  }

  // Whether Enter waits on typed text: not for unreadable text Enter or
  // blur already kept, so the next Enter submits a surrounding form.
  #waits() {
    if (this.#pending === null) return false

    return !(this.#committedRejection && this.#parse(this.#pending).kind === "unreadable")
  }

  // The rejection the field shows: the typed text's own, or the one an
  // edit kept.
  #shown() {
    const typed = this.#pending !== null && this.#pending.trim() ? this.#parse(this.#pending) : null
    if (typed && this.#error(typed, this.#committedRejection)) return { text: this.#pending, result: typed }
    if (this.#kept === null || !typed || this.#accepted(typed)) return null

    const kept = this.#parse(this.#kept)
    return this.#error(kept, true) ? { text: this.#kept, result: kept } : null
  }

  // Which rejection a result shows: unreadable and unfinished text only
  // once committed, a date that cannot be or is out of bounds also as soon
  // as it is whole under the complete behaviour.
  #error(result, committed) {
    if (!result) return null
    if ((result.kind === "unreadable" || result.kind === "incomplete") && committed) return "unreadable"
    if ((result.kind === "nonexistent" || result.kind === "outOfRange") &&
        (committed || (result.isComplete && this.#behavior() === "complete"))) return result.kind
    return null
  }

  #accepted(result) {
    return result.kind === "value" && result.isComplete
  }

  #behavior() {
    const own = this.entryErrorBehaviorValue || this.element.closest(BEHAVIOR_HOST)?.dataset.defaultEntryErrorBehavior
    return own === "blur-or-enter" ? "blur-or-enter" : "complete"
  }

  #message(result) {
    const messages = this.messagesValue
    if (result.kind === "nonexistent") return messages.nonexistent ?? "Enter a real date"
    if (result.kind === "outOfRange") return messages.outOfRange ?? "Enter an available date"
    return messages.invalid ?? "Invalid date"
  }

  // Paints the rejection: the error edge, the glyph, the status under the
  // field in place of the field's own (unless a host's error with a
  // message wins), aria-invalid, and the announcement.
  #reflect() {
    if (!this.hasInputTarget) return

    const shown = this.#shown()
    const message = shown ? this.#message(shown.result) : ""
    const host = this.#host()
    const own = !!shown && !host.wins
    const id = this.inputTarget.id
    // The field's own rejection status; the control alone has none, and
    // leaves its description and the host's status to the host.
    const entry = document.getElementById(`${id}-entry-error`)
    this.#flag(this.element, "data-rejected", !!shown)
    this.#flag(this.element, "data-own-error", own)
    if (entry) {
      if (shown) (entry.querySelector(`${STATUS_CONTENT} > span:last-child`) ?? entry).textContent = message
      if (entry.hidden === own) entry.hidden = !own
      this.#write(this.inputTarget, "aria-describedby", this.#described(host, own).join(" ") || null)
    }
    this.#write(this.inputTarget, "aria-invalid", shown || host.invalid ? "true" : null)
    if (this.hasAlertTarget && message !== this.#announced) {
      this.#announced = message
      this.alertTarget.textContent = message
    }
    this.#reportError(shown)
  }

  // The host's status: the field's values while its seam is live, else the
  // server's, which never wins over a rejection. invalid for an error, wins
  // for an error with a message, box while its message shows (null: as the
  // server drew it).
  #host() {
    const field = this.#field()
    if (!field) return { invalid: this.element.dataset.status === "error", wins: false, box: null }

    const written = field.getAttribute(FIELD_STATUS) ?? ""
    const type = STATUSES.includes(written) ? written : ""
    const text = type ? (field.getAttribute(FIELD_MESSAGE) ?? "").trim() : ""
    return { invalid: type === "error", wins: type === "error" && text !== "", box: text !== "" }
  }

  // The live field round the box, or the live field that composes it.
  #field() {
    return this.liveValue ? this.element.closest(FIELD) : null
  }

  // The server's ids, with the host's message after the description while
  // it shows, or the rejection's own status in its place.
  #described(host, own) {
    const id = this.inputTarget.id
    const status = `${id}-status`
    const ids = [...this.#base]
    if (own) ids.push(`${id}-entry-error`)
    else if (host.box ?? !!document.getElementById(status)) ids.splice(ids.indexOf(`${id}-desc`) + 1, 0, status)
    return ids
  }

  #readBase() {
    if (!this.hasInputTarget) return

    const id = this.inputTarget.id
    const messages = [`${id}-status`, `${id}-entry-error`]
    this.#base = (this.inputTarget.getAttribute("aria-describedby") || "").split(/\s+/).filter((each) => each && !messages.includes(each))
  }

  #flag(element, name, on) {
    if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
  }

  #write(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  // Dispatches entry-error as the shown rejection starts, changes or ends:
  // { kind, text, value }, value the ISO date a range rejection names.
  #reportError(shown) {
    const error = shown ? { kind: shown.result.kind, text: shown.text, value: shown.result.date ?? null } : null
    const last = this.#reportedError
    if (error === last || (error && last && error.kind === last.kind && error.text === last.text && error.value === last.value)) return

    this.#reportedError = error
    this.dispatch("entry-error", { detail: { error } })
  }

  // --- reading typed text ---

  // A typed English date: { kind, date, isComplete }, kind one of value,
  // nonexistent, outOfRange, incomplete, unreadable or empty. The
  // Gregorian fallback reads what the token reader cannot, on commit only.
  #parse(text) {
    const result = this.#read(text)
    if (result.kind !== "unreadable" && result.kind !== "nonexistent") return result

    const date = this.#fallback(text)
    if (!date) return result
    return { kind: this.#inBounds(date) ? "value" : "outOfRange", date, isComplete: false }
  }

  #read(text) {
    const s = text.replaceAll("`", "'").toLowerCase().trim()
    if (!s) return { kind: "empty" }
    if (this.dateFormatValue === "system_date") {
      const iso = /^(\d{4})-(\d{1,2})-(\d{1,2})$/.exec(s)
      if (iso) return this.#finish(gregorian(+iso[1], +iso[2], +iso[3]), true)
    }
    const tokens = tokenize(s)
    if (typeof tokens === "string") return tokens === "incomplete" ? INCOMPLETE : UNREADABLE

    const nums = tokens.filter((token) => token.t === "num")
    const months = tokens.filter((token) => token.t === "month")
    if (months.length > 1) return UNREADABLE
    if (nums.length === 0 && months.length === 0) return UNREADABLE

    const assigned = new Map()
    let month
    if (months.length === 1) {
      month = months[0].m
      if (nums.length === 0 || nums.length > 2) return nums.length === 0 ? INCOMPLETE : UNREADABLE
      // With a month name, a number of three or more digits is the year.
      const long = nums.filter((n) => n.v.length >= 3)
      let rest = ["day", "year"]
      if (nums.length === 1) rest = long.length === 1 ? ["year"] : ["day"]
      else if (long.length === 1) rest = nums[0] === long[0] ? ["year", "day"] : ["day", "year"]
      nums.forEach((n, k) => assigned.set(n, rest[k]))
    } else {
      if (nums.length < 2) return INCOMPLETE
      if (nums.length > 3 || !sameSeparators(tokens)) return UNREADABLE
      // Month first, then day and year; a leading long number is an ISO year.
      let order = nums.length === 2 ? ["month", "day"] : ["month", "day", "year"]
      if (nums.length === 3 && nums[0].v.length >= 3) order = ["year", "month", "day"]
      if (nums.length === 2 && nums.some((n) => n.v.length >= 3)) return INCOMPLETE
      nums.forEach((n, k) => assigned.set(n, order[k]))
    }
    const tokenOf = (field) => nums.find((n) => assigned.get(n) === field)
    const dayToken = tokenOf("day")
    const yearToken = tokenOf("year")
    const monthToken = tokenOf("month")
    if (!dayToken) return INCOMPLETE
    if (monthToken) month = Number(monthToken.v)

    const day = Number(dayToken.v)
    if (day < 1 || day > 31 || month < 1 || month > 13) {
      // A lone 0 starts a two-digit day or month such as 07.
      return [dayToken, monthToken].some((token) => token?.v === "0") ? INCOMPLETE : UNREADABLE
    }
    const current = new Date().getFullYear()
    let year = current
    let yearComplete = false
    if (yearToken) {
      const digits = yearToken.v.length
      if (digits === 2) year = windowedYear(Number(yearToken.v), current)
      else if (digits >= 4) {
        year = Number(yearToken.v)
        yearComplete = true
      } else return INCOMPLETE
    }
    const date = gregorian(year, month, day)
    return this.#finish(date, !!yearToken && yearComplete && lastFieldClosed(tokens, assigned, date))
  }

  #finish(date, isComplete) {
    if (!date) return { kind: "nonexistent", isComplete }
    return { kind: this.#inBounds(date) ? "value" : "outOfRange", date, isComplete }
  }

  // The fallback reader: ISO, "Month d, yyyy", "d Month yyyy", a month
  // and day in the current year, numbers with one separator, then the
  // browser's own reading for anything but bare numbers.
  #fallback(text) {
    const s = text.trim()
    if (!s) return null
    const current = new Date().getFullYear()
    const named = (name) => NAMED_MONTHS.get(name.toLowerCase()) ?? null
    let match = /^(\d{4})-(\d{1,2})-(\d{1,2})$/.exec(s)
    if (match) return gregorian(+match[1], +match[2], +match[3])
    match = /^([A-Za-z]+)\s+(\d{1,2}),?\s+(\d{4})$/.exec(s)
    if (match && named(match[1])) return gregorian(+match[3], named(match[1]), +match[2])
    match = /^(\d{1,2})\s+([A-Za-z]+),?\s+(\d{4})$/.exec(s)
    if (match && named(match[2])) return gregorian(+match[3], named(match[2]), +match[1])
    match = /^([A-Za-z]+)\s+(\d{1,2})$/.exec(s)
    if (match && named(match[1])) return gregorian(current, named(match[1]), +match[2])
    match = /^(\d{1,2})\s+([A-Za-z]+)$/.exec(s)
    if (match && named(match[2])) return gregorian(current, named(match[2]), +match[1])
    match = /^(\d{1,2})([-/.])(\d{1,2})([-/.])(\d{4})$/.exec(s)
    if (match) return match[2] === match[4] ? numericDate(+match[1], +match[3], +match[5]) : null
    match = /^(\d{1,2})[-/.](\d{1,2})$/.exec(s)
    if (match) return numericDate(+match[1], +match[2], current)
    if (/^\d+$/.test(s)) return null

    const parsed = new Date(s)
    if (Number.isNaN(parsed.getTime())) return null
    return gregorian(parsed.getFullYear(), parsed.getMonth() + 1, parsed.getDate())
  }

  #inBounds(iso) {
    return !(this.minValue && iso < this.minValue) && !(this.maxValue && iso > this.maxValue)
  }

  // The date as the field writes it, in English.
  #format(iso) {
    const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(iso || "")
    if (!match) return ""
    if (this.dateFormatValue === "system_date") return iso

    const [year, month, day] = [Number(match[1]), Number(match[2]), Number(match[3])]
    const name = MONTHS[month - 1]
    const long = name[0].toUpperCase() + name.slice(1)
    const short = long.slice(0, 3)
    if (this.dateFormatValue === "date") return `${short} ${day}, ${year}`
    if (this.dateFormatValue === "date_weekday") {
      const weekday = WEEKDAYS[weekdayOf(year, month, day)]
      return `${weekday[0].toUpperCase()}${weekday.slice(1, 3)}, ${short} ${day}, ${year}`
    }
    return `${long} ${day}, ${year}`
  }

  // --- the popover and the calendar ---

  #open() {
    this.#keepFocus = true
    this.#popover()?.open()
  }

  // Shows a typed date's month in the calendar.
  #turnTo(iso) {
    this.#calendarValue("month", iso.slice(0, 7))
  }

  #calendarValue(name, value) {
    const calendar = this.#calendarElement()
    if (calendar && value !== undefined) calendar.setAttribute(`data-poetry--core--calendar-${name}-value`, value)
  }

  #calendarElement() {
    return this.#panel?.querySelector(CALENDAR) ?? this.element.querySelector(CALENDAR)
  }

  #name(state) {
    const label = this.messagesValue[state]
    if (label && this.hasToggleTarget) this.toggleTarget.setAttribute("aria-label", label)
  }

  #isOpen() {
    return this.hasToggleTarget && this.toggleTarget.getAttribute("aria-expanded") === "true"
  }

  #ownPopover(event) {
    return event.target === this.#popoverElement()
  }

  #popoverElement() {
    return this.element.querySelector(POPOVER)
  }

  #popover() {
    const root = this.#popoverElement()
    return root ? this.application.getControllerForElementAndIdentifier(root, "poetry--core--popover") : null
  }

  #panelElement() {
    const id = this.hasToggleTarget ? this.toggleTarget.getAttribute("aria-controls") : null
    return id ? document.getElementById(id) : null
  }

  #bindPanel() {
    const panel = this.#panelElement()
    if (!panel || panel === this.#panel) return

    this.#unbindPanel()
    this.#panel = panel
    panel.addEventListener(MOUNT_AUTO_FOCUS, this.#mountFocus)
    panel.addEventListener(UNMOUNT_AUTO_FOCUS, this.#unmountFocus)
    panel.addEventListener(INTERACT_OUTSIDE, this.#outside)
    panel.addEventListener(CALENDAR_CHANGE, this.#pick)
  }

  #unbindPanel() {
    const panel = this.#panel
    if (!panel) return

    panel.removeEventListener(MOUNT_AUTO_FOCUS, this.#mountFocus)
    panel.removeEventListener(UNMOUNT_AUTO_FOCUS, this.#unmountFocus)
    panel.removeEventListener(INTERACT_OUTSIDE, this.#outside)
    panel.removeEventListener(CALENDAR_CHANGE, this.#pick)
    this.#panel = null
  }
}

// The tokens of typed text: numbers, month names, skipped weekday words
// and separators; or "incomplete" for an unknown word at the end that
// starts a known one, "unreadable" for any other.
function tokenize(s) {
  const out = []
  const end = s.trimEnd().length
  let i = 0
  while (i < end) {
    const ch = s[i]
    if (/\s/.test(ch)) {
      i++
      continue
    }
    if (/\d/.test(ch)) {
      let j = i
      while (j < s.length && /\d/.test(s[j])) j++
      out.push({ t: "num", v: s.slice(i, j) })
      i = j
      continue
    }
    const word = matchWord(s, i)
    if (word) {
      out.push(wordToken(word))
      i += word.length
      continue
    }
    if (SEPARATOR.test(ch)) {
      let j = i
      while (j < end && (SEPARATOR.test(s[j]) || /\s/.test(s[j]))) j++
      out.push({ t: "sep", v: s.slice(i, j).replace(/\s+/g, "") })
      i = j
      continue
    }
    let j = i
    while (j < end && LETTER.test(s[j])) j++
    const run = s.slice(i, j)
    const joined = VOCABULARY.find((known) => s.startsWith(known, i) && VOCABULARY.some((next) => s.startsWith(next, i + known.length)))
    if (joined) {
      out.push(wordToken(joined))
      i += joined.length
      continue
    }
    const month = monthByPrefix(run)
    if (month) {
      out.push({ t: "month", m: month })
      i = j
      continue
    }
    if (j >= end && run && VOCABULARY.some((known) => known.startsWith(run))) return "incomplete"
    return "unreadable"
  }
  return out
}

// A known word at i that no letter follows.
function matchWord(s, i) {
  return VOCABULARY.find((word) => s.startsWith(word, i) && !LETTER.test(s[i + word.length] ?? "")) ?? null
}

function wordToken(word) {
  const month = MONTH_WORDS.get(word)
  return month ? { t: "month", m: month } : { t: "word" }
}

// The month a typed abbreviation names when it starts only one month name.
function monthByPrefix(run) {
  if (run.length < 3) return null
  let found = null
  for (const [name, month] of MONTH_WORDS) {
    if (!name.startsWith(run)) continue
    if (found !== null && found !== month) return null
    found = month
  }
  return found
}

// Whether the numbers share one separator.
function sameSeparators(tokens) {
  let previous = null
  let seenNumber = false
  let pending = null
  for (const token of tokens) {
    if (token.t === "num") {
      if (seenNumber) {
        const separator = pending ?? ""
        if (previous !== null && separator !== previous) return false
        previous = separator
      }
      seenNumber = true
      pending = null
    } else if (token.t === "sep") {
      pending = token.v
    } else {
      pending = null
      seenNumber = false
      previous = null
    }
  }
  return true
}

// Whether the text has stopped growing: no separator trails it, and its
// last field cannot take another digit.
function lastFieldClosed(tokens, assigned, date) {
  const last = tokens.at(-1)
  if (!last || last.t === "sep") return false
  if (last.t !== "num") return true

  const field = assigned.get(last)
  if (field === "year" || last.v.length >= 2) return true
  const value = Number(last.v)
  if (field === "day") return value * 10 > 31
  return value * 10 > (date ? 12 : 13)
}

// A two-digit year in the century that puts it at most 80 years before
// and 19 after the current year.
function windowedYear(twoDigits, current) {
  let year = current - (current % 100) + twoDigits
  if (year > current + 19) year -= 100
  else if (year < current - 80) year += 100
  return year
}

// Month first, unless only the second number can be a month.
function numericDate(first, second, year) {
  if (first > 12 && second <= 12) return gregorian(year, second, first)
  if (first > 12 && second > 12) return null
  return gregorian(year, first, second)
}

// The ISO date, or null when it does not exist.
function gregorian(year, month, day) {
  if (year < 1 || year > 9999 || month < 1 || month > 12 || day < 1) return null
  if (day > (month === 2 && leap(year) ? 29 : MONTH_LENGTHS[month - 1])) return null
  return `${String(year).padStart(4, "0")}-${String(month).padStart(2, "0")}-${String(day).padStart(2, "0")}`
}

function leap(year) {
  return (year % 4 === 0 && year % 100 !== 0) || year % 400 === 0
}

function weekdayOf(year, month, day) {
  const date = new Date(Date.UTC(2000, month - 1, day))
  date.setUTCFullYear(year)
  return date.getUTCDay()
}
