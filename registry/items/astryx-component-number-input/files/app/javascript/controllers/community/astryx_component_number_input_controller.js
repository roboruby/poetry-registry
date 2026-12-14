// Number input: a number typed as text. The server renders the field with
// its number at rest and the number in a hidden field; this controller
// keeps what the original's NumberInput keeps:
//
// - the draft: what is typed stays as typed until Enter or blur commits
//   it (the hidden field, its change event, and
//   community--astryx-component-number-input:change with { value }). A
//   number outside min and max commits at the bound; blur, or a clamp,
//   writes the committed number back into the field;
// - the refusal: text that reads as no number, a fraction in an
//   integer-only field, or any number while min is above max stays as
//   typed and is refused at Enter or blur. It sets data-rejected and
//   aria-invalid, shows Invalid number as the field's status in place of
//   the host's (an error message the host set stays), announces it, and
//   dispatches community--astryx-component-number-input:entry-error with
//   { error }. An edit that makes the text valid or empty ends it at once;
// - stepping: ArrowUp and ArrowDown, the wheel over the focused input and
//   the stepper buttons move along the step's grid from min and stop at
//   the bounds; a held stepper repeats into the field, faster as it goes,
//   and commits once when it is let go;
// - the number in words at rest (valueFormat, its number written with
//   fractionDigits digits after the point when that is set) and the plain
//   number while focused, the clear button, and a disabled field's
//   tooltip, which opens only while the field is disabled.
//
// The bounds and disabled are read from the root as they are written: a
// host's script that writes the min, max or disabled value gets what the
// server renders for them. The input's aria-valuemin and aria-valuemax and
// the steppers at the bounds follow min and max, as the clamp and the
// refusal at the next commit do. Disabled sets the root's data-disabled
// (the dimmed box and the hidden clear button), the field label's
// data-disabled, the input's aria-disabled and readonly, the steppers'
// aria-disabled, and disables the hidden field so it posts nothing; it
// drops a draft and a held stepper, as the original's field does when it
// turns disabled. The disabled message's tooltip and description follow it.
//
// With the field's status seam (live: the field round the box has
// live_status:), the host's status is the field's status and message
// values, read as they are written. The field stamps the host's message
// box, glyph and edge; this controller keeps the input's aria-invalid and
// aria-describedby for the host's status and the refusal together, as the
// original's entry-error report decides between them: the refusal's own
// status takes the place of a warning, a success or an error with no
// message, a host's error with a message wins over it, and when either
// ends the other shows.
//
// A host sets the number by writing the number value
// (data-community--astryx-component-number-input-number-value="12", or ""
// to empty it): the draft is dropped and nothing is dispatched. After a
// morph the server's number wins only when the server changed it.
//
// Adapted from Astryx's NumberInput (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/NumberInput/NumberInput.tsx, numberParser.ts and
// numberInputCommit.ts, with utils/unicodeDigits.ts, at v0.7.22. The
// original's onChange is the change event, its onEntryErrorChange the
// entry-error event.
import { Controller } from "@hotwired/stimulus"

// A held stepper: the first repeat after 500ms, then each interval 0.9 of
// the one before, from 250ms down to 50ms.
const HOLD = { delay: 500, first: 250, acceleration: 0.9, least: 50 }
const DECIMAL_DIGIT = /\p{Nd}/u
const INVISIBLE = /[​-‍‎‏؜⁦-⁩﻿]/g
const CURRENCY = /\p{Sc}/u
const MINUS_SIGNS = "−‒–-"
// Every character a locale writes between digits.
const SEPARATORS = ",.' ’٫٬"
const NUMBER_BODY = new RegExp(`^[0-9${SEPARATORS}]+$`)
const MACHINE_NUMBER = /^(?:\d+\.?\d*|\.\d+)$/
const symbolsByLocale = new Map()
const FIELD = '[data-controller~="community--astryx-component-field"]'
const FIELD_STATUS = "data-community--astryx-component-field-status-value"
const FIELD_MESSAGE = "data-community--astryx-component-field-message-value"
const STATUSES = [ "error", "warning", "success" ]
const LABEL = '[data-slot="field-label"]'
const TOOLTIP = "poetry--core--tooltip"
const TOOLTIP_WRAPPER = '[data-slot="tooltip"]'

