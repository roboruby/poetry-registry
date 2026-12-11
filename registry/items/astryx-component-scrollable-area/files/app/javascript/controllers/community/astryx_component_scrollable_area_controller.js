// A scroll viewport's keyboard stop and scroll state. The server renders
// the viewport named, as a group or a region. While a requested logical
// axis overflows by more than a pixel, this controller makes the viewport
// a tab stop, records which axes scroll
// (data-scrolls-inline, data-scrolls-block, which the stylesheet reads for
// overscroll containment), and, while nothing overflows and the viewport
// does not keep sticky containment, marks it data-fits so it clips. It
// measures once on connect, then once a frame after the viewport or its
// content box resizes, the content changes, the window resizes, a font or
// an image loads. A hidden or empty viewport is not measured: the last
// answer stands. A morph puts the server's attributes back, so it writes
// again after one.
//
// Adapted from Astryx's ScrollableArea (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the measuring in
// packages/core/src/hooks/useScrollableArea.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"

// The original's tolerance: a pixel of rounding is no overflow.
const TOLERANCE = 1

export default class extends Controller {
  static values = { axis: { type: String, default: "block" }, sticky: { type: String, default: "when_scrollable" } }

  /** Starts watching the viewport and measures it at once. */
  connect() {
    this.answer = { inline: false, block: false }
    this.frame = null
    this.schedule = () => this.#schedule()
    this.watched = new Set()
    if (typeof ResizeObserver !== "undefined") {
      this.resizes = new ResizeObserver(this.schedule)
      this.resizes.observe(this.element)
    }
    this.mutations = new MutationObserver(() => {
      this.#watch()
      this.#schedule()
    })
    this.mutations.observe(this.element, {
      childList: true, subtree: true, characterData: true,
      attributes: true, attributeFilter: ["class", "dir", "hidden", "style"]
    })
    this.#watch()
    window.addEventListener("resize", this.schedule)
    this.element.addEventListener("load", this.schedule, true)
    this.element.addEventListener("transitionend", this.schedule)
    document.fonts?.addEventListener?.("loadingdone", this.schedule)
    this.#measure()
  }

  /** Stops watching and takes back what it wrote. */
  disconnect() {
    if (this.frame != null) cancelAnimationFrame(this.frame)
    this.frame = null
    this.resizes?.disconnect()
    this.mutations.disconnect()
    this.watched.clear()
    window.removeEventListener("resize", this.schedule)
    this.element.removeEventListener("load", this.schedule, true)
    this.element.removeEventListener("transitionend", this.schedule)
    document.fonts?.removeEventListener?.("loadingdone", this.schedule)
    this.#write({ inline: false, block: false }, true)
  }

  /** A morph put the server's attributes back: writes the answer again once it has finished. */
  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => {
      if (this.element.isConnected) this.#write(this.answer, true)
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

  /** Watches the content box's size: the viewport keeps its own while its content grows. */
  #watch() {
    if (!this.resizes) return
    const children = new Set(Array.from(this.element.children).filter((child) => child.tagName !== "STYLE"))
    for (const child of this.watched) {
      if (!children.has(child)) {
        this.resizes.unobserve(child)
        this.watched.delete(child)
      }
    }
    for (const child of children) {
      if (this.watched.has(child)) continue
      this.resizes.observe(child)
      this.watched.add(child)
    }
  }

  /** Reads which requested logical axes overflow; skips a viewport it cannot measure. */
  #measure() {
    const viewport = this.element
    if (!viewport.isConnected || viewport.clientWidth === 0 || viewport.clientHeight === 0) return
    const style = getComputedStyle(viewport)
    if (style.display === "none") return
    const vertical = style.writingMode.startsWith("vertical") || style.writingMode.startsWith("sideways")
    const across = viewport.scrollWidth - viewport.clientWidth > TOLERANCE
    const down = viewport.scrollHeight - viewport.clientHeight > TOLERANCE
    const wants = (axis) => this.axisValue === axis || this.axisValue === "both"
    this.#write({
      inline: wants("inline") && (vertical ? down : across),
      block: wants("block") && (vertical ? across : down)
    })
  }

  /** Writes the stop, the scroll state and the clip for the answer, only what changes, or all of it for `force`. */
  #write(answer, force = false) {
    const overflowing = answer.inline || answer.block
    this.answer = { inline: answer.inline, block: answer.block }
    const signature = [answer.inline, answer.block].join()
    if (!force && signature === this.signature) return
    this.signature = signature
    this.#toggle("tabindex", overflowing ? "0" : null)
    this.#toggle("data-scrolls-inline", answer.inline ? "" : null)
    this.#toggle("data-scrolls-block", answer.block ? "" : null)
    this.#toggle("data-fits", !overflowing && this.stickyValue !== "always" ? "" : null)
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
