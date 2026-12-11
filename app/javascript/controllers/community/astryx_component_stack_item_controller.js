// A layout part's scroll region. The server renders the region with the
// host's role and name only; while it may scroll and its content overflows
// it on either axis by more than a pixel, this controller makes it a
// keyboard stop when nothing inside it takes focus, and, unless the host
// gave it a role, a group named by its label value ("Content" by default).
// When the content fits again, what it wrote goes. It measures once on
// connect, then once a frame after the region or one of its children
// resizes, the content changes, the window resizes or something inside
// loads. A hidden or empty region is not measured: the last answer stands.
// A morph puts the server's attributes back, so it writes again after one.
//
// Adapted from Astryx's StackItem (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the scroll
// region in packages/core/src/hooks/useScrollRegionProps.ts and
// AppShell/observeMainOverflow.ts and hooks/StackItemScrollRegion.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const FOCUSABLE = [
  "a[href]", "area[href]", "button:not([disabled])", "input:not([disabled]):not([type=\"hidden\"])",
  "select:not([disabled])", "textarea:not([disabled])", "iframe", "audio[controls]", "video[controls]",
  "summary", "[contenteditable]:not([contenteditable=\"false\"])", "[tabindex]:not([tabindex=\"-1\"])"
].join(", ")
const SCROLLS = ["auto", "scroll", "overlay"]
// The original's SCROLL_OVERFLOW_TOLERANCE: a pixel of rounding is no overflow.
const TOLERANCE = 1

export default class extends Controller {
  static values = { label: String, group: Boolean }

  /** Starts watching the region and measures it at once. */
  connect() {
    this.overflowing = false
    this.stopped = false
    this.frame = null
    this.schedule = () => this.#schedule()
    this.watched = new Set()
    if (typeof ResizeObserver !== "undefined") {
      this.resizes = new ResizeObserver(this.schedule)
      this.resizes.observe(this.element)
    }
    this.mutations = new MutationObserver(() => {
      this.#watchChildren()
      this.#schedule()
    })
    this.mutations.observe(this.element, {
      childList: true, subtree: true, characterData: true,
      attributes: true, attributeFilter: ["class", "dir", "hidden", "style"]
    })
    this.#watchChildren()
    window.addEventListener("resize", this.schedule)
    this.element.addEventListener("load", this.schedule, true)
    this.element.addEventListener("transitionend", this.schedule)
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
    this.#write(false)
  }

  /** A morph put the server's attributes back: writes the answer again once it has finished. */
  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => {
      if (this.element.isConnected) this.#write(this.overflowing, true)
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

  /** Watches each direct child's size: the region keeps its own while its content grows. */
  #watchChildren() {
    if (!this.resizes) return
    const children = new Set(this.element.children)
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

  /** Writes whether the content overflows the region on an axis that scrolls; skips a region it cannot measure. */
  #measure() {
    const region = this.element
    if (!region.isConnected || region.clientWidth === 0 || region.clientHeight === 0) return
    const style = getComputedStyle(region)
    if (style.display === "none") return
    const across = SCROLLS.includes(style.overflowX) && region.scrollWidth - region.clientWidth > TOLERANCE
    const down = SCROLLS.includes(style.overflowY) && region.scrollHeight - region.clientHeight > TOLERANCE
    this.#write(across || down)
  }

  /** Writes the region's stop, role and name for the answer, only when it changes or `force` says so. */
  #write(overflowing, force = false) {
    const focusable = overflowing && this.element.querySelector(FOCUSABLE) != null
    const stop = overflowing && !focusable
    if (!force && overflowing === this.overflowing && stop === this.stopped) return
    this.overflowing = overflowing
    this.stopped = stop
    this.#toggle("tabindex", stop ? "0" : null)
    if (!this.groupValue) return
    this.#toggle("role", overflowing ? "group" : null)
    this.#toggle("aria-label", overflowing ? this.labelValue : null)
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
