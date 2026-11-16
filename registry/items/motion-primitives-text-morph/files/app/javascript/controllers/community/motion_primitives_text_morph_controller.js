// The text morph's motion. The server renders the text at rest, one box
// per letter keyed by data-char (the letter lowercased and its count).
// When the text changes the controller measures every letter, swaps in the
// new ones, and plays the layout move: a key both texts share springs from
// its old place to its new one, a key that leaves fades out where it stood
// (taken out of the flow, as motion's popLayout does), and a new key fades
// in. The text changes through the text value (a script, or the control:
// element: a field it follows, a button stepping through texts), or a
// Turbo morph, which writes the server's letters; the controller measures
// before it and moves from there after. Reduced motion swaps at once;
// teardown and the Turbo cache end every move at the letters' own style.
//
// Adapted from motion-primitives/text-morph (MIT, Copyright (c) 2024
// ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { loadEngine } from "@poetry/motion/load_engine"
import { prefersReducedMotion, spring, track, release } from "@poetry/motion/policy"

const SPRING = "motion-primitives-text-morph"
const CHAR = "motion-primitives-text-morph-char"
const READER = "motion-primitives-text-morph-reader"

export default class extends Controller {
  static values = { text: String, texts: Array, control: String }

  connect() {
    const scope = scopeOf(this)
    this.shown = this.textValue
    this.flights = new Set()
    this.held = null
    this.engine = null
    this.charClass = this.#letters()[0]?.className || "inline-block"
    if (!prefersReducedMotion()) loadEngine().then((engine) => { this.engine = engine })

    scope.listen(this.element, "turbo:before-morph-element", (event) => {
      if (event.target === this.element) this.held = this.#measure()
    })
    scope.listen(this.element, "turbo:morph-element", (event) => {
      if (event.target !== this.element) return
      const held = this.held
      this.held = null
      this.shown = this.textValue
      if (held) this.#play(held)
    })
    this.#follow(scope)
    scope.defer(() => this.#stopAll())
    this.ready = true
  }

  disconnect() {
    this.ready = false
    teardown(this)
  }

  textValueChanged(text) {
    if (this.ready && text !== this.shown) this.#morph(text)
  }

  // The control: a text field sets the text as you type; anything else
  // steps through texts on a press (a click, which keyboards fire too).
  #follow(scope) {
    if (!this.controlValue) return
    const control = document.getElementById(this.controlValue)
    if (!control) return
    if (control.matches("input, textarea")) {
      scope.listen(control, "input", () => this.#set(control.value))
    } else {
      scope.listen(control, "click", () => {
        const texts = this.textsValue
        if (texts.length) this.#set(texts[(texts.indexOf(this.shown) + 1) % texts.length])
      })
    }
  }

  #set(text) {
    this.textValue = text
    if (text !== this.shown) this.#morph(text)
  }

  #morph(text) {
    const held = this.#measure()
    const counts = {}
    const letters = [...text].map((char) => {
      const lower = char.toLowerCase()
      counts[lower] = (counts[lower] || 0) + 1
      const span = document.createElement("span")
      span.className = this.charClass
      span.dataset.slot = CHAR
      span.dataset.char = `${lower}${counts[lower]}`
      span.setAttribute("aria-hidden", "true")
      span.textContent = char === " " ? " " : char
      return span
    })
    // Screen readers read the hidden copy of the text; the letters are aria-hidden.
    const reader = this.#reader()
    reader.textContent = text
    this.element.replaceChildren(reader, ...letters)
    this.shown = text
    this.#play(held)
  }

  // Where every letter shows now, a copy of it to fade out if it leaves,
  // and its opacity; then any move in flight ends.
  #measure() {
    const held = this.#letters().map((node) => ({
      key: node.dataset.char,
      rect: node.getBoundingClientRect(),
      opacity: Number(getComputedStyle(node).opacity),
      copy: node.cloneNode(true)
    }))
    this.#stopAll()
    return held
  }

  #play(held) {
    const engine = this.engine
    if (!this.ready || !engine || prefersReducedMotion()) {
      if (!engine && !prefersReducedMotion()) loadEngine().then((loaded) => { this.engine = loaded })
      return
    }
    const { animate } = engine
    const transition = spring(SPRING)
    const letters = this.#letters()
    const keys = new Set(letters.map((node) => node.dataset.char))
    const before = new Map(held.map((letter) => [letter.key, letter]))
    const box = this.element.getBoundingClientRect()
    const left = box.left + this.element.clientLeft
    const top = box.top + this.element.clientTop

    // Leaving letters, out of the flow at the place they showed.
    const leaving = held.filter((letter) => !keys.has(letter.key)).map((letter) => {
      const ghost = letter.copy
      ghost.removeAttribute("style")
      ghost.setAttribute("data-exiting", "")
      Object.assign(ghost.style, {
        position: "absolute", left: `${letter.rect.left - left}px`, top: `${letter.rect.top - top}px`,
        margin: "0", pointerEvents: "none"
      })
      this.element.append(ghost)
      return { ghost, opacity: letter.opacity }
    })

    // Measure every staying letter before any of them moves.
    const moves = letters.map((node) => ({ node, from: before.get(node.dataset.char), to: node.getBoundingClientRect() }))
    for (const { node, from, to } of moves) {
      if (!from) {
        this.#fly(animate(node, { opacity: [0, 1] }, transition), { element: node, properties: ["opacity"] })
        continue
      }
      const keyframes = {}
      const x = from.rect.left - to.left
      const y = from.rect.top - to.top
      if (Math.abs(x) > 0.5 || Math.abs(y) > 0.5) Object.assign(keyframes, { x: [x, 0], y: [y, 0] })
      if (from.opacity < 1) keyframes.opacity = [from.opacity, 1]
      if (Object.keys(keyframes).length) {
        this.#fly(animate(node, keyframes, transition), { element: node, properties: ["transform", "opacity"] })
      }
    }
    for (const { ghost, opacity } of leaving) {
      this.#fly(animate(ghost, { opacity: [opacity, 0] }, transition), { finish: () => ghost.remove() })
    }
  }

  #fly(animation, target) {
    this.flights.add(animation)
    track(animation, target)
    Promise.resolve(animation.finished).then(() => this.flights.delete(animation), () => this.flights.delete(animation))
  }

  // Ends every move at the letters' own style; leaving letters go.
  #stopAll() {
    for (const flight of this.flights) release(flight)
    this.flights.clear()
    for (const ghost of this.element.querySelectorAll(":scope > [data-exiting]")) ghost.remove()
  }

  #letters() {
    return [...this.element.children].filter((node) => node.dataset.slot === CHAR && !node.hasAttribute("data-exiting"))
  }

  // The visually hidden copy of the text, made here when the markup came
  // without one.
  #reader() {
    const reader = [...this.element.children].find((node) => node.dataset.slot === READER)
    if (reader) return reader
    const span = document.createElement("span")
    span.className = "sr-only"
    span.dataset.slot = READER
    return span
  }
}
