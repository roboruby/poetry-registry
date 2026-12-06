// The glowing dot pattern. The server renders the dots as an SVG pattern;
// with glow on, this controller measures the box, draws one circle per cell
// (the item's keyframe pulses each on its own random delay and duration) and
// hides the pattern rect. It redraws when the box changes size and after a
// Turbo morph. Static patterns do nothing here.
//
// Adapted from Magic UI's dot-pattern (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { useMeasure } from "@poetry/controllers/behaviors/measure"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const SVG = "http://www.w3.org/2000/svg"

export default class extends Controller {
  static targets = ["dots", "field"]
  static values = {
    width: Number, height: Number, x: Number, y: Number,
    cx: Number, cy: Number, cr: Number, glow: Boolean
  }

  #box = { width: 0, height: 0 }
  #restoring = false

  connect() {
    if (!this.glowValue) return

    const scope = scopeOf(this)
    useMeasure(this, this.element, (box) => this.#resize(box))
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
  }

  disconnect() {
    teardown(this)
  }

  #resize({ width, height }) {
    if (!width || !height || (width === this.#box.width && height === this.#box.height)) return

    this.#box = { width, height }
    this.#draw()
  }

  #draw() {
    const { width, height } = this.#box
    if (!this.hasDotsTarget || !width) return

    const columns = Math.ceil(width / this.widthValue)
    const rows = Math.ceil(height / this.heightValue)
    // Each circle names the glow gradient itself, as the original's do: a
    // fill inherited from the group did not paint each dot's own fade.
    const fill = this.dotsTarget.getAttribute("fill")
    const fragment = document.createDocumentFragment()
    for (let row = 0; row < rows; row++) {
      for (let column = 0; column < columns; column++) {
        const dot = document.createElementNS(SVG, "circle")
        dot.setAttribute("data-slot", "magicui-dot-pattern-dot")
        dot.setAttribute("cx", column * this.widthValue + this.cxValue + this.xValue)
        dot.setAttribute("cy", row * this.heightValue + this.cyValue + this.yValue)
        dot.setAttribute("r", this.crValue)
        if (fill) dot.setAttribute("fill", fill)
        dot.style.setProperty("--magicui-dot-pattern-delay", `${Math.random() * 5}s`)
        dot.style.setProperty("--magicui-dot-pattern-duration", `${Math.random() * 3 + 2}s`)
        fragment.appendChild(dot)
      }
    }
    this.dotsTarget.replaceChildren(fragment)
    if (this.hasFieldTarget) this.fieldTarget.setAttribute("hidden", "")
  }

  // A morph puts the server's markup back; one microtask per burst redraws.
  #queueRestore() {
    if (this.#restoring) return

    this.#restoring = true
    queueMicrotask(() => {
      this.#restoring = false
      this.#draw()
    })
  }
}
