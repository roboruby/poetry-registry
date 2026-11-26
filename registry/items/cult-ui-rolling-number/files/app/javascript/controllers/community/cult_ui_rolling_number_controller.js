// Rolling number: a number that springs to each new value. The server
// renders the value, formatted. When it changes (a Turbo morph brings a new
// one, or a script sets the value attribute), the visible digits spring
// from the figure they show to the new one with the item's mass, stiffness
// and damping, rounded to its precision and formatted with
// Intl.NumberFormat; a change mid-roll carries on from where the digits
// are, at their speed. start and complete are dispatched around each roll.
// Reduced motion, teardown and the Turbo cache show the new number at once.
//
// A control anywhere on the page tunes the spring when it names the number
// (data-cult-ui-rolling-number-for: its id) and the setting
// (data-cult-ui-rolling-number-spring: mass, stiffness or damping): a range
// input as it moves, a Poetry slider on every step. An <output> naming the
// same pair shows the setting. With min or max, a command button whose step
// would take the number past it is disabled.
//
// Adapted from cult-ui's rolling-number (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { loadEngine } from "@poetry/motion/load_engine"
import { prefersReducedMotion, track, release } from "@poetry/motion/policy"

// A frame older than this no longer gives the digits' speed (ms).
const VELOCITY_WINDOW = 50
// The spring settings a control may tune.
const SPRING = ["mass", "stiffness", "damping"]
const FOR = "data-cult-ui-rolling-number-for"
const SETTING = "data-cult-ui-rolling-number-spring"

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
    locale: String,
    // The bounds a command may not take the number past (none when absent).
    min: Number,
    max: Number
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
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    scope.listen(document, "input", (event) => this.#tune(event))
    scope.listen(document, "poetry:slider:change", (event) => this.#tune(event))
    this.#booted = true
    this.#guard()
  }

  disconnect() {
    this.#booted = false
    this.#generation++
    if (this.#flight) release(this.#flight.animation)
    teardown(this)
  }

  valueValueChanged(value) {
    if (!this.#booted) return
    this.#roll(value)
    this.#guard()
  }

  // A button's command (commandfor this element): --increment or
  // --decrement by the button's value, 1 when blank; never past min or max.
  command(event) {
    const next = this.#after(event.command, event.source?.value)
    if (next !== null && this.#within(next)) this.valueValue = next
  }

  // Where a command would take the number (null for another command).
  #after(command, value) {
    const step = Number(value) || 1
    if (command === "--increment") return this.valueValue + step
    if (command === "--decrement") return this.valueValue - step
    return null
  }

  #within(number) {
    return !(this.hasMinValue && number < this.minValue) && !(this.hasMaxValue && number > this.maxValue)
  }

  // Disables each command button whose step would leave the bounds.
  #guard() {
    if (!this.element.id || (!this.hasMinValue && !this.hasMaxValue)) return
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(this.element.id)}"]`)) {
      const next = this.#after(button.getAttribute("command"), button.value)
      if (next !== null) button.disabled = !this.#within(next)
    }
  }

  // A control naming this number and a spring setting moved: take its value
  // (a Poetry slider's first thumb, else the field's) and show it.
  #tune(event) {
    const id = this.element.id
    const control = id && event.target.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const setting = control.getAttribute(SETTING)
    if (!SPRING.includes(setting)) return
    const number = Number(event.detail?.value?.[0] ?? event.target.value)
    if (!Number.isFinite(number) || (setting !== "damping" && number <= 0) || number < 0) return
    this[`${setting}Value`] = number
    for (const output of document.querySelectorAll(`output[${FOR}="${CSS.escape(id)}"][${SETTING}="${setting}"]`)) {
      output.textContent = String(number)
    }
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
