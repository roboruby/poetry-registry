import { Controller } from "@hotwired/stimulus"

/**
 * Number roll: rolls a server-rendered number to its new value. The
 * server writes the finished number; when the value changes (a Turbo
 * morph, a stream, a host writing the value attribute, or a button's
 * --increment / --decrement command) this formats it with
 * Intl.NumberFormat, keeps every place that survives, rolls each digit by
 * its delta, and slides entering and leaving characters. The rolls
 * element is never morphed, so a morph cannot reset a roll midway.
 *
 * Adapted from assistant-ui's number-roll (MIT, Copyright (c) 2026 AgentbaseAI Inc.).
 */
const SLOT = "assistant-ui-number-roll"
const CELLS = Array.from({ length: 10 }, (_, i) => i)
const SUPPORT = "translateY(clamp(-1lh, calc((mod(7.5, 10) - 5) * 1lh), 1lh))"

let propertyRegistered = false

const supportsRoll = () =>
  typeof CSS !== "undefined" && typeof CSS.registerProperty === "function" && CSS.supports("transform", SUPPORT)

const registerRollProperty = () => {
  if (propertyRegistered) return
  propertyRegistered = true
  try {
    CSS.registerProperty({ name: "--aui-number-roll-pos", syntax: "<number>", inherits: true, initialValue: "0" })
  } catch {
    /* Already registered, by the item's @property rule or another copy. */
  }
}

const formatters = new Map()
const formatterFor = (locale, format) => {
  const key = `${locale}\u0000${JSON.stringify(format)}`
  if (!formatters.has(key)) formatters.set(key, new Intl.NumberFormat(locale || undefined, format))
  return formatters.get(key)
}

// Intl parts keyed as the server keys them: integer digits and groups right to left, the rest left to right.
const toParts = (value, formatter, prefix, suffix) => {
  const atoms = []
  if (prefix) atoms.push({ kind: "symbol", type: "prefix", value: prefix })
  for (const part of formatter.formatToParts(value)) {
    if (part.type === "integer" || part.type === "fraction") {
      for (const char of part.value) {
        const digit = char.charCodeAt(0) - 48
        if (digit >= 0 && digit <= 9) atoms.push({ kind: part.type, digit })
        else atoms.push({ kind: "symbol", type: part.type, value: char })
      }
    } else if (part.type === "group") {
      atoms.push({ kind: "group", value: part.value })
    } else {
      atoms.push({ kind: "symbol", type: part.type === "minusSign" || part.type === "plusSign" ? "sign" : part.type, value: part.value })
    }
  }
  if (suffix) atoms.push({ kind: "symbol", type: "suffix", value: suffix })

  const counts = new Map()
  const nextKey = (type) => {
    const count = counts.get(type) ?? 0
    counts.set(type, count + 1)
    return `${type}:${count}`
  }
  const parts = new Array(atoms.length)
  for (let i = atoms.length - 1; i >= 0; i--) {
    const atom = atoms[i]
    if (atom.kind === "integer") parts[i] = { type: "digit", key: nextKey("int"), digit: atom.digit }
    else if (atom.kind === "group") parts[i] = { type: "symbol", key: nextKey("group"), value: atom.value }
  }
  atoms.forEach((atom, i) => {
    if (atom.kind === "fraction") parts[i] = { type: "digit", key: nextKey("fraction"), digit: atom.digit }
    else if (atom.kind === "symbol") parts[i] = { type: "symbol", key: `${nextKey(atom.type)}:${atom.value}`, value: atom.value }
  })
  return parts
}

// Keeps every shown part whose key survives, in place; leaving parts stay, marked, until their timer.
const merge = (prev, next) => {
  const nextKeys = new Set(next.map((part) => part.key))
  const prevByKey = new Map(prev.map((part) => [part.key, part]))
  const out = []
  let i = 0
  const emitExited = (until) => {
    while (i < prev.length && prev[i].key !== until) {
      const old = prev[i++]
      if (!nextKeys.has(old.key)) out.push({ ...old, exiting: true })
    }
  }
  for (const part of next) {
    const old = prevByKey.get(part.key)
    if (old) {
      emitExited(part.key)
      i++
      out.push({ ...part, old })
    } else {
      out.push({ ...part, entered: true })
    }
  }
  emitExited(undefined)
  return out
}

