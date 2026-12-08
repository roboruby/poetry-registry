// Colour field: the input takes hex characters only (a keystroke that
// would make anything else is undone). Blur or Enter commits: #rgb or
// #rrggbb (the # optional) is written back as #RRGGBB, text that is not a
// colour reverts to the last value, and an empty field clears it. Arrow
// Up / Page Up add one to the colour's hex number, Arrow Down / Page Down
// take one away, Home goes to #000000 and End to #FFFFFF. Every committed
// change dispatches change with detail.value; a change made while the
// input has focus (an arrow key, Enter) is also announced, as the
// original's live region reads the new colour. A Turbo morph that brings
// a new server value adopts it, otherwise the committed value is written
// back.
//
// With a channel value the field edits that one channel as a number, as
// the original's channel mode does. The colour is held in the channel's
// space (hsl, hsb or rgb) so steps do not drift. Typing takes digits, a
// point, a sign and the unit; blur or Enter clamps the number to the
// channel's range and snaps it to whole steps (text that is no number
// reverts, an empty field clears the colour); the arrows and Page keys
// step it by one, Home and End go to the ends of the range. The number
// shows as the original formats it (300°, 45%, 128), and change carries
// detail { value, channel }: the whole colour as #RRGGBB (#RRGGBBAA when
// translucent) and the channel's number. A hidden field under the name
// holds the colour.
//
// Keyboard focus is marked on the input as data-focus-visible ("true"
// when focus came from the keyboard, "false" after a pointer press), as
// the original tells the two apart: a text input matches :focus-visible
// on a click too. The Tailwind colour field's look keys its ring on it.
//
// Adapted from React Aria's css-colorfield (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"
import { announce } from "@poetry/controllers/helpers/announce"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const PARTIAL = /^#?[0-9a-f]{0,6}$/i
const FULL = /^#?([0-9a-f]{3}|[0-9a-f]{6})$/i
const MAX = 0xffffff
// Keys that do not make the last interaction a keyboard one on their own.
const MODIFIERS = new Set(["Control", "Shift", "Meta"])
const NUMBER = /^-?\d*(\.\d*)?\s*[%°]?$/
const COLOR = /^#?([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i
// Each channel's place in its space, its range and its format.
const CHANNELS = {
  hue: { index: 0, max: 360, format: { style: "unit", unit: "degree", unitDisplay: "narrow" } },
  saturation: { index: 1, max: 100, format: { style: "percent" } },
  lightness: { index: 2, max: 100, format: { style: "percent" } },
  brightness: { index: 2, max: 100, format: { style: "percent" } },
  red: { index: 0, max: 255, format: { style: "decimal" } },
  green: { index: 1, max: 255, format: { style: "decimal" } },
  blue: { index: 2, max: 255, format: { style: "decimal" } },
  alpha: { index: 3, max: 100, format: { style: "percent" } }
}

export default class extends Controller {
  static targets = ["input"]
  static events = ["change"]

  static values = {
    // The value the server rendered, as #RRGGBB or "".
    value: { type: String, default: "" },
    channel: String,
    colorSpace: String,
    name: String
  }

  #committed = ""
  #server = ""
  #text = ""
  #pointer = false
  // Channel mode: [first, second, third, alpha] in the channel's space, or null.
  #color = null

