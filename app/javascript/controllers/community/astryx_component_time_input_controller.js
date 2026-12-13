// Time input: a time of day typed as text. The server renders the field
// with its time written in the field's form and the ISO time in a hidden
// field; this controller keeps what the original's TimeInput and its
// typed-time hook keep:
//
// - the draft: each keystroke that reads as an allowed time commits it
//   (the hidden field, its change event, and
//   community--astryx-component-time-input:change with { value }), and
//   the text stays as typed until blur writes it back in the field's form;
// - the refusal: text that reads as no time, or a time outside min and
//   max, stays as typed and is refused at Enter or blur (a time outside
//   the bounds typed out in full, at once, unless the field waits for
//   Enter or blur). It sets data-rejected and aria-invalid, shows
//   Invalid time as the field's status in place of the host's (an error
//   message the host set stays), announces it, and dispatches
//   community--astryx-component-time-input:entry-error with { error };
// - ArrowUp and ArrowDown, which step the committed time (from an empty
//   field, from the browser's clock) by the increment, wrapping round
//   midnight and stopping at the bounds, and say the stepped time;
// - the clear button, the focused field's format hint, and a disabled
//   field's tooltip, which focus inside the box opens.
//
// With the field's status seam (live: the field round the box, or the
// field that composes the box alone, has live_status:), the host's status
// is the field's status and message values, read as they are written. The
// field stamps the host's message box, glyph and edge; this controller
// keeps the input's aria-invalid (and, in its own field, its
// aria-describedby) for the host's status and the refusal together, as
// the original's entry-error report decides between them: the refusal's
// own status takes the place of a warning, a success or an error with no
// message, a host's error with a message wins over it, and when either
// ends the other shows.
//
// A host sets the time by writing the time value
// (data-community--astryx-component-time-input-time-value="14:30"): the
// draft is dropped and nothing is dispatched. After a morph the server's
// time wins only when the server changed it.
//
// Adapted from Astryx's TimeInput and useTypedTime (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/TimeInput/TimeInput.tsx and useTypedTime.ts, with
// utils/timeParser.ts and utils/timeFormat.ts, at v0.7.22. The original's
// onChange is the change event, its onEntryErrorChange the entry-error event.
import { Controller } from "@hotwired/stimulus"

const SPACES = /[   ]/g
const WORD_BOUNDARY = /^[\d\s]?$/
const DAY_PERIOD = /\s*[ap]\.?m?\.?\s*$/
const CLOCK_PARTS = /^(\d{1,2}):(\d{2})(?::(\d{2}))?$/
const COMPACT_PARTS = /^(\d{2})(\d{2})(\d{2})?$/
const ISO = /^\s*(\d{1,2}):(\d{1,2})(?::(\d{1,2})(?:\.\d+)?)?\s*$/
const DAY = 24 * 60
const FIELD = '[data-controller~="community--astryx-component-field"]'
const FIELD_STATUS = "data-community--astryx-component-field-status-value"
const FIELD_MESSAGE = "data-community--astryx-component-field-message-value"
const STATUSES = ["error", "warning", "success"]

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
 * Hour, minute and second, or null when the text is not an ISO time.
 *
 * @param {string} time
 * @returns {number[] | null}
 */
function partsOf(time) {
  const match = ISO.exec(time ?? "")
  if (!match) return null

  const [hour, minute, second] = [match[1], match[2], match[3] ?? "0"].map(Number)
  if (hour > 23 || minute > 59 || second > 59) return null
  return [hour, minute, second]
}

/**
 * The seconds since midnight, for comparing two times.
 *
 * @param {string} time
 * @returns {number}
 */
function secondsOf(time) {
  const [hour, minute, second] = partsOf(time)
  return hour * 3600 + minute * 60 + second
}

/**
 * Whether two refusals are the same.
 *
 * @param {object | null} a
 * @param {object | null} b
 * @returns {boolean}
 */
function sameError(a, b) {
  if (a === b) return true
  if (!a || !b) return false
  return a.kind === b.kind && a.text === b.text && a.value === b.value
}

