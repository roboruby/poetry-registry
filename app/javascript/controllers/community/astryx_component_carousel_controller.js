// The carousel's edges. It follows the row's scroll, its size and its
// items' sizes, and publishes where the row can go: data-fade on the root
// (start, end or both, for the edge fades), each pill inert or not, and
// the viewport a tab stop only while the row overflows. With looping both
// pills stay while the row overflows. Each write happens only when its
// value changes, and a morph that puts the server's state back is
// measured again.
//
// A press scrolls about a view (the view less half the first item, never
// less than one item); under snap it lands on the stop nearest that step,
// at least one stop on; with looping a press past an edge goes to the
// other end. Shift with the wheel scrolls the row while it overflows. A
// pill that hides while it holds the focus hands it to the viewport.
//
// Adapted from Astryx's Carousel (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx, packages/core/src/Carousel/Carousel.tsx
// at v0.7.22, with its edge measure from hooks/useScrollOverflow.ts and the
// snap stops from SnapPaging/snapPagingValue.ts.
import { Controller } from "@hotwired/stimulus"

// How far past an edge the row must be before that edge counts (px).
const TOLERANCE = 1

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["start", "end"]
  static values = { looping: Boolean, snap: Boolean }

  #viewport = null
  #observer = null
  #frame = 0
  #settle = 0
  #overflow = false
  #edges = { start: false, end: false }
  #wheelOn = false
  #onScroll = () => this.#schedule()
  #onWheel = (event) => this.#wheel(event)

  /** Finds the viewport, follows it, and measures before the first paint. */
  connect() {
    this.#viewport = this.element.querySelector(':scope > [data-slot="carousel"] > [data-slot="carousel-content"]')
    if (!this.#viewport) return

    this.#viewport.addEventListener("scroll", this.#onScroll, { passive: true })
    if (typeof ResizeObserver === "function") {
      this.#observer = new ResizeObserver(() => this.#schedule())
      this.#observer.observe(this.#viewport)
      if (this.#viewport.firstElementChild) this.#observer.observe(this.#viewport.firstElementChild)
    }
    this.#measure()
    this.#settleSoon()
  }

  /** Stops following the row. */
  disconnect() {
    this.#viewport?.removeEventListener("scroll", this.#onScroll)
    this.#listenWheel(false)
    this.#observer?.disconnect()
    this.#observer = null
    cancelAnimationFrame(this.#frame)
    cancelAnimationFrame(this.#settle)
    this.#frame = 0
    this.#settle = 0
  }

  /** A morph put the server's state back: measures again once it has finished. */
  morphed() {
    queueMicrotask(() => {
      this.#measure()
      this.#settleSoon()
    })
  }

  /** The start pill's click: about a view back. */
  previous() {
    this.#step(-1)
  }

  /** The end pill's click: about a view on. */
  next() {
    this.#step(1)
  }

  // The pills fade from the frame after the measured state has painted, so
  // they take it at once.
  #settleSoon() {
    if (this.#settle || this.element.hasAttribute("data-settled")) return

    this.#settle = requestAnimationFrame(() => {
      this.#settle = requestAnimationFrame(() => {
        this.#settle = 0
        this.element.setAttribute("data-settled", "")
      })
    })
  }

  #schedule() {
    if (this.#frame) return

    this.#frame = requestAnimationFrame(() => {
      this.#frame = 0
      this.#measure()
    })
  }

  // Reads where the row is, then writes what changed.
  #measure() {
    const viewport = this.#viewport
    if (!viewport) return

    const offset = Math.abs(viewport.scrollLeft)
    const travel = viewport.scrollWidth - viewport.clientWidth
    this.#overflow = travel > TOLERANCE
    this.#edges = { start: offset > TOLERANCE, end: offset < travel - TOLERANCE }
    this.#apply()
  }

  #apply() {
    const wraps = this.loopingValue && this.#overflow
    const start = wraps || this.#edges.start
    const end = wraps || this.#edges.end
    const fade = wraps || (start && end) ? "both" : start ? "start" : end ? "end" : null

    write(this.element, "data-fade", fade)
    write(this.#viewport, "tabindex", this.#overflow ? "0" : "-1")
    if (this.hasStartTarget) this.#show(this.startTarget, start)
    if (this.hasEndTarget) this.#show(this.endTarget, end)
    this.#listenWheel(this.#overflow)
  }

  // Shows or hides a pill. One that hides while it holds the focus hands
  // it to the viewport, which takes it even out of the tab order.
  #show(pill, shown) {
    if (pill.inert === !shown) return

    const focused = !shown && pill.contains(document.activeElement)
    pill.inert = !shown
    if (focused) this.#viewport.focus({ preventScroll: true })
  }

  #step(direction) {
    const viewport = this.#viewport
    if (!viewport) return

    this.#measure()
    const behavior = reducedMotion() ? "auto" : "smooth"
    const sign = isRtl(viewport) ? -1 : 1
    if (this.loopingValue && this.#overflow && (direction === 1 ? !this.#edges.end : !this.#edges.start)) {
      // Past the edge: overshoot by the whole row and let the browser stop
      // at the other end.
      viewport.scrollBy({ left: sign * -direction * viewport.scrollWidth, behavior })
      return
    }

    const first = viewport.querySelector('[data-slot="carousel-item"]')
    const itemWidth = first ? first.offsetWidth : 0
    const amount = Math.max(viewport.clientWidth - itemWidth * 0.5, itemWidth)
    if (this.snapValue) {
      const at = Math.abs(viewport.scrollLeft)
      const travel = Math.max(0, viewport.scrollWidth - viewport.clientWidth)
      viewport.scrollTo({ left: sign * pageStop(viewport, at, travel, direction, amount), behavior })
      return
    }
    viewport.scrollBy({ left: sign * direction * amount, behavior })
  }

  #listenWheel(on) {
    if (on === this.#wheelOn) return

    this.#wheelOn = on
    if (on) this.#viewport.addEventListener("wheel", this.#onWheel, { passive: false })
    else this.#viewport?.removeEventListener("wheel", this.#onWheel)
  }

  // A mouse wheel gives only deltaY; with Shift held it scrolls the row by
  // the notch, once. It reads no style or layout.
  #wheel(event) {
    if (event.defaultPrevented || !event.shiftKey || event.deltaY === 0 || event.deltaX !== 0) return

    event.preventDefault()
    this.#viewport.scrollBy({ left: event.deltaY, behavior: "auto" })
  }
}

