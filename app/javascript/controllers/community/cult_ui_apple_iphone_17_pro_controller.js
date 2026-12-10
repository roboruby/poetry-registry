// Apple iPhone 17 Pro: steps the phone's Dynamic Island and sets its
// frame's finish. The server renders every size's content and the finish;
// this controller writes the island's size (data-size) and the content
// size it shows (data-content, kept while the content fades out) and the
// root's finish (data-frame-color), and the item's stylesheet springs the
// island and crossfades the camera and the content from them.
//
// A click on the screen or the island, or Enter and Space on the island,
// steps to the next size of the steps value (a size not listed steps to
// the first); a click on another control inside the screen is left to it.
// A button with commandfor the phone's id and command --island-size or
// --frame-color sets the size or the finish from its value and carries
// aria-pressed for the one shown. Each change of size dispatches change
// with the size and the one before, and an element naming the phone
// (data-cult-ui-apple-iphone-17-pro-for: its id) shows the size.
//
// Adapted from cult-ui's apple-iphone-17-pro (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// The island's sizes; the first two show the camera, the rest content.
const SIZES = ["default", "compact", "expanded", "large", "ultra"]
const CAMERA = ["default", "compact"]
const FINISHES = ["graphite", "silver", "gold", "blue"]
const FOR = "data-cult-ui-apple-iphone-17-pro-for"
// A click inside one of these belongs to it, not to the screen.
const CONTROLS = "a[href], button, input, select, textarea, label, summary, [role='button'], [contenteditable='true']"

export default class extends Controller {
  static targets = ["screen", "island"]
  static events = ["change"]

  static values = {
    // The island's size.
    size: { type: String, default: "default" },
    // The sizes a click steps through, in order.
    steps: { type: Array, default: ["default", "expanded"] },
    // The frame's finish.
    frameColor: { type: String, default: "graphite" }
  }

  #booted = false

  connect() {
    scopeOf(this).listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    this.#render()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  sizeValueChanged() {
    if (this.#booted) this.#render()
  }

  frameColorValueChanged() {
    if (this.#booted) this.#render()
  }

  // A click on the screen, or on the island (a click Enter and Space make
  // too): the next size of the steps.
  step(event) {
    const control = event.target.closest?.(CONTROLS)
    if (control && control !== this.islandTarget && this.screenTarget.contains(control)) return
    const steps = this.stepsValue.filter((size) => SIZES.includes(size))
    if (!steps.length) return
    this.#resize(steps[(steps.indexOf(this.sizeValue) + 1) % steps.length])
  }

  // A button's command (commandfor this element): --island-size or
  // --frame-color, to the button's value.
  command(event) {
    const value = event.source?.value
    if (event.command === "--island-size" && SIZES.includes(value)) this.#resize(value)
    if (event.command === "--frame-color" && FINISHES.includes(value) && value !== this.frameColorValue) {
      this.frameColorValue = value
      this.#render()
    }
  }

  #resize(size) {
    const previous = this.sizeValue
    if (size === previous) return
    this.sizeValue = size
    this.#render()
    this.dispatch("change", { detail: { size, previous } })
  }

  // Writes the state where the stylesheet and the page read it, touching
  // only what differs.
  #render() {
    const size = SIZES.includes(this.sizeValue) ? this.sizeValue : "default"
    const finish = FINISHES.includes(this.frameColorValue) ? this.frameColorValue : "graphite"
    const island = this.islandTarget
    const camera = CAMERA.includes(size)
    this.#write(island, "data-size", size)
    if (!camera) this.#write(island, "data-content", size)
    this.#write(island, "aria-expanded", String(!camera))
    this.#write(this.element, "data-frame-color", finish)

    const id = this.element.id
    if (!id) return
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(id)}"]`)) {
      const command = button.getAttribute("command")
      const current = command === "--island-size" ? size : command === "--frame-color" ? finish : null
      if (current !== null) this.#write(button, "aria-pressed", String(button.value === current))
    }
    for (const label of document.querySelectorAll(`[${FOR}="${CSS.escape(id)}"]`)) {
      if (label.textContent !== size) label.textContent = size
    }
  }

  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }

  // A morph puts the server's attributes back: show the values again (a
  // morph that changed a value has already called its callback).
  #morphed(event) {
    if (event.target === this.element) this.#render()
  }
}