export default class extends Controller {
  static targets = ["box", "input", "value", "clear", "error", "alert", "live"]
  static values = {
    time: String,
    hourFormat: { type: String, default: "h12" },
    seconds: Boolean,
    increment: { type: Number, default: 1 },
    min: String,
    max: String,
    disabled: Boolean,
    loading: Boolean,
    invalid: Boolean,
    callerMessage: Boolean,
    entryErrorBehavior: String,
    describedBy: String,
    placeholder: String,
    hint: String,
    am: { type: String, default: "AM" },
    pm: { type: String, default: "PM" },
    invalidText: { type: String, default: "Invalid time" },
    live: Boolean
  }
  static events = ["change", "entry-error"]

  #time = ""
  #server = ""
  #pending = null
  #committedBy = null
  #kept = null
  #shown = null
  #booted = false
  #watch = null

  /** Reads the server's time, and the host's status as it is written. */
  connect() {
    this.#time = this.#normalize(this.timeValue)
    this.#server = this.#time
    const field = this.#field()
    if (field) {
      this.#watch = new MutationObserver(() => this.#reflectRefusal())
      this.#watch.observe(field, { attributes: true, attributeFilter: [FIELD_STATUS, FIELD_MESSAGE] })
      this.#reflectRefusal()
    }
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    this.#watch?.disconnect()
    this.#watch = null
  }

