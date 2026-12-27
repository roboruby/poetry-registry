// The conversation map's scroll-spy: finds the thread viewport (the element
// whose DOM id the viewport value names, else the nearest scrollable
// ancestor of the first message_<id> element, else the page itself, whose
// scroll fires on window and whose box is the window's), and on scroll and
// resize (one measure per animation frame, passive listeners) marks the turn
// crossing the reading line active and the turns on screen in view, by
// setting on the merged map's ticks the same attributes and bar classes it
// renders. A tick's click scrolls only that viewport, smoothly, to the turn
// (scrollIntoView would drag every scrollable ancestor) and dispatches
// community--assistant-ui-conversation-map:select with {id}. Placed sticky
// inside the viewport, the rail's box is kept as tall as the viewport, as
// the original sizes it from the viewport's measured height.
//
// Adapted from @assistant-ui/conversation-map (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const TICK = '[data-slot="assistant-ui-elements-conversation-map-tick"]'
const RAIL = '[data-slot="assistant-ui-conversation-map-rail"]'
// A message scrolled to the top lands a fraction of a pixel below it, which
// would otherwise hand the active tick to the turn before.
const TOP_TOLERANCE = 1

// The viewport's box on screen. The page's own scrolling element measures as
// the whole document, so a thread that scrolls the page reads the window's
// box instead.
const frame = (viewport) => {
  if (viewport !== document.scrollingElement) return viewport.getBoundingClientRect()
  const height = viewport.clientHeight
  return { top: 0, bottom: height, height }
}

// The line a message has to cross to count as the one being read: the top of
// the viewport for most of a thread, sliding to the bottom across the final
// screenful so the last screen's turns stay reachable.
const readingLine = (viewport) => {
  const rect = frame(viewport)
  const height = viewport.clientHeight
  if (height <= 0) return rect.top + TOP_TOLERANCE

  const remaining = viewport.scrollHeight - height - viewport.scrollTop
  const descent = Math.min(1, Math.max(0, (height - remaining) / height))
  return rect.top + rect.height * descent + TOP_TOLERANCE
}

const scrollable = (node) => {
  const overflow = getComputedStyle(node).overflowY
  return overflow === "auto" || overflow === "scroll" || overflow === "overlay"
}

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static values = { members: Array, viewport: String, activeBar: String, inViewBar: String, restBar: String }
  static events = ["select"]

  #viewport = null
  // What fires the viewport's scroll: the viewport itself, or window for the page.
  #scroller = null
  #frame = 0
  #observer = null
  #schedule = () => { if (!this.#frame) this.#frame = requestAnimationFrame(() => this.#measure()) }
  #onMorph = (event) => { if (this.element.contains(event.target) || event.target.contains?.(this.element)) this.#attach() }
  #onClick = (event) => this.#select(event)

  connect() {
    document.addEventListener("turbo:morph-element", this.#onMorph)
    // Capture, so the merged map's own scrollIntoView never runs.
    this.element.addEventListener("click", this.#onClick, true)
    this.#attach()
  }

  disconnect() {
    document.removeEventListener("turbo:morph-element", this.#onMorph)
    this.element.removeEventListener("click", this.#onClick, true)
    this.#detach()
  }

  membersValueChanged() { if (this.#viewport) this.#attach() }

  #attach() {
    const viewport = this.#findViewport()
    if (viewport !== this.#viewport) {
      this.#detach()
      this.#viewport = viewport
      if (viewport) {
        this.#scroller = viewport === document.scrollingElement ? window : viewport
        this.#scroller.addEventListener("scroll", this.#schedule, { passive: true })
        if (this.#scroller === window) window.addEventListener("resize", this.#schedule, { passive: true })
        this.#observer = new ResizeObserver(this.#schedule)
        this.#observer.observe(viewport)
      }
    }
    this.#schedule()
  }

  #detach() {
    if (this.#frame) cancelAnimationFrame(this.#frame)
    this.#frame = 0
    this.#scroller?.removeEventListener("scroll", this.#schedule)
    if (this.#scroller === window) window.removeEventListener("resize", this.#schedule)
    this.#scroller = null
    this.#observer?.disconnect()
    this.#observer = null
    this.#viewport = null
  }

  #findViewport() {
    if (this.viewportValue) return document.getElementById(this.viewportValue)
    const [first] = this.membersValue[0] || []
    let node = first === undefined ? null : document.getElementById(`message_${first}`)?.parentElement
    while (node && node !== document.body && !scrollable(node)) node = node.parentElement
    return node && node !== document.body ? node : document.scrollingElement
  }

  #measure() {
    this.#frame = 0
    const viewport = this.#viewport
    if (!viewport) return

    this.#fit(viewport)
    const view = frame(viewport)
    const line = readingLine(viewport)
    let current
    const onScreen = []
    for (const [id, head] of this.membersValue) {
      const element = document.getElementById(`message_${id}`)
      if (!element) continue
      const box = element.getBoundingClientRect()
      if (box.top >= view.bottom) break

      if (box.top <= line) current = head
      if (box.bottom > view.top && !onScreen.includes(head)) onScreen.push(head)
    }
    this.#paint(current ?? this.membersValue[0]?.[1], onScreen)
  }

  // The sticky rail's box takes the viewport's height, and the strip gives
  // back the row gap of a flex or grid thread it sits first in, so the
  // first message stays where it was. A morph puts the server's boxes back
  // without either, and the re-attach measures again.
  #fit(viewport) {
    const rail = this.element.querySelector(RAIL)
    if (!rail) return
    const height = `${viewport.clientHeight}px`
    if (rail.style.height !== height) rail.style.height = height
    const gap = parseFloat(getComputedStyle(this.element.parentElement).rowGap) || 0
    const margin = gap > 0 ? `-${gap}px` : ""
    if (this.element.style.marginBottom !== margin) this.element.style.marginBottom = margin
  }

  // The merged map's server render, re-applied tick by tick.
  #paint(activeId, visibleIds) {
    this.element.querySelectorAll(TICK).forEach((tick) => {
      const id = tick.dataset.entryId
      const active = id === activeId
      const inView = active || visibleIds.includes(id)
      tick.toggleAttribute("data-active", active)
      tick.toggleAttribute("data-in-view", inView)
      if (active) tick.setAttribute("aria-current", "true")
      else tick.removeAttribute("aria-current")
      const bar = tick.firstElementChild
      if (bar) bar.className = active ? this.activeBarValue : inView ? this.inViewBarValue : this.restBarValue
    })
  }

  #select(event) {
    const tick = event.target.closest?.(TICK)
    if (!tick || !this.element.contains(tick)) return
    event.stopPropagation()

    const id = tick.dataset.entryId
    const viewport = this.#viewport
    const element = document.getElementById(`message_${id}`)
    if (viewport && element) {
      const top = element.getBoundingClientRect().top - frame(viewport).top + viewport.scrollTop
      const reduce = reducedMotion()
      viewport.scrollTo({ top, behavior: reduce ? "auto" : "smooth" })
    }
    this.dispatch("select", { detail: { id } })
  }
}
