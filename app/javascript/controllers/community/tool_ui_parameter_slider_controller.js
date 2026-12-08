// The parameter slider's paint: each row draws a Poetry Slider's value as
// a masked fill, a two-bar handle and a signed readout, and works out how
// far the handle's bars part around the label or value they cross (by
// distance while dragging, fully while resting on the text). Reset puts
// the payload's values back at once; every button dispatches
// community--tool-ui-parameter-slider:action with { id, values }, and
// every move dispatches :change with { values }.
//
// The buttons are the original's: one with a confirm label asks for a
// second press (Escape or the timeout puts it back), :before-action can
// refuse an action (preventDefault, or a promise given to waitUntil that
// answers false), and a promise given to :action's waitUntil shows the
// button's spinner, and holds the other buttons, until it settles.
//
// Adapted from tool-ui's parameter-slider (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const THUMB_HALF = 6
const EDGE_THRESHOLD = 3
const TRACK_CENTER_Y = 24 - 0.5 // the text sits half a pixel above centre
const PAD_X = 4
const PAD_X_OUTER = 0
const PAD_Y = 2
const MARGIN_X = 12
const MARGIN_X_OUTER = 4
const MARGIN_Y = 12
const RELEASE_INSET = 8
const OUTER_RADIUS = 0.3

export default class extends Controller {
  static targets = ["row", "button"]
  static values = { confirmTimeout: { type: Number, default: 3000 } }
  static events = ["change", "action", "before-action"]

  #observer = null
  #confirming = null
  #confirmTimer = null
  #running = false

