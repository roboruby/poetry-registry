// Rating, editable: a row of stars a person rates with. The server renders
// the value's stars filled, a decimal's star clipped to its share (the
// width of its fill svg), the chosen star checked and the Tab stop.
// Hovering a star previews the rating up to it, the printed value
// following, and leaving the star restores the rating. A click sets the
// value; ArrowRight and ArrowLeft (ArrowDown and ArrowUp, a radio group's
// keys) move it by one within 1..max, and focus follows. A pick that
// changes the value dispatches change with { value }, and a hidden input
// target, when there is one, carries the value for a form. A script or a
// morph that writes the value repaints and says nothing.
//
// Adapted from ReUI's rating (MIT, Copyright (c) 2025 Keenthemes Inc),
// https://github.com/keenthemes/reui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  static targets = ["star", "fill", "readout", "input"]
  static events = ["change"]

  static values = {
    // The rating: how many stars are filled, a decimal filling part of one.
    value: Number
  }

  #booted = false
  #hovered = null

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    this.#booted = true
    this.#reflect()
  }

  disconnect() {
    this.#booted = false
    this.#hovered = null
    teardown(this)
  }

  // A script or a morph changed the value: show it.
  valueValueChanged() {
    if (this.#booted) this.#reflect()
  }

  // A click on a star: the rating takes it.
  pick(event) {
    this.#choose(this.#numberOf(event.currentTarget))
  }

  // The pointer over a star previews the rating up to it.
  hover(event) {
    this.#hovered = this.#numberOf(event.currentTarget)
    this.#paint()
  }

  // The pointer left a star: back to the value.
  leave() {
    this.#hovered = null
    this.#paint()
  }

  // The arrows move the rating by one, from a decimal to its next whole
  // star either way, and focus follows.
  navigate(event) {
    const total = this.starTargets.length
    const value = this.#clamp(this.valueValue)
    let next
    switch (event.key) {
      case "ArrowRight":
      case "ArrowDown":
        next = Math.min(total, Math.floor(value) + 1)
        break
      case "ArrowLeft":
      case "ArrowUp":
        next = Math.max(1, Math.ceil(value) - 1)
        break
      default:
        return
    }
    event.preventDefault()
    this.#choose(next)
    this.starTargets[next - 1]?.focus()
  }

  // A person's pick: set it, and say so when it changed.
  #choose(number) {
    const next = this.#clamp(number)
    if (next === this.valueValue) return
    this.valueValue = next
    this.#reflect()
    this.dispatch("change", { detail: { value: next } })
  }

  // The checked star, the Tab stop, the hidden input and the fill, from
  // the value.
  #reflect() {
    const value = this.#clamp(this.valueValue)
    const whole = Number.isInteger(value) && value >= 1
    const stop = whole ? value - 1 : 0
    this.starTargets.forEach((star, index) => {
      this.#write(star, "aria-checked", String(whole && index + 1 === value))
      this.#write(star, "tabindex", index === stop ? "0" : "-1")
    })
    if (this.hasInputTarget && this.inputTarget.value !== String(value)) this.inputTarget.value = String(value)
    this.#paint()
  }

  // Fills each star up to the hovered one, else to the value, a decimal's
  // star to its share, and prints the shown rating.
  #paint() {
    const shown = this.#hovered ?? this.#clamp(this.valueValue)
    this.starTargets.forEach((star, index) => {
      const share = Math.min(Math.max(shown - index, 0), 1)
      const filled = share === 1
      if (star.hasAttribute("data-filled") !== filled) star.toggleAttribute("data-filled", filled)
      const fill = this.fillTargets[index]
      if (fill) this.#write(fill, "width", `${Math.round(share * 10000) / 100}%`)
    })
    if (this.hasReadoutTarget) {
      const text = shown.toFixed(1)
      if (this.readoutTarget.textContent !== text) this.readoutTarget.textContent = text
    }
  }

  // A morph puts the server's attributes back: show the value and the
  // hover again once the whole row is morphed.
  #morphed(event) {
    if (event.target === this.element) this.#reflect()
  }

  #write(element, name, text) {
    if (element.getAttribute(name) !== text) element.setAttribute(name, text)
  }

  #numberOf(star) {
    return this.starTargets.indexOf(star) + 1
  }

  #clamp(number) {
    return Math.min(Math.max(number || 0, 0), this.starTargets.length)
  }
}
