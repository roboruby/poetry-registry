// Deck: a stack of cards swiped away one at a time. The server renders the
// card at the index on top, the next ones beneath it (each smaller by the
// scale step and 4px lower, up to stackSize cards), and the cards before the
// index gone.
//
// Dragging the top card moves it sideways at 0.35 of the pointer's travel,
// grows it to 1.05, tilts it with its offset (25 degrees at 200px) and fades
// it from the threshold to nothing at 200px. All of that is CSS read from
// one number the controller writes, --kibo-ui-deck-x, so a spring or a tween
// of that number moves the whole pose. Released with the pointer more than
// threshold pixels from where it started, the card flies 500px off that side
// in 0.3s while the next card rises to full size, and the deck dispatches
// :swipe with { index, direction } at once and :change with { index } when
// the next card is on top; short of that, it springs home. ArrowLeft and
// ArrowRight on the focused deck swipe the top card the same way.
//
// The index is a value: a script that writes it plays the top card's exit
// toward the direction value (animate) and then shows that index, with no
// event, as the original's controlled index does. A button anywhere on the
// page that names the deck (data-kibo-ui-deck-for: its id) is its "next"
// control, toward its data-kibo-ui-deck-direction, and is disabled once no
// card is left; an element naming it with data-kibo-ui-deck-show="index" or
// "direction" shows that value.
//
// Adapted from Kibo UI's deck (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useDrag } from "@poetry/motion/behaviors/drag"
import { useAnimate } from "@poetry/motion/behaviors/animate"

const FOR = "data-kibo-ui-deck-for"
const SHOW = "data-kibo-ui-deck-show"
const TOWARD = "data-kibo-ui-deck-direction"
const X = "--kibo-ui-deck-x"
// The share of the pointer's travel the card moves: the original holds the
// card to its origin with an elastic pull.
const ELASTIC = 0.35
// Where the tilt is at its most and the fade at nothing; how far a card flies.
const REACH = 200
const AWAY = 500
const EXIT_MS = 300

export default class extends Controller {
  static targets = ["cards", "card", "empty"]
  static events = ["swipe", "change"]

  static values = {
    // The card on top, counting from 0; the number of cards is the empty deck.
    index: Number,
    // Pixels of pointer travel past which a released card is swiped away.
    threshold: { type: Number, default: 150 },
    // How many cards show, the top one included.
    stackSize: { type: Number, default: 3 },
    // How much smaller each card beneath is than the one above it.
    scale: { type: Number, default: 0.05 },
    // The cards' perspective, in pixels.
    perspective: { type: Number, default: 1000 },
    // Whether an index set from outside plays the top card's exit first.
    animate: { type: Boolean, default: true },
    // Which way that exit goes: "left" or "right".
    direction: { type: String, default: "left" }
  }

  #booted = false
  // The index the controller holds, and the one the cards show (they differ
  // while a card leaves).
  #index = 0
  #shown = 0
  #leaving = null
  #home = null
  #origin = 0
  #pose = 0

