// Rolling number: a number that springs to each new value. The server
// renders the value, formatted. When it changes (a Turbo morph brings a new
// one, or a script sets the value attribute), the visible digits spring
// from the figure they show to the new one with the item's mass, stiffness
// and damping, rounded to its precision and formatted with
// Intl.NumberFormat; a change mid-roll carries on from where the digits
// are, at their speed. start and complete are dispatched around each roll.
// Reduced motion, teardown and the Turbo cache show the new number at once.
//
// Adapted from cult-ui's rolling-number (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { loadEngine } from "@poetry/motion/load_engine"
import { prefersReducedMotion, track, release } from "@poetry/motion/policy"

// A frame older than this no longer gives the digits' speed (ms).
const VELOCITY_WINDOW = 50

export default class extends Controller {
  static targets = ["display", "reader"]
  static events = ["start", "complete"]

  static values = {
    // The number, already rendered by the server.
    value: Number,
    // The spring the digits follow.
    mass: { type: Number, default: 0.8 },
    stiffness: { type: Number, default: 75 },
    damping: { type: Number, default: 15 },
    // The decimal places the digits round to.
    precision: { type: Number, default: 0 },
    // Intl.NumberFormat options, as the server formatted the number.
    format: Object,
    // The locale the server formatted the number for.
    locale: String
  }

  #booted = false
  #current = 0
  #velocity = 0
  #sampled = 0
  #shown = ""
  #server = null
  #flight = null
  #generation = 0

  connect() {
    this.#current = this.valueValue
    this.#velocity = 0
    this.#sampled = 0
    this.#snapshot()
    this.#shown = this.#server.text
    scopeOf(this).listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    this.#generation++
    if (this.#flight) release(this.#flight.animation)
    teardown(this)
  }

  valueValueChanged(value) {
    if (this.#booted) this.#roll(value)
  }

  // A button's command (commandfor this element): --increment or
  // --decrement by the button's value, 1 when blank.
  command(event) {
    const step = Number(event.source?.value) || 1
    if (event.command === "--increment") this.valueValue += step
    else if (event.command === "--decrement") this.valueValue -= step
  }

  async #roll(target) {
    const final = this.#textFor(target)
    this.readerTarget.textContent = final
    const generation = ++this.#generation
    this.#interrupt()
    if (target === this.#current) {
      this.#land(target, final)
      return
    }

    this.dispatch("start", { detail: { value: target } })
    if (prefersReducedMotion()) {
      this.#land(target, final)
      return this.dispatch("complete", { detail: { value: target } })
    }

    const { animate } = await loadEngine()
    if (generation !== this.#generation) return
    const formatter = this.#formatter()
    const velocity = performance.now() - this.#sampled < VELOCITY_WINDOW ? this.#velocity : 0
    const flight = { target, final }
    this.#flight = flight
    flight.animation = animate(this.#current, target, {
      type: "spring",
      mass: this.massValue,
      stiffness: this.stiffnessValue,
      damping: this.dampingValue,
      velocity,
      restDelta: 0.001,
      restSpeed: 0.01,
      onUpdate: (latest) => {
        this.#follow(latest)
        this.#write(formatter.format(this.#round(latest)))
      },
      onComplete: () => {
        if (this.#flight !== flight) return
        this.#flight = null
        this.#land(target, final)
        this.dispatch("complete", { detail: { value: target } })
      }
    })
    // The cache, reduced motion turning on and teardown land the number.
    track(flight.animation, { finish: () => {
      if (this.#flight !== flight) return
      this.#flight = null
      this.#land(target, final)
    } })
  }

  // Stops a roll in flight where it is, for the next one to carry on from.
  #interrupt() {
    const flight = this.#flight
    this.#flight = null
    if (flight) release(flight.animation)
  }

  #land(target, final) {
    this.#current = target
    this.#velocity = 0
    this.#sampled = 0
    this.#write(final)
  }

  // Tracks the figure the digits show and how fast it moves (per second).
  #follow(latest) {
    const now = performance.now()
    if (this.#sampled && now > this.#sampled) this.#velocity = ((latest - this.#current) * 1000) / (now - this.#sampled)
    this.#current = latest
    this.#sampled = now
  }

  #write(text) {
    if (this.displayTarget.textContent !== text) this.displayTarget.textContent = text
    this.#shown = text
  }

  // A morph puts the server's text back: keep it as the text for the
  // server's value, and show the roll's digits again until they get there.
  #morphed(event) {
    if (event.target !== this.element) return
    this.#snapshot()
    if (this.#flight || this.valueValue !== this.#current) this.#write(this.#shown)
  }

  #snapshot() {
    this.#server = { value: this.valueValue, text: this.displayTarget.textContent }
  }

  // The server's own text for its value; Intl's for a value a script set.
  #textFor(target) {
    if (this.#server && this.#server.value === target) return this.#server.text
    return this.#formatter().format(this.#round(target))
  }

  #round(number) {
    return Number(number.toFixed(Math.min(Math.max(this.precisionValue, 0), 20)))
  }

  #formatter() {
    return new Intl.NumberFormat(this.localeValue || undefined, this.formatValue)
  }
}
