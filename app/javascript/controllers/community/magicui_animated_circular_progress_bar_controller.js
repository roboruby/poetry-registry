import { Controller } from "@hotwired/stimulus"

/**
 * The circular gauge's client side. The server draws the arcs at the
 * value, and a Turbo morph glides them to the next one with no script.
 * This redraws them when the value changes without a render: a host
 * writing the value attribute, or a button's command (commandfor this
 * element). --increment and --decrement move by the button's value, 1
 * when blank, and stop at the ends of the range; --cycle steps up and
 * starts over from the lower bound once the upper one is reached. The
 * arcs' own CSS transition does the gliding.
 *
 * Adapted from Magic UI's animated-circular-progress-bar (MIT, Copyright (c) Magic UI).
 */
const CIRCUMFERENCE = 2 * Math.PI * 45
// The share of the ring, in percent, left empty at each end of the fill.
const GAP = 5
const TRACK_LIMIT = 100 - 2 * GAP

// A dash as long as share percent of the ring, then a gap of the rest.
const dash = (share) => `${((share * CIRCUMFERENCE) / 100).toFixed(3)} ${CIRCUMFERENCE.toFixed(3)}`

export default class extends Controller {
  static targets = ["track", "indicator", "number"]
  static values = { value: Number, min: { type: Number, default: 0 }, max: { type: Number, default: 100 } }

  /**
   * Redraws for a new value. The first call is for the value the server drew.
   *
   * @param {number} _value
   * @param {number | undefined} was
   * @returns {void}
   */
  valueValueChanged(_value, was) {
    if (was !== undefined) this.#draw()
  }

  /**
   * A button's command (commandfor this element): --increment, --decrement or --cycle by the button's value, 1 when blank.
   *
   * @param {CommandEvent} event
   * @returns {void}
   */
  command(event) {
    const step = Number(event.source?.value) || 1
    const { minValue: min, maxValue: max, valueValue: now } = this
    if (event.command === "--increment") this.valueValue = Math.min(max, now + step)
    else if (event.command === "--decrement") this.valueValue = Math.max(min, now - step)
    else if (event.command === "--cycle") this.valueValue = now >= max ? min : Math.min(max, now + step)
  }

  // The arcs, the number and the progressbar's value, as the server draws them.
  #draw() {
    const { minValue: min, maxValue: max } = this
    const value = Math.min(max, Math.max(min, this.valueValue))
    const percent = Math.min(100, Math.max(0, Math.round(((value - min) / (max - min)) * 100)))
    this.element.setAttribute("aria-valuenow", String(value))
    this.indicatorTarget.setAttribute("stroke-dasharray", dash(percent))
    this.trackTarget.setAttribute("stroke-dasharray", dash(Math.max(0, TRACK_LIMIT - percent)))
    this.trackTarget.classList.toggle("hidden", percent > TRACK_LIMIT)
    this.numberTarget.textContent = String(percent)
    this.numberTarget.dataset.currentValue = String(percent)
  }
}
