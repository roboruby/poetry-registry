// Colour area: press or drag anywhere on the square to move the thumb to
// that point; the thumb's two range inputs take the keys (arrows step 1,
// Shift with an arrow, Page Up/Down and Home/End step a page: 15 degrees of
// hue, 17 of red, green or blue, 10 of the rest). The axes are any two
// channels of the area's space (saturation by brightness or lightness by
// default); the third channel and the alpha hold still. Each move repaints
// the thumb and dispatches change; release dispatches change-end. The
// server renders the starting state and the square's paint; a Turbo morph
// that brings a new value adopts it (and repaints the square when the held
// channel moved), otherwise the moved value is written back.
//
// Adapted from React Aria's css-colorarea (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const CHANNELS = { hsb: ["hue", "saturation", "brightness"], hsl: ["hue", "saturation", "lightness"], rgb: ["red", "green", "blue"] }
const AXES = { hsb: ["saturation", "brightness"], hsl: ["saturation", "lightness"], rgb: ["red", "green"] }
const MAX = { hue: 360, red: 255, green: 255, blue: 255 }
const PAGE = { hue: 15, red: 17, green: 17, blue: 17 }
const SPECTRUM = "hsl(0 100% 50%), hsl(60 100% 50%), hsl(120 100% 50%), hsl(180 100% 50%), hsl(240 100% 50%), hsl(300 100% 50%), hsl(360 100% 50%)"

export default class extends Controller {
  static targets = ["thumb", "xInput", "yInput"]
  static events = ["change", "change-end"]

  static values = {
    // hsb, hsl or rgb: the space the axes' channels belong to.
    space: { type: String, default: "hsb" },
    // The hue, in degrees, x and y in their channels' units, as the server
    // rendered them.
    hue: Number,
    x: Number,
    y: Number,
    // The channels across and up, the held third channel's value, and alpha.
    xChannel: String,
    yChannel: String,
    z: Number,
    alpha: { type: Number, default: 1 }
  }

  #color = { x: 0, y: 0, z: 0, alpha: 1 }
  #server = null
  #pointer = null
  #paintedZ = null

