// Liquid glass button group: the toolbar's own behaviour beside its glass. The server renders the
// group finished; the core's controller draws each body's glass, Poetry's roving focus moves
// between the items (one Tab stop, the arrow keys, Home and End), and this controller, on the
// outermost group, does two things the original's toolbar does.
//
// An item that shows its word (the reveal targets) opens under the pointer, or under the keyboard's
// focus (focus-visible, not a click), and closes when the pointer leaves or focus goes; a finger's
// word stays a moment after it lifts. Open, the item carries data-revealed: the item's stylesheet
// opens its padding and its word together, over the word's own measured width (the word targets,
// measured here and kept up to date as fonts load). The body grows with it and the bodies beside
// it are pushed along: the core's followGlass keeps every glass in the toolbar drawn where it is
// on each frame of the move.
//
// A disabled item stays reachable with the arrow keys (it says so with aria-disabled) and does
// nothing when pressed: a click on it, Enter or Space are stopped before anything else hears them.
//
// A Turbo morph puts the server's attributes back: the words are measured again. The glass layer
// is loaded only in a browser with WebGL2, the same module the core's controller loads.
//
// Ported from glass-button-group.tsx and glass-layer.tsx's GlassReveal of Liquid Glass (MIT,
// Copyright (c) 2026 Bilal Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const LAYER = "controllers/community/liquid_glass_liquid_glass/glass_layer"
// How long a word a finger brought stays after the finger has lifted (ms).
const TOUCH_HOLD = 1200
// The word's measured width, read by the item's stylesheet.
const WIDE = "--community-liquid-glass-button-group-word"
const ITEM = "[data-poetry-collection-item]"

export default class extends Controller {
  static targets = ["reveal", "word"]

  #closing = new Map()
  #sizes = null
  #layer = null
  #remeasuring = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "click", (event) => this.#refuse(event), { capture: true })
    scope.listen(this.element, "keydown", (event) => this.#refuseKey(event), { capture: true })
    scope.listen(this.element, "turbo:morph-element", () => this.#remeasure())
    scope.defer(() => this.#stop())
    this.#sizes = new ResizeObserver((entries) => entries.forEach(({ target }) => this.#measure(target.parentElement)))
    for (const word of this.wordTargets) this.#watch(word)
    if (this.hasRevealTarget) this.#load()
  }

  disconnect() {
    teardown(this)
  }

  /** @param {HTMLElement} word */
  wordTargetConnected(word) {
    if (this.#sizes) this.#watch(word)
  }

  /** @param {HTMLElement} word */
  wordTargetDisconnected(word) {
    const text = word.firstElementChild
    if (text) this.#sizes?.unobserve(text)
  }

  /** @param {HTMLElement} item */
  revealTargetDisconnected(item) {
    clearTimeout(this.#closing.get(item))
    this.#closing.delete(item)
  }

  /** The pointer came onto an item that shows its word. */
  enter(event) {
    this.#turn(event.currentTarget, true)
  }

  /** The pointer left it: at once, or a moment after a finger lifts. */
  leave(event) {
    this.#turn(event.currentTarget, false, event.pointerType === "touch" ? TOUCH_HOLD : 0)
  }

  /** The keyboard's focus came onto it (a click's focus shows nothing more than the pointer does). */
  focus(event) {
    if (event.currentTarget.matches(":focus-visible")) this.#turn(event.currentTarget, true)
  }

  blur(event) {
    this.#turn(event.currentTarget, false)
  }

  // Opens or closes the item's word, now or `after` ms from now, and keeps the glass of the whole
  // toolbar following the move.
  #turn(item, open, after = 0) {
    clearTimeout(this.#closing.get(item))
    this.#closing.delete(item)
    const go = () => {
      this.#closing.delete(item)
      if (item.hasAttribute("data-revealed") === open) return
      item.toggleAttribute("data-revealed", open)
      this.#follow(item)
    }
    if (after) this.#closing.set(item, window.setTimeout(go, after))
    else go()
  }

  /** Every glass in the toolbar is drawn where it is while the item grows or shrinks. */
  #follow(item) {
    const root = item.closest('[role="toolbar"]') ?? item.closest("[data-liquid-glass-host]") ?? item
    this.#load().then((layer) => layer?.followGlass(root))
  }

  /** The core's glass layer, for its followGlass: a promise of the module, or null without WebGL2. */
  #load() {
    if (typeof WebGL2RenderingContext === "undefined") return Promise.resolve(null)
    this.#layer ??= import(LAYER).catch(() => null)
    return this.#layer
  }

  /** Measures a word from now on, as its text's size changes (a font that loads). */
  #watch(word) {
    const text = word.firstElementChild
    if (!text) return
    this.#measure(word)
    this.#sizes.observe(text)
  }

  // The word's own width (its style's, not its box on screen, which a swelling glass scales), for
  // the stylesheet to open it to.
  #measure(word) {
    const text = word?.firstElementChild
    if (!text) return
    const wide = parseFloat(getComputedStyle(text).width)
    if (!(wide > 0)) return
    const value = `${wide}px`
    if (word.style.getPropertyValue(WIDE) !== value) word.style.setProperty(WIDE, value)
    if (!word.hasAttribute("data-measured")) word.setAttribute("data-measured", "")
  }

  // A morph puts the server's markup back (no width, no mark): every word is measured again, once
  // for the whole burst of morphed elements.
  #remeasure() {
    if (this.#remeasuring) return
    this.#remeasuring = true
    queueMicrotask(() => {
      this.#remeasuring = false
      if (this.element.isConnected) this.wordTargets.forEach((word) => this.#measure(word))
    })
  }

  /** The disabled item the event came from, if any. */
  #disabled(event) {
    const item = event.target instanceof Element ? event.target.closest(ITEM) : null
    return item && this.element.contains(item) && item.getAttribute("aria-disabled") === "true"
  }

  // A disabled item takes no press: its click is stopped before any listener of its own.
  #refuse(event) {
    if (!this.#disabled(event)) return
    event.preventDefault()
    event.stopImmediatePropagation()
  }

  // Nor Enter or Space, which would press it (or open a menu it is the trigger of).
  #refuseKey(event) {
    if ((event.key !== "Enter" && event.key !== " ") || !this.#disabled(event)) return
    event.preventDefault()
    event.stopImmediatePropagation()
  }

  #stop() {
    for (const timer of this.#closing.values()) clearTimeout(timer)
    this.#closing.clear()
    this.#sizes?.disconnect()
    this.#sizes = null
  }
}
