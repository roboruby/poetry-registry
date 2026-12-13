// The product detail block's browser work, nothing the server owns. The
// quantity's Decrease and Increase step the number input by one through
// its number value, and the number it commits from typing or its arrow
// keys comes back on its change event; either way Decrease is
// aria-disabled at the least quantity and Increase at the greatest, and
// both keep their Tab stop, as the original's isDisabled buttons do. Add to
// Cart stamps its toast with the quantity and the chosen glaze written
// into the server's words; Buy it now stamps its own. One toast of each
// kind at a time, so a second press replaces the first, as the original's
// uniqueID does. A Turbo morph puts the server's quantity and button
// states back, so they are written again after one from this state. The
// hero needs no script: the gallery's style shows the picture whose
// thumbnail is checked.
//
// Adapted from Astryx's template-product-detail (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOAST = "poetry--core--toast"
const NUMBER = "community--astryx-component-number-input"

export default class extends Controller {
  static targets = [ "decrease", "increase", "glaze" ]
  static values = { id: String, quantity: Number, min: Number, max: Number, glazes: Object, cartWords: String }

  #count = null
  #morphQueued = false
  #onMorph = null

  /** Starts from the server's quantity once, and listens for morphs. */
  connect() {
    if (this.#count === null) this.#count = this.quantityValue
    this.#onMorph = () => {
      if (this.#morphQueued) return
      this.#morphQueued = true
      queueMicrotask(() => {
        this.#morphQueued = false
        this.#write()
        this.#paint()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    this.#paint()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
    this.#onMorph = null
  }

  /** Decrease: one less, never below the least. */
  decrease(event) {
    if (this.#held(event)) return
    this.#set(Math.max(this.minValue, this.#quantity() - 1))
  }

  /** Increase: one more, never above the greatest. */
  increase(event) {
    if (this.#held(event)) return
    this.#set(Math.min(this.maxValue, this.#quantity() + 1))
  }

  /**
   * The number input committed a number (typed, or its arrow keys): the
   * buttons follow it.
   *
   * @param {CustomEvent} event
   */
  follow(event) {
    if (!(event.target instanceof Element) || !this.element.contains(event.target)) return
    this.#count = event.detail?.value ?? null
    this.#paint()
  }

  /** Add to Cart: its toast, with the quantity and the glaze. */
  cart() {
    const words = this.cartWordsValue
      .replace("%{quantity}", () => String(this.#quantity()))
      .replace("%{glaze}", () => this.#glaze())
    this.#stamp("add-to-cart", words)
  }

  /**
   * A demo button: its toast as the server wrote it.
   *
   * @param {Event} event
   */
  toast(event) {
    const key = event.currentTarget.dataset.astryxTemplateProductDetailToast
    if (key) this.#stamp(key)
  }

  // A disabled button keeps its focus and its clicks; it does nothing.
  #held(event) {
    if (event.currentTarget.getAttribute("aria-disabled") !== "true") return false
    event.preventDefault()
    return true
  }

  // The quantity, or the least while the field is empty, as the original's
  // quantity ?? 1.
  #quantity() {
    return this.#count ?? this.minValue
  }

  #set(count) {
    this.#count = count
    this.#write()
    this.#paint()
  }

  // The number input shows the quantity through its number value; writing
  // the number it already holds changes nothing.
  #write() {
    if (this.#count === null) return
    const field = this.element.querySelector(`[data-controller~="${NUMBER}"]`)
    const name = `data-${NUMBER}-number-value`
    const text = String(this.#count)
    if (field && field.getAttribute(name) !== text) field.setAttribute(name, text)
  }

  #paint() {
    const count = this.#quantity()
    if (this.hasDecreaseTarget) this.#disable(this.decreaseTarget, count <= this.minValue)
    if (this.hasIncreaseTarget) this.#disable(this.increaseTarget, count >= this.maxValue)
  }

  #disable(button, off) {
    if (off && button.getAttribute("aria-disabled") !== "true") button.setAttribute("aria-disabled", "true")
    if (!off && button.hasAttribute("aria-disabled")) button.removeAttribute("aria-disabled")
  }

  // The chosen glaze's label, read from its segmented control's choice.
  #glaze() {
    const chosen = this.hasGlazeTarget ? this.glazeTarget.querySelector('[data-value][aria-checked="true"]') : null
    const value = chosen?.dataset.value ?? ""
    return this.glazesValue[value] ?? value
  }

  // Replaces the toast of this kind still showing, then stamps the block's
  // template for it, its words first written into the template when given.
  #stamp(key, words = null) {
    const name = `${this.idValue}-${key}`
    const template = document.getElementById(`${this.idValue}-toast-${key}`)
    if (!(template instanceof HTMLTemplateElement)) return

    if (words !== null) {
      const title = template.content.querySelector('[data-slot="toast-title"]')
      if (title && title.textContent !== words) title.textContent = words
    }
    document.querySelectorAll(`[data-astryx-template-product-detail-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }
}
