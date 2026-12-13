// Date Time Input: the date box and the time box under one label, joined
// into one value. The server renders both boxes (the date input's and the
// time input's items, each alone) and the joined value; this controller
// keeps what the original's DateTimeInput keeps between its two segments:
//
// - the join: each date or time the boxes commit is posted as
//   "YYYY-MM-DDTHH:MM" (":SS" with seconds) from the hidden field, empty
//   until both parts are set, with a change event on the hidden field and
//   community--astryx-component-date-time-input:change with { value };
// - the default time: a date that commits with no time takes the
//   browser's clock, pulled inside min or max on their days, whose times
//   the time box then enforces;
// - clearing: an emptied date clears the whole value, an emptied time
//   keeps the one it had, and a time typed before any date is dropped
//   when the time box loses focus (the arrows step nothing without a date);
// - the message: a rejected date or a refused time shows under the row in
//   place of the host's status, the date's first, and describes both inputs.
//
// The boxes speak through their own seams: their change and entry-error
// events, and the time box's time, min and max values, which this
// controller writes.
//
// With the field's status seam (live: the field has live_status:), the
// host's status is the field's status and message values, read as they
// are written: the field stamps its message box, the edges and the date
// box's glyph, each box keeps its input's aria-invalid, and this
// controller keeps both inputs' aria-describedby and the message. A
// host's error with a message then wins over a rejected date as over a
// refused time (a host writing the status hears the rejections); without
// the seam a rejected date always shows its own message. A disabled or
// busy field keeps this controller on the seam, for the descriptions and
// the date input's aria-invalid, which its box then leaves alone.
//
// Adapted from Astryx's DateTimeInput (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/DateTimeInput/DateTimeInput.tsx at v0.7.22. The
// original's onChange is the change event.
import { Controller } from "@hotwired/stimulus"

const DATE_ROOT = '[data-slot="astryx-component-date-input"]'
const TIME_ROOT = '[data-slot="astryx-component-time-input"]'
const DATE_INPUT = '[data-slot="astryx-component-date-input-input"]'
const TIME_INPUT = '[data-slot="astryx-component-time-input-input"]'
const STATUS_TEXT = '[data-slot="astryx-component-field-status-content"] > span:last-child'
const DATE_VALUE = "data-community--astryx-component-date-input-value-value"
const DATE_MESSAGES = "data-community--astryx-component-date-input-messages-value"
const TIME_PREFIX = "data-community--astryx-component-time-input"
const ISO_TIME = /^(\d{1,2}):(\d{2})(?::(\d{2}))?$/
const FIELD = '[data-controller~="community--astryx-component-field"]'
const FIELD_STATUS = "data-community--astryx-component-field-status-value"
const FIELD_MESSAGE = "data-community--astryx-component-field-message-value"
const STATUSES = ["error", "warning", "success"]
const DATE_CONTROLLER = '[data-controller~="community--astryx-component-date-input"]'

/**
 * Two digits.
 *
 * @param {number} number
 * @returns {string}
 */
function pad(number) {
  return String(number).padStart(2, "0")
}

/**
 * The seconds since midnight of an ISO time, or null.
 *
 * @param {string} time
 * @returns {number | null}
 */
function secondsOf(time) {
  const match = ISO_TIME.exec(time || "")
  return match ? Number(match[1]) * 3600 + Number(match[2]) * 60 + Number(match[3] ?? 0) : null
}

/**
 * The date and the time of an ISO date-time.
 *
 * @param {string} value
 * @returns {{ date: string, time: string }}
 */
function split(value) {
  const [date = "", time = ""] = (value || "").split("T")
  return { date, time }
}

export default class extends Controller {
  static targets = ["value"]
  static values = {
    min: String,
    max: String,
    seconds: Boolean,
    callerMessage: Boolean,
    live: Boolean
  }
  static events = ["change"]

  // The value last posted.
  #joined = ""
  // The date box's rejection and the time box's refusal, from their
  // entry-error events.
  #dateError = null
  #timeError = null
  // Each input's description, as the server wrote it.
  #dateDescribedBy = ""
  #timeDescribedBy = ""
  #booted = false
  #watch = null

