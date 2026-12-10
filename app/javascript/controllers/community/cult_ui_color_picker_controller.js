// The colour picker's browser half. A click on the plane sets saturation
// and lightness from where it lands (clicks only, as the original takes
// them), the hue slider moves the hue, the text field applies a full
// #RRGGBB or hsl(h, s%, l%) as it is typed, and a preset applies itself.
// Each change shows at once: the trigger's text and swatch, the plane's
// hue, the handle, the field and the preset's check. The colour then
// leaves as hsl(h, s%, l%) in a change event and the hidden input. Text
// that is no colour yet shows in the trigger and changes nothing else.
// A reset of the host's form returns the picker to its first colour. The
// server renders the first state; this re-applies it after a morph.
//
// Adapted from cult-ui's color-picker (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const HEX_TEXT = /^#[0-9A-Fa-f]{6}$/
const HSL_TEXT = /^hsl\(\d+,\s*\d+%,\s*\d+%\)$/
const NUMBER = /\d+(\.\d+)?/g
const PRESET = "[data-cult-ui-color-picker-preset]"
const PLANE = '[data-slot="cult-ui-color-picker-plane"]'
const HUE = '[data-slot="cult-ui-color-picker-hue"]'
const INPUT = "[data-cult-ui-color-picker-input]"

// The original's conversions, as it wrote them.
const hslToHex = (h, s, l) => {
  l /= 100
  const a = (s * Math.min(l, 1 - l)) / 100
  const f = (n) => {
    const k = (n + h / 30) % 12
    const color = l - a * Math.max(Math.min(k - 3, 9 - k, 1), -1)
    return Math.round(255 * color).toString(16).padStart(2, "0")
  }
  return `#${f(0)}${f(8)}${f(4)}`
}

const hexToHsl = (hex) => {
  const result = /^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i.exec(hex)
  if (!result) return [0, 0, 0]

  const r = parseInt(result[1], 16) / 255
  const g = parseInt(result[2], 16) / 255
  const b = parseInt(result[3], 16) / 255
  const max = Math.max(r, g, b)
  const min = Math.min(r, g, b)
  let h = 0
  let s = 0
  const l = (max + min) / 2

  if (max !== min) {
    const d = max - min
    s = l > 0.5 ? d / (2 - max - min) : d / (max + min)
    switch (max) {
      case r:
        h = (g - b) / d + (g < b ? 6 : 0)
        break
      case g:
        h = (b - r) / d + 2
        break
      case b:
        h = (r - g) / d + 4
        break
    }
    h /= 6
  }

  return [Math.round(h * 360), Math.round(s * 100), Math.round(l * 100)]
}

// The first three numbers in a text, 0 for any missing.
const numbers = (text) => {
  const found = text.match(NUMBER)?.map(Number) || []
  return [0, 1, 2].map((index) => found[index] ?? 0)
}

const normalizeColor = (color) => {
  if (color.startsWith("#")) return color.toUpperCase()
  if (color.startsWith("hsl")) {
    const [h, s, l] = numbers(color)
    return `hsl(${Math.round(h)}, ${Math.round(s)}%, ${Math.round(l)}%)`
  }
  return color
}

const trimColorString = (color, maxLength = 20) =>
  color.length <= maxLength ? color : `${color.slice(0, maxLength - 3)}...`

export default class extends Controller {
  static values = { color: String }

  #hsl = [0, 0, 0]
  #text = ""
  #panel = null
  #form = null
  #onPanelClick = (event) => this.#panelClick(event)
  #onPanelInput = (event) => this.#panelInput(event)
  #onReset = () => setTimeout(() => this.#change(this.colorValue))
  #reapply = () => queueMicrotask(() => this.#render())

  connect() {
    this.#take(this.colorValue)
    this.element.addEventListener("turbo:morph-element", this.#reapply)
    this.#form = this.element.closest("form")
    this.#form?.addEventListener("reset", this.#onReset)
    this.#render()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
    this.#form?.removeEventListener("reset", this.#onReset)
    this.#form = null
    this.#unbindPanel()
  }

  // poetry:popover:open: the panel's listeners ride it wherever it moves.
  opened() {
    this.#bindPanel()
  }

  // --- the original's handleColorChange ---

  #take(color) {
    const normalized = normalizeColor(String(color ?? ""))
    this.#text = normalized
    this.#hsl = normalized.startsWith("#") ? hexToHsl(normalized) : numbers(normalized)
  }