const rollDelta = (from, to, dir) => {
  const up = (((to - from) % 10) + 10) % 10
  if (dir > 0) return up
  if (dir < 0) return up - 10
  return up > 5 ? up - 10 : up
}

const span = (slot, attrs = {}) => {
  const el = document.createElement("span")
  if (slot) el.dataset.slot = slot
  for (const [name, val] of Object.entries(attrs)) el.setAttribute(name, val)
  return el
}

export default class extends Controller {
  static targets = ["text", "plain", "rolls"]

  static values = {
    // The number shown.
    value: Number,
    // Intl.NumberFormat options.
    format: Object,
    // The Intl locale; the page's when blank.
    locale: String,
    // Text before and after the number.
    prefix: String,
    suffix: String,
    // Which way digits roll: auto, up or down.
    trend: { type: String, default: "auto" },
    // The roll's length in milliseconds.
    duration: { type: Number, default: 500 }
  }

  connect() {
    this.enhanced = supportsRoll()
    this.exitTimers = new Map()
    if (this.enhanced) registerRollProperty()
    this.shown = this.#readServerParts()
    this.shownValue = this.valueValue
    this.shownText = this.hasTextTarget ? this.textTarget.textContent : ""
    this.onBeforeMorph = (event) => { if (this.hasRollsTarget && event.target === this.rollsTarget) event.preventDefault() }
    this.onMorph = () => { if (!this.queued) { this.queued = true; queueMicrotask(() => { this.queued = false; this.#sync() }) } }
    this.element.addEventListener("turbo:before-morph-element", this.onBeforeMorph)
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    // A locale the server does not write (it writes English) is put right at once, without a roll.
    if (this.#format().formatted !== this.shownText) this.#sync({ animate: false })
    this.booted = true
  }

  disconnect() {
    this.element.removeEventListener("turbo:before-morph-element", this.onBeforeMorph)
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    for (const timer of this.exitTimers.values()) clearTimeout(timer)
    this.exitTimers.clear()
    this.booted = false
  }

  /**
   * A button's command (commandfor this element): --increment or --decrement by the button's value, 1 when blank.
   *
   * @param {CommandEvent} event
   * @returns {void}
   */
  command(event) {
    const step = Number(event.source?.value) || 1
    if (event.command === "--increment") this.setValue(this.valueValue + step)
    else if (event.command === "--decrement") this.setValue(this.valueValue - step)
  }

  /**
   * Rolls to a new number now.
   *
   * @param {number} value
   * @returns {void}
   */
  setValue(value) {
    this.valueValue = value
    this.#sync()
  }

  valueValueChanged() { if (this.booted) this.#sync() }
  formatValueChanged() { if (this.booted) this.#sync() }
  localeValueChanged() { if (this.booted) this.#sync() }
  prefixValueChanged() { if (this.booted) this.#sync() }
  suffixValueChanged() { if (this.booted) this.#sync() }

  durationValueChanged() {
    if (!this.booted) return
    this.element.style.setProperty("--aui-number-roll-duration", `${this.durationValue}ms`)
    for (const timer of this.exitTimers.values()) clearTimeout(timer)
    this.exitTimers.clear()
    this.#scheduleExits()
  }

  #format() {
    const formatter = formatterFor(this.localeValue, this.formatValue)
    const formatted = `${this.prefixValue}${formatter.format(this.valueValue)}${this.suffixValue}`
    return { formatter, formatted }
  }

  #sync({ animate = true } = {}) {
    const { formatter, formatted } = this.#format()
    if (formatted === this.shownText) return
    if (this.hasTextTarget) this.textTarget.textContent = formatted
    if (this.hasPlainTarget) this.plainTarget.textContent = formatted
    const dir = !animate ? 0 : this.trendValue === "up" ? 1 : this.trendValue === "down" ? -1 : Math.sign(this.valueValue - this.shownValue)
    this.shownText = formatted
    this.shownValue = this.valueValue
    if (!this.hasRollsTarget) return
    const next = toParts(this.valueValue, formatter, this.prefixValue, this.suffixValue)
    if (!animate || !this.enhanced) {
      for (const timer of this.exitTimers.values()) clearTimeout(timer)
      this.exitTimers.clear()
      this.shown = next.map((part) => ({ ...part, roll: part.digit, el: this.#build(part) }))
      this.rollsTarget.replaceChildren(...this.shown.map((part) => part.el))
      return
    }
    this.#render(merge(this.shown, next), dir)
  }

  #render(merged, dir) {
    const rolls = this.rollsTarget
    rolls.style.setProperty("--aui-number-roll-shift", dir === 0 ? "0%" : dir > 0 ? "35%" : "-35%")
    this.shown = merged.map((part) => {
      if (part.exiting) {
        part.el.dataset.exiting = ""
        return part
      }
      const old = part.old
      if (!old || old.type !== part.type) {
        old?.el.remove()
        const fresh = { ...part, roll: part.digit, el: this.#build(part) }
        fresh.el.dataset.entered = ""
        return fresh
      }
      const el = old.el
      delete el.dataset.entered
      delete el.dataset.exiting
      const kept = { type: part.type, key: part.key, digit: part.digit, value: part.value, roll: old.roll, el }
      if (part.type === "digit" && part.digit !== old.digit) {
        kept.roll = old.roll + rollDelta(old.digit, part.digit, dir)
        const digit = el.querySelector(`[data-slot="${SLOT}-digit"]`)
        digit.dataset.digit = part.digit
        digit.style.setProperty("--aui-number-roll-pos", kept.roll)
        digit.querySelector(`[data-slot="${SLOT}-sizer"]`).dataset.d = part.digit
      }
      return kept
    })
    // Kept parts never pass each other, so only new parts are inserted; moving a node would restart its roll.
    let cursor = rolls.firstChild
    for (const { el } of this.shown) {
      if (el === cursor) cursor = cursor.nextSibling
      else rolls.insertBefore(el, cursor)
    }
    this.#scheduleExits()
  }

  // Each leaving part has its own timer, so a new batch never extends one already leaving.
  #scheduleExits() {
    const exiting = new Set(this.shown.filter((part) => part.exiting).map((part) => part.key))
    for (const [key, timer] of this.exitTimers) {
      if (!exiting.has(key)) {
        clearTimeout(timer)
        this.exitTimers.delete(key)
      }
    }
    for (const key of exiting) {
      if (this.exitTimers.has(key)) continue
      this.exitTimers.set(key, setTimeout(() => {
        this.exitTimers.delete(key)
        this.shown = this.shown.filter((part) => {
          if (!(part.exiting && part.key === key)) return true
          part.el.remove()
          return false
        })
      }, this.durationValue))
    }
  }

  // The parts the server rendered, read back from its markup.
  #readServerParts() {
    if (!this.hasRollsTarget) return []
    return Array.from(this.rollsTarget.children).map((el) => {
      const digit = el.querySelector(`[data-slot="${SLOT}-digit"]`)
      const key = el.dataset.key
      if (digit) return { type: "digit", key, digit: Number(digit.dataset.digit), roll: Number(digit.dataset.digit), el }
      return { type: "symbol", key, value: el.textContent, el }
    })
  }

  // The same markup the server writes for one part.
  #build(part) {
    const root = span(`${SLOT}-part`, { "data-key": part.key })
    const clip = span(`${SLOT}-clip`)
    if (part.type === "digit") {
      const digit = span(`${SLOT}-digit`, { "data-digit": part.digit, style: `--aui-number-roll-pos: ${part.digit}` })
      digit.append(span(`${SLOT}-sizer`, { "data-d": part.digit }),
        ...CELLS.map((cell) => span(`${SLOT}-cell`, { "data-d": cell, style: `--aui-number-roll-cell: ${cell}` })))
      clip.append(digit)
    } else {
      const symbol = span(`${SLOT}-symbol`)
      symbol.textContent = part.value
      clip.append(symbol)
    }
    root.append(clip)
    return root
  }
}
