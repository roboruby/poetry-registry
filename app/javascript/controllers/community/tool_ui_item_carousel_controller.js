// The item carousel's edge buttons: each shows while there is more to
// scroll its way (re-measured on scroll and resize) and pages the row to
// the next snap point, one card at a time below 640px and about four
// fifths of the view above, with a smooth scroll unless motion is
// reduced. Cards and action buttons dispatch
// community--tool-ui-item-carousel:item { itemId } and
// :action { itemId, actionId } for the host to act on.
//
// Adapted from tool-ui's item-carousel (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const EDGE_THRESHOLD_PX = 8
const SNAP_EPSILON_PX = 5
const PAGE_SCROLL_RATIO = 0.8
const PAGE_SCROLL_BREAKPOINT_PX = 640
const PENDING_MS = 500

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["viewport", "item", "previous", "next"]

  connect() {
    this.edges = { left: false, right: false }
    this.pending = null
    this.frame = null
    this.schedule = () => {
      if (this.frame !== null) cancelAnimationFrame(this.frame)
      this.frame = requestAnimationFrame(() => {
        this.frame = null
        this.#measure()
      })
    }
    this.morphed = () => queueMicrotask(() => this.#reflect())
    this.element.addEventListener("turbo:morph-element", this.morphed)
    if (this.hasViewportTarget && typeof ResizeObserver !== "undefined") {
      this.resizer = new ResizeObserver(this.schedule)
      this.resizer.observe(this.viewportTarget)
    }
    this.schedule()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.morphed)
    this.resizer?.disconnect()
    if (this.frame !== null) cancelAnimationFrame(this.frame)
  }

  scrolled() {
    this.schedule()
  }

  previous() {
    this.#page(-1)
  }

  next() {
    this.#page(1)
  }

  open(event) {
    this.dispatch("item", { detail: { itemId: String(event.params.itemId) } })
  }

  act(event) {
    this.dispatch("action", { detail: { itemId: String(event.params.itemId), actionId: String(event.params.actionId) } })
  }

  #page(direction) {
    if (!this.hasViewportTarget || this.itemTargets.length === 0) return

    const viewport = this.viewportTarget
    const padding = Number.parseFloat(getComputedStyle(viewport).scrollPaddingLeft) || 0
    const items = this.itemTargets
    const snaps = items.map((item) => Math.max(0, item.offsetLeft - padding))
    const scrollLeft = Math.round(viewport.scrollLeft)

    let current = snaps.length - 1
    if (this.pending && performance.now() < this.pending.until) {
      current = Math.min(this.pending.index, snaps.length - 1)
    } else {
      for (let i = 0; i < snaps.length; i++) {
        if (Math.abs(snaps[i] - scrollLeft) < SNAP_EPSILON_PX) { current = i; break }
        if (snaps[i] > scrollLeft) { current = Math.max(0, i - 1); break }
      }
    }

    const step = items.length > 1 ? items[1].offsetLeft - items[0].offsetLeft : 0
    const safeStep = step > 0 ? step : items[0].offsetWidth || 1
    const pageStep = viewport.clientWidth >= PAGE_SCROLL_BREAKPOINT_PX
      ? Math.max(1, Math.floor((viewport.clientWidth * PAGE_SCROLL_RATIO) / safeStep))
      : 1
    const target = Math.min(Math.max(current + direction * pageStep, 0), items.length - 1)

    this.pending = { index: target, until: performance.now() + PENDING_MS }
    if (Math.abs(snaps[target] - viewport.scrollLeft) <= 1) return

    const reduced = reducedMotion()
    viewport.scrollTo({ left: snaps[target], behavior: reduced ? "auto" : "smooth" })
  }

  #measure() {
    if (!this.hasViewportTarget) return

    const viewport = this.viewportTarget
    const scrollLeft = Math.round(viewport.scrollLeft)
    const max = Math.max(0, Math.round(viewport.scrollWidth - viewport.clientWidth))
    this.edges = { left: scrollLeft > EDGE_THRESHOLD_PX, right: scrollLeft < max - EDGE_THRESHOLD_PX }
    this.#reflect()
  }

  // Writes each button's state from the controller's own, so a Turbo morph
  // cannot put the server's hidden buttons back.
  #reflect() {
    if (this.hasPreviousTarget) this.#show(this.previousTarget, this.edges.left)
    if (this.hasNextTarget) this.#show(this.nextTarget, this.edges.right)
  }

  #show(button, visible) {
    button.toggleAttribute("data-visible", visible)
    button.tabIndex = visible ? 0 : -1
    button.setAttribute("aria-hidden", visible ? "false" : "true")
  }
}
