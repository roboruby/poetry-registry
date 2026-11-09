// The conversation map's browser work: one tab stop over the ticks (the
// focused tick, else the active one, else the first), Arrow Up/Down, Home
// and End between ticks, the tick's hover card on keyboard focus (pointer
// hover rides the hover card's own 120 ms / 80 ms timers), and a click that
// scrolls #message_<id> into view and dispatches
// community--assistant-ui-elements-conversation-map:select with the id.
//
// Adapted from @assistant-ui/elements-conversation-map (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const TICK = '[data-slot="assistant-ui-elements-conversation-map-tick"]'
const CARD = '[data-slot="hover-card"]'
const OPEN_VALUE = "data-poetry--core--hover-card-open-value"
const KEYS = { ArrowUp: -1, ArrowDown: 1 }

export default class extends Controller {
  static events = ["select"]

  #focusedId = null
  #onMorph = (event) => { if (event.target === this.element) this.#applyTabStop() }
  // The original shares one card across the ticks: when one opens (by
  // pointer or focus), every other tick's card closes.
  #onOpen = (event) => {
    this.element.querySelectorAll(CARD).forEach((card) => {
      if (card !== event.target && card.getAttribute(OPEN_VALUE) === "true") card.setAttribute(OPEN_VALUE, "false")
    })
  }

  connect() {
    document.addEventListener("turbo:morph-element", this.#onMorph)
    this.element.addEventListener("poetry:hover-card:open", this.#onOpen)
    this.#applyTabStop()
  }

  disconnect() {
    document.removeEventListener("turbo:morph-element", this.#onMorph)
    this.element.removeEventListener("poetry:hover-card:open", this.#onOpen)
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

  focusIn(event) {
    const tick = event.target.closest?.(TICK)
    if (!tick) return

    this.#focusedId = tick.dataset.entryId
    this.#applyTabStop()
    if (tick.matches(":focus-visible")) this.#setOpen(tick, true)
  }

  focusOut(event) {
    const tick = event.target.closest?.(TICK)
    if (tick) this.#setOpen(tick, false)
  }

  select(event) {
    const tick = event.target.closest?.(TICK)
    if (!tick) return

    const id = tick.dataset.entryId
    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches
    document.getElementById(`message_${id}`)?.scrollIntoView({ behavior: reduce ? "auto" : "smooth", block: "start" })
    this.dispatch("select", { detail: { id } })
  }

  #ticks() {
    return Array.from(this.element.querySelectorAll(TICK))
  }

  #applyTabStop() {
    const ticks = this.#ticks()
    if (!ticks.length) return

    let stop = ticks.findIndex((tick) => tick.dataset.entryId === this.#focusedId)
    if (stop === -1) stop = ticks.findIndex((tick) => tick.hasAttribute("data-active"))
    if (stop === -1) stop = 0
    ticks.forEach((tick, index) => tick.setAttribute("tabindex", index === stop ? "0" : "-1"))
  }

  #setOpen(tick, open) {
    tick.closest(CARD)?.setAttribute(OPEN_VALUE, open ? "true" : "false")
  }
}
