// Text that shows an animated image through its letters. The words are
// drawn in the fallback colour; the controller loads the image off screen
// and, once it has, sets it as the words' background and marks the text
// data-loaded, which clips the image to the glyphs over a transparent
// fill. A failed load leaves the fallback colour. A control anywhere on
// the page changes the text, the image, the size, the weight or the font
// when it names this element (data-cult-ui-text-gif-for: its id) and an
// option (data-cult-ui-text-gif-option: text, gif_url, size, weight, font):
// an input as it is typed in, a select as it changes.
//
// Adapted from cult-ui's text-gif (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const FOR = "data-cult-ui-text-gif-for"
const OPTION = "data-cult-ui-text-gif-option"
const FALLBACK = "--community-cult-ui-text-gif-fallback"
const DEFAULT_DURATION = 300
// Each option a control may name, with its value's name.
const OPTIONS = { text: "text", gif_url: "gifUrl", size: "size", weight: "weight", font: "font" }
// The events a control may report a new setting with.
const CONTROL_EVENTS = ["input", "change", "poetry:select:change"]

/**
 * What a control's event says its setting is now: a select's value, else
 * the field's own.
 *
 * @param {Event} event
 * @returns {string}
 */
function reading(event) {
  const detail = event.detail
  if (detail && typeof detail.value === "string") return detail.value
  return event.target.value
}

export default class extends Controller {
  static targets = ["text"]
  static values = {
    gifUrl: String,
    text: String,
    size: String,
    weight: String,
    font: String,
    fallbackColor: String,
    transitionDuration: { type: Number, default: DEFAULT_DURATION }
  }

  #image = null
  #booted = false

  connect() {
    const scope = scopeOf(this)
    for (const type of CONTROL_EVENTS) scope.listen(document, type, (event) => this.#tune(event))
    scope.listen(this.element, "turbo:morph-element", () => this.#apply())
    this.#booted = true
    this.#apply()
    this.#load()
  }

  disconnect() {
    this.#booted = false
    this.#drop()
    teardown(this)
  }

  gifUrlValueChanged() { if (this.#booted) this.#load() }
  textValueChanged() { if (this.#booted) this.#apply() }
  sizeValueChanged() { if (this.#booted) this.#apply() }
  weightValueChanged() { if (this.#booted) this.#apply() }
  fontValueChanged() { if (this.#booted) this.#apply() }
  fallbackColorValueChanged() { if (this.#booted) this.#apply() }
  transitionDurationValueChanged() { if (this.#booted) this.#apply() }

  /**
   * Puts the options on the text, writing only what differs.
   *
   * @returns {void}
   */
  #apply() {
    if (!this.hasTextTarget) return
    const text = this.textTarget
    if (text.textContent !== this.textValue) text.textContent = this.textValue
    for (const name of ["size", "weight", "font"]) {
      const value = this[`${name}Value`]
      if (value && text.dataset[name] !== value) text.dataset[name] = value
    }
    if (this.fallbackColorValue && text.style.getPropertyValue(FALLBACK) !== this.fallbackColorValue) {
      text.style.setProperty(FALLBACK, this.fallbackColorValue)
    }
    const duration = `${this.transitionDurationValue}ms`
    if (this.transitionDurationValue !== DEFAULT_DURATION && text.style.transitionDuration !== duration) {
      text.style.transitionDuration = duration
    } else if (this.transitionDurationValue === DEFAULT_DURATION && text.style.transitionDuration) {
      text.style.removeProperty("transition-duration")
    }
  }

  /**
   * Loads the image off screen: the words go back to the fallback colour
   * at once, and take the image when it has loaded. A failure leaves them
   * in the fallback colour.
   *
   * @returns {void}
   */
  #load() {
    this.#drop()
    if (!this.hasTextTarget) return
    const text = this.textTarget
    text.removeAttribute("data-loaded")
    text.style.removeProperty("background-image")
    const url = this.gifUrlValue
    if (!url) return

    const image = new Image()
    this.#image = image
    image.onload = () => {
      if (this.#image !== image) return
      text.style.setProperty("background-image", `url(${JSON.stringify(url)})`)
      text.dataset.loaded = "true"
    }
    image.onerror = () => {
      if (this.#image === image) text.removeAttribute("data-loaded")
    }
    image.src = url
  }

  #drop() {
    if (!this.#image) return
    this.#image.onload = null
    this.#image.onerror = null
    this.#image = null
  }

  /**
   * Takes the setting of a control that names this element.
   *
   * @param {Event} event
   * @returns {void}
   */
  #tune(event) {
    const id = this.element.id
    const control = id && event.target?.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const name = OPTIONS[control.getAttribute(OPTION)]
    if (!name) return

    const next = String(reading(event) ?? "")
    if (name !== "text" && !next.trim()) return
    if (next !== this[`${name}Value`]) this[`${name}Value`] = next
  }
}