  connect() {
    this.#joined = this.hasValueTarget ? this.valueTarget.value : this.#join()
    this.#readDescriptions()
    this.element.addEventListener("keydown", this.#holdArrows, true)
    const field = this.#field()
    if (field) {
      this.#watch = new MutationObserver(() => this.#refresh())
      this.#watch.observe(field, { attributes: true, attributeFilter: [FIELD_STATUS, FIELD_MESSAGE] })
    }
    this.#booted = true
    this.#refresh()
  }

  disconnect() {
    this.#booted = false
    this.#watch?.disconnect()
    this.#watch = null
    this.element.removeEventListener("keydown", this.#holdArrows, true)
  }

  // --- the boxes' events ---

  /**
   * The date box committed a date, or cleared it: a date takes the time
   * the field has, else the browser's clock, inside the bounds of its
   * day; no date clears the whole value.
   *
   * @param {CustomEvent} event
   */
  dated(event) {
    if (!this.#owns(event.target, DATE_ROOT)) return

    const date = event.detail?.value || ""
    if (!date) {
      this.#bound("")
      this.#writeTime("")
      this.#post("")
      return
    }
    this.#bound(date)
    const time = this.#clamp(date, this.#time() || this.#now())
    this.#writeTime(time)
    this.#post(`${date}T${time}`)
  }

  /**
   * The time box committed a time: joined to the date when there is one.
   * An emptied time puts the last one back, since a date-time is never
   * half cleared.
   *
   * @param {CustomEvent} event
   */
  timed(event) {
    if (!this.#owns(event.target, TIME_ROOT)) return

    const date = this.#date()
    if (!date) return

    const time = event.detail?.value || ""
    if (time) {
      this.#post(`${date}T${time}`)
      return
    }
    // The time box's own value callback answers its "" first.
    const kept = split(this.#joined).time
    if (kept) setTimeout(() => this.#writeTime(kept), 0)
  }

  /**
   * The date box's rejection started, changed or ended.
   *
   * @param {CustomEvent} event
   */
  rejected(event) {
    if (!this.#owns(event.target, DATE_ROOT)) return

    this.#dateError = event.detail?.error ?? null
    this.#refresh()
  }

  /**
   * The time box's refusal started, changed or ended.
   *
   * @param {CustomEvent} event
   */
  refused(event) {
    if (!this.#owns(event.target, TIME_ROOT)) return

    this.#timeError = event.detail?.error ?? null
    this.#refresh()
  }

  /**
   * Focus left the time box with no date set: the time typed there is dropped.
   *
   * @param {FocusEvent} event
   */
  left(event) {
    if (event.target !== this.#timeInput() || this.#date()) return

    setTimeout(() => {
      if (this.element.isConnected && !this.#date() && document.activeElement !== this.#timeInput()) this.#writeTime("")
    }, 0)
  }

  /** A morph put the server's markup back: the descriptions and the message go on again. */
  morphed(event) {
    if (event.target !== this.element) return

    this.#joined = this.hasValueTarget ? this.valueTarget.value : this.#join()
    this.#readDescriptions()
    this.#refresh()
  }

  // --- the join ---

  // Posts a value that differs from the last one.
  #post(value) {
    if (value === this.#joined) return

    this.#joined = value
    if (this.hasValueTarget) {
      this.valueTarget.value = value
      this.valueTarget.dispatchEvent(new Event("change", { bubbles: true }))
    }
    this.dispatch("change", { detail: { value: value || null } })
  }

  #join() {
    const date = this.#date()
    const time = this.#time()
    return date && time ? `${date}T${time}` : ""
  }

  // The time inside the bounds of the date's day.
  #clamp(date, time) {
    const min = split(this.minValue)
    const max = split(this.maxValue)
    const seconds = secondsOf(time)
    if (min.date === date && min.time && seconds < secondsOf(min.time)) return this.#normalize(min.time)
    if (max.date === date && max.time && seconds > secondsOf(max.time)) return this.#normalize(max.time)
    return time
  }

  // The time box's bounds: the times of min and max on their own days.
  #bound(date) {
    const root = this.#timeRoot()
    if (!root) return

    const min = split(this.minValue)
    const max = split(this.maxValue)
    this.#attribute(root, `${TIME_PREFIX}-min-value`, date && min.date === date ? min.time : "")
    this.#attribute(root, `${TIME_PREFIX}-max-value`, date && max.date === date ? max.time : "")
  }

  // The time box's time: the box drops its draft and rewrites itself, and
  // dispatches nothing.
  #writeTime(time) {
    const root = this.#timeRoot()
    if (root) this.#attribute(root, `${TIME_PREFIX}-time-value`, time)
  }

  #now() {
    const now = new Date()
    const clock = [now.getHours(), now.getMinutes(), ...(this.secondsValue ? [now.getSeconds()] : [])]
    return clock.map(pad).join(":")
  }

  #normalize(time) {
    const seconds = secondsOf(time)
    if (seconds === null) return time

    const clock = [Math.floor(seconds / 3600), Math.floor(seconds / 60) % 60, ...(this.secondsValue ? [seconds % 60] : [])]
    return clock.map(pad).join(":")
  }

  // --- the message ---

  // Shows the date's rejection, else the time's refusal (unless the host's
  // error has its own message: over a date, only on the seam), under the
  // row in place of the host's status, and describes both inputs by it.
  #refresh() {
    if (!this.#booted) return

    const host = this.#host()
    const dateMessage = this.#dateError && !(host.live && host.wins) ? this.#rejection(this.#dateError.kind) : ""
    const timeMessage = this.#timeError && !host.wins ? this.#invalidTime() : ""
    const message = dateMessage || timeMessage
    if (this.element.hasAttribute("data-entry-error") !== !!message) this.element.toggleAttribute("data-entry-error", !!message)

    const entry = this.#entry()
    if (entry) {
      if (message) {
        const text = entry.querySelector(STATUS_TEXT) ?? entry
        if (text.textContent !== message) text.textContent = message
      }
      if (entry.hidden !== !message) entry.hidden = !message
    }
    const shown = message ? entry?.id : null
    this.#describe(this.#dateInput(), null, this.#dateDescribedBy, shown, host)
    this.#describe(this.#timeInput(), this.#timeRoot(), this.#timeDescribedBy, shown, host)
    // A disabled or busy date box has no controller to mark its input.
    const dateInput = this.#dateInput()
    if (host.live && dateInput && !this.#dateRoot()?.matches(DATE_CONTROLLER)) {
      if (host.invalid) this.#attribute(dateInput, "aria-invalid", "true")
      else if (dateInput.hasAttribute("aria-invalid")) dateInput.removeAttribute("aria-invalid")
    }
  }

  // The host's status: the field's values while its seam is live, else the
  // server's. invalid for an error, wins for an error with a message, box
  // while its message shows (null: as the server drew it).
  #host() {
    const field = this.#field()
    if (!field) return { live: false, invalid: false, wins: this.callerMessageValue, box: null }

    const written = field.getAttribute(FIELD_STATUS) ?? ""
    const type = STATUSES.includes(written) ? written : ""
    const text = type ? (field.getAttribute(FIELD_MESSAGE) ?? "").trim() : ""
    return { live: true, invalid: type === "error", wins: type === "error" && text !== "", box: text !== "" }
  }

  // The field round the row, while its status seam is live.
  #field() {
    return this.liveValue ? this.element.closest(FIELD) : null
  }

  // An input names the shown message in place of the host's status, and
  // on the seam the host's message after the description while it shows;
  // the time box keeps its described-by value in step, which it writes
  // itself.
  #describe(input, root, described, shown, host) {
    if (!input) return

    const id = this.#dateInput()?.id
    const status = `${id}-status`
    let ids = described.split(/\s+/).filter(Boolean)
    if (host.box !== null) {
      ids = ids.filter((each) => each !== status)
      if (host.box) ids.splice(ids.indexOf(`${id}-desc`) + 1, 0, status)
    }
    if (shown) ids = [...ids.filter((each) => each !== status), shown]
    const value = ids.join(" ")
    if (root) this.#attribute(root, `${TIME_PREFIX}-described-by-value`, value)
    if (value) this.#attribute(input, "aria-describedby", value)
    else if (input.hasAttribute("aria-describedby")) input.removeAttribute("aria-describedby")
  }

  // The inputs' descriptions as the server wrote them.
  #readDescriptions() {
    this.#dateDescribedBy = this.#dateInput()?.getAttribute("aria-describedby") ?? ""
    this.#timeDescribedBy = this.#timeRoot()?.getAttribute(`${TIME_PREFIX}-described-by-value`) ?? ""
  }

