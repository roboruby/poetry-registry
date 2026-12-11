// The table's scroll region. The server renders the region named (a group
// called by the table's label, "Table" by default) and scrolling sideways;
// while the table is wider than the region by more than a pixel, this
// controller makes the region a keyboard stop (tabindex="0") and marks it
// data-scrollable, and marks each edge that hides content
// (data-scroll-start, data-scroll-end) for the stylesheet's edge fades.
// When the table fits again, what it wrote goes. It measures once on
// connect, then once a frame after the region or its table resizes, the
// window resizes or the region scrolls. A hidden region is not measured:
// the last answer stands. A morph puts the server's attributes back, so it
// writes again after one.
//
// Adapted from Astryx's Table (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: the scroll wrapper in
// packages/core/src/Table/Table.tsx, its scroll state from
// hooks/useScrollableArea.ts and its fades from hooks/scrollEdgeFade.ts at
// v0.7.22.
import { Controller } from "@hotwired/stimulus"

// A pixel of rounding is no overflow.
const TOLERANCE = 1

export default class extends Controller {
  /** Starts watching the region and measures it at once. */
  connect() {
    this.answer = null
    this.frame = null
    this.schedule = () => this.#schedule()
    if (typeof ResizeObserver !== "undefined") {
      this.resizes = new ResizeObserver(this.schedule)
      this.resizes.observe(this.element)
      const table = this.element.querySelector(":scope > [data-slot='table-container'] > table")
      if (table) this.resizes.observe(table)
    }
    this.element.addEventListener("scroll", this.schedule, { passive: true })
    window.addEventListener("resize", this.schedule)
    this.#measure()
  }

  /** Stops watching and takes back what it wrote. */
  disconnect() {
    if (this.frame != null) cancelAnimationFrame(this.frame)
    this.frame = null
    this.resizes?.disconnect()
    this.element.removeEventListener("scroll", this.schedule)
    window.removeEventListener("resize", this.schedule)
    this.#write({ scrolls: false, start: false, end: false })
    this.answer = null
  }

  /** A morph put the server's attributes back: writes the answer again once it has finished. */
  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => {
      if (this.element.isConnected && this.answer) this.#write(this.answer, true)
    })
  }

  /** Measures on the next frame, once however many signals arrive in this one. */
  #schedule() {
    if (this.frame != null) return
    this.frame = requestAnimationFrame(() => {
      this.frame = null
      this.#measure()
    })
  }

  /** Reads whether the table overflows the region, and which edges hide content. */
  #measure() {
    const region = this.element
    if (!region.isConnected || region.clientWidth === 0) return
    const overflow = region.scrollWidth - region.clientWidth
    const scrolls = overflow > TOLERANCE
    // Right to left, the offset runs from 0 at the start edge to minus the overflow.
    const offset = Math.abs(region.scrollLeft)
    this.#write({
      scrolls,
      start: scrolls && offset > TOLERANCE,
      end: scrolls && overflow - offset > TOLERANCE
    })
  }

  /** Writes the stop and the edge marks for the answer, only when it changes or `force` says so. */
  #write(answer, force = false) {
    const last = this.answer
    if (!force && last && last.scrolls === answer.scrolls && last.start === answer.start && last.end === answer.end) return
    this.answer = answer
    this.#toggle("tabindex", answer.scrolls ? "0" : null)
    this.#toggle("data-scrollable", answer.scrolls ? "" : null)
    this.#toggle("data-scroll-start", answer.start ? "" : null)
    this.#toggle("data-scroll-end", answer.end ? "" : null)
  }

  /** Sets an attribute, or removes it for null, touching it only when it differs. */
  #toggle(name, value) {
    if (value == null) {
      if (this.element.hasAttribute(name)) this.element.removeAttribute(name)
    } else if (this.element.getAttribute(name) !== value) {
      this.element.setAttribute(name, value)
    }
  }
}
