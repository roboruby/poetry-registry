// Keeps a timer's words moving from the browser's clock. One timeout is set
// to the next moment the text can change (every second, or every minute
// from an hour on in the elapsed format) and is cleared when the element
// leaves the page or its start changes. The text and its datetime are
// written only when they differ. A timer with no start counts from the
// moment it was created. Unit names and digits come from Intl in the page's
// language, "en" when it has none.
//
// Adapted from Astryx's Timer (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/Timer/Timer.tsx
// and utils/timeFormat.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const SECOND = 1000
const MINUTE = 60 * SECOND
const HOUR_SECONDS = 3600
const MAX_TIMEOUT = 2147483647

export default class extends Controller {
  static values = {
    start: String,
    format: { type: String, default: "elapsed" }
  }

  #timer = null
  #mounted = Date.now()
  #connected = false
  #previousText = null
  #previousDateTime = null
  #formats = new Map()
  #list = null

  /** Writes the words for now and starts waiting for the next change. */
  connect() {
    this.#connected = true
    this.#run()
  }

  /** Stops the clock. */
  disconnect() {
    this.#connected = false
    window.clearTimeout(this.#timer)
    this.#timer = null
  }

  startValueChanged() {
    if (this.#connected) this.#run()
  }

  formatValueChanged() {
    if (this.#connected) this.#run()
  }

  // --- the clock ---

  #run() {
    window.clearTimeout(this.#timer)
    const parsed = this.startValue === "" ? NaN : Number(this.startValue)
    this.#start = Number.isFinite(parsed) ? parsed : this.#mounted
    this.#previousText = null
    this.#previousDateTime = null
    this.#tick()
  }

  #start = 0

  #tick() {
    const now = Date.now()
    const elapsed = Math.max(0, now - this.#start)
    const { text, dateTime } = this.#presentation(elapsed)

    if (text !== this.#previousText) {
      this.element.textContent = text
      this.#previousText = text
    }
    if (dateTime !== this.#previousDateTime) {
      this.element.setAttribute("datetime", dateTime)
      this.#previousDateTime = dateTime
    }
    this.#timer = window.setTimeout(() => this.#tick(), this.#untilNextChange(now, elapsed))
  }

  #untilNextChange(now, elapsed) {
    if (now < this.#start) return Math.min(this.#start - now + SECOND, MAX_TIMEOUT)

    const precision = this.formatValue === "elapsed" && elapsed >= HOUR_SECONDS * SECOND ? MINUTE : SECOND
    return precision - (elapsed % precision)
  }

  // --- the words ---

  #presentation(elapsed) {
    const seconds = Math.floor(elapsed / SECOND)

    if (this.formatValue === "clock") {
      const hours = Math.floor(seconds / HOUR_SECONDS)
      const minutes = Math.floor((seconds % HOUR_SECONDS) / 60)
      const rest = seconds % 60
      const text = hours > 0 ? `${hours}:${pad(minutes)}:${pad(rest)}` : `${minutes}:${pad(rest)}`
      return { text, dateTime: `PT${seconds}S` }
    }

    if (seconds < 60) return { text: this.#duration([["second", seconds]]), dateTime: `PT${seconds}S` }

    const totalMinutes = Math.floor(seconds / 60)
    if (totalMinutes < 60) {
      return { text: this.#duration([["minute", totalMinutes], ["second", seconds % 60]]), dateTime: `PT${seconds}S` }
    }
    return {
      text: this.#duration([["hour", Math.floor(totalMinutes / 60)], ["minute", totalMinutes % 60]]),
      dateTime: `PT${totalMinutes * 60}S`
    }
  }

  // Parts, largest unit first, each after the first with two digits, joined
  // as the language writes a list of units.
  #duration(parts) {
    const locale = this.#locale()
    this.#list ??= new Intl.ListFormat(locale, { type: "unit", style: "narrow" })
    return this.#list.format(parts.map(([unit, value], index) => this.#unit(locale, unit, index > 0).format(value)))
  }

  #unit(locale, unit, padded) {
    const key = `${unit}|${padded}`
    let format = this.#formats.get(key)
    if (!format) {
      format = new Intl.NumberFormat(locale, {
        style: "unit",
        unit,
        unitDisplay: "narrow",
        minimumIntegerDigits: padded ? 2 : 1,
        useGrouping: false
      })
      this.#formats.set(key, format)
    }
    return format
  }

  #locale() {
    const lang = document.documentElement.lang || "en"
    try {
      return Intl.getCanonicalLocales(lang)[0]
    } catch {
      return "en"
    }
  }
}

function pad(value) {
  return String(value).padStart(2, "0")
}
