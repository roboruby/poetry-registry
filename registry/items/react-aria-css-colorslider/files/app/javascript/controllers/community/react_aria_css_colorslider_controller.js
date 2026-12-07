// Colour slider: a pointer pressed on the track sets the channel from its
// point along the track and keeps setting it while it drags; the hidden
// range input takes the keys (arrows step by the channel's step, Shift with
// an arrow and Page Up / Page Down by its page step, Home and End to the
// ends). Each change moves the thumb, refills it with the colour, repaints
// the track's gradient, rewrites the value and dispatches change; a release
// or a key press dispatches change-end. The track and the thumb are painted
// from the display colour, as the original's are: a hue slider at full
// saturation and brightness, opaque; an alpha slider the colour itself; any
// other channel the colour without its transparency. The server renders the
// starting state; a Turbo morph that brings a new value adopts it, otherwise
// the moved value is written back.
//
// Adapted from React Aria's css-colorslider (Apache-2.0, Copyright Adobe),
// https://github.com/adobe/react-spectrum.
import { Controller } from "@hotwired/stimulus"

const STOPS = 12
const SPACE_CHANNELS = { hsl: ["hue", "saturation", "lightness"], hsb: ["hue", "saturation", "brightness"], rgb: ["red", "green", "blue"] }
// [min, max, step, page step], as React Aria ranges them.
const RANGES = {
  hue: [0, 360, 1, 15], saturation: [0, 100, 1, 10], lightness: [0, 100, 1, 10], brightness: [0, 100, 1, 10],
  alpha: [0, 1, 0.01, 0.1], red: [0, 255, 1, 17], green: [0, 255, 1, 17], blue: [0, 255, 1, 17]
}

export default class extends Controller {
  static targets = ["track", "thumb", "output", "input"]
  static events = ["change", "change-end"]

  static values = {
    channel: { type: String, default: "hue" },
    space: { type: String, default: "hsl" },
    // The colour in the slider's space, as the server rendered it: three channels and alpha.
    color: Array,
    // The locale's decimal separator and percentage format (%n for the number), from the host's I18n.
    separator: { type: String, default: "." },
    percent: { type: String, default: "%n%" }
  }

  #color = [0, 0, 0, 1]
  #server = null
  #pointer = null
  #morphQueued = false

