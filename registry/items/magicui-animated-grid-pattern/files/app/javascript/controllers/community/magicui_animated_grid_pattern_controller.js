// The animated grid pattern's squares. The item's keyframes fade each
// square in, hold it lit and fade it out; when its fade-out ends, this
// controller moves it to a random cell of the box and plays its fades
// again, as the original re-keys a square to move it. It spreads the
// squares over the box it measures, again whenever the box changes size,
// and puts them back after a Turbo morph. Under reduced motion the fades
// never run, so the squares stay lit where they were placed.
//
// Adapted from Magic UI's animated-grid-pattern (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { useMeasure } from "@poetry/controllers/behaviors/measure"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const FADE_OUT = "community-magicui-animated-grid-pattern-out"

export default class extends Controller {
  static targets = ["square"]
  static values = { width: Number, height: Number }

  #box = { width: 0, height: 0 }
  #cells = []
  #restoring = false

  connect() {
    const scope = scopeOf(this)
    useMeasure(this, this.element, (box) => this.#resize(box))
    scope.listen(this.element, "animationend", (event) => this.#cycle(event))
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
  }

  disconnect() {
    teardown(this)
  }

  // A new box size spreads every square over it, as the original does.
  #resize({ width, height }) {
    if (!width || !height || (width === this.#box.width && height === this.#box.height)) return

    this.#box = { width, height }
    this.squareTargets.forEach((square, index) => this.#move(square, index))
  }

  // A square that has faded out moves, then fades in again after its delay.
  #cycle(event) {
    if (event.animationName !== FADE_OUT) return

    const index = this.squareTargets.indexOf(event.target)
    if (index < 0) return

    this.#move(event.target, index)
    event.target.getAnimations?.().forEach((animation) => animation.play())
  }

  #move(square, index) {
    if (!this.#box.width) return

    this.#cells[index] = [
      Math.floor((Math.random() * this.#box.width) / this.widthValue),
      Math.floor((Math.random() * this.#box.height) / this.heightValue)
    ]
    this.#place(square, index)
  }

  #place(square, index) {
    const [column, row] = this.#cells[index]
    square.setAttribute("x", column * this.widthValue + 1)
    square.setAttribute("y", row * this.heightValue + 1)
  }

  // A morph puts the server's cells back; one microtask per burst restores ours.
  #queueRestore() {
    if (this.#restoring) return

    this.#restoring = true
    queueMicrotask(() => {
      this.#restoring = false
      this.squareTargets.forEach((square, index) => {
        if (this.#cells[index]) this.#place(square, index)
        else this.#move(square, index)
      })
    })
  }
}
