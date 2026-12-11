// The timestamp's work after load, in two places.
//
// On a live relative timestamp (the root, with an instant value) it
// rewrites the words and the time's name as the clock moves: every second
// under a minute, every 30 seconds under an hour, every minute under a day,
// every 5 minutes beyond. While the time, or a control the time names, has
// focus the words hold still, and they catch up when focus leaves. An auto
// timestamp that passes its threshold turns to its date and time and stops.
//
// On a card with copyable rows (its body, with copy targets) a copy button
// writes its row's value to the clipboard, turns to a check and "Copied"
// for 1.5 seconds (an x and the failure words when the write fails), and
// says so in the card's status line.
//
// Adapted from Astryx's Timestamp (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/Timestamp/
// Timestamp.tsx, formatRelativeTime.ts and TimestampHoverCard.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"

const MINUTE = 60
const HOUR = 3600
const DAY = 86400
const MONTH = 30 * DAY
const YEAR = 365 * DAY
// A future time this close is clock skew, and reads "now".
const SKEW = 30
const FEEDBACK = 1500
// Controls whose name comes from their content.
const NAMED_FROM_CONTENT =
  "button,summary,a[href],[role=button],[role=link],[role=tab],[role^=menuitem],[role=option],[role=radio],[role=checkbox],[role=switch],[role=treeitem]"

export default class extends Controller {
  static targets = ["time", "copy", "status"]
  static values = {
    instant: String,
    relative: { type: String, default: "long" },
    threshold: { type: Number, default: 0 },
    fallback: String,
    label: String,
    copied: { type: String, default: "Copied" },
    failed: { type: String, default: "Failed to copy value to clipboard." }
  }

  #timer = null
  #feedback = null
  #holds = false
  #copier = null
  #button = null

  /** Starts the live words, or readies the copy buttons. */
  connect() {
    if (this.instantValue && this.hasTimeTarget) this.#startLive()
    if (this.hasCopyTarget) {
      this.#copier = useClipboard(this, { resetAfter: FEEDBACK, onChange: (copied) => this.#show(this.#button, copied ? "true" : null) })
    }
  }

  /** Stops the clock and the feedback, and removes the listeners. */
  disconnect() {
    window.clearTimeout(this.#timer)
    window.clearTimeout(this.#feedback)
    this.#timer = null
    teardown(this)
  }

  /**
   * A copy button's click: writes its row's value to the clipboard.
   *
   * @param {Event} event
   */
  async copy(event) {
    const button = event.currentTarget
    window.clearTimeout(this.#feedback)
    if (this.#button && this.#button !== button) this.#show(this.#button, null)
    this.#button = button

    const copied = await this.#copier?.copy(event.params.text ?? "")
    if (copied) return

    this.#show(button, "false")
    this.#feedback = window.setTimeout(() => this.#show(button, null), FEEDBACK)
  }

  // --- copy feedback ---

  #show(button, state) {
    if (!button) return

    if (state === null) {
      if (button.hasAttribute("data-copied")) button.removeAttribute("data-copied")
      this.#name(button, this.#restingName(button))
      return
    }
    if (button.dataset.copied !== state) button.dataset.copied = state
    const words = state === "true" ? this.copiedValue : this.failedValue
    this.#name(button, words)
    if (this.hasStatusTarget) this.statusTarget.textContent = words
  }

  // The name it had before the copy: "Copy" and the value.
  #restingName(button) {
    return button.getAttribute("data-community--astryx-component-timestamp-label-param") ?? ""
  }

  #name(button, words) {
    if (words && button.getAttribute("aria-label") !== words) button.setAttribute("aria-label", words)
  }

  // --- live words ---

  #startLive() {
    const sync = () => {
      const holds = this.#isHeld()
      if (this.#holds && !holds) {
        this.#holds = holds
        this.#refresh()
        return
      }
      this.#holds = holds
    }
    useListen(this, document, "focusin", sync)
    useListen(this, document, "focusout", sync)
    this.#holds = this.#isHeld()
    this.#refresh()
  }

  // Writes the words for now and waits for the next change; while held, it
  // only waits.
  #refresh() {
    window.clearTimeout(this.#timer)
    const instant = Date.parse(this.instantValue)
    if (Number.isNaN(instant)) return

    const diff = Math.round((Date.now() - instant) / 1000)
    if (this.thresholdValue > 0 && Math.abs(diff) > this.thresholdValue) {
      this.#write(this.fallbackValue, null)
      return
    }
    const words = relativeWords(diff, this.relativeValue)
    this.#write(words, this.labelValue ? this.labelValue.replace("%{relative}", words) : null)
    this.#timer = window.setTimeout(() => this.#tick(), interval(diff))
  }

  #tick() {
    if (this.#holds) {
      const diff = Math.round((Date.now() - Date.parse(this.instantValue)) / 1000)
      this.#timer = window.setTimeout(() => this.#tick(), interval(diff))
      return
    }
    this.#refresh()
  }

  #write(words, label) {
    const time = this.timeTarget
    if (words && time.textContent !== words) time.textContent = words
    if (label === null) {
      if (time.hasAttribute("aria-label")) time.removeAttribute("aria-label")
    } else if (time.getAttribute("aria-label") !== label) {
      time.setAttribute("aria-label", label)
    }
  }

  // The time has focus, or a control whose name it helps form does.
  #isHeld() {
    const time = this.timeTarget
    const focused = document.activeElement
    if (!focused || focused === document.body) return false

    return (
      focused === time ||
      (focused.contains(time) && focused.matches(NAMED_FROM_CONTENT) && !focused.matches("[aria-label],[aria-labelledby]")) ||
      time.closest("label")?.control === focused
    )
  }
}

// How long until the words can change.
function interval(diff) {
  const size = Math.abs(diff)
  if (size < MINUTE) return 1000
  if (size < HOUR) return 30000
  if (size < DAY) return 60000
  return 300000
}

// The original's tiers in English, through the platform's relative-time
// wording: "now", then seconds, minutes, hours, days, 30-day months and
// 365-day years, rounded down; the long form says "yesterday".
function relativeWords(diff, style) {
  const size = Math.abs(diff)
  const format = (numeric) => new Intl.RelativeTimeFormat("en", { numeric, style })
  if (size < 10 || (diff < 0 && size <= SKEW)) return format("auto").format(0, "second")

  let count
  let unit
  if (size < MINUTE) [count, unit] = [size, "second"]
  else if (size < HOUR) [count, unit] = [Math.floor(size / MINUTE), "minute"]
  else if (size < DAY) [count, unit] = [Math.floor(size / HOUR), "hour"]
  else if (size < MONTH) [count, unit] = [Math.floor(size / DAY), "day"]
  else if (size < YEAR) [count, unit] = [Math.floor(size / MONTH), "month"]
  else [count, unit] = [Math.floor(size / YEAR), "year"]

  const value = diff < 0 ? count : -count
  const numeric = style === "long" && unit === "day" && value === -1 ? "auto" : "always"
  return format(numeric).format(value, unit)
}