  /** A time written from outside replaces the time and drops the draft. */
  timeValueChanged(value) {
    if (!this.#booted) return

    const time = this.#normalize(value)
    if (time === this.#time) return

    this.#time = time
    this.#drop()
    this.#render()
  }

  /**
   * A morph put the server's attributes back: the server's time wins when
   * the server changed it, and the rest is written again from this state.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target !== this.element) return

    const server = this.#normalize(this.timeValue)
    if (server !== this.#server) {
      this.#server = server
      this.#time = server
      this.#drop()
    }
    this.#render()
  }

  // --- the input ---

  /** A keystroke: the text is the draft, and a time it reads as is committed. */
  typed() {
    if (this.disabledValue) return

    const text = this.inputTarget.value
    this.#pending = text
    this.#committedBy = null
    const draft = this.#read(text)
    if (draft.time !== null && draft.time !== this.#time) this.#commit(draft.time)
    else this.#render()
  }

  /**
   * Enter commits the draft (and lets a form submit); the arrows step the
   * time. A disabled field takes no key and submits nothing on Enter.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (this.disabledValue) {
      if (event.key === "Enter") event.preventDefault()
      return
    }
    if (event.isComposing || event.keyCode === 229) return
    if (event.key === "Enter") {
      this.#settle("enter")
      return
    }
    if (event.key !== "ArrowUp" && event.key !== "ArrowDown") return

    event.preventDefault()
    const step = event.key === "ArrowUp" ? this.incrementValue : -this.incrementValue
    const next = this.#adjust(this.#time || this.#now(), step)
    if (!this.#inRange(next)) return

    this.#drop()
    if (next === this.#time) this.#render()
    else this.#commit(next)
    this.#say(this.hasLiveTarget ? this.liveTarget : null, this.#format(next))
  }

  /** Focus shows the format hint as the placeholder. */
  focused() {
    if (!this.disabledValue && this.hintValue) this.inputTarget.placeholder = this.hintValue
  }

  /** Blur puts the placeholder back and commits the draft. */
  left() {
    if (!this.disabledValue && this.placeholderValue) this.inputTarget.placeholder = this.placeholderValue
    this.#settle("blur")
  }

  /**
   * A press on the box outside the input and its buttons focuses the input.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    if (this.disabledValue || event.target === this.inputTarget) return
    if (event.target instanceof Element && event.target.closest("button")) return

    this.inputTarget.focus()
  }

  /**
   * The clear button's pointerdown: focus stays where it is.
   *
   * @param {PointerEvent} event
   */
  hold(event) {
    if (event.pointerType !== "touch") event.preventDefault()
  }

  /**
   * Empties the time and the draft and focuses the input: at once from the
   * keyboard, a frame later from a press, so a touch does not scroll.
   *
   * @param {MouseEvent} event
   */
  clear(event) {
    const input = this.inputTarget
    if (!event || event.detail === 0) input.focus()
    else requestAnimationFrame(() => input.focus({ preventScroll: true }))
    this.#drop()
    this.#commit("")
  }

  /**
   * Focus inside a disabled box opens its tooltip, as focus on the box would.
   *
   * @param {FocusEvent} event
   */
  reveal(event) {
    if (event.target !== this.boxTarget) this.boxTarget.dispatchEvent(new FocusEvent("focus"))
  }

  /**
   * Focus that leaves a disabled box shuts its tooltip.
   *
   * @param {FocusEvent} event
   */
  conceal(event) {
    if (event.relatedTarget instanceof Node && this.boxTarget.contains(event.relatedTarget)) return

    this.boxTarget.dispatchEvent(new FocusEvent("blur"))
  }

  // --- the draft ---

  /**
   * Enter or blur: a refused draft stays and shows why; an accepted one is
   * committed, and blur writes it back in the field's form. Emptied text
   * clears the time.
   *
   * @param {"enter" | "blur"} trigger
   */
  #settle(trigger) {
    if (this.#pending === null || this.disabledValue) return

    const draft = this.#read(this.#pending)
    if (draft.rejection) {
      if (this.#committedBy !== "blur") this.#committedBy = trigger
      this.#render()
      return
    }
    if (trigger === "blur") this.#drop()
    const time = draft.time ?? ""
    if (time === this.#time) this.#render()
    else this.#commit(time)
  }

  /**
   * What the typed text names: the time, or why it is refused, and
   * whether every part of a time is there.
   *
   * @param {string} text
   * @returns {{ time: string | null, rejection: object | null, complete: boolean }}
   */
  #read(text) {
    if (!text.trim()) return { time: null, rejection: null, complete: false }

    const time = this.#parse(text)
    if (time === null) return { time: null, rejection: { kind: "unreadable", text }, complete: false }
    if (!this.#inRange(time)) {
      return { time: null, rejection: { kind: "outOfRange", text, value: time }, complete: this.#complete(text) }
    }
    return { time, rejection: null, complete: true }
  }

  /**
   * The refusal to show: one an Enter or blur revealed, or a complete one
   * under the complete behaviour, kept through edits that leave the draft
   * refused; none while disabled or loading.
   *
   * @returns {object | null}
   */
  #entryError() {
    const draft = this.#pending === null ? null : this.#read(this.#pending)
    if (!draft?.rejection) {
      this.#kept = null
      return null
    }
    const fresh = this.#committedBy !== null || (this.#revealsComplete() && draft.complete) ? draft.rejection : null
    if (fresh) this.#kept = fresh
    if (this.disabledValue || this.loadingValue) return null

    return fresh ?? this.#kept
  }

  /**
   * Whether a complete refused time shows as it is typed: the field's own
   * behaviour, else its form layout's default, else complete.
   *
   * @returns {boolean}
   */
  #revealsComplete() {
    const layout = this.element.closest("[data-default-entry-error-behavior]")
    const behavior = this.entryErrorBehaviorValue || layout?.getAttribute("data-default-entry-error-behavior") || "complete"
    return behavior === "complete"
  }

  /** Drops the draft and its kept refusal. */
  #drop() {
    this.#pending = null
    this.#committedBy = null
    this.#kept = null
  }

  /**
   * Commits a time ("" for none): the field, the hidden field and its
   * change event, then the component's change event.
   *
   * @param {string} time
   */
  #commit(time) {
    this.#time = time
    this.#render()
    if (this.hasValueTarget) this.valueTarget.dispatchEvent(new Event("change", { bubbles: true }))
    this.dispatch("change", { detail: { value: time || null } })
  }

  // --- the page ---

  /** Writes the state into the page, each attribute only when it changes. */
  #render() {
    const input = this.inputTarget
    const text = this.#pending ?? this.#format(this.#time)
    if (input.value !== text) input.value = text
    if (this.hasValueTarget && this.valueTarget.value !== this.#time) this.valueTarget.value = this.#time
    if (this.timeValue !== this.#time) this.timeValue = this.#time
    this.element.toggleAttribute("data-has-value", this.#time !== "")
    this.#reflectRefusal()
  }

  /**
   * The refusal's marks: the root's state, aria-invalid, the status shown
   * in place of the host's and named in aria-describedby, the alert as it
   * starts, and the entry-error event as it changes.
   */
  #reflectRefusal() {
    const input = this.inputTarget
    const error = this.#entryError()
    const host = this.#host()
    const own = error !== null && !host.wins
    this.#flag(this.element, "data-rejected", error !== null)
    this.#flag(this.element, "data-own-error", own)
    if (this.hasErrorTarget && this.errorTarget.hidden === own) this.errorTarget.hidden = !own
    this.#write(input, "aria-invalid", error !== null || host.invalid ? "true" : null)
    this.#write(input, "aria-describedby", this.#described(host, own).join(" ") || null)

    if (sameError(error, this.#shown)) return
    if (error && !this.#shown) this.#say(this.hasAlertTarget ? this.alertTarget : null, this.invalidTextValue)
    this.#shown = error
    this.dispatch("entry-error", { detail: { error } })
  }

  /**
   * The host's status: the field's values while its seam is live, else the
   * server's. invalid for an error, wins for an error with a message (it
   * shows in place of the refusal's own), box while its message shows.
   *
   * @returns {{ invalid: boolean, wins: boolean, box: boolean | null }}
   */
  #host() {
    const field = this.#field()
    if (!field) return { invalid: this.invalidValue, wins: this.callerMessageValue, box: null }

    const written = field.getAttribute(FIELD_STATUS) ?? ""
    const type = STATUSES.includes(written) ? written : ""
    const text = type ? (field.getAttribute(FIELD_MESSAGE) ?? "").trim() : ""
    return { invalid: type === "error", wins: type === "error" && text !== "", box: text !== "" }
  }

  /** The live field round the box, or the live field that composes it. */
  #field() {
    return this.liveValue ? this.element.closest(FIELD) : null
  }

  /**
   * The ids that describe the input: the server's (the composing field's,
   * for the box alone), with the host's message after the description
   * while it shows, or the refusal's own status in its place.
   *
   * @param {{ box: boolean | null }} host
   * @param {boolean} own
   * @returns {string[]}
   */
  #described(host, own) {
    const status = `${this.inputTarget.id}-status`
    let ids = this.describedByValue.split(/\s+/).filter(Boolean)
    if (!this.hasErrorTarget) return ids

    if (host.box !== null) {
      ids = ids.filter((id) => id !== status)
      const description = ids.indexOf(`${this.inputTarget.id}-desc`)
      if (host.box) ids.splice(description + 1, 0, status)
    }
    if (own) ids = [...ids.filter((id) => id !== status), this.errorTarget.id]
    return ids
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

  /**
   * Text for a live region: cleared at once and written a frame later, so
   * a repeat is heard again.
   *
   * @param {HTMLElement | null} region
   * @param {string} text
   */
  #say(region, text) {
    if (!region) return

    region.textContent = ""
    requestAnimationFrame(() => {
      region.textContent = text
    })
  }

  // --- times ---

  /**
   * An ISO time in the field's own form: HH:MM, or HH:MM:SS with seconds;
   * "" for none.
   *
   * @param {string} text
   * @returns {string}
   */
  #normalize(text) {
    const parts = partsOf(text)
    return parts ? this.#iso(...parts) : ""
  }

  #iso(hour, minute, second) {
    return this.secondsValue ? `${pad(hour)}:${pad(minute)}:${pad(second)}` : `${pad(hour)}:${pad(minute)}`
  }