/**
 * The value of any Unicode decimal digit: each script lays its ten digits
 * out in a row, so the walk back to the script's zero gives it.
 *
 * @param {string} char
 * @returns {number | null}
 */
function digitValue(char) {
  const point = char.codePointAt(0)
  for (let zero = point; point - zero < 10; zero--) {
    if (!DECIMAL_DIGIT.test(String.fromCodePoint(zero - 1))) return point - zero
  }
  return null
}

/**
 * Text with every decimal digit written as its ASCII digit, or null.
 *
 * @param {string} text
 * @returns {string | null}
 */
function toAsciiDigits(text) {
  let out = ""
  for (const char of text) {
    if (!DECIMAL_DIGIT.test(char)) {
      out += char
      continue
    }
    const value = digitValue(char)
    if (value === null) return null
    out += String(value)
  }
  return out
}

/**
 * The locale's grouping and decimal separators and its group sizes.
 *
 * @param {string} locale
 * @returns {{ group: string, decimal: string, primary: number, secondary: number }}
 */
function symbolsFor(locale) {
  const key = locale || ""
  if (symbolsByLocale.has(key)) return symbolsByLocale.get(key)

  let format
  try {
    format = new Intl.NumberFormat(locale || undefined)
  } catch {
    format = new Intl.NumberFormat("en")
  }
  const parts = format.formatToParts(12345.6)
  const sizes = format.formatToParts(11111111111).filter((part) => part.type === "integer").map((part) => part.value.length)
  const grouped = sizes.length > 1
  const symbols = {
    group: (parts.find((part) => part.type === "group")?.value ?? ",").normalize("NFKC"),
    decimal: parts.find((part) => part.type === "decimal")?.value ?? ".",
    primary: grouped ? sizes[sizes.length - 1] : 3,
    secondary: grouped ? sizes[sizes.length - 2] : 3
  }
  symbolsByLocale.set(key, symbols)
  return symbols
}

/**
 * Digits and separators as a plain machine number under one reading, or
 * null when they are not well formed under it.
 */
function readUnder(core, group, decimal, primary, secondary, minGroups) {
  let whole = core
  let fraction = null
  if (decimal !== "" && core.includes(decimal)) {
    const at = core.indexOf(decimal)
    if (core.includes(decimal, at + decimal.length)) return null

    whole = core.slice(0, at)
    fraction = core.slice(at + decimal.length)
    if (!/^\d*$/.test(fraction)) return null
  }
  let digits
  if (group !== "" && whole.includes(group)) {
    const chunks = whole.split(group)
    if (chunks.length - 1 < minGroups || !chunks.every((chunk) => /^\d+$/.test(chunk))) return null
    if (chunks[chunks.length - 1].length !== primary || chunks[0].length > secondary) return null
    for (let index = 1; index < chunks.length - 1; index++) {
      if (chunks[index].length !== secondary) return null
    }
    digits = chunks.join("")
  } else {
    if (!/^\d*$/.test(whole)) return null
    digits = whole
  }
  if (digits === "" && (fraction === null || fraction === "")) return null
  return fraction === null ? digits : `${digits}.${fraction}`
}

/**
 * The plain number digits and separators name: the locale's reading, then
 * the machine form, then a separator repeated in groups of three.
 */
