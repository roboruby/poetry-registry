// Text area: the server renders the field with its text and count; this
// controller keeps what the original's TextArea does in the browser:
//
// - each keystroke dispatches community--astryx-component-text-area:change
//   with { value }; Enter inserts a line and dispatches nothing;
// - with a limit, the count is user-perceived characters (graphemes), the
//   counter turns to its error look past the limit and the textarea is
//   marked invalid there;
// - the characters remaining are announced politely when the count crosses
//   into the last fifth of the limit, the characters over the limit at once
//   when it crosses the limit, never on every keystroke;
// - a disabled field keeps its tab stop, takes no typing, and Enter inserts
//   nothing; focus inside its box opens the reason's tooltip;
// - a field that is busy announces its start once, politely.
//
// With the field's status seam (live_status:), the field's controller
// writes aria-invalid as a host's status comes and goes; past the limit
// this controller puts it back, since a text over the limit stays invalid
// whatever status the host shows.
//
// Adapted from Astryx's TextArea (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/TextArea/TextArea.tsx at v0.7.22, with
// utils/characters.ts's grapheme count.
import { Controller } from "@hotwired/stimulus"

const WARNING_THRESHOLD = 0.8

export default class extends Controller {
  static targets = [ "box", "input", "counter", "counterValue", "announcement", "alert" ]
  static values = {
    disabled: Boolean,
    readonly: Boolean,
    loading: Boolean,
    loadingText: { type: String, default: "Loading" },
    limit: Number,
    counterFormat: { type: String, default: "{count}/{limit}" },
    remainingOne: { type: String, default: "{count} character remaining" },
    remainingOther: { type: String, default: "{count} characters remaining" },
    overOne: { type: String, default: "{count} character over the limit" },
    overOther: { type: String, default: "{count} characters over the limit" }
  }
  static events = [ "change" ]

  #watch = null

  /** Announces a busy start; the first keystroke starts the zone tracking. */
  connect() {
    this.zone = null
    if (this.loadingValue) this.#say(this.hasAnnouncementTarget && this.announcementTarget, this.loadingTextValue)
    if (this.#counted) {
      this.#watch = new MutationObserver(() => this.#mark())
      this.#watch.observe(this.inputTarget, { attributes: true, attributeFilter: [ "aria-invalid" ] })
    }
  }

  disconnect() {
    this.#watch?.disconnect()
    this.#watch = null
  }

  /** Each keystroke: the count, the announcement on a new zone, the event. */
  typed() {
    if (this.disabledValue || this.readonlyValue) return

    const value = this.inputTarget.value
    if (this.#counted) this.#count(this.#length(value), true)
    this.dispatch("change", { detail: { value } })
  }

  /**
   * A disabled field takes no key: Enter inserts no line.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (this.disabledValue && event.key === "Enter") event.preventDefault()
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

  get #counted() {
    return this.hasLimitValue && this.hasCounterTarget && this.hasCounterValueTarget
  }

  /**
   * The characters a person sees: an emoji or a flag counts as one.
   *
   * @param {string} text
   * @returns {number}
   */
  #length(text) {
    if (text === "") return 0
    if (typeof Intl !== "undefined" && Intl.Segmenter) {
      this.segmenter ||= new Intl.Segmenter(undefined, { granularity: "grapheme" })
      let total = 0
      for (const _ of this.segmenter.segment(text)) total += 1
      return total
    }
    return Array.from(text).length
  }

  /**
   * Writes the counter and the invalid mark, and announces on a new zone.
   *
   * @param {number} length
   * @param {boolean} announce
   */
  #count(length, announce) {
    const limit = this.limitValue
    const over = length > limit
    const text = this.#fill(this.counterFormatValue, length, limit)
    if (this.counterValueTarget.textContent !== text) this.counterValueTarget.textContent = text
    if (this.counterTarget.hasAttribute("data-over") !== over) this.counterTarget.toggleAttribute("data-over", over)
    this.#mark()
    if (!announce) return

    const zone = over ? "over" : length >= limit * WARNING_THRESHOLD ? "near" : "under"
    if (zone === this.zone) return

    this.zone = zone
    if (zone === "over") {
      const extra = length - limit
      this.#say(this.hasAlertTarget && this.alertTarget, this.#fill(extra === 1 ? this.overOneValue : this.overOtherValue, extra, limit))
    } else if (zone === "near") {
      const left = limit - length
      this.#say(this.hasAnnouncementTarget && this.announcementTarget, this.#fill(left === 1 ? this.remainingOneValue : this.remainingOtherValue, left, limit))
    }
  }

  /**
   * aria-invalid for an error status, which the edge's data-status says, or
   * for text past the limit; written only when it differs.
   */
  #mark() {
    const invalid = this.element.dataset.status === "error" || this.counterTarget.hasAttribute("data-over")
    if (this.inputTarget.hasAttribute("aria-invalid") === invalid) return

    if (invalid) this.inputTarget.setAttribute("aria-invalid", "true")
    else this.inputTarget.removeAttribute("aria-invalid")
  }

  /**
   * A template with its count and limit in the page's number format.
   *
   * @param {string} template
   * @param {number} count
   * @param {number} limit
   * @returns {string}
   */
  #fill(template, count, limit) {
    const format = new Intl.NumberFormat(document.documentElement.lang || undefined)
    return template.replace("{count}", format.format(count)).replace("{limit}", format.format(limit))
  }

  /**
   * The words for a live region: cleared at once and written a frame later,
   * so a repeat is heard again.
   *
   * @param {HTMLElement|false} region
   * @param {string} text
   */
  #say(region, text) {
    if (!region) return

    region.textContent = ""
    requestAnimationFrame(() => {
      region.textContent = text
    })
  }
}
