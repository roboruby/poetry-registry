// Colour picker: keeps the controls in the popover and the trigger's
// swatch on one colour. The area, any hsb slider and the hex field each
// dispatch change as they move; the picker turns that into hue,
// saturation and brightness, repaints the trigger's swatch, hands the
// colour to the other controls, and dispatches change with detail.value
// as #RRGGBB. The controls take a new colour the way they take one from
// the server: their value attributes are rewritten and a
// turbo:morph-element tells them to adopt it. The controller sits on the
// panel, so it travels with it when the popover moves to body.
//
// Adapted from React Aria's css-colorpicker (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const AREA = "community--react-aria-css-colorarea"
const SLIDER = "community--react-aria-css-colorslider"
const FIELD = "community--react-aria-css-colorfield"

export default class extends Controller {
  static events = ["change"]

  static values = {
    hue: Number,
    saturation: Number,
    brightness: Number,
    // The id of the trigger's swatch, which stays outside the panel.
    swatch: String
  }

  #color = { h: 0, s: 0, v: 0 }
  #server = null
  #morphQueued = false

  connect() {
    this.#adopt()
    this.onArea = (event) => this.#take(event, { h: event.detail.hue, s: event.detail.saturation, v: event.detail.brightness })
    this.onSlider = (event) => {
      const key = { hue: "h", saturation: "s", brightness: "v" }[event.detail.channel]
      if (key) this.#take(event, { ...this.#color, [key]: event.detail.value })
    }
    this.onField = (event) => {
      const hsb = this.#fromHex(event.detail.value)
      if (hsb) this.#take(event, hsb)
    }
    this.onMorph = (event) => {
      if (event.target !== this.element || this.#morphQueued) return
      this.#morphQueued = true
      queueMicrotask(() => {
        this.#morphQueued = false
        this.#morphed()
      })
    }
    this.element.addEventListener(`${AREA}:change`, this.onArea)
    this.element.addEventListener(`${SLIDER}:change`, this.onSlider)
    this.element.addEventListener(`${FIELD}:change`, this.onField)
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener(`${AREA}:change`, this.onArea)
    this.element.removeEventListener(`${SLIDER}:change`, this.onSlider)
    this.element.removeEventListener(`${FIELD}:change`, this.onField)
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  #take(event, color) {
    const next = { h: Number(color.h), s: Number(color.s), v: Number(color.v) }
    const source = event.target.closest(`[data-controller~="${AREA}"], [data-controller~="${SLIDER}"], [data-controller~="${FIELD}"]`)
    const changed = this.#hex(next) !== this.#hex(this.#color) || next.h !== this.#color.h
    this.#color = next
    this.#paintSwatch()
    this.#push(source)
    if (changed) this.dispatch("change", { detail: { value: this.#hex(next) } })
  }

  // Hands the colour to every control but the one that moved. Each adopts
  // a value on a morph only when it differs from the last one it adopted,
  // so a placeholder goes first; the controls that adopt on a microtask get
  // one turn per step, and the last morph has each paint what it adopted.
  async #push(source = null) {
    const controls = [...this.element.querySelectorAll(`[data-controller~="${AREA}"], [data-controller~="${SLIDER}"], [data-controller~="${FIELD}"]`)]
      .filter((control) => control !== source)
    if (!controls.length) return
    const color = { ...this.#color }
    for (const placeholder of [true, false]) {
      for (const control of controls) this.#write(control, color, placeholder)
      for (const control of controls) this.#morph(control)
      await Promise.resolve()
    }
    for (const control of controls) this.#morph(control)
  }

  #write(control, { h, s, v }, placeholder) {
    if (control.matches(`[data-controller~="${AREA}"]`)) {
      if (control.getAttribute(`data-${AREA}-space-value`) === "hsl") return
      control.setAttribute(`data-${AREA}-hue-value`, String(placeholder ? -1 : h))
      control.setAttribute(`data-${AREA}-x-value`, String(s))
      control.setAttribute(`data-${AREA}-y-value`, String(v))
    } else if (control.matches(`[data-controller~="${SLIDER}"]`)) {
      if (control.getAttribute(`data-${SLIDER}-space-value`) !== "hsb") return
      control.setAttribute(`data-${SLIDER}-color-value`, JSON.stringify(placeholder ? [-1, -1, -1, 1] : [h, s, v, 1]))
    } else {
      control.setAttribute(`data-${FIELD}-value-value`, placeholder ? "" : this.#hex({ h, s, v }))
    }
  }

  #morph(control) {
    control.dispatchEvent(new CustomEvent("turbo:morph-element", { bubbles: false }))
  }

  #paintSwatch() {
    const swatch = this.swatchValue && document.getElementById(this.swatchValue)
    if (!swatch) return
    const hex = this.#hex(this.#color)
    swatch.style.setProperty("--swatch-color", hex)
    swatch.setAttribute("aria-label", hex)
  }

  // A morph of the panel brings the server's markup back: a new server
  // colour wins, otherwise the picked colour is handed out again.
  #morphed() {
    const server = this.#serverValue()
    if (this.#server && ["h", "s", "v"].some((key) => server[key] !== this.#server[key])) {
      this.#adopt()
    } else {
      this.#push()
    }
    this.#paintSwatch()
  }

  #adopt() {
    this.#server = this.#serverValue()
    this.#color = { ...this.#server }
  }

  #serverValue() {
    return { h: this.hueValue, s: this.saturationValue, v: this.brightnessValue }
  }

  #hex({ h, s, v }) {
    const sat = s / 100
    const val = v / 100
    const f = (n) => {
      const k = (n + h / 60) % 6
      return val - val * sat * Math.max(0, Math.min(k, 4 - k, 1))
    }
    return `#${[5, 3, 1].map((n) => Math.round(f(n) * 255).toString(16).padStart(2, "0")).join("").toUpperCase()}`
  }

  #fromHex(text) {
    const match = /^#?([0-9a-f]{6})$/i.exec(String(text || ""))
    if (!match) return null
    const [r, g, b] = match[1].match(/../g).map((pair) => parseInt(pair, 16) / 255)
    const max = Math.max(r, g, b)
    const delta = max - Math.min(r, g, b)
    let h = 0
    if (delta) {
      if (max === r) h = 60 * (((g - b) / delta) % 6)
      else if (max === g) h = 60 * ((b - r) / delta + 2)
      else h = 60 * ((r - g) / delta + 4)
    }
    // A grey has no hue of its own: it keeps the one the picker had.
    const round = (n) => Math.round(n * 100) / 100
    return { h: delta ? round((h + 360) % 360) : this.#color.h, s: round(max ? (delta / max) * 100 : 0), v: round(max * 100) }
  }
}
