// The project status dashboard's browser work: the release phase, the
// demo toast, and the donut's tooltip places. The server draws every
// piece the phase changes once for each phase it shows for
// (data-astryx-template-dashboard-progress-when-phase, space-separated):
// each phase's timeline, each risk row and each workstream row. A choice
// shows the pieces of the chosen phase and hides the rest, recounts each
// group's shown rows into its count, and shows its empty state in place
// of its list when none is left. Export status stamps its demo toast,
// one at a time, so a second press replaces the first, as the
// original's uniqueID does.
//
// The donut is drawn from noon clockwise by turning the chart's ring in
// the block's stylesheet (the chart starts at three o'clock and runs
// counterclockwise); the controller turns the places its tooltip opens
// beside the same way, so a slice's tooltip opens beside that slice.
//
// Adapted from Astryx's template-dashboard-progress (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.jsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-dashboard-progress"
const TOAST = "poetry--core--toast"
const TOOLTIP = "poetry--charts--tooltip"

export default class extends Controller {
  static values = { id: String, phase: String }

  #onMorph = null

  /** Turns the donut's tooltip places, again after a Turbo morph puts the server's back. */
  connect() {
    this.#onMorph = () => this.#turn()
    document.addEventListener("turbo:morph", this.#onMorph)
    this.#turn()
  }

  /** Stops listening for morphs. */
  disconnect() {
    document.removeEventListener("turbo:morph", this.#onMorph)
  }

  /**
   * The phase control chose a phase (poetry:toggle-group:change, the value
   * in its detail).
   *
   * @param {CustomEvent} event
   */
  choose(event) {
    if (!event.target.closest(`[${DATA}-filter="phase"]`)) return
    const value = event.detail?.value
    if (value == null || value === this.phaseValue) return

    this.phaseValue = value
    this.#show()
  }

  /**
   * Export status: its demo toast, replacing one still shown.
   *
   * @param {Event} event
   */
  toast(event) {
    const key = event.currentTarget.getAttribute(`${DATA}-toast`)
    if (!key) return

    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[${DATA}-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }

  // -- internals -------------------------------------------------------------

  /**
   * Shows the pieces drawn for the chosen phase, then each group's count,
   * its list while it has rows and its empty state when it has none.
   */
  #show() {
    for (const piece of this.element.querySelectorAll(`[${DATA}-when-phase]`)) {
      this.#hide(piece, !piece.getAttribute(`${DATA}-when-phase`).split(" ").includes(this.phaseValue))
    }

    const counts = {}
    for (const item of this.element.querySelectorAll(`[${DATA}-item]`)) {
      const group = item.getAttribute(`${DATA}-item`)
      counts[group] = (counts[group] ?? 0) + (item.hasAttribute("hidden") ? 0 : 1)
    }
    for (const count of this.element.querySelectorAll(`[${DATA}-count]`)) {
      const words = String(counts[count.getAttribute(`${DATA}-count`)] ?? 0)
      if (count.textContent !== words) count.textContent = words
    }
    for (const empty of this.element.querySelectorAll(`[${DATA}-empty]`)) {
      this.#hide(empty, (counts[empty.getAttribute(`${DATA}-empty`)] ?? 0) > 0)
    }
    for (const full of this.element.querySelectorAll(`[${DATA}-full]`)) {
      this.#hide(full, (counts[full.getAttribute(`${DATA}-full`)] ?? 0) === 0)
    }
  }

  /** Sets or drops an element's hidden attribute, only when it changes. */
  #hide(element, hidden) {
    if (element.hasAttribute("hidden") !== hidden) element.toggleAttribute("hidden", hidden)
  }

  /**
   * The stylesheet mirrors the donut's ring across the line from its
   * centre toward half past one, so a ring that starts at three o'clock
   * and runs counterclockwise starts at noon and runs clockwise. The
   * places its tooltip opens beside are mirrored the same way, once, and
   * the tooltip reads them again.
   */
  #turn() {
    for (const payload of this.element.querySelectorAll(`[${DATA}-donut] [data-slot="chart-coordinates"]`)) {
      if (payload.hasAttribute(`${DATA}-turned`)) continue

      const svg = payload.parentElement.querySelector('[data-slot="chart-svg"]')
      const [, , width, height] = (svg?.getAttribute("viewBox") ?? "").split(/\s+/).map(Number)
      if (!width || !height) continue

      const coordinates = JSON.parse(payload.textContent)
      const cx = width / 2
      const cy = height / 2
      coordinates.anchors = (coordinates.anchors ?? []).map(([x, y]) => [cx - (y - cy), cy - (x - cx)])
      payload.textContent = JSON.stringify(coordinates)
      payload.setAttribute(`${DATA}-turned`, "")

      const frame = payload.closest(`[data-controller~="${TOOLTIP}"]`)
      if (frame) this.application.getControllerForElementAndIdentifier(frame, TOOLTIP)?.refresh()
    }
  }
}
