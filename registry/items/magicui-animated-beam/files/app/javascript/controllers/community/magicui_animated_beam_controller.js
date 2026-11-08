// The animated beam's line. The server renders the beam without one,
// since only the browser knows where its two ends land: this controller
// finds the from and to elements by id, measures them against the beam's
// own box (which covers their container) and draws the quadratic curve
// between their centers, bent by the curvature and moved by the offsets,
// into the faint path and the mask the light shows through. It draws it
// again whenever the box or either end changes size, and after a Turbo
// morph puts the server's empty line back. The light's travel is a CSS
// keyframe from the item's stylesheet, so nothing here animates.
//
// Adapted from Magic UI's animated-beam (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { useMeasure } from "@poetry/controllers/behaviors/measure"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  static targets = ["path"]
  static values = {
    from: String,
    to: String,
    curvature: Number,
    startXOffset: Number,
    startYOffset: Number,
    endXOffset: Number,
    endYOffset: Number
  }

  #queued = false

  connect() {
    const scope = scopeOf(this)
    useMeasure(this, this.element, () => this.#draw())
    this.#ends().filter(Boolean).forEach((end) => useMeasure(this, end, () => this.#draw()))
    scope.listen(this.element, "turbo:morph-element", () => this.#queueDraw())
  }

  disconnect() {
    teardown(this)
  }

  #ends() {
    return [this.fromValue, this.toValue].map((id) => (id ? document.getElementById(id) : null))
  }

  #draw() {
    const [from, to] = this.#ends()
    if (!from || !to) return

    const box = this.element.getBoundingClientRect()
    const start = from.getBoundingClientRect()
    const end = to.getBoundingClientRect()
    const startX = start.left - box.left + start.width / 2 + this.startXOffsetValue
    const startY = start.top - box.top + start.height / 2 + this.startYOffsetValue
    const endX = end.left - box.left + end.width / 2 + this.endXOffsetValue
    const endY = end.top - box.top + end.height / 2 + this.endYOffsetValue
    const d = `M ${startX},${startY} Q ${(startX + endX) / 2},${startY - this.curvatureValue} ${endX},${endY}`

    this.pathTargets.forEach((path) => path.setAttribute("d", d))
  }

  // A morph bursts one event per element; one microtask draws once.
  #queueDraw() {
    if (this.#queued) return

    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      this.#draw()
    })
  }
}