  connect() {
    const scope = scopeOf(this)
    this.#index = this.#clamp(this.indexValue)
    this.#shown = this.#index
    this.#tune()
    for (const card of this.cardTargets) {
      scope.listen(card, "pointerdown", (event) => this.#grab(event, card))
      useDrag(this, card, {
        axis: "x",
        onMove: ({ x }) => this.#move(card, x),
        onEnd: ({ x }) => this.#release(card, x)
      })
    }
    scope.listen(document, "click", (event) => this.#control(event))
    scope.listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    this.#booted = true
    this.#mark()
    this.#publish()
  }

  disconnect() {
    this.#booted = false
    this.#leaving = null
    this.#home = null
    teardown(this)
  }

  // ArrowLeft and ArrowRight on the focused deck swipe the top card.
  key(event) {
    if (event.target !== this.element) return
    const direction = { ArrowLeft: "left", ArrowRight: "right" }[event.key]
    if (!direction) return
    event.preventDefault()
    this.#swipe(direction, 0)
  }

  // A script or a morph wrote the index: play the exit toward the direction
  // value, then show it. A change the controller made itself is already shown.
  indexValueChanged(value) {
    if (!this.#booted) return
    const index = this.#clamp(value)
    if (index === this.#index) return
    this.#index = index
    this.#publish()
    this.#follow()
  }

  directionValueChanged() {
    if (this.#booted) this.#publish()
  }

  // The option values the stylesheet reads: the scale step, the fade's
  // length past the threshold, and the perspective.
  #tune() {
    this.element.style.setProperty("--kibo-ui-deck-step", String(this.scaleValue))
    this.element.style.setProperty("--kibo-ui-deck-fade", String(Math.max(REACH - this.thresholdValue, 1)))
    if (this.hasCardsTarget) this.cardsTarget.style.setProperty("--kibo-ui-deck-perspective", `${this.perspectiveValue}px`)
  }

  // A press on the top card stops a spring home where it is, so the drag
  // takes the card from there. The stopped animation clears its property
  // once more after the engine's next frame, so the pose is put back then.
  #grab(event, card) {
    if (event.button !== 0 || card !== this.#top() || this.#leaving) return
    this.#origin = Number.parseFloat(card.style.getPropertyValue(X)) || 0
    this.#pose = this.#origin
    if (!this.#home) return
    this.#home.stop()
    this.#home = null
    card.style.setProperty(X, String(this.#pose))
    requestAnimationFrame(() => {
      if (card.hasAttribute("data-dragging") && card.style.getPropertyValue(X) === "") card.style.setProperty(X, String(this.#pose))
    })
  }

  #move(card, pointer) {
    if (card !== this.#top() || this.#leaving) return
    this.#pose = this.#origin + pointer * ELASTIC
    card.style.setProperty(X, String(this.#pose))
  }

  // Past the threshold the card is swiped toward the pointer; short of it, it
  // springs home. The drag's own spring is never used: the card's pose is X.
  #release(card, pointer) {
    for (const name of ["--motion-drag-x", "--motion-drag-y", "translate"]) card.style.removeProperty(name)
    if (card !== this.#top() || this.#leaving) return true
    const from = this.#origin + pointer * ELASTIC
    this.#origin = 0
    if (Math.abs(pointer) > this.thresholdValue) {
      this.#swipe(pointer > 0 ? "right" : "left", from)
      return true
    }
    if (!from) {
      card.style.removeProperty(X)
      return true
    }
    const home = useAnimate(this, card, { [X]: [from, 0] }, { spring: "kibo-ui-deck" })
    this.#home = home
    home.finished.then(() => {
      if (this.#home !== home) return
      this.#home = null
      card.style.removeProperty(X)
    })
    return true
  }

  // A person's swipe: say so, send the top card off, then put the next one
  // on top and say that too.
  async #swipe(direction, from) {
    const card = this.#top()
    if (!card || this.#leaving) return
    const index = this.#shown
    this.dispatch("swipe", { detail: { index, direction } })
    this.#index = index + 1
    await this.#leave(card, direction, from)
    if (!this.#booted) return
    this.#settle()
    this.dispatch("change", { detail: { index: this.#index } })
  }

  // The index moved from outside: the top card leaves toward the direction
  // value first when it may, then the cards show the index.
  async #follow() {
    if (this.#leaving) return
    const card = this.#top()
    if (card && this.animateValue) await this.#leave(card, this.directionValue === "right" ? "right" : "left", 0)
    if (!this.#booted) return
    this.#settle()
  }

  // Flies the card 500px off toward direction while the card beneath it
  // rises to full size.
  async #leave(card, direction, from) {
    this.#home?.stop()
    this.#home = null
    const next = this.#visible()[1]
    const leaving = (this.#leaving = { card })
    card.setAttribute("data-leaving", direction)
    next?.setAttribute("data-rising", "")
    const away = direction === "right" ? AWAY : -AWAY
    await useAnimate(this, card, { [X]: [from, away] }, { duration: EXIT_MS, easing: "kibo-ui-deck" }).finished
    if (this.#leaving !== leaving) return
    card.removeAttribute("data-leaving")
    card.style.removeProperty(X)
  }

  // Shows the held index: everything before it gone, the stack after it.
  #settle() {
    this.#leaving = null
    this.#shown = this.#index
    if (this.indexValue !== this.#index) this.indexValue = this.#index
    this.#mark()
    this.#publish()
  }

  // Each card's place from the shown index: gone before it, a depth within
  // the stack, hidden past it; the top card marked, the rest hidden from
  // assistive technology, and the deck marked empty when nothing is left.
  #mark() {
    const size = Math.max(Math.round(this.stackSizeValue) || 1, 1)
    this.cardTargets.forEach((card, position) => {
      const depth = position - this.#shown
      const shown = depth >= 0 && depth < size
      if (card.hidden === shown) card.hidden = !shown
      card.removeAttribute("data-rising")
      if (!shown) {
        for (const name of ["data-top", "data-depth", "aria-hidden"]) card.removeAttribute(name)
        card.style.removeProperty("--kibo-ui-deck-depth")
        return
      }
      this.#write(card, "data-depth", String(depth))
      card.style.setProperty("--kibo-ui-deck-depth", String(depth))
      card.toggleAttribute("data-top", depth === 0)
      if (depth === 0) card.removeAttribute("aria-hidden")
      else this.#write(card, "aria-hidden", "true")
    })
    const empty = this.#shown >= this.cardTargets.length
    this.element.toggleAttribute("data-empty", empty)
    if (this.hasEmptyTarget) {
      if (empty) this.emptyTarget.removeAttribute("aria-hidden")
      else this.#write(this.emptyTarget, "aria-hidden", "true")
    }
  }

  // A click on a button that names this deck: the next card, toward the
  // button's direction, as the index set from outside.
  #control(event) {
    const id = this.element.id
    const control = id && event.target.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id || control.hasAttribute(SHOW)) return
    if (control.disabled || this.#index >= this.cardTargets.length) return
    const toward = control.getAttribute(TOWARD)
    if (toward === "left" || toward === "right") this.directionValue = toward
    this.indexValue = this.#index + 1
  }

  // Writes the index and the direction into every element that shows them,
  // and disables the deck's buttons once no card is left.
  #publish() {
    const id = this.element.id
    if (!id) return
    const done = this.#index >= this.cardTargets.length
    for (const control of document.querySelectorAll(`[${FOR}="${CSS.escape(id)}"]`)) {
      const shows = control.getAttribute(SHOW)
      if (shows === "index") this.#text(control, String(this.#index))
      else if (shows === "direction") this.#text(control, this.directionValue)
      else if ("disabled" in control && control.disabled !== done) control.disabled = done
    }
  }

  // A morph puts the server's attributes back: show the index again.
  #morphed(event) {
    if (event.target !== this.element) return
    this.#leaving = null
    this.#index = this.#clamp(this.indexValue)
    this.#shown = this.#index
    this.#tune()
    this.#mark()
    this.#publish()
  }

  #top() {
    return this.cardTargets[this.#shown] ?? null
  }

  #visible() {
    return this.cardTargets.filter((card) => !card.hidden)
  }

  #write(element, name, text) {
    if (element.getAttribute(name) !== text) element.setAttribute(name, text)
  }

  #text(element, text) {
    if (element.textContent !== text) element.textContent = text
  }

  #clamp(number) {
    return Math.min(Math.max(Math.round(Number(number)) || 0, 0), this.cardTargets.length)
  }
}