  // The date box's words for a rejection's kind, as its own field shows them.
  #rejection(kind) {
    let messages = {}
    try {
      messages = JSON.parse(this.#dateRoot()?.getAttribute(DATE_MESSAGES) || "{}")
    } catch {
      messages = {}
    }
    if (kind === "nonexistent") return messages.nonexistent ?? "Enter a real date"
    if (kind === "outOfRange") return messages.outOfRange ?? "Enter an available date"
    return messages.invalid ?? "Invalid date"
  }

  // Without a date the arrows step nothing, as the original's do.
  #holdArrows = (event) => {
    if (event.key !== "ArrowUp" && event.key !== "ArrowDown") return
    if (event.target !== this.#timeInput() || this.#date() || event.isComposing) return

    event.preventDefault()
    event.stopPropagation()
  }

  // --- the parts ---

  #owns(target, selector) {
    return target instanceof Element && target.matches(selector) && target.parentElement?.closest(`[data-controller~="${this.identifier}"]`) === this.element
  }

  #date() {
    return this.#dateRoot()?.getAttribute(DATE_VALUE) ?? ""
  }

  #time() {
    return this.#timeRoot()?.getAttribute(`${TIME_PREFIX}-time-value`) ?? ""
  }

  #invalidTime() {
    return this.#timeRoot()?.getAttribute(`${TIME_PREFIX}-invalid-text-value`) || "Invalid time"
  }

  #dateRoot() {
    return this.element.querySelector(DATE_ROOT)
  }

  #timeRoot() {
    return this.element.querySelector(TIME_ROOT)
  }

  #dateInput() {
    return this.element.querySelector(DATE_INPUT)
  }

  #timeInput() {
    return this.element.querySelector(TIME_INPUT)
  }

  #entry() {
    const id = this.#dateInput()?.id
    return id ? document.getElementById(`${id}-entry-status`) : null
  }

  #attribute(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }
}
