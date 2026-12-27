// The conversation map's browser work: one tab stop over the ticks (the
// focused tick, else the active one, else the first), Arrow Up/Down, Home
// and End between ticks, the rail's one hover card, and a click that
// scrolls #message_<id> into view and dispatches
// community--assistant-ui-elements-conversation-map:select with the id.
//
// The card is a Poetry hover card whose trigger is the stack of ticks, so
// pointer hover rides the hover card's own 120 ms / 80 ms timers. This
// controller points the card at the tick under the pointer or focus (the
// popper's setAnchorElement), writes that turn's title and preview into
// it, and opens it for keyboard focus through the hover card's open value.
// Between ticks the card stays open: it hops, with new words.
//
// Adapted from @assistant-ui/elements-conversation-map (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const TICK = '[data-slot="assistant-ui-elements-conversation-map-tick"]'
const CARD = '[data-slot="assistant-ui-elements-conversation-map-card"]'
const TITLE = '[data-slot="assistant-ui-elements-conversation-map-card-title"]'
const PREVIEW = '[data-slot="assistant-ui-elements-conversation-map-card-preview"]'
const HOVER_CARD = '[data-slot="hover-card"]'
const PANEL = '[data-slot="hover-card-content"]'
const OPEN_VALUE = "data-poetry--core--hover-card-open-value"
const OPEN_DELAY_VALUE = "data-poetry--core--hover-card-open-delay-value"
const POPPER = "poetry--core--popper"
const KEYS = { ArrowUp: -1, ArrowDown: 1 }

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static events = ["select"]

  #focusedId = null
  // The card's node is kept: while open it is portaled out of the rail.
  #card = null
  // The tick the card stands beside.
  #shown = null
  #focusTimer = null
  // After a morph of the rail, once the controllers it brought have connected.
  #onMorph = (event) => { if (event.target === this.element) queueMicrotask(() => this.#afterMorph()) }

  connect() {
    document.addEventListener("turbo:morph-element", this.#onMorph)
    this.#cardNode()
    this.#applyTabStop()
  }

  disconnect() {
    document.removeEventListener("turbo:morph-element", this.#onMorph)
    clearTimeout(this.#focusTimer)
    this.#card = this.#shown = null
  }

  keydown(event) {
    const ticks = this.#ticks()
    const current = ticks.indexOf(event.target)
    if (current === -1) return

    let next
    if (event.key in KEYS) next = current + KEYS[event.key]
    else if (event.key === "Home") next = 0
    else if (event.key === "End") next = ticks.length - 1
    else return

    event.preventDefault()
    ticks[Math.min(Math.max(next, 0), ticks.length - 1)]?.focus()
  }

  pointerOver(event) {
    this.#show(this.#tickAt(event.target))
  }

  // Keyboard focus, as the original: a card that is up moves to the tick
  // at once; one that is not waits out the hover card's open delay.
  focusIn(event) {
    const tick = this.#tickAt(event.target)
    if (!tick) return

    this.#focusedId = tick.dataset.entryId
    this.#applyTabStop()
    if (!tick.matches(":focus-visible")) return

    clearTimeout(this.#focusTimer)
    if (this.#isOpen()) return this.#show(tick)

    this.#focusTimer = setTimeout(() => {
      if (document.activeElement !== tick) return

      this.#show(tick)
      this.#setOpen(true)
    }, Number(this.#hoverCard()?.getAttribute(OPEN_DELAY_VALUE)) || 0)
  }

  // Focus that moves to another tick keeps the card; focus that leaves the
  // ticks closes it.
  focusOut(event) {
    if (!this.#tickAt(event.target) || this.#tickAt(event.relatedTarget)) return

    clearTimeout(this.#focusTimer)
    this.#setOpen(false)
  }

  // A press on a tick is not a press outside the card: as in the original,
  // the card stays up through a click. The hover card's dismissal layer
  // asks first (its interact-outside event), and this says no.
  pressOutside(event) {
    if (this.#tickAt(event.detail?.originalEvent?.target)) event.preventDefault()
  }

  select(event) {
    const tick = this.#tickAt(event.target)
    if (!tick) return

    const id = tick.dataset.entryId
    const reduce = reducedMotion()
    document.getElementById(`message_${id}`)?.scrollIntoView({ behavior: reduce ? "auto" : "smooth", block: "start" })
    this.dispatch("select", { detail: { id } })
  }

  #ticks() {
    return Array.from(this.element.querySelectorAll(TICK))
  }

  #tickAt(node) {
    const tick = node instanceof Element ? node.closest(TICK) : null
    return tick && this.element.contains(tick) ? tick : null
  }

  #applyTabStop() {
    const ticks = this.#ticks()
    if (!ticks.length) return

    let stop = ticks.findIndex((tick) => tick.dataset.entryId === this.#focusedId)
    if (stop === -1) stop = ticks.findIndex((tick) => tick.hasAttribute("data-active"))
    if (stop === -1) stop = 0
    ticks.forEach((tick, index) => tick.setAttribute("tabindex", index === stop ? "0" : "-1"))
  }

  // Moves the card to a tick: that turn's words, and the tick as what the
  // popper floats against from now on.
  #show(tick) {
    if (!tick || tick === this.#shown) return

    const popper = this.application.getControllerForElementAndIdentifier(this.#hoverCard(), POPPER)
    const card = this.#cardNode()
    if (!popper || !card) return

    this.#shown = tick
    const title = card.querySelector(TITLE)
    const preview = card.querySelector(PREVIEW)
    if (title) title.textContent = tick.getAttribute("aria-label") ?? ""
    if (preview) preview.textContent = tick.dataset.preview ?? ""
    popper.setAnchorElement(tick)
  }

  // The card's node, looked for again once the one kept has left the page.
  // A rail may hold none (one copied while its card was open, the card
  // portaled out of it): nothing is shown there.
  #cardNode() {
    if (!this.#card?.isConnected) this.#card = this.element.querySelector(CARD)
    return this.#card
  }

  #hoverCard() {
    return this.element.querySelector(HOVER_CARD)
  }

  #isOpen() {
    return this.#hoverCard()?.getAttribute(OPEN_VALUE) === "true"
  }

  #setOpen(open) {
    this.#hoverCard()?.setAttribute(OPEN_VALUE, open ? "true" : "false")
  }

  // A morph puts the server's words back in the card and may bring new
  // ticks, so the card is pointed again at the tick of the turn it showed.
  // A morph that lands while the card is open closes it for the hover
  // card (the server renders it closed), brings a second, closed card into
  // the rail and leaves the open one where it was portaled, out of the
  // hover card's reach: that one is taken away, and the new one opened in
  // its place when the turn is still there.
  #afterMorph() {
    this.#applyTabStop()
    const id = this.#shown?.dataset.entryId
    const before = this.#card
    this.#card = this.element.querySelector(CARD) ?? before
    this.#shown = null
    const left = before === this.#card ? null : before?.closest(PANEL)
    left?.remove()
    const tick = id == null ? null : this.#ticks().find((candidate) => candidate.dataset.entryId === id)
    if (!tick) return

    this.#show(tick)
    if (left?.hasAttribute("data-open")) this.#setOpen(true)
  }
}
