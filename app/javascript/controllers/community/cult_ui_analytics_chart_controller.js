// Analytics chart: the card of the point the pointer is near, and of the
// point that has keyboard focus. The server renders every point's card,
// the pinned ones shown (data-active). Moving the pointer over the chart
// shows the card of the point nearest it along x, within 48 of the 600
// units the drawing is wide, over the pinned cards (data-raised), and
// hides that point's dot under the card's ring; leaving the chart hides
// it again. Focus on a point (Tab reaches the first, the arrow keys move
// between them) shows its card the same way, and Escape hides the card
// that pointing or focus showed. A card that would run past the window's
// side is moved back inside it, so a narrow page never scrolls sideways.
//
// Adapted from cult-ui's analytics-chart (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

// The drawing's width in view box units, and how near the pointer must
// come to a point along x.
const VIEW_WIDTH = 600
const REACH = 48
// The room kept between a card and the window's side, in pixels.
const EDGE = 8
const POINT = '[data-slot="cult-ui-analytics-chart-point"]'
const CARD = '[data-slot="cult-ui-analytics-chart-card"]'

export default class extends Controller {
  static targets = ["svg", "point", "dot"]

  #hovered = null
  #focused = null
  #observer = null
  #onResize = null
  #onMorph = null
  #queued = false

  connect() {
    this.#onResize = () => this.#fit()
    this.#onMorph = () => this.#morphed()
    this.#observer = new ResizeObserver(this.#onResize)
    this.#observer.observe(this.element)
    window.addEventListener("resize", this.#onResize)
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    this.#render()
    this.#fit()
  }

  disconnect() {
    this.#observer?.disconnect()
    window.removeEventListener("resize", this.#onResize)
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
  }

  // The pointer moved over the chart: the nearest point along x, when it
  // is within reach.
  move(event) {
    const box = (this.hasSvgTarget ? this.svgTarget : this.element).getBoundingClientRect()
    if (!box.width) return
    const x = ((event.clientX - box.left) / box.width) * VIEW_WIDTH
    let nearest = null
    let distance = Number.POSITIVE_INFINITY
    for (const point of this.pointTargets) {
      const gap = Math.abs(Number(point.dataset.x) - x)
      if (gap < distance) {
        distance = gap
        nearest = Number(point.dataset.index)
      }
    }
    this.#hover(distance < REACH ? nearest : null)
  }

  leave() {
    this.#hover(null)
  }

  focusPoint(event) {
    const point = event.target.closest?.(POINT)
    if (!point) return
    this.#focused = Number(point.dataset.index)
    this.#render()
  }

  blurPoint(event) {
    if (event.relatedTarget?.closest?.(POINT) && this.element.contains(event.relatedTarget)) return
    if (this.#focused === null) return
    this.#focused = null
    this.#render()
  }

  // Escape hides the card that pointing or focus showed; the pinned stay.
  dismiss(event) {
    if (event.key !== "Escape" || event.isComposing) return
    if (this.#hovered === null && this.#focused === null) return
    this.#hovered = null
    this.#focused = null
    this.#render()
  }

  #hover(index) {
    if (index === this.#hovered) return
    this.#hovered = index
    this.#render()
  }

  // Marks each point shown (pinned, pointed at or focused) and raised
  // (pointed at or focused), and its dot with it.
  #render() {
    const shown = new Set()
    for (const point of this.pointTargets) {
      const index = Number(point.dataset.index)
      const raised = index === this.#hovered || index === this.#focused
      const active = raised || point.hasAttribute("data-pinned")
      this.#flag(point, "data-raised", raised)
      this.#flag(point, "data-active", active)
      if (active) shown.add(String(index))
    }
    for (const dot of this.dotTargets) this.#flag(dot, "data-active", shown.has(dot.dataset.index))
  }

  #flag(element, name, on) {
    if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
  }

  // Moves a card that runs past the window's side back inside it, and a
  // card that fits back to its own place.
  #fit() {
    if (!this.element.getBoundingClientRect().width) return
    const right = document.documentElement.clientWidth - EDGE
    for (const card of this.element.querySelectorAll(CARD)) {
      const current = Number.parseFloat(card.style.translate) || 0
      const box = card.getBoundingClientRect()
      const left = box.left - current
      let shift = 0
      if (left + box.width > right) shift = right - (left + box.width)
      if (left + shift < EDGE) shift = EDGE - left
      shift = Math.round(shift)
      if (shift !== current) card.style.translate = shift ? `${shift}px 0` : ""
    }
  }

  // A morph puts the server's attributes back: show the cards again and
  // place them, once for the burst.
  #morphed() {
    if (this.#queued) return
    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      if (!this.element.isConnected) return
      this.#render()
      this.#fit()
    })
  }
}