function toPlainNumber(core, locale) {
  if (!NUMBER_BODY.test(core)) return null

  const { group, decimal, primary, secondary } = symbolsFor(locale)
  const inLocale = readUnder(core, group, decimal, primary, secondary, 1)
  if (inLocale !== null) return inLocale
  if (MACHINE_NUMBER.test(core)) return core

  const separators = [ ...new Set(core.replace(/\d/g, "")) ]
  if (separators.length === 0 || separators.length > 2) return null
  for (const candidate of separators) {
    const occurrences = core.split(candidate).length - 1
    const minGroups = /^[\s'’]$/.test(candidate) ? 1 : 2
    if (occurrences < minGroups) continue

    const other = separators.find((separator) => separator !== candidate) ?? ""
    if (other !== "" && core.split(other).length - 1 !== 1) continue

    const read = readUnder(core, candidate, other, 3, 3, minGroups)
    if (read !== null) return read
  }
  return null
}

function stripCurrency(text) {
  let out = text.trim()
  if (CURRENCY.test(out.charAt(0))) out = out.slice(1).trim()
  if (CURRENCY.test(out.charAt(out.length - 1))) out = out.slice(0, -1).trim()
  return out
}

/**
 * The number text names as a person in the locale writes one: grouped,
 * signed (either end, or an accounting bracket), with a currency symbol or
 * an exponent; null rather than a guess.
 *
 * @param {string} text
 * @param {string} locale
 * @returns {number | null}
 */
function parseLocaleNumber(text, locale) {
  const normalized = toAsciiDigits(text.normalize("NFKC").replace(INVISIBLE, ""))
  if (normalized === null) return null

  let rest = normalized.trim()
  let sign = 1
  const accounting = /^\((.*)\)$/s.exec(rest)
  if (accounting) {
    sign = -1
    rest = accounting[1].trim()
  }
  rest = stripCurrency(rest)
  let signed = false
  const leading = new RegExp(`^([+${MINUS_SIGNS}])\\s*`).exec(rest)
  const trailing = leading ? null : new RegExp(`\\s*([+${MINUS_SIGNS}])$`).exec(rest)
  const written = leading ?? trailing
  if (written) {
    signed = true
    sign = written[1] === "+" ? sign : -sign
    rest = leading ? rest.slice(written[0].length) : rest.slice(0, rest.length - written[0].length)
  }
  if (accounting && signed) return null

  rest = stripCurrency(rest)
  let exponent = 0
  const power = /\s*[eE]\s*([+-]?\d+)$/.exec(rest)
  if (power) {
    exponent = Number(power[1])
    rest = rest.slice(0, rest.length - power[0].length)
  }
  const core = rest.trim()
  if (core === "") return null

  const plain = toPlainNumber(core, locale)
  if (plain === null) return null

  const magnitude = Number(plain)
  if (!Number.isFinite(magnitude)) return null

  const scaled = exponent === 0 ? magnitude : Number((magnitude * 10 ** exponent).toPrecision(15))
  if (!Number.isFinite(scaled)) return null

  const result = sign * scaled
  return Object.is(result, -0) ? 0 : result
}

/**
 * The decimal places a number is written with.
 *
 * @param {number} value
 * @returns {number}
 */
function decimals(value) {
  const [ coefficient, exponent ] = String(value).toLowerCase().split("e")
  const fraction = coefficient.split(".")[1]?.length ?? 0
  return Math.max(0, fraction - (exponent === undefined ? 0 : Number(exponent)))
}

function sameError(a, b) {
  if (a === b) return true
  if (!a || !b) return false
  return a.kind === b.kind && a.text === b.text && a.value === b.value
}

export default class extends Controller {
  static targets = [ "box", "input", "value", "clear", "increment", "decrement", "error", "alert" ]
  static values = {
    number: String,
    min: Number,
    max: Number,
    step: { type: Number, default: 1 },
    integerOnly: Boolean,
    valueFormat: String,
    fractionDigits: Number,
    clearable: Boolean,
    wheel: Boolean,
    disabled: Boolean,
    readonly: Boolean,
    invalid: Boolean,
    callerMessage: Boolean,
    describedBy: String,
    locale: String,
    invalidText: { type: String, default: "Invalid number" },
    live: Boolean
  }
  static events = [ "change", "entry-error" ]

  #value = null
  #server = null
  #pending = null
  #shown = null
  #reported = null
  #focused = false
  #held = null
  #hold = null
  #afterHold = false
  #cancelledPointer = null
  #onWheel = null
  #booted = false
  #watch = null

  /** Reads the server's number and listens to the wheel. */
  connect() {
    this.#value = this.#numberOf(this.numberValue)
    this.#server = this.#value
    this.#focused = document.activeElement === this.inputTarget
    if (this.wheelValue) {
      this.#onWheel = (event) => this.#wheel(event)
      this.inputTarget.addEventListener("wheel", this.#onWheel, { passive: false })
    }
    const field = this.#field()
    if (field) {
      this.#watch = new MutationObserver(() => this.#reflectRefusal())
      this.#watch.observe(field, { attributes: true, attributeFilter: [ FIELD_STATUS, FIELD_MESSAGE ] })
    }
    this.#booted = true
    this.#render()
  }

  disconnect() {
    this.#booted = false
    this.#watch?.disconnect()
    this.#watch = null
    if (this.#onWheel) this.inputTarget.removeEventListener("wheel", this.#onWheel)
    this.#onWheel = null
    this.#cancelHold()
  }

  /** A number written from outside replaces the number and drops the draft. */
  numberValueChanged(value) {
    if (!this.#booted) return

    const number = this.#numberOf(value)
    if (number === this.#value) return

    this.#value = number
    this.#endDraft()
    this.#render()
  }

  /** A least number written from outside: the input and the steppers follow. */
  minValueChanged() {
    if (this.#booted) this.#render()
  }

  /** A greatest number written from outside: the input and the steppers follow. */
  maxValueChanged() {
    if (this.#booted) this.#render()
  }

  /**
   * Disabled written from outside: the field takes the server's disabled
   * markup, or gives it up. Turning disabled drops a draft and a held
   * stepper; turning enabled shuts the disabled message's tooltip.
   *
   * @param {boolean} disabled
   */
  disabledValueChanged(disabled) {
    if (!this.#booted) return

    if (disabled) {
      this.#cancelHold()
      this.#endDraft()
    } else {
      this.#tooltip()?.blurClose()
    }
    this.#render()
  }

  /**
   * A morph put the server's attributes back: the server's number wins
   * when the server changed it, and the rest is written again from this
   * state.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target !== this.element) return

    const server = this.#numberOf(this.numberValue)
    if (server !== this.#server) {
      this.#server = server
      this.#value = server
      this.#endDraft()
    }
    this.#render()
  }

  // --- the input ---

  /** A keystroke: the text is the draft; one that reads clears a shown refusal. */
  typed() {
    if (this.#locked()) return

    this.#pending = this.inputTarget.value
    if (this.#shown && this.#rejection(this.#pending) === null) this.#shown = null
    this.#render()
  }

  /**
   * Enter commits the draft (and lets a form submit); ArrowUp and
   * ArrowDown with no modifier step. A disabled field takes no key and
   * submits nothing on Enter.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (this.disabledValue) {
      if (event.key === "Enter") event.preventDefault()
      return
    }
    if (event.isComposing || event.keyCode === 229) return

    const modified = event.altKey || event.ctrlKey || event.metaKey || event.shiftKey
    if (!modified && (event.key === "ArrowUp" || event.key === "ArrowDown")) {
      event.preventDefault()
      this.#step(event.key === "ArrowUp" ? 1 : -1)
      return
    }
    if (event.key === "Enter") this.#commit("enter")
  }

  /**
   * Focus shows the plain number; text that focus arrived with all
   * selected is selected again after the swap, so typing replaces it.
   */
  focused() {
    const input = this.inputTarget
    const selected = input.value.length > 0 && input.selectionStart === 0 && input.selectionEnd === input.value.length
    this.#focused = true
    const before = input.value
    this.#render()
    if (selected && input.value !== before) input.setSelectionRange(0, input.value.length)
  }

  /** Blur commits the draft and shows the number at rest. */
  left() {
    this.#commit("blur")
    this.#focused = false
    this.#render()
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
   * Empties the number and the draft and focuses the input: at once from
   * the keyboard, inside the press from a pointer, without scrolling.
   *
   * @param {MouseEvent} event
   */
  clear(event) {
    if (this.#locked()) return

    this.#endDraft()
    this.#set(null)
    if (!event || event.detail === 0) this.inputTarget.focus()
    else this.inputTarget.focus({ preventScroll: true })
    this.#render()
  }

  /**
   * A pointer moving over a disabled box opens its tooltip; over an
   * enabled one it opens nothing.
   *
   * @param {PointerEvent} event
   */
  hover(event) {
    if (this.disabledValue) this.#tooltip()?.pointerMove(event)
  }

  /**
   * Focus inside a disabled box opens its tooltip, as focus on the box would.
   *
   * @param {FocusEvent} event
   */
  reveal(event) {
    if (!this.disabledValue) return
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

  // --- the steppers ---

  /**
   * A stepper's pointerdown keeps focus where it is and starts a hold: a
   * mouse or a pen held past the delay repeats the step into the field.
   *
   * @param {PointerEvent} event
   */
  grip(event) {
    event.preventDefault()
    this.#afterHold = false
    if (this.#cancelledPointer === event.pointerId) this.#cancelledPointer = null
    this.#cancelHold()
    const direction = this.#directionOf(event.currentTarget)
    if (event.button !== 0 || event.pointerType === "touch" || this.#locked() || !this.#canStep(direction)) return

    const first = this.#next(this.#steppingBase(), direction)
    if (first === null) return

    try {
      event.currentTarget.setPointerCapture?.(event.pointerId)
    } catch {
      // A pointer the browser no longer tracks cannot be captured; the hold still ends on its release.
    }
    const hold = { pointerId: event.pointerId, timer: null, held: null, interval: HOLD.first }
    const repeat = () => {
      const next = hold.held === null ? first : this.#next(hold.held, direction)
      if (next === null || next === hold.held) {
        hold.timer = null
        return
      }
      hold.held = next
      this.#held = next
      this.#render()
      hold.timer = setTimeout(repeat, hold.interval)
      hold.interval = Math.max(HOLD.least, hold.interval * HOLD.acceleration)
    }
    hold.timer = setTimeout(repeat, HOLD.delay)
    this.#hold = hold
  }

  /**
   * A stepper's pointerup ends a hold and commits what it reached.
   *
   * @param {PointerEvent} event
   */
  release(event) {
    this.#endHold("release", event.pointerId)
  }

  /**
   * A cancelled pointer or a lost capture ends a hold as a release would,
   * and arms nothing for the click.
   *
   * @param {PointerEvent} event
   */
  lose(event) {
    this.#endHold("cancel", event.pointerId)
  }

  /**
   * A context menu during a hold ends it with no commit.
   *
   * @param {MouseEvent} event
   */
  menu(event) {
    const hold = this.#hold
    if (!hold) return

    if (event.pointerType === "pen") {
      event.preventDefault()
      return
    }
    this.#cancelHold()
    this.#cancelledPointer = hold.pointerId
    this.#afterHold = true
  }

  /**
   * A stepper's click steps once and focuses the input; the click after a
   * held press steps nothing.
   *
   * @param {MouseEvent} event
   */
  tap(event) {
    const afterHold = this.#afterHold
    this.#afterHold = false
    if (afterHold && event.detail > 0) {
      this.inputTarget.focus()
      return
    }
    const direction = this.#directionOf(event.currentTarget)
    if (this.#locked() || !this.#canStep(direction)) return

    this.inputTarget.focus()
    this.#step(direction)
  }

  #endHold(end, pointerId) {
    const hold = this.#hold
    if (!hold || hold.pointerId !== pointerId) {
      if (this.#cancelledPointer === pointerId) {
        this.#cancelledPointer = null
        if (end === "release") this.#afterHold = true
      }
      return
    }
    this.#hold = null
    clearTimeout(hold.timer)
    if (hold.held === null) return

    this.#afterHold = end === "release"
    this.#held = null
    if (!this.#locked()) {
      this.#endDraft()
      if (hold.held !== this.#value) this.#set(hold.held)
    }
    this.#render()
  }

  #cancelHold() {
    const hold = this.#hold
    if (!hold) return

    this.#hold = null
    this.#cancelledPointer = hold.held !== null ? hold.pointerId : null
    clearTimeout(hold.timer)
    if (this.#held !== null) {
      this.#held = null
      if (this.#booted) this.#render()
    }
  }

  #directionOf(button) {
    return this.hasIncrementTarget && button === this.incrementTarget ? 1 : -1
  }

  // --- stepping ---

  #wheel(event) {
    if (document.activeElement !== this.inputTarget || this.#locked() || event.deltaY === 0) return
    if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return

    event.preventDefault()
    event.stopPropagation()
    this.#step(event.deltaY < 0 ? 1 : -1)
  }

  /**
   * One step from the draft (when it reads in range) or the committed
   * number: the draft ends and the stepped number commits.
   *
   * @param {1 | -1} direction
   */
  #step(direction) {
    if (this.#locked()) return

    const next = this.#next(this.#steppingBase(), direction)
    if (next === null) return

    this.#endDraft()
    if (next !== this.#value) this.#set(next)
    this.#render()
  }

  /** What a step starts from: the draft when it reads in range, else the number. */
  #steppingBase() {
    if (this.#pending === null) return this.#value
    if (this.#pending.trim() === "") return null

    return this.#inRange(this.#pending) ?? this.#value
  }

  #canStep(direction) {
    const base = this.#held ?? this.#steppingBase()
    return this.#next(base, direction) !== base
  }

  #effectiveStep() {
    const step = this.stepValue
    if (!Number.isFinite(step) || step <= 0 || (this.integerOnlyValue && !Number.isInteger(step))) return 1
    return step
  }

  /**
   * The next number on the step's grid from min (or 0), clamped to the
   * bounds; from no number, min (or 0) going up and max (or 0) going down.
   *
   * @param {number | null} current
   * @param {1 | -1} direction
   * @returns {number | null}
   */
  #next(current, direction) {
    const min = this.#bound("min")
    const max = this.#bound("max")
    const integer = this.integerOnlyValue
    const step = this.#effectiveStep()
    const base = min !== null && (!integer || Number.isInteger(min)) ? min : 0
    let next
    if (current === null) {
      next = direction === 1 ? (min ?? 0) : (max ?? 0)
      if (integer) next = direction === 1 ? Math.ceil(next) : Math.floor(next)
    } else {
      const position = (current - base) / step
      const tolerance = Number.EPSILON * Math.max(1, Math.abs(position)) * 4
      const steps = direction === 1 ? Math.floor(position + tolerance) + 1 : Math.ceil(position - tolerance) - 1
      next = base + steps * step
    }
    next = Number(next.toFixed(Math.min(12, Math.max(decimals(step), decimals(base)))))
    if (min !== null) next = Math.max(min, next)
    if (max !== null) next = Math.min(max, next)
    if (!Number.isFinite(next) || (integer && !Number.isInteger(next))) return current
    return Object.is(next, -0) ? 0 : next
  }

  // --- the draft ---

  /**
   * Enter or blur: a refused draft stays and shows why; an accepted one
   * commits, clamped to the bounds, and blur (or a clamp) writes the
   * committed number back. Emptied text clears a clearable field and
   * otherwise brings the number back on blur.
   *
   * @param {"enter" | "blur"} trigger
   */
  #commit(trigger) {
    if (this.#pending === null) return
    if (this.disabledValue) {
      this.#endDraft()
      this.#render()
      return
    }
    const rejection = this.#rejection(this.#pending)
    if (rejection) {
      this.#shown = rejection
      this.#render()
      return
    }
    this.#shown = null
    const text = this.#pending
    if (text.trim() === "") {
      if (trigger === "blur") this.#pending = null
      if (this.clearableValue && this.#value !== null) this.#set(null)
      this.#render()
      return
    }
    const value = this.#parse(text)
    const [ min, max ] = this.#range()
    const committed = min !== null && value < min ? min : (max !== null && value > max ? max : value)
    if (trigger === "blur" || committed !== value) this.#pending = null
    if (committed !== this.#value) this.#set(committed)
    this.#render()
  }

  /** Drops the draft and its refusal. */
  #endDraft() {
    this.#pending = null
    this.#shown = null
  }

  /**
   * The refusal of typed text, or null for text that can commit, empty
   * text included: no number, a fraction in an integer-only field, or any
   * number while min is above max.
   *
   * @param {string} text
   * @returns {{ kind: string, text: string, value?: number } | null}
   */
  #rejection(text) {
    if (text.trim() === "") return null

    const value = parseLocaleNumber(text.trim(), this.localeValue)
    if (value === null) return { kind: "unreadable", text }
    if (this.integerOnlyValue && !Number.isInteger(value)) return { kind: "fractional", text, value }

    const [ min, max ] = this.#range()
    if (min !== null && max !== null && min > max) return { kind: "outOfRange", text, value }
    return null
  }

  /** The bounds a commit clamps to, rounded inward for an integer-only field. */
  #range() {
    const integer = this.integerOnlyValue
    const min = this.#bound("min")
    const max = this.#bound("max")
    return [ min !== null && integer ? Math.ceil(min) : min, max !== null && integer ? Math.floor(max) : max ]
  }

  /**
   * A bound as the root holds it now, or null when it is absent, empty or
   * no number.
   *
   * @param {"min" | "max"} key
   * @returns {number | null}
   */
  #bound(key) {
    const written = this.element.getAttribute(`data-${this.identifier}-${key}-value`)
    if (written === null || written.trim() === "") return null

    const value = Number(written)
    return Number.isFinite(value) ? value : null
  }

  #parse(text) {
    const value = parseLocaleNumber(text.trim(), this.localeValue)
    if (value === null || (this.integerOnlyValue && !Number.isInteger(value))) return null
    return value
  }

  /** The number typed text names when it lies within the bounds, else null. */
  #inRange(text) {
    const value = this.#parse(text)
    const min = this.#bound("min")
    const max = this.#bound("max")
    if (value === null) return null
    if (min !== null && value < min) return null
    if (max !== null && value > max) return null
    return value
  }

  /**
   * Commits a number (null for none): the hidden field and its change
   * event, then the component's change event.
   *
   * @param {number | null} value
   */
  #set(value) {
    this.#value = value
    if (this.hasValueTarget) {
      this.valueTarget.value = value === null ? "" : String(value)
      this.valueTarget.dispatchEvent(new Event("change", { bubbles: true }))
    }
    this.dispatch("change", { detail: { value } })
  }

  #locked() {
    return this.disabledValue || this.readonlyValue
  }

  #numberOf(text) {
    if (text === null || text === undefined || String(text).trim() === "") return null

    const number = Number(text)
    return Number.isFinite(number) ? number : null
  }

  // --- the page ---

  /** The plain number with the locale's decimal separator. */
  #editable(value) {
    const { decimal } = symbolsFor(this.localeValue)
    const raw = String(value)
    return decimal === "." ? raw : raw.replace(".", decimal)
  }

  /**
   * The number at rest: the template filled, or the number alone, written
   * with fractionDigits digits after the point when that is set.
   *
   * @param {number} value
   * @returns {string}
   */
  #formatted(value) {
    const written = this.hasFractionDigitsValue ? value.toFixed(Math.min(20, Math.max(0, Math.trunc(this.fractionDigitsValue) || 0))) : String(value)
    return this.valueFormatValue ? this.valueFormatValue.replaceAll("%{value}", written) : written
  }

  /** Whether the number at rest is written other than plain, which aria-valuetext then says. */
  #formats() {
    return this.valueFormatValue !== "" || this.hasFractionDigitsValue
  }

  /** Writes the state into the page, each attribute only when it changes. */
  #render() {
    const input = this.inputTarget
    const value = this.#value
    let text
    if (this.#held !== null) text = this.#editable(this.#held)
    else if (this.#pending !== null) text = this.#pending
    else if (value === null) text = ""
    else text = this.#focused ? this.#editable(value) : this.#formatted(value)
    if (input.value !== text) input.value = text

    const raw = value === null ? "" : String(value)
    if (this.hasValueTarget && this.valueTarget.value !== raw) this.valueTarget.value = raw
    if (this.numberValue !== raw) this.numberValue = raw
    this.#write(input, "aria-valuenow", value === null ? null : raw)
    this.#write(input, "aria-valuetext", value !== null && this.#formats() ? this.#formatted(value) : null)
    for (const key of [ "min", "max" ]) {
      const bound = this.#bound(key)
      this.#write(input, `aria-value${key}`, bound === null ? null : String(bound))
    }
    this.#flag(this.element, "data-has-value", value !== null)
    this.#reflectDisabled()
    for (const direction of [ 1, -1 ]) {
      const button = direction === 1 ? (this.hasIncrementTarget && this.incrementTarget) : (this.hasDecrementTarget && this.decrementTarget)
      if (button) this.#write(button, "aria-disabled", this.#locked() || !this.#canStep(direction) ? "true" : null)
    }
    this.#reflectRefusal()
  }

  /**
   * Disabled as the server renders it: the root's and the label's marks
   * (the dimmed box and label, the hidden clear button), the input's
   * aria-disabled and readonly (a read-only field stays read only), and the
   * hidden field disabled so it posts nothing.
   */
  #reflectDisabled() {
    const disabled = this.disabledValue
    const input = this.inputTarget
    this.#flag(this.element, "data-disabled", disabled)
    this.#write(input, "aria-disabled", disabled ? "true" : null)
    this.#flag(input, "readonly", disabled || this.readonlyValue)
    if (this.hasValueTarget && this.valueTarget.disabled !== disabled) this.valueTarget.disabled = disabled
    for (const label of input.labels ?? []) {
      if (label.matches(LABEL)) this.#write(label, "data-disabled", disabled ? "true" : null)
    }
  }

  /**
   * The disabled message's tooltip controller, once it has connected; null
   * for a field with no message.
   *
   * @returns {Object | null}
   */
  #tooltip() {
    const wrapper = this.boxTarget.closest(TOOLTIP_WRAPPER)
    if (!wrapper || !this.element.contains(wrapper)) return null

    return this.application.getControllerForElementAndIdentifier(wrapper, TOOLTIP)
  }

  /**
   * The refusal's marks: the root's state, aria-invalid, the status shown
   * in place of the host's and named in aria-describedby, the alert as it
   * starts, and the entry-error event as it changes. A held stepper shows
   * a number on the grid, so it shows no refusal.
   */
  #reflectRefusal() {
    const input = this.inputTarget
    const error = this.disabledValue ? null : this.#shown
    const shown = this.#held === null ? error : null
    const host = this.#host()
    const own = shown !== null && !host.wins
    this.#flag(this.element, "data-rejected", shown !== null)
    this.#flag(this.element, "data-own-error", own)
    if (this.hasErrorTarget && this.errorTarget.hidden === own) this.errorTarget.hidden = !own
    this.#write(input, "aria-invalid", shown !== null || host.invalid ? "true" : null)
    this.#write(input, "aria-describedby", this.#described(host, own).join(" ") || null)

    if (sameError(error, this.#reported)) return
    if (error && !this.#reported) this.#say(this.invalidTextValue)
    this.#reported = error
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

  /** The field round the box, while its status seam is live. */
  #field() {
    return this.liveValue ? this.element.closest(FIELD) : null
  }

  /**
   * The ids that describe the input: the server's, with the host's message
   * after the description while it shows, or the refusal's own status in
   * its place, and the disabled message while the field is disabled.
   *
   * @param {{ box: boolean | null }} host
   * @param {boolean} own
   * @returns {string[]}
   */
  #described(host, own) {
    const status = `${this.inputTarget.id}-status`
    const reason = `${this.inputTarget.id}-disabled-reason`
    let ids = this.describedByValue.split(/\s+/).filter(Boolean)
    if (!this.disabledValue) ids = ids.filter((id) => id !== reason)
    else if (!ids.includes(reason) && this.element.contains(document.getElementById(reason))) ids.push(reason)
    if (host.box !== null) {
      ids = ids.filter((id) => id !== status)
      const description = ids.indexOf(`${this.inputTarget.id}-desc`)
      if (host.box) ids.splice(description + 1, 0, status)
    }
    if (own && this.hasErrorTarget) ids = [ ...ids.filter((id) => id !== status), this.errorTarget.id ]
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
   * The refusal for the alert region: cleared at once and written a frame
   * later, so a repeat is heard again.
   *
   * @param {string} text
   */
  #say(text) {
    if (!this.hasAlertTarget) return

    const region = this.alertTarget
    region.textContent = ""
    requestAnimationFrame(() => {
      region.textContent = text
    })
  }
}
