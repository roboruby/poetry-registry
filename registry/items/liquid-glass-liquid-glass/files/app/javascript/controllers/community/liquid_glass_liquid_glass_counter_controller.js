// Liquid glass counter: a number whose digits roll to their new value, each on a drum of 0-9. The
// server renders the number finished (Component.counter): the formatted text in an aria-hidden
// reel and the same text in a visually hidden copy, which is what is read out. This loads the
// counter's module (glass_counter.js, no engine) and mounts it on that element: the reel's digits
// become drums at rest, and each new value rolls the digits that change, 130 ms a number, each
// column 90 ms after the one before it, and lands them with a small spring.
//
// The value is the controller's value, so whatever writes it rolls the number: another
// controller (the slider writes it as its thumb moves), a Turbo Stream or morph that renders a
// new value, or a button anywhere on the page that commands it (command "--set" with
// commandfor the counter's id, its value the number). follow turns the drums the way the value
// went (up for a larger number, down for a smaller one), as under a slider's thumb; without it
// they always turn onward. locales and format are Intl.NumberFormat's. Reduced motion (Poetry's
// data-motion, then the visitor's setting) puts the new number there at once. A Turbo morph puts
// the server's text back in the reel: the counter is mounted on it again.
//
// Ported from glass-counter.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah
// Gürşen), https://github.com/bilalgursen/liquid-glass: GlassCounter's props are this
// controller's values.
import { Controller } from "@hotwired/stimulus"

const COUNTER = "controllers/community/liquid_glass_liquid_glass/glass_counter"

export default class extends Controller {
  static values = {
    // The number shown.
    value: Number,
    // The drums turn the way the value went (a slider); without it, always onward (a counter).
    follow: Boolean,
    // Intl.NumberFormat's locales, as a language tag (the browser's when empty).
    locales: String,
    // Intl.NumberFormat's options, as JSON (minimumFractionDigits, style and the rest).
    format: Object
  }

  #counter = null
  #mounting = 0
  #morphing = false
  #onMorph = () => this.#morphed()

  connect() {
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    this.#mount()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
    this.#unmount()
  }

  valueValueChanged() { this.#show() }
  followValueChanged() { this.#show() }
  localesValueChanged() { this.#show() }
  formatValueChanged() { this.#show() }

  /** A button's command (commandfor this element): --set takes the button's value. */
  command(event) {
    if (event.command !== "--set") return
    const next = Number(event.source?.value)
    if (Number.isFinite(next)) this.valueValue = next
  }

  /** The counter's options, from the values. */
  #options() {
    return { follow: this.followValue, locales: this.localesValue || undefined, format: this.formatValue }
  }

  /** The value, to the mounted counter (nothing before it is mounted: the mount reads it). */
  #show() {
    this.#counter?.set(this.valueValue, this.#options())
  }

  /** Loads the module and mounts the counter on the element, at the current value. */
  #mount() {
    const ticket = ++this.#mounting
    import(COUNTER)
      .then(({ mountGlassCounter }) => {
        if (ticket !== this.#mounting || !this.element.isConnected) return
        this.#counter = mountGlassCounter(this.element, { value: this.valueValue, ...this.#options() })
      })
      .catch((error) => console.warn("Liquid glass counter unavailable", error))
  }

  /** Stops a roll that is still going and lets the counter go. */
  #unmount() {
    this.#mounting++
    this.#counter?.dispose()
    this.#counter = null
  }

  /** A morph's burst of events, once: mount the counter again on the server's text. */
  #morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.element.isConnected) return
      this.#unmount()
      this.#mount()
    })
  }
}