  /**
   * The time as the field writes it: "2:30 PM" or "14:30".
   *
   * @param {string} time
   * @returns {string}
   */
  #format(time) {
    const parts = partsOf(time)
    if (!parts) return ""

    const [hour, minute, second] = parts
    const clock = `:${pad(minute)}${this.secondsValue ? `:${pad(second)}` : ""}`
    if (this.hourFormatValue === "h24") return `${pad(hour)}${clock}`

    return `${hour % 12 || 12}${clock} ${hour < 12 ? this.amValue : this.pmValue}`
  }

  #now() {
    const now = new Date()
    return this.#iso(now.getHours(), now.getMinutes(), now.getSeconds())
  }

  /**
   * A time moved by whole minutes, round midnight; a fractional step
   * leaves it as it is.
   *
   * @param {string} time
   * @param {number} minutes
   * @returns {string}
   */
  #adjust(time, minutes) {
    const parts = partsOf(time)
    if (!parts || !Number.isInteger(minutes)) return time

    const total = (((parts[0] * 60 + parts[1] + minutes) % DAY) + DAY) % DAY
    return this.#iso(Math.floor(total / 60), total % 60, parts[2])
  }

  #inRange(time) {
    if (this.minValue && partsOf(this.minValue) && secondsOf(time) < secondsOf(this.minValue)) return false
    if (this.maxValue && partsOf(this.maxValue) && secondsOf(time) > secondsOf(this.maxValue)) return false
    return true
  }

  /**
   * Typed text with its day-period word, in the field's words or English,
   * peeled off and written as a trailing am or pm.
   *
   * @param {string} input
   * @returns {string | null}
   */
  #readable(input) {
    if (!input) return null

    const fold = (text) => text.normalize("NFKC").replace(SPACES, " ").toLowerCase().trim()
    let text = fold(input)
    const periods = [ [ fold(this.amValue), false ], [ fold(this.pmValue), true ] ]
      .filter(([ word ]) => word && word !== "am" && word !== "pm")
      .sort((a, b) => b[0].length - a[0].length)
    for (const [ word, isPM ] of periods) {
      if (text.startsWith(word) && WORD_BOUNDARY.test(text.charAt(word.length))) {
        return `${text.slice(word.length).trim()} ${isPM ? "pm" : "am"}`
      }
      if (text.endsWith(word) && WORD_BOUNDARY.test(text.charAt(text.length - word.length - 1))) {
        return `${text.slice(0, -word.length).trim()} ${isPM ? "pm" : "am"}`
      }
    }
    return text
  }

  /**
   * The ISO time typed text names: "2:30 PM", "2:30pm", "14:30", "1430",
   * "143000", "2pm", "2 p.m."; null when none fits.
   *
   * @param {string} input
   * @returns {string | null}
   */
  #parse(input) {
    const text = this.#readable(input)
    if (!text) return null

    const isPM = /p\.?m?\.?\s*$/i.test(text)
    const isAM = /a\.?m?\.?\s*$/i.test(text)
    const meridiem = isPM || isAM
    const digits = text.replace(/\s*[ap]\.?m?\.?\s*$/i, "").trim()
    const to24 = (hour) => {
      if (!meridiem) return hour
      if (hour < 1 || hour > 12) return null
      if (isPM && hour !== 12) return hour + 12
      if (isAM && hour === 12) return 0
      return hour
    }
    const valid = (hour, minute, second) =>
      hour !== null && hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59 && second >= 0 && second <= 59

    if (/^\d{1,2}$/.test(digits)) {
      const hour = to24(Number(digits))
      return valid(hour, 0, 0) ? this.#iso(hour, 0, 0) : null
    }
    if (/^\d{4}$/.test(digits) || /^\d{6}$/.test(digits)) {
      const hour = to24(Number(digits.slice(0, 2)))
      const minute = Number(digits.slice(2, 4))
      const second = digits.length === 6 ? Number(digits.slice(4, 6)) : 0
      return valid(hour, minute, second) ? this.#iso(hour, minute, second) : null
    }
    const parts = digits.split(":")
    if (parts.length < 2 || parts.length > 3) return null

    const [hour, minute, second] = [ parseInt(parts[0], 10), parseInt(parts[1], 10), parts.length === 3 ? parseInt(parts[2], 10) : 0 ]
    if ([ hour, minute, second ].some(Number.isNaN)) return null

    const hour24 = to24(hour)
    return valid(hour24, minute, second) ? this.#iso(hour24, minute, second) : null
  }

  /**
   * Whether typed text holds every part of a time: the hour, both minute
   * digits, both second digits when the field shows seconds, and in a
   * 12-hour field a day period unless the hour reads as 0 or 13 to 23.
   *
   * @param {string} input
   * @returns {boolean}
   */
  #complete(input) {
    const text = this.#readable(input)
    if (text === null) return false

    const hasPeriod = DAY_PERIOD.test(text)
    const digits = text.replace(DAY_PERIOD, "").trim()
    const parts = CLOCK_PARTS.exec(digits) ?? COMPACT_PARTS.exec(digits)
    if (!parts || (this.secondsValue && parts[3] === undefined)) return false
    if (this.hourFormatValue === "h24" || hasPeriod) return true

    const hour = Number(parts[1])
    return hour === 0 || (hour >= 13 && hour <= 23)
  }
}