  connect() {
    this.#adopt()
    scopeOf(this).listen(this.element, "turbo:morph-element", () => this.#morphed())
  }

  disconnect() {
    this.#pointer = null
    teardown(this)
  }

  press(event) {
    if (this.#disabled() || event.button !== 0) return
    event.preventDefault()
    this.#pointer = event.pointerId
    try {
      this.element.setPointerCapture(event.pointerId)
    } catch (_error) {
      // the browser no longer tracks this pointer; the drag goes on without capture
    }
    this.xInputTarget.focus({ preventScroll: true })
    this.#moveTo(event)
  }

  drag(event) {
    if (this.#pointer === null || event.pointerId !== this.#pointer) return
    this.#moveTo(event)
  }

  release(event) {
    if (this.#pointer === null || event.pointerId !== this.#pointer) return
    this.#pointer = null
    try {
      this.element.releasePointerCapture(event.pointerId)
    } catch (_error) {
      // already released
    }
    this.dispatch("change-end", { detail: this.#detail() })
  }

  key(event) {
    if (this.#disabled()) return
    const [xPage, yPage] = [this.#x, this.#y].map((channel) => PAGE[channel] ?? 10)
    const moves = {
      ArrowRight: ["x", event.shiftKey ? xPage : 1], ArrowLeft: ["x", -(event.shiftKey ? xPage : 1)],
      End: ["x", xPage], Home: ["x", -xPage],
      ArrowUp: ["y", event.shiftKey ? yPage : 1], ArrowDown: ["y", -(event.shiftKey ? yPage : 1)],
      PageUp: ["y", yPage], PageDown: ["y", -yPage]
    }
    const move = moves[event.key]
    if (!move) return
    event.preventDefault()
    const [axis, by] = move
    const rtl = axis === "x" && getComputedStyle(this.element).direction === "rtl" ? -1 : 1
    const next = { ...this.#color, [axis]: this.#snap(this.#color[axis] + by * rtl, axis) }
    ;(axis === "x" ? this.xInputTarget : this.yInputTarget).focus({ preventScroll: true })
    if (this.#set(next)) this.dispatch("change-end", { detail: this.#detail() })
  }

  // An assistive technology set an input's value directly.
  input(event) {
    const axis = event.target === this.yInputTarget ? "y" : "x"
    if (this.#set({ ...this.#color, [axis]: this.#snap(Number(event.target.value), axis) })) {
      this.dispatch("change-end", { detail: this.#detail() })
    }
  }

  get #x() {
    return this.xChannelValue || AXES[this.#space][0]
  }

  get #y() {
    return this.yChannelValue || AXES[this.#space][1]
  }

  get #z() {
    return CHANNELS[this.#space].find((channel) => channel !== this.#x && channel !== this.#y)
  }

  get #space() {
    return CHANNELS[this.spaceValue] ? this.spaceValue : "hsb"
  }

  // The default pair over a hue: the stylesheet paints it from the hue property.
  #defaultAxes() {
    return this.#space !== "rgb" && this.#x === AXES[this.#space][0] && this.#y === AXES[this.#space][1]
  }

  #moveTo(event) {
    const box = this.element.getBoundingClientRect()
    if (!box.width || !box.height) return
    let x = (event.clientX - box.left) / box.width
    if (getComputedStyle(this.element).direction === "rtl") x = 1 - x
    const y = 1 - (event.clientY - box.top) / box.height
    this.#set({ ...this.#color, x: this.#snap(x * this.#max(this.#x), "x"), y: this.#snap(y * this.#max(this.#y), "y") })
  }

  // Applies a colour; returns true when it changed (and dispatches change).
  #set(color) {
    if (["x", "y", "z", "alpha"].every((key) => color[key] === this.#color[key])) return false
    this.#color = color
    this.#paint()
    this.dispatch("change", { detail: this.#detail() })
    return true
  }

  #paint() {
    const { x, y, z } = this.#color
    if (this.#defaultAxes()) this.element.style.setProperty("--react-aria-css-colorarea-hue", String(z))
    else if (z !== this.#paintedZ) this.#paintSquare()
    this.element.style.setProperty("--react-aria-css-colorarea-x", `${(x / this.#max(this.#x)) * 100}%`)
    this.element.style.setProperty("--react-aria-css-colorarea-y", `${100 - (y / this.#max(this.#y)) * 100}%`)
    if (this.hasThumbTarget) this.thumbTarget.style.setProperty("--react-aria-css-colorthumb-color", this.#hex())
    const text = `${this.xInputTarget.getAttribute("aria-label")} ${this.#text(this.#x, x)}, ${this.yInputTarget.getAttribute("aria-label")} ${this.#text(this.#y, y)}`
    for (const [input, value] of [[this.xInputTarget, x], [this.yInputTarget, y]]) {
      input.value = String(Math.round(value))
      input.setAttribute("aria-valuetext", text)
    }
  }

  // The square for any pair but the default: gradient layers whose blend
  // is the colour at each point, the third channel held at z. The server
  // paints the same; this repaints when a morph moves the held channel.
  #paintSquare() {
    this.#paintedZ = this.#color.z
    const direction = { [this.#x]: "to right", [this.#y]: "to top" }
    const ramp = (channel, ...stops) => `linear-gradient(${direction[channel]}, ${stops.join(", ")})`
    const flat = (color) => `linear-gradient(${color}, ${color})`
    const onAxis = (channel) => channel in direction
    const held = this.#channels()
    const number = (n) => String(Math.round(n * 10000) / 10000)
    let image
    let blend = ""

    if (this.#space === "rgb") {
      const pure = { red: [255, 0, 0], green: [0, 255, 0], blue: [0, 0, 255] }
      const rgb = (parts) => `rgb(${parts.map(number).join(" ")})`
      const base = pure[this.#z].map((part) => Math.round((part * held[this.#z]) / 255 * 100) / 100)
      image = [ramp(this.#x, "black", rgb(pure[this.#x])), ramp(this.#y, "black", rgb(pure[this.#y])), rgb(base)].join(", ")
      blend = "screen"
    } else if (this.#space === "hsb") {
      const shade = onAxis("brightness") ? ramp("brightness", "black", "transparent") : flat(`rgb(0 0 0 / ${number(1 - held.brightness / 100)})`)
      const wash = onAxis("saturation") ? ramp("saturation", "white", "transparent") : flat(`rgb(255 255 255 / ${number(1 - held.saturation / 100)})`)
      const base = onAxis("hue") ? ramp("hue", SPECTRUM) : `hsl(${number(held.hue)} 100% 50%)`
      image = [shade, wash, base].join(", ")
    } else {
      const lightness = held.lightness / 100
      const saturation = held.saturation / 100
      let light
      if (onAxis("lightness")) light = ramp("lightness", "black", "transparent 50%", "transparent 50%", "white")
      else if (lightness < 0.5) light = flat(`rgb(0 0 0 / ${number(1 - 2 * lightness)})`)
      else light = flat(`rgb(255 255 255 / ${number(2 * lightness - 1)})`)
      if (!onAxis("hue")) {
        image = `${light}, ${ramp("saturation", `hsl(${number(held.hue)} 0% 50%)`, `hsl(${number(held.hue)} 100% 50%)`)}`
      } else {
        let grey
        if (onAxis("lightness")) {
          const veil = number(1 - saturation)
          grey = ramp("lightness", `rgb(0 0 0 / ${veil})`, `rgb(255 255 255 / ${veil})`)
        } else {
          const level = number(lightness * 255)
          grey = ramp("saturation", `rgb(${level} ${level} ${level})`, `rgb(${level} ${level} ${level} / 0)`)
        }
        image = [grey, light, ramp("hue", SPECTRUM)].join(", ")
      }
    }
    this.element.style.setProperty("background", image)
    if (blend) this.element.style.setProperty("background-blend-mode", blend)
    else this.element.style.removeProperty("background-blend-mode")
  }

  // A morph brings the server's markup back: a new server value wins,
  // otherwise the value the viewer moved to is written again.
  #morphed() {
    const server = this.#serverValue()
    if (this.#server && ["x", "y", "z", "alpha"].some((key) => server[key] !== this.#server[key])) this.#adopt()
    this.#paintedZ = null
    this.#paint()
  }

  #adopt() {
    this.#server = this.#serverValue()
    this.#color = { ...this.#server }
    // The server painted the square for its own value.
    this.#paintedZ = this.zValue
  }

  // The default pair's held channel is the hue the colour picker writes.
  #serverValue() {
    return { x: this.xValue, y: this.yValue, z: this.#defaultAxes() ? this.hueValue : this.zValue, alpha: this.alphaValue }
  }

  #disabled() {
    return this.element.hasAttribute("data-disabled")
  }

  #max(channel) {
    return MAX[channel] ?? 100
  }

  #snap(value, axis) {
    return Math.min(this.#max(axis === "x" ? this.#x : this.#y), Math.max(0, Math.round(value)))
  }

  // A channel's number as the original reads it: 219°, 58%, 128.
  #text(channel, value) {
    const rounded = Math.round(value)
    if (channel === "hue") return `${rounded}°`
    return MAX[channel] ? String(rounded) : `${rounded}%`
  }

  // Every channel of the space by name.
  #channels() {
    const { x, y, z } = this.#color
    return { [this.#x]: x, [this.#y]: y, [this.#z]: z }
  }

  // Red, green and blue from 0 to 1.
  #rgb() {
    const c = this.#channels()
    if (this.#space === "rgb") return [c.red, c.green, c.blue].map((v) => v / 255)
    const h = c.hue
    const s = c.saturation / 100
    if (this.#space === "hsl") {
      const l = c.lightness / 100
      const a = s * Math.min(l, 1 - l)
      return [0, 8, 4].map((n) => {
        const k = (n + h / 30) % 12
        return l - a * Math.max(-1, Math.min(k - 3, 9 - k, 1))
      })
    }
    const v = c.brightness / 100
    return [5, 3, 1].map((n) => {
      const k = (n + h / 60) % 6
      return v - v * s * Math.max(0, Math.min(k, 4 - k, 1))
    })
  }

  #hex() {
    const pair = (v) => Math.round(Math.min(1, Math.max(0, v)) * 255).toString(16).padStart(2, "0")
    const alpha = this.#color.alpha < 1 ? pair(this.#color.alpha) : ""
    return `#${this.#rgb().map(pair).join("")}${alpha}`
  }

  #detail() {
    const { x, y, alpha } = this.#color
    const channels = this.#channels()
    const [a, b, c] = CHANNELS[this.#space].map((channel) => channels[channel])
    const translucent = alpha < 1
    const value = this.#space === "rgb"
      ? `rgb${translucent ? "a" : ""}(${a}, ${b}, ${c}${translucent ? `, ${alpha}` : ""})`
      : `${this.#space}${translucent ? "a" : ""}(${a}, ${b}%, ${c}%${translucent ? `, ${alpha}` : ""})`
    return {
      ...channels, x, y, space: this.#space, xChannel: this.#x, yChannel: this.#y, alpha, value, hex: this.#hex()
    }
  }
}
