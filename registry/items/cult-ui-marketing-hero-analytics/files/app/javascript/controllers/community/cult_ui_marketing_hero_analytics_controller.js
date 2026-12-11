// Marketing hero analytics: the point of the chart the pointer or the
// keyboard is on. The server draws the chart, the hover line and a tooltip
// holding the words of every point. Moving the pointer over the chart
// picks the point nearest it along x: the line stands at that point, its
// dot grows, the fill shows to its left and the tooltip shows its words
// 12 px right of and below it, or 210 px to its left when the tooltip
// would pass the hero's right side. Leaving the chart hides them. The
// chart takes focus: focus shows the first point, the arrow keys, Home and
// End step through the points, and each step is announced.
//
// Adapted from cult-ui's marketing-hero-analytics (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

// The tooltip's offset from its point, and the room it needs to its
// right before it moves to the point's left, in pixels.
const OFFSET = 12
const ROOM = 200
// Where the line and the tooltip stand, as fractions of the hero.
const ACROSS = "--cult-ui-marketing-hero-analytics-x"
const DOWN = "--cult-ui-marketing-hero-analytics-y"

export default class extends Controller {
  static targets = ["frame", "svg", "point", "clip", "line", "tooltip", "words", "status"]

  #index = null
  #frame = 0
  #queued = false
  #onMorph = null

  connect() {
    this.#onMorph = () => this.#morphed()
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    this.#render()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
    cancelAnimationFrame(this.#frame)
  }

  // The pointer moved over the chart: the point nearest it along x.
  move(event) {
    const count = this.pointTargets.length
    const box = this.frameTarget.getBoundingClientRect()
    if (!count || !box.width) return
    const ratio = Math.min(1, Math.max(0, (event.clientX - box.left) / box.width))
    this.#show(Math.round(ratio * (count - 1)))
  }

  leave() {
    this.#show(null)
  }

  // Focus shows the first point, unless the pointer already shows one.
  focus() {
    if (this.#index !== null || !this.pointTargets.length) return
    this.#show(0)
    this.#announce()
  }

  blur() {
    this.#show(null)
  }

  step(event) {
    const last = this.pointTargets.length - 1
    if (last < 0 || event.altKey || event.ctrlKey || event.metaKey) return
    const current = this.#index
    let next
    if (event.key === "ArrowRight") next = current === null ? 0 : Math.min(last, current + 1)
    else if (event.key === "ArrowLeft") next = current === null ? last : Math.max(0, current - 1)
    else if (event.key === "Home") next = 0
    else if (event.key === "End") next = last
    else return
    event.preventDefault()
    this.#show(next)
    this.#announce()
  }

  #show(index) {
    if (index === this.#index) return
    this.#index = index
    this.#render()
  }

  // Marks the shown point and its words, and places the line, the
  // tooltip and the fill's edge at it; with none shown, hides them.
  #render() {
    const index = this.#index
    const point = index === null ? null : this.pointTargets.find((each) => Number(each.dataset.index) === index)
    for (const each of this.pointTargets) this.#flag(each, "data-active", each === point)
    for (const words of this.wordsTargets) this.#flag(words, "hidden", Number(words.dataset.index) !== index || !point)
    if (this.hasLineTarget) this.#flag(this.lineTarget, "hidden", !point)
    if (this.hasTooltipTarget) this.#flag(this.tooltipTarget, "hidden", !point)
    if (!point) {
      this.#clip(0)
      return
    }
    const view = this.svgTarget.viewBox.baseVal
    const x = Number(point.dataset.x)
    const across = x / view.width
    this.#property(ACROSS, across)
    this.#property(DOWN, Number(point.dataset.y) / view.height)
    this.#clip(x)
    if (this.hasTooltipTarget) {
      const width = this.element.getBoundingClientRect().width
      this.#flag(this.tooltipTarget, "data-flip", across * width + OFFSET + ROOM > width)
    }
  }

  // Reads the shown point's words into the status region on the next
  // frame, so a repeat is heard as a change.
  #announce() {
    if (!this.hasStatusTarget) return
    const status = this.statusTarget
    const words = this.wordsTargets.find((each) => Number(each.dataset.index) === this.#index)
    cancelAnimationFrame(this.#frame)
    status.textContent = ""
    if (!words) return
    const read = (part) => words.querySelector(`[data-slot="cult-ui-marketing-hero-analytics-tooltip-${part}"]`)?.textContent.trim() ?? ""
    const said = `${read("name")} ${read("value")}, ${read("label")}`
    this.#frame = requestAnimationFrame(() => {
      status.textContent = said
    })
  }

  #clip(x) {
    if (!this.hasClipTarget) return
    const width = String(x)
    if (this.clipTarget.getAttribute("width") !== width) this.clipTarget.setAttribute("width", width)
  }

  #property(name, value) {
    const written = String(value)
    if (this.element.style.getPropertyValue(name) !== written) this.element.style.setProperty(name, written)
  }

  #flag(element, name, on) {
    if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
  }

  // A morph puts the server's attributes back: show the point again, once
  // for the burst.
  #morphed() {
    if (this.#queued) return
    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      if (this.element.isConnected) this.#render()
    })
  }
}