  connect() {
    this.#adopt()
    if (this.channelValue) this.#holder()
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#morphed()))
    scope.listen(document, "pointerdown", () => { this.#pointer = true }, { capture: true })
    scope.listen(document, "keydown", (event) => this.#modality(event), { capture: true })
    scope.listen(this.inputTarget, "focus", () => this.#markFocus())
    scope.listen(this.inputTarget, "blur", () => this.inputTarget.removeAttribute("data-focus-visible"))
  }

  disconnect() {
    teardown(this)
  }

  type() {
    const input = this.inputTarget
    if ((this.channelValue ? NUMBER : PARTIAL).test(input.value)) {
      this.#text = input.value
      return
    }
    const caret = Math.max(0, (input.selectionStart ?? this.#text.length) - (input.value.length - this.#text.length))
    input.value = this.#text
    input.setSelectionRange(caret, caret)
  }

  key(event) {
    if (this.inputTarget.disabled || this.inputTarget.readOnly) return
    if (this.channelValue) return this.#channelKey(event)
    switch (event.key) {
      case "Enter":
        this.commit()
        return
      case "ArrowUp":
      case "PageUp":
        this.#step(1)
        break
      case "ArrowDown":
      case "PageDown":
        this.#step(-1)
        break
      case "Home":
        this.#set(0)
        break
      case "End":
        this.#set(MAX)
        break
      default:
        return
    }
    event.preventDefault()
  }

  commit() {
    if (this.channelValue) return this.#commitChannel()
    const text = this.inputTarget.value.trim()
    if (text === "") {
      this.#apply("")
    } else {
      const parsed = this.#parse(text)
      this.#apply(parsed === null ? this.#committed : this.#format(parsed))
    }
  }

  #step(delta) {
    const current = this.#parse(this.inputTarget.value.trim()) ?? this.#parse(this.#committed) ?? 0
    this.#set(Math.min(MAX, Math.max(0, current + delta)))
  }

  #set(number) {
    this.#apply(this.#format(number))
  }

  #apply(hex) {
    this.inputTarget.value = hex
    this.#text = hex
    if (hex === this.#committed) return
    this.#committed = hex
    this.dispatch("change", { detail: { value: hex } })
    if (hex !== "" && document.activeElement === this.inputTarget) announce(hex, "assertive")
  }

  // A key press makes the last interaction a keyboard one; Escape in a
  // field focused by a click turns its ring on, as in the original.
  #modality(event) {
    if (event.metaKey || event.ctrlKey || MODIFIERS.has(event.key)) return
    this.#pointer = false
    if (event.key === "Escape" && event.target === this.inputTarget) this.#markFocus()
  }

  #markFocus() {
    const value = String(!this.#pointer)
    if (this.inputTarget.getAttribute("data-focus-visible") !== value) {
      this.inputTarget.setAttribute("data-focus-visible", value)
    }
  }

  #parse(text) {
    const match = FULL.exec(text)
    if (!match) return null
    const digits = match[1].length === 3 ? [...match[1]].map((c) => c + c).join("") : match[1]
    return parseInt(digits, 16)
  }

  #format(number) {
    return `#${number.toString(16).padStart(6, "0").toUpperCase()}`
  }

  #morphed() {
    if (this.valueValue !== this.#server) {
      this.#adopt()
    } else {
      this.inputTarget.value = this.#committed
      this.#text = this.#committed
    }
  }