  #change(color) {
    this.#take(color)
    this.#render()
    const [h, s, l] = this.#hsl
    this.dispatch("change", { detail: { value: this.#value(), hex: hslToHex(h, s, l) } })
  }

  #value() {
    const [h, s, l] = this.#hsl
    return `hsl(${h.toFixed(1)}, ${s.toFixed(1)}%, ${l.toFixed(1)}%)`
  }

  // --- the panel's events ---

  #panelClick(event) {
    const preset = event.target.closest?.(PRESET)
    if (preset) return this.#change(preset.dataset.cultUiColorPickerPreset)

    const plane = event.target.closest?.(PLANE)
    if (!plane) return

    const rect = plane.getBoundingClientRect()
    const s = Math.round(((event.clientX - rect.left) / rect.width) * 100)
    const l = Math.round(100 - ((event.clientY - rect.top) / rect.height) * 100)
    this.#change(`hsl(${this.#hsl[0]}, ${s}%, ${l}%)`)
  }

  #panelInput(event) {
    const field = event.target
    if (field.matches?.(HUE)) {
      const [, s, l] = this.#hsl
      return this.#change(`hsl(${Number(field.value)}, ${s}%, ${l}%)`)
    }
    if (!field.matches?.(INPUT)) return

    if (HEX_TEXT.test(field.value) || HSL_TEXT.test(field.value)) return this.#change(field.value)

    this.#text = field.value
    this.#render()
  }

  // --- state to DOM, writing only what differs ---

  #render() {
    this.#bindPanel()
    const [h, s, l] = this.#hsl
    const text = this.#text
    const paint = CSS.supports("color", text) ? text : null

    for (const holder of [this.element, this.#body()]) {
      if (!holder) continue
      this.#setVar(holder, "--cult-ui-color-picker-hue", String(h))
      this.#setVar(holder, "--cult-ui-color-picker-saturation", `${s}%`)
      this.#setVar(holder, "--cult-ui-color-picker-lightness", `${l}%`)
      if (paint) this.#setVar(holder, "--cult-ui-color-picker-color", paint)
    }

    const label = this.element.querySelector('[data-slot="cult-ui-color-picker-text"]')
    const shown = trimColorString(text)
    if (label && label.textContent !== shown) label.textContent = shown

    const hue = this.#panel?.querySelector(HUE)
    if (hue && Number(hue.value) !== Math.round(h)) hue.value = String(h)

    const input = this.#panel?.querySelector(INPUT)
    if (input && input.value !== text) input.value = text

    for (const preset of this.#panel?.querySelectorAll(PRESET) ?? []) {
      const on = String(preset.dataset.cultUiColorPickerPreset === text)
      if (preset.getAttribute("aria-pressed") !== on) preset.setAttribute("aria-pressed", on)
    }

    const field = this.element.querySelector("input[data-cult-ui-color-picker-field]")
    const value = this.#value()
    if (field && field.value !== value) field.value = value
  }

  #setVar(element, name, value) {
    if (element.style.getPropertyValue(name) !== value) element.style.setProperty(name, value)
  }

  // --- the parts, portal-safe ---

  #trigger() {
    return this.element.querySelector("[data-cult-ui-color-picker-trigger]")
  }

  #body() {
    return this.#panel?.querySelector('[data-slot="cult-ui-color-picker-body"]')
  }

  // The panel is found through the trigger's aria-controls id: it moves to
  // body while open, out of this element.
  #bindPanel() {
    const id = this.#trigger()?.getAttribute("aria-controls")
    const panel = (id && document.getElementById(id)) || this.element.querySelector('[data-slot="popover-content"]')
    if (panel === this.#panel) return

    this.#unbindPanel()
    this.#panel = panel
    panel?.addEventListener("click", this.#onPanelClick)
    panel?.addEventListener("input", this.#onPanelInput)
  }

  #unbindPanel() {
    this.#panel?.removeEventListener("click", this.#onPanelClick)
    this.#panel?.removeEventListener("input", this.#onPanelInput)
    this.#panel = null
  }
}
