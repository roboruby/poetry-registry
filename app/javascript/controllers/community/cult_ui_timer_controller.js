// Timer: counts up from zero on requestAnimationFrame while it runs. The
// server renders zero in the format; loading starts it on load when motion
// is allowed (with motion reduced the saved value stays), and buttons
// anywhere on the page command it with commandfor: its id:
// --start (counts from zero again), --stop, --reset (zero, running or not)
// and --toggle. data-running on the timer drives the icon's spin, and each
// toggle button gets data-running and its name for the state it is in, from
// data-label-running and data-label-idle the server wrote.
//
// Adapted from cult-ui's timer (MIT, Copyright (c) 2023 Jordan-Gilliam),
// https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { prefersReducedMotion } from "@poetry/motion/policy"

export default class extends Controller {
  static targets = ["display"]

  static values = {
    // ss_ms, mm_ss or hh_mm_ss.
    format: { type: String, default: "ss_ms" },
    // Start on load (when motion is allowed).
    loading: Boolean
  }

  #elapsed = 0
  #startedAt = 0
  #frame = null
  #running = false

  connect() {
    this.#elapsed = 0
    this.#running = false
    scopeOf(this).listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    if (this.loadingValue && !prefersReducedMotion()) this.start()
    else this.#reflect()
  }

  disconnect() {
    this.#running = false
    this.#cancel()
    teardown(this)
  }

  // A button's command (commandfor this element).
  command(event) {
    switch (event.command) {
      case "--start": return this.start()
      case "--stop": return this.stop()
      case "--reset": return this.reset()
      case "--toggle": return this.#running ? this.stop() : this.start()
    }
  }

  start() {
    if (this.#running) return
    this.#running = true
    this.#elapsed = 0
    this.#startedAt = performance.now()
    this.#reflect()
    this.#frame = requestAnimationFrame(() => this.#tick())
  }

  stop() {
    if (!this.#running) return
    this.#elapsed = performance.now() - this.#startedAt
    this.#running = false
    this.#cancel()
    this.#reflect()
  }

  reset() {
    this.#elapsed = 0
    this.#startedAt = performance.now()
    this.#write()
  }

  #tick() {
    if (!this.#running) return
    this.#elapsed = performance.now() - this.#startedAt
    this.#write()
    this.#frame = requestAnimationFrame(() => this.#tick())
  }

  #cancel() {
    if (this.#frame !== null) cancelAnimationFrame(this.#frame)
    this.#frame = null
  }

  // The server's attributes and text come back after a morph.
  #morphed(event) {
    if (event.target !== this.element) return
    this.#reflect()
  }

  #write() {
    const text = this.#text()
    if (this.displayTarget.textContent !== text) this.displayTarget.textContent = text
  }

  // Shows the running state on the timer and on its toggle buttons.
  #reflect() {
    this.#flag(this.element, this.#running)
    this.#write()
    const id = this.element.id
    if (!id) return
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(id)}"][command="--toggle"]`)) {
      this.#flag(button, this.#running)
      const name = button.getAttribute(this.#running ? "data-label-running" : "data-label-idle")
      if (name && button.getAttribute("aria-label") !== name) button.setAttribute("aria-label", name)
    }
  }

  #flag(element, on) {
    if (element.hasAttribute("data-running") !== on) element.toggleAttribute("data-running", on)
  }

  #text() {
    const total = Math.floor(this.#elapsed / 1000)
    const hundredths = Math.floor((this.#elapsed % 1000) / 10)
    const pad = (number) => String(number).padStart(2, "0")
    switch (this.formatValue) {
      case "hh_mm_ss": return `${pad(Math.floor(total / 3600))}:${pad(Math.floor((total % 3600) / 60))}:${pad(total % 60)}`
      case "mm_ss": return `${pad(Math.floor(total / 60))}:${pad(total % 60)}`
      default: return `${pad(total)}.${pad(hundredths)}`
    }
  }
}
