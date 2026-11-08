// The carousel's paging: the track springs to index × (100 / slides in
// view) percent of its width, the buttons disable at the ends, the dots
// mark the current slide, and slides out of view go inert. A horizontal
// drag stretches the track at half the pointer's travel and pages one
// slide once that passes ten pixels, then springs back. The index is a
// value, so a host can set it; each change dispatches
// community--motion-primitives-carousel:change with { index }.
//
// Adapted from motion-primitives's carousel (MIT, Copyright (c) 2024
// ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { useSpring } from "@poetry/motion/behaviors/spring"
import { useDrag } from "@poetry/motion/behaviors/drag"

const OFFSET = "--motion-primitives-carousel-offset"
const ELASTIC = 0.5
const SWIPE_PX = 10

export default class extends Controller {
  static targets = ["viewport", "drag", "track", "item", "previous", "next", "dot"]
  static values = { index: Number, draggable: Boolean }

  connect() {
    const scope = scopeOf(this)
    this.visible = 1
    this.offset = useSpring(this, this.trackTarget, OFFSET, { unit: "%", spring: "motion-primitives-carousel" })
    if (this.draggableValue && this.hasDragTarget) {
      useDrag(this, this.dragTarget, { axis: "x", onEnd: ({ x }) => this.#swipe(x * ELASTIC) })
    }
    if (typeof ResizeObserver !== "undefined") {
      const resizer = new ResizeObserver(() => this.#measure())
      resizer.observe(this.viewportTarget)
      scope.defer(() => resizer.disconnect())
    }
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#reflect(true)))
    this.ready = true
    this.#measure(true)
  }

  disconnect() {
    this.ready = false
    teardown(this)
  }

  previous() {
    if (this.#current() > 0) this.indexValue = this.#current() - 1
  }

  next() {
    if (this.#current() < this.itemTargets.length - 1) this.indexValue = this.#current() + 1
  }

  go(event) {
    this.indexValue = Number(event.params.index)
  }

  indexValueChanged(index) {
    if (!this.ready) return
    this.#reflect()
    this.dispatch("change", { detail: { index: this.#current() } })
  }

  #swipe(moved) {
    if (moved <= -SWIPE_PX) this.next()
    else if (moved >= SWIPE_PX) this.previous()
  }

  #current() {
    const last = Math.max(this.itemTargets.length - 1, 0)
    return Math.min(Math.max(Math.round(this.indexValue) || 0, 0), last)
  }

  // How many slides fit the frame (one for full-width slides, three for
  // basis-1/3), which sets how far one step moves the track.
  #measure(now = false) {
    const width = this.itemTargets[0]?.offsetWidth
    this.visible = width ? Math.max(1, Math.round(this.viewportTarget.clientWidth / width)) : 1
    this.#reflect(now)
  }

  // Writes everything from the controller's own index, so a Turbo morph
  // cannot leave the server's first state behind.
  #reflect(now = false) {
    const index = this.#current()
    const count = this.itemTargets.length
    const offset = index * (100 / this.visible)
    if (now) this.trackTarget.style.setProperty(OFFSET, `${offset}%`)
    this.offset.set(offset)
    if (this.hasPreviousTarget) this.previousTarget.disabled = index === 0
    if (this.hasNextTarget) this.nextTarget.disabled = index + 1 >= count
    this.dotTargets.forEach((dot, position) => {
      dot.toggleAttribute("data-active", position === index)
      if (position === index) dot.setAttribute("aria-current", "true")
      else dot.removeAttribute("aria-current")
    })
    this.itemTargets.forEach((item, position) => {
      item.inert = position < index || position >= index + this.visible
    })
  }
}
