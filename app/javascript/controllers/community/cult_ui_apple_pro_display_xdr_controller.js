// Apple Pro Display XDR: steps the display's built-in screens and blinks
// its camera light. The server renders every screen and the light; this
// controller writes the screen shown (data-mode on the root, which tints
// the hover glow, and hidden on the screens not shown) and the light's
// state (data-led on the camera), and the item's stylesheet draws them.
//
// A click on the screen's button (Enter and Space on it make one) shows
// the next screen: grading, wallpaper, photo, gradient, then grading
// again. The dock's buttons sit beside that button, not in it, so a click
// on one leaves the screen as it is. The pointer arriving on the camera
// turns the light on for 700 ms.
//
// Adapted from cult-ui's apple-pro-display-xdr (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// The built-in screens, in the order a click steps through them.
const MODES = ["grading", "wallpaper", "photo", "gradient"]
// How long the camera's light stays on after the pointer arrives.
const LED_MS = 700

export default class extends Controller {
  static targets = ["cycle", "camera", "pane"]

  static values = {
    // The built-in screen shown.
    mode: { type: String, default: "wallpaper" }
  }

  #booted = false
  #ledTimer = null

  connect() {
    scopeOf(this).listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    this.#render()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    this.#clearLed()
    teardown(this)
  }

  modeValueChanged() {
    if (this.#booted) this.#render()
  }

  // A click on the screen's button: the next built-in screen.
  cycle() {
    const index = MODES.indexOf(this.modeValue)
    this.modeValue = MODES[(index + 1) % MODES.length]
  }

  // The pointer arrived on the camera: the light, on for 700 ms.
  blink() {
    if (!this.hasCameraTarget) return
    this.#clearLed()
    this.#write(this.cameraTarget, "data-led", "")
    this.#ledTimer = window.setTimeout(() => {
      this.#ledTimer = null
      if (this.hasCameraTarget) this.cameraTarget.removeAttribute("data-led")
    }, LED_MS)
  }

  #clearLed() {
    if (this.#ledTimer !== null) window.clearTimeout(this.#ledTimer)
    this.#ledTimer = null
  }

  // Writes the screen shown where the stylesheet reads it, touching only
  // what differs.
  #render() {
    const mode = MODES.includes(this.modeValue) ? this.modeValue : "wallpaper"
    this.#write(this.element, "data-mode", mode)
    for (const pane of this.paneTargets) {
      const shown = pane.dataset.screen === mode
      if (pane.hidden === shown) pane.hidden = !shown
    }
  }

  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }

  // A morph puts the server's attributes back: show the screen again (a
  // morph that changed the value has already called its callback).
  #morphed(event) {
    if (event.target === this.element) this.#render()
  }
}
