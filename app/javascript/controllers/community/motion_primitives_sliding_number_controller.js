// The sliding number's motion. The server rests every place on its digit
// (--community-motion-primitives-sliding-number-digit, inline); the
// controller springs --community-motion-primitives-sliding-number-live
// from the figure a place shows to its data-digit, and the column of 0 to
// 9 follows in CSS. The spring runs on a plain number, never a unitless
// CSS string (the engine finishes those in one frame), and carries its
// velocity into the next change. A Turbo morph writes the server's new
// digits; the controller keeps the figures on screen across it and springs
// on from there. A script that sets the value attribute gets the places
// rebuilt here, new places appearing on their digit as the original's do.
// Reduced motion lands each place at once; teardown and the Turbo cache
// drop the live figure, leaving the server's digit.
//
// Adapted from motion-primitives/sliding-number (MIT, Copyright (c) 2024
// ibelick), https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { loadEngine } from "@poetry/motion/load_engine"
import { prefersReducedMotion, spring, track, release } from "@poetry/motion/policy"

const REST = "--community-motion-primitives-sliding-number-digit"
const LIVE = "--community-motion-primitives-sliding-number-live"
const SPRING = "motion-primitives-sliding-number"
const VELOCITY_WINDOW = 50

export default class extends Controller {
  static targets = ["reader", "minus", "integer", "separator", "decimals"]
  static values = { value: Number, padStart: Boolean }

  connect() {
    const scope = scopeOf(this)
    this.places = new WeakMap()
    this.flights = new Set()
    this.held = null
    this.shown = this.valueValue
    scope.listen(this.element, "turbo:before-morph-element", (event) => {
      if (event.target === this.element) this.#hold()
    })
    scope.listen(this.element, "turbo:morph-element", (event) => {
      if (event.target === this.element) this.#settle()
    })
    scope.defer(() => {
      for (const flight of this.flights) release(flight)
      this.flights.clear()
    })
    this.ready = true
  }

  disconnect() {
    this.ready = false
    teardown(this)
  }

  valueValueChanged(value) {
    if (this.ready && value !== this.shown) this.#render(value)
  }

  // The places as the original lays them out: JavaScript's own digits,
  // padded to two when padStart is set and the whole part is under 10.
  #render(value) {
    const [whole, decimals = ""] = Math.abs(value).toString().split(".")
    const padded = this.padStartValue && parseInt(whole, 10) < 10 ? `0${whole}` : whole
    const template = this.integerTarget.firstElementChild
    this.minusTarget.hidden = !(value < 0)
    this.#fill(this.integerTarget, [...padded].reverse(), template)
    this.separatorTarget.hidden = !decimals
    this.#fill(this.decimalsTarget, [...decimals], template)
    const separator = decimals ? `${this.separatorTarget.textContent}${decimals}` : ""
    this.readerTarget.textContent = `${value < 0 ? "-" : ""}${padded}${separator}`
    this.shown = value
    this.#slide()
  }

  // Existing places keep the figure they show; new ones rest on their digit.
  #fill(group, digits, template) {
    const columns = [...group.children]
    columns.forEach((column) => this.#place(column))
    while (columns.length > digits.length) columns.pop().remove()
    while (columns.length < digits.length) {
      const column = template.cloneNode(true)
      column.style.removeProperty(LIVE)
      group.append(column)
      columns.push(column)
    }
    digits.forEach((digit, index) => {
      columns[index].dataset.digit = digit
      columns[index].style.setProperty(REST, digit)
    })
  }

  // Springs every place that is off its digit.
  #slide() {
    for (const column of this.#columns()) {
      const place = this.places.get(column)
      const target = Number(column.dataset.digit)
      if (place && (place.current !== target || place.flight)) this.#springTo(column, place, target)
    }
  }

  async #springTo(column, place, target) {
    const generation = ++place.generation
    if (prefersReducedMotion()) {
      this.#stop(place)
      return this.#write(column, place, target)
    }
    const { animate } = await loadEngine()
    if (!this.ready || generation !== place.generation) return
    const velocity = performance.now() - place.sampled < VELOCITY_WINDOW ? place.velocity : 0
    this.#stop(place)
    const flight = animate(place.current, target, {
      ...spring(SPRING),
      velocity,
      restDelta: 0.001,
      restSpeed: 0.01,
      onUpdate: (latest) => this.#follow(column, place, latest),
      onComplete: () => {
        if (place.flight !== flight) return
        place.flight = null
        this.flights.delete(flight)
        place.velocity = 0
        this.#write(column, place, target)
      }
    })
    place.flight = flight
    this.flights.add(flight)
    // The Turbo cache and reduced motion turning on drop the live figure.
    track(flight, { element: column, properties: [LIVE], persist: true })
  }

  #stop(place) {
    const flight = place.flight
    place.flight = null
    if (flight) {
      this.flights.delete(flight)
      release(flight)
    }
  }

  // The figure a place shows and how fast it moves (per second).
  #follow(column, place, latest) {
    const now = performance.now()
    if (place.sampled && now > place.sampled) place.velocity = ((latest - place.current) * 1000) / (now - place.sampled)
    place.sampled = now
    this.#write(column, place, latest)
  }

  #write(column, place, figure) {
    place.current = figure
    column.style.setProperty(LIVE, figure)
  }

  // A place's state, created from the figure it shows now.
  #place(column, figure = null) {
    let place = this.places.get(column)
    if (!place) {
      const shown = figure ?? (Number(column.style.getPropertyValue(LIVE) || column.style.getPropertyValue(REST)) || 0)
      place = { current: shown, velocity: 0, sampled: 0, flight: null, generation: 0 }
      this.places.set(column, place)
    }
    this.#write(column, place, place.current)
    return place
  }

  // Before a morph: the figure each place shows, by group and place.
  #hold() {
    this.held = [this.integerTarget, this.decimalsTarget].map((group) =>
      [...group.children].map((column) => this.places.get(column)?.current ??
        Number(column.style.getPropertyValue(LIVE) || column.style.getPropertyValue(REST))))
  }

  // After it: each place back on the figure it showed (the morph wrote the
  // server's style), then on to its new digit.
  #settle() {
    const held = this.held
    this.held = null
    this.shown = this.valueValue
    if (held) {
      [this.integerTarget, this.decimalsTarget].forEach((group, index) => {
        [...group.children].forEach((column, place) => {
          const figure = held[index][place]
          if (figure !== undefined && !Number.isNaN(figure)) this.#place(column, figure)
        })
      })
    }
    this.#slide()
  }

  #columns() {
    return [...this.integerTarget.children, ...this.decimalsTarget.children]
  }
}