/** Sets or removes an attribute, only when it differs from what is there. */
function write(element, name, value) {
  if (value === null) {
    if (element.hasAttribute(name)) element.removeAttribute(name)
  } else if (element.getAttribute(name) !== value) {
    element.setAttribute(name, value)
  }
}

function isRtl(element) {
  return getComputedStyle(element).direction === "rtl"
}

/**
 * Where a press under snap goes from offset `at`: the stop nearest `amount`
 * on, and at least one stop on.
 */
function pageStop(viewport, at, travel, direction, amount) {
  const stops = snapStops(viewport, at, travel)
  const target = at + direction * amount
  const nearest = stops.reduce((best, stop) => (Math.abs(stop - target) < Math.abs(best - target) ? stop : best), stops[0])
  if (direction === 1 && nearest <= at + 0.5) return stops.find((stop) => stop > at + 0.5) ?? nearest
  if (direction === -1 && nearest >= at - 0.5) return [...stops].reverse().find((stop) => stop < at - 0.5) ?? nearest
  return nearest
}

/**
 * The row's stops, one per page: each item's start less its snap margin,
 * from the row's start, within the row's travel. Stops closer than half a
 * pixel are one stop, and a stop within half its preceding step of the end
 * gives way to the end.
 */
function snapStops(viewport, at, travel) {
  const rtl = isRtl(viewport)
  const box = viewport.getBoundingClientRect()
  const border = rtl ? viewport.offsetWidth - viewport.clientWidth - viewport.clientLeft : viewport.clientLeft
  const stops = []
  for (const item of viewport.querySelectorAll('[data-slot="carousel-item"]')) {
    const rect = item.getBoundingClientRect()
    const style = getComputedStyle(item)
    const margin = Number.parseFloat(rtl ? style.scrollMarginRight : style.scrollMarginLeft) || 0
    const fromEdge = rtl ? box.right - rect.right : rect.left - box.left
    const stop = Math.min(Math.max(fromEdge - border + at - margin, 0), travel)
    if (stops.length === 0 || stop > stops[stops.length - 1] + 0.5) stops.push(stop)
  }
  const n = stops.length
  if (n >= 3 && stops[n - 1] >= travel - 0.5 && stops[n - 1] - stops[n - 2] < (stops[n - 2] - stops[n - 3]) / 2) {
    stops.splice(n - 2, 1)
  }
  return n > 0 ? stops : [0]
}