  #adopt() {
    this.#server = this.valueValue
    this.#committed = this.valueValue
    this.#text = this.inputTarget.value
    if (this.channelValue) {
      this.#color = this.#toSpace(this.valueValue)
      this.#committed = this.inputTarget.value
    }
  }

  // --- channel mode ---------------------------------------------------------

  get #channel() {
    return CHANNELS[this.channelValue]
  }

  #channelKey(event) {
    const { max } = this.#channel
    switch (event.key) {
      case "Enter":
        this.commit()
        return
      case "ArrowUp":
      case "PageUp":
        this.#nudge(1)
        break
      case "ArrowDown":
      case "PageDown":
        this.#nudge(-1)
        break
      case "Home":
        this.#setChannel(0)
        break
      case "End":
        this.#setChannel(max)
        break
      default:
        return
    }
    event.preventDefault()
  }

  // One step from what is typed, or from the colour held.
  #nudge(delta) {
    const typed = this.#number(this.inputTarget.value)
    const current = typed ?? this.#channelOf(this.#color) ?? 0
    this.#setChannel(Math.round(current + delta))
  }

  #commitChannel() {
    const text = this.inputTarget.value.trim()
    if (text === "") return this.#applyChannel(null)
    const number = this.#number(text)
    if (number === null) {
      this.inputTarget.value = this.#committed
      this.#text = this.#committed
      return
    }
    this.#setChannel(Math.round(number))
  }

  #setChannel(number) {
    const { index, max } = this.#channel
    const color = this.#color ? [...this.#color] : this.#toSpace("#000000")
    color[index] = Math.min(max, Math.max(0, number)) / (index === 3 ? 100 : 1)
    this.#applyChannel(color)
  }

  #applyChannel(color) {
    this.#color = color
    const text = color ? this.#formatChannel(this.#channelOf(color)) : ""
    this.inputTarget.value = text
    this.#text = text
    if (text === this.#committed) return
    this.#committed = text
    const hex = color ? this.#toHex(color) : ""
    const field = this.#holder()
    if (field) field.value = hex
    this.dispatch("change", { detail: { value: hex, channel: color ? this.#channelOf(color) : null } })
    if (text !== "" && document.activeElement === this.inputTarget) announce(text, "assertive")
  }

  #channelOf(color) {
    if (!color) return null
    const { index } = this.#channel
    return index === 3 ? Math.round(color[3] * 10000) / 100 : color[index]
  }

  #number(text) {
    if (!NUMBER.test(text.trim())) return null
    const number = parseFloat(text)
    return Number.isNaN(number) ? null : number
  }

  #formatChannel(number) {
    const { format } = this.#channel
    const value = format.style === "percent" ? number / 100 : number
    try {
      return new Intl.NumberFormat(document.documentElement.lang || "en-US", format).format(value)
    } catch {
      return String(number)
    }
  }

  // The hidden field holding the whole colour; made here when the page
  // did not render one.
  #holder() {
    if (!this.nameValue) return null
    let field = this.element.querySelector('[data-slot="react-aria-css-colorfield-value"]')
    if (!field) {
      field = document.createElement("input")
      field.type = "hidden"
      field.name = this.nameValue
      field.value = this.valueValue
      field.dataset.slot = "react-aria-css-colorfield-value"
      this.element.append(field)
    }
    return field
  }

  // Hex to [first, second, third, alpha] in the channel's space, rounded
  // to hundredths as the original's conversions are.
  #toSpace(hex) {
    const match = COLOR.exec(hex || "")
    if (!match) return null
    let digits = match[1]
    if (digits.length === 3) digits = [...digits].map((c) => c + c).join("")
    const [r, g, b] = [0, 2, 4].map((i) => parseInt(digits.slice(i, i + 2), 16))
    const alpha = digits.length === 8 ? Math.round(parseInt(digits.slice(6), 16) / 255 * 100) / 100 : 1
    const space = this.colorSpaceValue
    if (space === "rgb") return [r, g, b, alpha]

    const [red, green, blue] = [r, g, b].map((v) => v / 255)
    const max = Math.max(red, green, blue)
    const min = Math.min(red, green, blue)
    const delta = max - min
    let hue = 0
    if (delta !== 0) {
      if (max === red) hue = ((green - blue) / delta) % 6
      else if (max === green) hue = (blue - red) / delta + 2
      else hue = (red - green) / delta + 4
    }
    hue = ((Math.round(hue * 60 * 100) / 100) % 360 + 360) % 360
    const round = (v) => Math.round(v * 10000) / 100
    if (space === "hsb") return [hue, round(max === 0 ? 0 : delta / max), round(max), alpha]
    const lightness = (max + min) / 2
    const saturation = delta === 0 ? 0 : delta / (1 - Math.abs(2 * lightness - 1))
    return [hue, round(saturation), round(lightness), alpha]
  }

  #toHex(color) {
    const space = this.colorSpaceValue
    let rgb
    if (space === "rgb") {
      rgb = color.slice(0, 3)
    } else {
      const [h, s, third] = [color[0], color[1] / 100, color[2] / 100]
      const f = space === "hsb"
        ? (n) => { const k = (n + h / 60) % 6; return third - third * s * Math.max(0, Math.min(k, 4 - k, 1)) }
        : (n) => { const k = (n + h / 30) % 12; const a = s * Math.min(third, 1 - third); return third - a * Math.max(-1, Math.min(k - 3, 9 - k, 1)) }
      rgb = space === "hsb" ? [f(5), f(3), f(1)].map((v) => v * 255) : [f(0), f(8), f(4)].map((v) => v * 255)
    }
    const pair = (v) => Math.round(Math.min(255, Math.max(0, v))).toString(16).padStart(2, "0")
    const alpha = color[3] < 1 ? pair(color[3] * 255) : ""
    return `#${rgb.map(pair).join("")}${alpha}`.toUpperCase()
  }
}
