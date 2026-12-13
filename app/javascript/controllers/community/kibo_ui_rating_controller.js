// Rating: a row of stars a person rates with. The server renders the
// value's stars filled (data-filled), the chosen star checked and the Tab
// stop. Hovering a star previews the rating up to it and leaving the row
// restores it; a focused star previews up to itself. A click sets the
// value; ArrowRight and ArrowLeft (ArrowDown and ArrowUp, a radio group's
// keys) move it by one within 1..max, Shift or Meta to the ends, and focus
// follows. Each change a person makes dispatches change with { value }, and
// a hidden input target, when there is one, carries the value for a form.
// A read-only rating takes no hover, click or key.
//
// A field anywhere on the page that names the rating
// (data-kibo-ui-rating-for: its id) sets the value as it is typed in, and
// shows each value a person picks on the stars.
//
// Adapted from Kibo UI's rating (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const FOR = "data-kibo-ui-rating-for"

export default class extends Controller {
  static targets = ["star", "input"]
  static events = ["change"]

  static values = {
    // How many stars are filled: 0 for none chosen yet.
    value: Number,
    // Shows the value and takes no hover, click or key.
    readOnly: Boolean
  }

  #booted = false
  #hovered = null
  #focused = null

  connect() {
    const scope = scopeOf(this)
    scope.listen(document, "input", (event) => this.#follow(event))
    scope.listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    this.#booted = true
    this.#reflect()
  }

  disconnect() {
    this.#booted = false
    this.#hovered = null
    this.#focused = null
    teardown(this)
  }

  // A script or a morph changed the value: show it.
  valueValueChanged() {
    if (this.#booted) this.#reflect()
  }

  // A click on a star: the rating takes it.
  pick(event) {
    if (this.readOnlyValue) return
    this.#choose(this.#numberOf(event.currentTarget))
  }

  // The pointer over a star previews the rating up to it.
  hover(event) {
    if (this.readOnlyValue) return
    this.#hovered = this.#numberOf(event.currentTarget)
    this.#paint()
  }

  // The pointer left the row: back to the focused star or the value.
  leave() {
    this.#hovered = null
    this.#paint()
  }

  // A focused star previews the rating up to it.
  focusStar(event) {
    this.#focused = this.#numberOf(event.currentTarget)
    this.#paint()
  }

  blurStar() {
    this.#focused = null
    this.#paint()
  }

  // The arrows move the rating by one from the focused star, Shift or Meta
  // to the first or last, and focus follows.
  navigate(event) {
    if (this.readOnlyValue) return
    const total = this.starTargets.length
    const from = this.#focused ?? this.valueValue
    const toEnd = event.shiftKey || event.metaKey
    let next
    switch (event.key) {
      case "ArrowRight":
      case "ArrowDown":
        next = toEnd ? total : Math.min(total, from + 1)
        break
      case "ArrowLeft":
      case "ArrowUp":
        next = toEnd ? 1 : Math.max(1, from - 1)
        break
      default:
        return
    }
    event.preventDefault()
    this.#choose(next)
    this.starTargets[next - 1]?.focus()
  }

  // A person's pick: set it, show it on the page's fields, and say so when
  // it changed.
  #choose(number) {
    const next = this.#clamp(number)
    if (next === this.valueValue) return
    this.#set(next)
    this.#publish(next)
    this.dispatch("change", { detail: { value: next } })
  }

  #set(number) {
    this.valueValue = this.#clamp(number)
    this.#reflect()
  }

  // The checked star, the Tab stop, the hidden input and the fill, from
  // the value.
  #reflect() {
    const value = this.#clamp(this.valueValue)
    const stop = Math.max(value, 1) - 1
    this.starTargets.forEach((star, index) => {
      this.#write(star, "aria-checked", String(index + 1 === value))
      if (!this.readOnlyValue) this.#write(star, "tabindex", index === stop ? "0" : "-1")
    })
    if (this.hasInputTarget && this.inputTarget.value !== String(value)) this.inputTarget.value = String(value)
    this.#paint()
  }

  // Fills each star up to the hovered one, else the focused one, else the
  // value.
  #paint() {
    const shown = this.#hovered ?? this.#focused ?? this.valueValue
    this.starTargets.forEach((star, index) => {
      const filled = index < shown
      if (star.hasAttribute("data-filled") !== filled) star.toggleAttribute("data-filled", filled)
    })
  }

  // A field naming this rating was typed in: take its number.
  #follow(event) {
    const id = this.element.id
    const control = id && event.target.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const number = Number(event.target.value)
    if (Number.isFinite(number)) this.#set(Math.round(number))
  }

  // Shows a picked value in every field that names this rating.
  #publish(value) {
    const id = this.element.id
    if (!id) return
    const text = String(value)
    for (const control of document.querySelectorAll(`[${FOR}="${CSS.escape(id)}"]`)) {
      if ("value" in control) {
        if (control.value !== text) control.value = text
      } else if (control.textContent !== text) {
        control.textContent = text
      }
    }
  }

  // A morph puts the server's attributes back: show the value, the hover
  // and the focus again once the whole row is morphed.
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