  connect() {
    if (typeof ResizeObserver !== "undefined") {
      this.#observer = new ResizeObserver(() => this.repaint())
      this.rowTargets.forEach((row) => this.#observer.observe(row))
    }
    this.repaint()
  }

  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
    clearTimeout(this.#confirmTimer)
  }

  // Redraws every row from its slider (connect, resize, a Turbo morph).
  repaint() {
    this.rowTargets.forEach((row) => this.#paint(row))
  }

  update(event) {
    const row = event.currentTarget
    this.#paint(row, Number(event.detail?.value?.[0]))
    this.dispatch("change", { detail: { values: this.#values() } })
  }

  // The Poetry Slider marks the drag on its own root before this bubbles.
  press(event) {
    this.#paint(event.currentTarget)
  }

  // The slider clears its drag mark in its own pointerup listener: paint after it.
  release() {
    requestAnimationFrame(() => this.repaint())
  }

  async run(event) {
    const button = event.currentTarget
    if (this.#running || button.disabled || button.hasAttribute("data-loading")) return
    if (button.dataset.confirmLabel && this.#confirming !== button) {
      this.#arm(button)
      return
    }

    const id = button.dataset.actionId
    this.#running = true
    try {
      if (!(await this.#allowed(id))) return
      if (id === "reset") this.#reset()
      const waits = []
      this.dispatch("action", { detail: { id, values: this.#values(), waitUntil: (promise) => waits.push(promise) } })
      if (waits.length === 0) return
      this.#busy(button, true)
      await Promise.allSettled(waits)
      this.#busy(button, false)
    } finally {
      this.#running = false
      this.#disarm()
    }
  }

  // Escape takes back a first press of a button that asks for a second.
  escape(event) {
    if (event.key === "Escape" && this.#confirming) this.#disarm()
  }

  #reset() {
    this.rowTargets.forEach((row) => {
      const initial = Number(row.dataset.initial)
      const slider = this.#slider(row)
      slider?.setAttribute("data-poetry--core--slider-value-value", JSON.stringify([initial]))
      this.#thumb(row)?.setAttribute("aria-valuenow", String(initial))
      this.#paint(row, initial)
    })
  }

  // The original's onBeforeAction: a listener refuses with preventDefault,
  // or answers later through waitUntil with a promise of true or false.
  async #allowed(id) {
    const waits = []
    const event = this.dispatch("before-action", {
      cancelable: true,
      detail: { id, values: this.#values(), waitUntil: (promise) => waits.push(promise) }
    })
    if (event.defaultPrevented) return false
    const results = await Promise.allSettled(waits)
    return results.every((result) => result.status === "fulfilled" && result.value !== false)
  }

  // The first press of a button with a confirm label: the label turns to
  // it, a ring pulses round the button, and the timeout puts it back.
  #arm(button) {
    this.#disarm()
    this.#confirming = button
    button.setAttribute("data-confirming", "")
    this.#label(button, button.dataset.confirmLabel)
    this.#confirmTimer = setTimeout(() => this.#disarm(), this.confirmTimeoutValue)
  }

  #disarm() {
    clearTimeout(this.#confirmTimer)
    const button = this.#confirming
    this.#confirming = null
    if (!button) return
    button.removeAttribute("data-confirming")
    this.#label(button, button.dataset.label)
  }

  #label(button, text) {
    const label = button.querySelector('[data-slot="tool-ui-parameter-slider-button-label"]')
    if (label && label.textContent !== text) label.textContent = text
    if (button.dataset.shortcut) button.setAttribute("aria-label", `${text} (${button.dataset.shortcut})`)
  }

  // While an action's promise runs its button spins and the others wait.
  #busy(button, on) {
    button.toggleAttribute("data-loading", on)
    if (on) button.setAttribute("aria-busy", "true")
    else button.removeAttribute("aria-busy")
    this.buttonTargets.forEach((other) => {
      if (other !== button) other.disabled = on || other.hasAttribute("data-locked")
    })
  }

  #values() {
    return this.rowTargets.map((row) => ({ id: row.dataset.sliderId, value: this.#current(row) }))
  }

  #slider(row) { return row.querySelector('[data-slot="slider"]') }
  #thumb(row) { return row.querySelector('[data-slot="slider-thumb"]') }

  #current(row) {
    const now = Number(this.#thumb(row)?.getAttribute("aria-valuenow"))
    return Number.isFinite(now) ? now : Number(row.dataset.initial)
  }

  #paint(row, given) {
    const value = Number.isFinite(given) ? given : this.#current(row)
    const min = Number(row.dataset.min)
    const max = Number(row.dataset.max)
    const crosses = min < 0 && max > 0
    const pct = percent(value, min, max)

    row.style.setProperty("--tool-ui-parameter-slider-pos", position(pct))
    row.toggleAttribute("data-edge", pct <= EDGE_THRESHOLD || pct >= 100 - EDGE_THRESHOLD)

    const fill = row.querySelector('[data-slot="tool-ui-parameter-slider-fill"]')
    if (fill) {
      if (crosses) {
        const zero = percent(0, min, max)
        fill.style.clipPath = `inset(0 ${rightInset(Math.max(pct, zero))} 0 ${leftInset(Math.min(pct, zero))})`
      } else {
        fill.style.clipPath = `inset(0 ${rightInset(pct)} 0 0)`
      }
    }

    const readout = row.querySelector('[data-slot="tool-ui-parameter-slider-value"]')
    if (readout) readout.textContent = display(value, crosses, row.dataset.precision, row.dataset.unit)
    this.#thumb(row)?.setAttribute("aria-valuetext", spoken(value, crosses, row.dataset.unit))

    this.#split(row, pct)
  }

  // The bars' gap: by distance from the text while dragging, but never
  // below the full split while the handle rests on the text.
  #split(row, pct) {
    const label = row.querySelector('[data-slot="tool-ui-parameter-slider-label"]')
    const readout = row.querySelector('[data-slot="tool-ui-parameter-slider-value"]')
    if (!label || !readout) return

    const track = row.getBoundingClientRect()
    if (track.width === 0) return
    const a = label.getBoundingClientRect()
    const b = readout.getBoundingClientRect()
    const thumb = (track.width * pct) / 100 + (THUMB_HALF - (pct * THUMB_HALF) / 50)
    const box = (rect) => ({ left: rect.left - track.left, right: rect.right - track.left, height: rect.height })

    const hitsLabel = thumb + THUMB_HALF > a.left - track.left + RELEASE_INSET && thumb - THUMB_HALF < a.right - track.left - RELEASE_INSET
    const hitsValue = thumb + THUMB_HALF > b.left - track.left + RELEASE_INSET && thumb - THUMB_HALF < b.right - track.left - RELEASE_INSET
    const full = Math.max(hitsLabel ? a.height + PAD_Y * 2 : 0, hitsValue ? b.height + PAD_Y * 2 : 0)

    const dragging = this.#slider(row)?.hasAttribute("data-dragging")
    const gap = dragging
      ? Math.max(gapFor(thumb, box(a), true), gapFor(thumb, box(b), false), full)
      : full

    row.toggleAttribute("data-split", gap > 0)
    row.style.setProperty("--tool-ui-parameter-slider-cut-top", gap > 0 ? `${gap / 2 + 0.5}px` : "0px")
    row.style.setProperty("--tool-ui-parameter-slider-cut-bottom", gap > 0 ? `${gap / 2 - 0.5}px` : "0px")
  }
}

function percent(value, min, max) {
  const range = max - min
  if (!Number.isFinite(range) || range <= 0) return 0
  return Math.max(0, Math.min(100, ((value - min) / range) * 100))
}

const round = (n) => String(Math.round(n * 10000) / 10000)

// Radix keeps a 12px thumb in bounds by a percent-dependent offset.
function position(pct) {
  return `calc(${round(pct)}% + ${round(THUMB_HALF - (pct * THUMB_HALF) / 50)}px)`
}

function leftInset(pct) {
  if (pct <= 1e-6) return "0"
  if (pct >= 100 - 1e-6) return "100%"
  return position(pct)
}

function rightInset(pct) {
  if (pct <= 1e-6) return "100%"
  if (pct >= 100 - 1e-6) return "0"
  return `calc(100% - ${position(pct)})`
}

function display(value, crosses, precision, unit) {
  const fixed = precision !== undefined && precision !== "" ? value.toFixed(Number(precision)) : String(value)
  const text = crosses && value >= 0 ? `+${fixed}` : fixed
  return unit ? `${text} ${unit}` : text
}

function spoken(value, crosses, unit) {
  const tail = unit ? ` ${unit}` : ""
  if (crosses && value > 0) return `plus ${value}${tail}`
  if (crosses && value < 0) return `minus ${Math.abs(value)}${tail}`
  return `${value}${tail}`
}

function roundedRectDistance(px, py, left, right, top, bottom, radiusLeft, radiusRight) {
  const innerLeft = left + radiusLeft
  const innerRight = right - radiusRight
  const innerTop = top + Math.max(radiusLeft, radiusRight)
  const innerBottom = bottom - Math.max(radiusLeft, radiusRight)
  const inLeft = px < innerLeft
  const inRight = px > innerRight

  if ((inLeft || inRight) && (py < innerTop || py > innerBottom)) {
    const radius = inLeft ? radiusLeft : radiusRight
    const cornerX = inLeft ? innerLeft : innerRight
    const cornerY = py < innerTop ? top + radius : bottom - radius
    return Math.hypot(px - cornerX, py - cornerY) - radius
  }

  const dx = Math.max(left - px, px - right, 0)
  const dy = Math.max(top - py, py - bottom, 0)
  if (dx === 0 && dy === 0) return -Math.min(px - left, right - px, py - top, bottom - py)
  return Math.max(dx, dy)
}

// The original's falloff: no gap outside a margin around the text, the
// full gap inside its padded box, linear between.
function gapFor(x, { left, right, height }, leftAligned) {
  const padLeft = leftAligned ? PAD_X_OUTER : PAD_X
  const padRight = leftAligned ? PAD_X : PAD_X_OUTER
  const marginLeft = leftAligned ? MARGIN_X_OUTER : MARGIN_X
  const marginRight = leftAligned ? MARGIN_X : MARGIN_X_OUTER
  const y = TRACK_CENTER_Y
  const radii = (h) => {
    const r = h / 2
    return leftAligned ? [r * OUTER_RADIUS, r] : [r, r * OUTER_RADIUS]
  }

  const outerHeight = height + PAD_Y * 2 + MARGIN_Y * 2
  const outer = roundedRectDistance(x, y, left - padLeft - marginLeft, right + padRight + marginRight,
    y - outerHeight / 2, y + outerHeight / 2, ...radii(outerHeight))
  if (outer > 0) return 0

  const innerHeight = height + PAD_Y * 2
  const inner = roundedRectDistance(x, y, left - padLeft, right + padRight,
    y - innerHeight / 2, y + innerHeight / 2, ...radii(innerHeight))
  if (inner <= 0) return innerHeight

  return innerHeight * (Math.abs(outer) / (Math.abs(outer) + inner))
}