  connect() {
    this.#adopt()
    this.onMorph = () => {
      if (this.#morphQueued) return
      this.#morphQueued = true
      queueMicrotask(() => {
        this.#morphQueued = false
        this.#morphed()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.#pointer = null
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  press(event) {
    if (this.#disabled() || event.button > 0) return
    event.preventDefault()
    this.#pointer = event.pointerId
    try {
      this.trackTarget.setPointerCapture?.(event.pointerId)
    } catch (_error) {
      // the browser no longer tracks this pointer; the drag goes on without capture
    }
    this.inputTarget.focus({ preventScroll: true })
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
      if (this.trackTarget.hasPointerCapture?.(event.pointerId)) this.trackTarget.releasePointerCapture(event.pointerId)
    } catch (_error) {
      // already released
    }
    this.dispatch("change-end", { detail: this.#detail() })
  }

  key(event) {
    if (this.#disabled()) return
    const [min, max, step, page] = RANGES[this.channelValue]
    const current = this.#channelValue()
    const moves = {
      ArrowRight: current + (event.shiftKey ? page : step), ArrowUp: current + (event.shiftKey ? page : step),
      ArrowLeft: current - (event.shiftKey ? page : step), ArrowDown: current - (event.shiftKey ? page : step),
      PageUp: current + page, PageDown: current - page, Home: min, End: max
    }
    if (!(event.key in moves)) return
    event.preventDefault()
    if (this.#set(moves[event.key])) this.dispatch("change-end", { detail: this.#detail() })
  }

  // An assistive technology set the input's value directly.
  entered() {
    if (this.#set(Number(this.inputTarget.value))) this.dispatch("change-end", { detail: this.#detail() })
  }

  #moveTo(event) {
    const box = this.trackTarget.getBoundingClientRect()
    const vertical = this.element.dataset.orientation === "vertical"
    const length = vertical ? box.height : box.width
    if (!length) return
    const fraction = vertical ? (box.bottom - event.clientY) / length : (event.clientX - box.left) / length
    const [min, max] = RANGES[this.channelValue]
    this.#set(min + Math.min(1, Math.max(0, fraction)) * (max - min))
  }

  // Sets the channel; returns true when it changed (and dispatches change).
  #set(raw) {
    const [min, max, step] = RANGES[this.channelValue]
    const snapped = Math.min(max, Math.max(min, Math.round(raw / step) * step))
    const next = Number(snapped.toFixed(step < 1 ? 2 : 0))
    const index = this.#index()
    if (next === this.#color[index]) return false
    this.#color = this.#color.map((value, i) => (i === index ? next : value))
    this.#paint()
    this.dispatch("change", { detail: this.#detail() })
    return true
  }

  #paint() {
    const [min, max] = RANGES[this.channelValue]
    const position = ((this.#channelValue() - min) * 100) / (max - min)
    this.element.style.setProperty("--react-aria-css-colorslider-position", `${Number(position.toFixed(2))}%`)
    this.trackTarget.style.setProperty("--react-aria-css-colorslider-gradient", this.#gradient())
    const thumb = this.hasThumbTarget ? this.thumbTarget : null
    if (thumb) thumb.style.setProperty("--react-aria-css-colorthumb-color", this.#css(this.#display()))
    const text = this.#text()
    if (this.hasOutputTarget) this.outputTarget.textContent = text
    this.inputTarget.value = String(this.#channelValue())
    this.inputTarget.setAttribute("aria-valuetext", text)
  }

  #gradient() {
    const [min, max] = RANGES[this.channelValue]
    const index = this.#index()
    const display = this.#display()
    const stops = []
    for (let i = 0; i <= STOPS; i++) {
      const color = [...display]
      color[index] = min + ((max - min) * i) / STOPS
      stops.push(this.#css(color))
    }
    const direction = this.element.dataset.orientation === "vertical" ? "to top" : "to right"
    return `linear-gradient(${direction}, ${stops.join(", ")})`
  }

  // A morph brings the server's markup back: a new server value wins,
  // otherwise the value the viewer moved to is written again.
  #morphed() {
    const server = this.#serverValue()
    if (this.#server && server.some((value, i) => value !== this.#server[i])) this.#adopt()
    this.#paint()
  }

  #adopt() {
    this.#server = this.#serverValue()
    this.#color = [...this.#server]
  }

  #serverValue() {
    const values = this.colorValue.map(Number)
    return values.length === 4 ? values : [0, 0, 0, 1]
  }

  // The colour the track and the thumb are painted from (the original's
  // display colour): the hue at full saturation and brightness for a hue
  // slider, the colour itself for alpha, the colour made opaque otherwise.
  #display() {
    const [a, b, c, alpha] = this.#color
    if (this.channelValue === "hue") return [a, 100, this.spaceValue === "hsb" ? 100 : 50, 1]
    if (this.channelValue === "alpha") return [a, b, c, alpha]
    return [a, b, c, 1]
  }

  #index() {
    return this.channelValue === "alpha" ? 3 : SPACE_CHANNELS[this.spaceValue].indexOf(this.channelValue)
  }

  #channelValue() {
    const value = this.#color[this.#index()]
    return this.channelValue === "alpha" ? Number(value.toFixed(2)) : Math.round(value)
  }

  #disabled() {
    return this.element.hasAttribute("data-disabled")
  }

  // The value in the locale's number format, as the server writes it: the
  // hue to two decimals with the locale's separator (198.63°), the
  // percentages whole in the locale's percentage format.
  #text() {
    const value = this.#channelValue()
    switch (this.channelValue) {
      case "hue": return `${String(Number(this.#color[this.#index()].toFixed(2))).replace(".", this.separatorValue)}°`
      case "alpha": return this.#percent(Math.round(value * 100))
      case "red": case "green": case "blue": return String(value)
      default: return this.#percent(value)
    }
  }

  #percent(number) {
    return this.percentValue.replace("%n", String(number))
  }

  #css(color) {
    const [r, g, b] = this.#rgb(color).map((v) => Math.round(v * 255))
    return `rgb(${r} ${g} ${b} / ${Number(color[3].toFixed(3))})`
  }

  // r, g, b from 0 to 1, from the colour in the slider's space.
  #rgb([a, b, c]) {
    if (this.spaceValue === "rgb") return [a / 255, b / 255, c / 255]
    const s = b / 100
    const third = c / 100
    if (this.spaceValue === "hsl") {
      const k = (n) => (n + a / 30) % 12
      const f = (n) => third - s * Math.min(third, 1 - third) * Math.max(-1, Math.min(k(n) - 3, 9 - k(n), 1))
      return [f(0), f(8), f(4)]
    }
    const f = (n) => {
      const k = (n + a / 60) % 6
      return third - third * s * Math.max(0, Math.min(k, 4 - k, 1))
    }
    return [f(5), f(3), f(1)]
  }

  #detail() {
    return {
      channel: this.channelValue,
      value: this.#channelValue(),
      color: this.#css(this.#color)
    }
  }
}
