// The post list's carousel: slides one, two or three compact cards to a
// view (whatever the slide's width says at this breakpoint), with dots and
// arrows that stop at the last full view. The cards are server-rendered.
//
// Adapted from manifest's post-list (MIT, Copyright (c) 2026 MNFST, Inc),
// https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["viewport", "track", "slide", "dot", "previous", "next"]
  static values = { variant: String }

  connect() {
    this.current = 0
    if (this.variantValue !== "carousel") return
    this.resizer = new ResizeObserver(() => this.#slide())
    if (this.hasViewportTarget) this.resizer.observe(this.viewportTarget)
    this.#slide()
  }

  disconnect() {
    this.resizer?.disconnect()
  }

  // A Turbo morph puts the server's markup back; lay the slide over it again.
  reapply(event) {
    if (event.target !== this.element) return
    if (this.variantValue === "carousel") this.#slide()
  }

  previous() {
    this.current = Math.max(0, this.current - 1)
    this.#slide()
  }

  next() {
    this.current += 1
    this.#slide()
  }

  goTo(event) {
    this.current = event.params.index
    this.#slide()
  }

  // How many slides one view holds, from the first slide's width.
  #perView() {
    const slide = this.slideTargets[0]
    if (!slide || !this.hasViewportTarget || !slide.offsetWidth) return 1
    return Math.max(1, Math.round(this.viewportTarget.clientWidth / slide.offsetWidth))
  }

  #slide() {
    if (!this.hasTrackTarget) return
    const perView = this.#perView()
    const last = Math.max(0, this.slideTargets.length - perView)
    this.current = Math.min(Math.max(0, this.current), last)
    this.trackTarget.style.transform = `translateX(-${(this.current * 100) / perView}%)`
    this.dotTargets.forEach((dot, index) => {
      const active = index === this.current
      dot.dataset.active = String(active)
      dot.setAttribute("aria-current", String(active))
    })
    if (this.hasPreviousTarget) this.previousTarget.disabled = this.current === 0
    if (this.hasNextTarget) this.nextTarget.disabled = this.current >= last
  }
}
