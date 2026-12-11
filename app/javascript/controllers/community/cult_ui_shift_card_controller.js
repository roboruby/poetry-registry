// Shift card: the browser half. The server renders the card at rest
// (data-state="closed") and CSS draws both states from data-state. The
// card opens while a mouse rests on it, after a tap or a click on it, and
// while keyboard focus is inside it; it closes once none of them holds it
// (the mouse leaves, a press lands outside, focus moves out). When it
// changes, each element carrying a data-cult-ui-shift-card-layout-id that
// appears travels, by translate and scale, from where the element with the
// same id was drawn to its own place and size: 0.3 s on a circular ease-in
// going in, 0.45 s on cubic-bezier(0.4, 0, 0.1, 1) coming back. A change
// mid-move starts from where the moving element is drawn. Under reduced
// motion (the visitor's setting, or data-motion="reduce" on <html> unless
// data-motion="full") the card changes at once. A morph puts the server's
// state back, so the card's own is written again.
//
// Adapted from cult-ui's shift-card (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const LAYOUT = "data-cult-ui-shift-card-layout-id"
const ROOT = '[data-slot="cult-ui-shift-card"]'
// 1 - sqrt(1 - t * t), stopped more densely where it steepens.
const CIRC_IN = "linear(0, 0.005 10%, 0.02 20%, 0.046 30%, 0.083 40%, 0.134 50%, 0.2 60%, 0.286 70%, 0.4 80%, 0.473 85%, 0.564 90%, 0.659 94%, 0.757 97%, 0.859 99%, 1)"
const OPENING = { duration: 300, easing: CIRC_IN }
const CLOSING = { duration: 450, easing: "cubic-bezier(0.4, 0, 0.1, 1)" }
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

export default class extends Controller {
  #hovered = false
  #tapped = false
  #focused = false
  #moves = []

  disconnect() {
    this.#stopMoves()
  }

  // The mouse rests on the card.
  enter() {
    this.#hovered = true
    this.#update()
  }

  // The mouse leaves: what it or a click opened closes.
  leave() {
    this.#hovered = false
    this.#tapped = false
    this.#update()
  }

  // A tap or a click on the card opens it.
  tap() {
    this.#tapped = true
    this.#update()
  }

  // Keyboard focus inside the card opens it; a mouse click's focus does not.
  focused(event) {
    if (!event.target.matches?.(":focus-visible")) return
    this.#focused = true
    this.#update()
  }

  // Focus moving out of the card lets it close.
  blurred(event) {
    if (this.element.contains(event.relatedTarget)) return
    this.#focused = false
    this.#update()
  }

  // A press outside the card ends a tap, and a touch's hover with it.
  outside(event) {
    if (this.element.contains(event.target)) return
    this.#tapped = false
    if (event.pointerType !== "mouse") this.#hovered = false
    this.#update()
  }

  // A morph wrote the server's closed state back: write the card's own.
  morphed() {
    const state = this.#open() ? "open" : "closed"
    if (this.element.dataset.state !== state) this.element.dataset.state = state
  }

  #open() {
    return this.#hovered || this.#tapped || this.#focused
  }

  #update() {
    const open = this.#open()
    if (open === (this.element.dataset.state === "open")) return

    const drawn = this.#drawn()
    this.#stopMoves()
    this.element.dataset.state = open ? "open" : "closed"
    if (!this.#reduced()) this.#move(drawn, open ? OPENING : CLOSING)
  }

  /** Each shared element that appeared, from where its partner was drawn. */
  #move(drawn, { duration, easing }) {
    for (const [id, from] of drawn) {
      const element = this.#shared().find((candidate) => candidate.getAttribute(LAYOUT) === id && candidate.getClientRects().length)
      if (!element || element === from.element || typeof element.animate !== "function") continue

      const to = element.getBoundingClientRect()
      if (!to.width || !to.height) continue

      const start = {
        transformOrigin: "0 0",
        translate: `${from.rect.left - to.left}px ${from.rect.top - to.top}px`,
        scale: `${from.rect.width / to.width} ${from.rect.height / to.height}`
      }
      this.#moves.push(element.animate([start, { transformOrigin: "0 0", translate: "0px 0px", scale: "1 1" }], { duration, easing }))
    }
  }

  /** Where each shared element is drawn now, a move still running included. */
  #drawn() {
    const drawn = new Map()
    for (const element of this.#shared()) {
      const rect = element.getBoundingClientRect()
      if (rect.width && rect.height) drawn.set(element.getAttribute(LAYOUT), { element, rect })
    }
    return drawn
  }

  /** This card's shared elements, not those of a card nested in it. */
  #shared() {
    return [...this.element.querySelectorAll(`[${LAYOUT}]`)].filter((element) => element.closest(ROOT) === this.element)
  }

  #stopMoves() {
    for (const move of this.#moves) move.cancel()
    this.#moves = []
  }

  /** The page's motion setting: data-motion on <html> over the media query. */
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
  }
}
