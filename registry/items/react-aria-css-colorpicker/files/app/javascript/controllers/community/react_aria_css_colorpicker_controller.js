// Colour picker: keeps the controls in the popover and the trigger's
// swatch on one colour. The area, any hsb slider and the hex field each
// dispatch change as they move; the picker turns that into hue,
// saturation and brightness, repaints the trigger's swatch and names it
// in words as the original does ("cyan blue"), hands the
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

// The swatch's name in words, as the original names a colour ("cyan blue",
// "dark vibrant magenta"); the server names it the same way
// (react-aria-css-colorswatch's ColorName). The picker's colour is always
// opaque. Adapted from React Aria (Apache-2.0, Copyright 2020 Adobe),
// https://github.com/adobe/react-spectrum: getColorName, getOklchHue and
// toOKLCH from packages/react-stately/src/color/Color.ts, with the words of
// packages/react-stately/intl/color/en-US.json.
const ORANGE_LIGHTNESS_THRESHOLD = 0.68
const YELLOW_GREEN_LIGHTNESS_THRESHOLD = 0.85
const MAX_DARK_LIGHTNESS = 0.55
const GRAY_THRESHOLD = 0.001
const OKLCH_HUES = [
  [0, "pink"], [15, "red"], [48, "orange"], [94, "yellow"], [135, "green"],
  [175, "cyan"], [264, "blue"], [284, "purple"], [320, "magenta"], [349, "pink"]
]
const LIN_SRGB_TO_XYZ = [
  506752 / 1228815, 87881 / 245763, 12673 / 70218,
  87098 / 409605, 175762 / 245763, 12673 / 175545,
  7918 / 409605, 87881 / 737289, 1001167 / 1053270
]
const XYZ_TO_LMS = [
  0.819022437996703, 0.3619062600528904, -0.1288737815209879,
  0.0329836539323885, 0.9292868615863434, 0.0361446663506424,
  0.0481771893596242, 0.2642395317527308, 0.6335478284694309
]
const LMS_TO_OKLAB = [
  0.210454268309314, 0.7936177747023054, -0.0040720430116193,
  1.9779985324311684, -2.42859224204858, 0.450593709617411,
  0.0259040424655478, 0.7827717124575296, -0.8086757549230774
]

const multiply = (m, x, y, z) => [m[0] * x + m[1] * y + m[2] * z, m[3] * x + m[4] * y + m[5] * z, m[6] * x + m[7] * y + m[8] * z]
const linear = (v) => (Math.abs(v) <= 0.04045 ? v / 12.92 : (v < 0 ? -1 : 1) * Math.pow((Math.abs(v) + 0.055) / 1.055, 2.4))

// r, g, b from 0 to 255 to OKLCH (lightness, chroma, hue in degrees).
function oklch(r, g, b) {
  const [x, y, z] = multiply(LIN_SRGB_TO_XYZ, linear(r / 255), linear(g / 255), linear(b / 255))
  const [l, a, bb] = multiply(LMS_TO_OKLAB, ...multiply(XYZ_TO_LMS, x, y, z).map(Math.cbrt))
  const hue = (Math.atan2(bb, a) * 180) / Math.PI
  return [l, Math.sqrt(a ** 2 + bb ** 2), hue >= 0 ? hue : hue + 360]
}

function oklchHue(l, c, h) {
  if (c < GRAY_THRESHOLD) return ["gray", l]
  for (let i = 0; i < OKLCH_HUES.length; i++) {
    let [hue, name] = OKLCH_HUES[i]
    const [nextHue, nextName] = OKLCH_HUES[i + 1] || [360, "pink"]
    if (h >= hue && h < nextHue) {
      // Orange splits into brown and orange by lightness.
      if (name === "orange") {
        if (l < ORANGE_LIGHTNESS_THRESHOLD) name = "brown"
        else l = l - ORANGE_LIGHTNESS_THRESHOLD + MAX_DARK_LIGHTNESS
      }
      // At least halfway to the next hue, its name is added; yellow shifts toward green when darker.
      if (h > hue + (nextHue - hue) / 2 && name !== nextName) name = `${name} ${nextName}`
      else if (name === "yellow" && l < YELLOW_GREEN_LIGHTNESS_THRESHOLD) name = "yellow green"
      return [name, l]
    }
  }
  return ["gray", l]
}

function colorName(r, g, b) {
  let [l, c, h] = oklch(r, g, b)
  if (l > 0.999) return "white"
  if (l < 0.001) return "black"
  let hue
  ;[hue, l] = oklchHue(l, c, h)
  let chroma = ""
  if (c <= 0.1 && c >= GRAY_THRESHOLD) chroma = l >= 0.7 ? "pale" : "grayish"
  else if (c >= 0.15) chroma = "vibrant"
  let lightness = ""
  if (l < 0.3) lightness = "very dark"
  else if (l < MAX_DARK_LIGHTNESS) lightness = "dark"
  else if (l < 0.7) lightness = ""
  else if (l < 0.85) lightness = "light"
  else lightness = "very light"
  return `${lightness} ${chroma} ${hue}`.replace(/\s+/g, " ").trim()
}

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
    const [r, g, b] = hex.slice(1).match(/../g).map((pair) => parseInt(pair, 16))
    swatch.setAttribute("aria-label", colorName(r, g, b))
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
