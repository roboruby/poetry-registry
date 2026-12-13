// Color picker: the server renders the colour (the plane's hue, the
// marker where the colour sits, the sliders, the fields). A press on the
// plane sets saturation and lightness from where it lands, and the drag
// follows the pointer across the window until it is released; the arrow
// keys move the marker too, Shift by ten. Poetry's sliders move the hue
// and the alpha, Poetry's Select shows another format's fields, and the
// eye dropper takes a colour from the screen where the browser has one
// (elsewhere the button is disabled). Each change a person makes shows at
// once and dispatches change with { value: [r, g, b, alpha], hex }; a
// hidden input target, when there is one, carries the colour for a form.
//
// Writing the root's value (a colour) or mode from outside repaints with
// no event. A field anywhere on the page that names the picker
// (data-kibo-ui-color-picker-for: its id) sets the colour as it is typed
// in, and shows each colour a person picks.
//
// Adapted from Kibo UI's color-picker (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const FOR = "data-kibo-ui-color-picker-for"
const CHANNEL = "data-kibo-ui-color-picker-channel"
const MODES = ["hex", "rgb", "css", "hsl"]
// Poetry's select and slider follow a write to their value attributes.
const SELECT_VALUE = "data-poetry--core--select-value-value"
const SLIDER_VALUE = "data-poetry--core--slider-value-value"
const HEX = /^#([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$/i
const FUNCTION = /^(rgba?|hsla?)\((.*)\)$/i

const clamp = (number, low, high) => Math.min(Math.max(number, low), high)

/**
 * The original's hsl to rgb: each channel 0 to 255, not rounded.
 *
 * @param {number} hue - degrees
 * @param {number} saturation - percent
 * @param {number} lightness - percent
 * @returns {number[]}
 */
const hslToRgb = (hue, saturation, lightness) => {
  const h = hue / 360
  const s = saturation / 100
  const l = lightness / 100
  if (s === 0) return [l * 255, l * 255, l * 255]

  const t2 = l < 0.5 ? l * (1 + s) : l + s - l * s
  const t1 = 2 * l - t2
  return [1, 0, -1].map((third) => {
    let t3 = h + third / 3
    if (t3 < 0) t3 += 1
    if (t3 > 1) t3 -= 1
    let value
    if (6 * t3 < 1) value = t1 + (t2 - t1) * 6 * t3
    else if (2 * t3 < 1) value = t2
    else if (3 * t3 < 2) value = t1 + (t2 - t1) * (2 / 3 - t3) * 6
    else value = t1
    return value * 255
  })
}

/**
 * The original's rgb to hsl, in degrees and percents.
 *
 * @returns {number[]}
 */
const rgbToHsl = (red, green, blue) => {
  const [r, g, b] = [red / 255, green / 255, blue / 255]
  const min = Math.min(r, g, b)
  const max = Math.max(r, g, b)
  const delta = max - min
  let h = 0
  if (delta === 0) h = 0
  else if (r === max) h = (g - b) / delta
  else if (g === max) h = 2 + (b - r) / delta
  else h = 4 + (r - g) / delta
  h = Math.min(h * 60, 360)
  if (h < 0) h += 360
  const l = (min + max) / 2
  let s = 0
  if (delta === 0) s = 0
  else if (l <= 0.5) s = delta / (max + min)
  else s = delta / (2 - max - min)
  return [h, s * 100, l * 100]
}

const hexPair = (number) => Math.round(number).toString(16).toUpperCase().padStart(2, "0")

/**
 * A colour's text as [hue, saturation, lightness, alpha] (alpha a whole
 * percent), or null: #RGB, #RGBA, #RRGGBB, #RRGGBBAA, rgb(a) and hsl(a),
 * read as the component reads value:.
 *
 * @param {string} text
 * @returns {number[] | null}
 */
const parse = (text) => {
  const source = String(text ?? "").trim()
  const hex = HEX.exec(source)
  if (hex) {
    let digits = hex[1]
    if (digits.length <= 4) digits = [...digits].map((digit) => digit + digit).join("")
    const [r, g, b, a] = digits.match(/../g).map((pair) => parseInt(pair, 16))
    return [...rgbToHsl(r, g, b), a === undefined ? 100 : Math.round((a / 255) * 100)]
  }

  const call = FUNCTION.exec(source)
  if (!call) return null

  const parts = call[2].split(/[\s,/]+/).filter(Boolean)
  if (parts.length < 3 || parts.length > 4) return null

  const numbers = parts.map((part) => Number(part.replace(/%$/, "").replace(/deg$/, "")))
  if (numbers.some((number) => !Number.isFinite(number))) return null

  const alpha = parts[3] === undefined
    ? 100
    : Math.round(clamp(parts[3].endsWith("%") ? numbers[3] : numbers[3] * 100, 0, 100))
  if (call[1].toLowerCase().startsWith("rgb")) {
    const rgb = numbers.slice(0, 3).map((number, index) => clamp(parts[index].endsWith("%") ? number * 2.55 : number, 0, 255))
    return [...rgbToHsl(...rgb), alpha]
  }
  return [((numbers[0] % 360) + 360) % 360, clamp(numbers[1], 0, 100), clamp(numbers[2], 0, 100), alpha]
}

/**
 * Where a colour sits on the plane, as fractions: the pointer maths read
 * backwards.
 *
 * @returns {number[]} [x, y]
 */
const positionOf = (saturation, lightness) => {
  const x = clamp(saturation / 100, 0, 1)
  const top = x < 0.01 ? 100 : 50 + 50 * (1 - x)
  return [x, clamp(1 - lightness / top, 0, 1)]
}

export default class extends Controller {
  static targets = ["selection", "eyeDropper", "format", "field", "input"]
  static events = ["change", "error"]

  static values = {
    // The colour: #RRGGBB, or #RRGGBBAA when it is see-through.
    value: String,
    // The colour unrounded: [hue, saturation, lightness, alpha].
    hsla: Array,
    // The format shown: hex, rgb, css or hsl.
    mode: { type: String, default: "hex" },
    // The plane's words, %{saturation} and %{lightness} for the numbers.
    selectionText: String
  }

  #booted = false
  #h = 0
  #s = 100
  #l = 50
  #a = 100
  #x = 1
  #y = 0
  #drag = null

  connect() {
    this.#take(this.hslaValue)
    const scope = scopeOf(this)
    scope.listen(document, "input", (event) => this.#follow(event))
    scope.listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    this.#booted = true
    this.#reflect()
  }

  disconnect() {
    this.#booted = false
    this.#endDrag()
    teardown(this)
  }

  /**
   * A script or a bound field wrote a colour: show it, with no event.
   *
   * @param {string} value
   */
  valueValueChanged(value) {
    if (!this.#booted || value === this.#value()) return
    const hsla = parse(value)
    if (!hsla) return
    this.#take(hsla)
    this.#reflect()
  }

  /**
   * The unrounded colour was written (a morph puts the server's back).
   *
   * @param {number[]} hsla
   */
  hslaValueChanged(hsla) {
    if (!this.#booted || this.#same(hsla)) return
    this.#take(hsla)
    this.#reflect()
  }

  /**
   * The format was written from outside: show its fields and move the
   * Select with it.
   *
   * @param {string} mode
   */
  modeValueChanged(mode) {
    if (!this.#booted || !MODES.includes(mode)) return
    this.#show(mode)
    const select = this.element.querySelector('[data-slot="select"]')
    if (select && select.getAttribute(SELECT_VALUE) !== mode) select.setAttribute(SELECT_VALUE, mode)
  }

  /**
   * A press on the plane: the colour under it, then the drag follows the
   * pointer across the window until it is released.
   *
   * @param {PointerEvent} event
   */
  press(event) {
    if (event.button !== 0) return
    event.preventDefault()
    this.selectionTarget.focus({ preventScroll: true })
    this.#endDrag()
    const pointer = event.pointerId
    try {
      this.selectionTarget.setPointerCapture(pointer)
    } catch {
      // The pointer may be gone already; the window listeners carry the drag.
    }
    const drag = new AbortController()
    this.#drag = drag
    const options = { signal: drag.signal }
    window.addEventListener("pointermove", (move) => this.#pointAt(move), options)
    window.addEventListener("pointerup", () => this.#endDrag(), options)
    window.addEventListener("pointercancel", () => this.#endDrag(), options)
    this.element.setAttribute("data-dragging", "")
    this.#pointAt(event)
  }

  /**
   * The arrow keys move the marker by 1% of the plane, Shift by 10%.
   *
   * @param {KeyboardEvent} event
   */
  navigate(event) {
    const step = event.shiftKey ? 0.1 : 0.01
    let [x, y] = [this.#x, this.#y]
    switch (event.key) {
      case "ArrowLeft": x -= step; break
      case "ArrowRight": x += step; break
      case "ArrowUp": y -= step; break
      case "ArrowDown": y += step; break
      default: return
    }
    event.preventDefault()
    this.#place(clamp(x, 0, 1), clamp(y, 0, 1))
  }

  /**
   * Poetry's slider moved (a person's drag or key): the hue or the alpha.
   *
   * @param {CustomEvent} event - poetry:slider:change, with { value: [n] }
   */
  slide(event) {
    const channel = event.target.closest?.(`[${CHANNEL}]`)?.getAttribute(CHANNEL)
    const next = Number(event.detail?.value?.[0])
    if (!Number.isFinite(next)) return
    if (channel === "hue" && next !== this.#h) this.#h = next
    else if (channel === "alpha" && next !== this.#a) this.#a = next
    else return
    this.#commit()
  }

  /**
   * Poetry's Select committed a format: its fields show.
   *
   * @param {CustomEvent} event - poetry:select:change, with { value }
   */
  pickMode(event) {
    const mode = String(event.detail?.value ?? "")
    if (!MODES.includes(mode) || mode === this.modeValue) return
    this.#show(mode)
    this.modeValue = mode
  }

  /**
   * The eye dropper: the browser's picker, where it has one. A colour
   * taken is opaque; a cancel changes nothing.
   *
   * @returns {Promise<void>}
   */
  async pick() {
    if (!("EyeDropper" in window)) return
    let result
    try {
      result = await new window.EyeDropper().open()
    } catch (error) {
      if (error?.name !== "AbortError") this.dispatch("error", { detail: { error } })
      return
    }
    const hsla = parse(result?.sRGBHex)
    if (!hsla) return
    this.#take([hsla[0], hsla[1], hsla[2], 100])
    this.#commit()
  }

  // --- the colour ---

  /** @param {number[]} hsla - [hue, saturation, lightness, alpha] */
  #take(hsla) {
    const [h, s, l, a] = (Array.isArray(hsla) && hsla.length === 4 ? hsla : [0, 100, 50, 100]).map(Number)
    this.#h = h
    this.#s = s
    this.#l = l
    this.#a = a
    ;[this.#x, this.#y] = positionOf(s, l)
  }

  /** The marker at x, y (fractions): saturation across, lightness down from the top's. */
  #place(x, y) {
    if (x === this.#x && y === this.#y) return
    this.#x = x
    this.#y = y
    this.#s = x * 100
    const top = x < 0.01 ? 100 : 50 + 50 * (1 - x)
    this.#l = top * (1 - y)
    this.#commit()
  }

  /** @param {PointerEvent} event */
  #pointAt(event) {
    const box = this.selectionTarget.getBoundingClientRect()
    if (box.width === 0 || box.height === 0) return
    this.#place(clamp((event.clientX - box.left) / box.width, 0, 1), clamp((event.clientY - box.top) / box.height, 0, 1))
  }

  #endDrag() {
    if (!this.#drag) return
    this.#drag.abort()
    this.#drag = null
    this.element.removeAttribute("data-dragging")
  }

  // A person's change: show it, write the page's fields, say so.
  #commit() {
    this.#reflect()
    const value = this.#value()
    this.#publish(value)
    const [r, g, b] = hslToRgb(this.#h, this.#s, this.#l)
    this.dispatch("change", { detail: { value: [r, g, b, this.#a / 100], hex: this.#hex() } })
  }

  #rgb() {
    return hslToRgb(this.#h, this.#s, this.#l).map((part) => Math.round(part))
  }

  #hex() {
    return `#${this.#rgb().map(hexPair).join("")}`
  }

  // #RRGGBB, and #RRGGBBAA when it is see-through.
  #value() {
    const alpha = Math.round(this.#a)
    return alpha >= 100 ? this.#hex() : `${this.#hex()}${hexPair((alpha / 100) * 255)}`
  }

  #same(hsla) {
    const mine = [this.#h, this.#s, this.#l, this.#a]
    return Array.isArray(hsla) && hsla.length === 4 && hsla.every((part, index) => Number(part) === mine[index])
  }

  // --- state to the page, writing only what differs ---

  #reflect() {
    const style = this.element.style
    this.#setVar(style, "--kibo-ui-color-picker-hue", String(Math.round(this.#h * 100) / 100))
    this.#setVar(style, "--kibo-ui-color-picker-x", `${Math.round(this.#x * 10000) / 100}%`)
    this.#setVar(style, "--kibo-ui-color-picker-y", `${Math.round(this.#y * 10000) / 100}%`)

    if (this.hasSelectionTarget) {
      this.#write(this.selectionTarget, "aria-valuenow", String(Math.round(this.#s)))
      const words = (this.selectionTextValue || "%{saturation}%, %{lightness}%")
        .replace("%{saturation}", String(Math.round(this.#s)))
        .replace("%{lightness}", String(Math.round(this.#l)))
      this.#write(this.selectionTarget, "aria-valuetext", words)
    }

    this.#moveSlider("hue", Math.round(this.#h))
    this.#moveSlider("alpha", Math.round(this.#a))

    const rgb = this.#rgb()
    const alpha = Math.round(this.#a)
    const texts = {
      hex: this.#hex(),
      r: rgb[0], g: rgb[1], b: rgb[2],
      css: `rgba(${rgb.join(", ")}, ${alpha}%)`,
      h: Math.round(this.#h), s: Math.round(this.#s), l: Math.round(this.#l),
      alpha
    }
    for (const field of this.fieldTargets) {
      const text = String(texts[field.getAttribute("data-kibo-ui-color-picker-field")] ?? "")
      if (field.value !== text) field.value = text
    }

    const value = this.#value()
    if (this.hasInputTarget && this.inputTarget.value !== value) this.inputTarget.value = value
    if (this.valueValue !== value) this.valueValue = value
    if (!this.#same(this.hslaValue)) this.hslaValue = [this.#h, this.#s, this.#l, this.#a]
    this.#show(this.modeValue)
    this.#eyeDropperSupport()
  }

  // Moves one of Poetry's sliders through its value, with no event.
  #moveSlider(channel, number) {
    const slider = this.element.querySelector(`[${CHANNEL}="${channel}"]`)
    const text = JSON.stringify([number])
    if (slider && slider.getAttribute(SLIDER_VALUE) !== text) slider.setAttribute(SLIDER_VALUE, text)
  }

  // Shows the chosen format's fields and hides the rest.
  #show(mode) {
    const shown = MODES.includes(mode) ? mode : "hex"
    for (const group of this.formatTargets) {
      const hidden = group.dataset.mode !== shown
      if (group.hidden !== hidden) group.hidden = hidden
    }
  }

  // Without the browser's eye dropper the button takes nothing.
  #eyeDropperSupport() {
    if (!this.hasEyeDropperTarget) return
    const missing = !("EyeDropper" in window)
    if (this.eyeDropperTarget.disabled !== missing) this.eyeDropperTarget.disabled = missing
  }

  #setVar(style, name, text) {
    if (style.getPropertyValue(name) !== text) style.setProperty(name, text)
  }

  #write(element, name, text) {
    if (element.getAttribute(name) !== text) element.setAttribute(name, text)
  }

  // --- the page's fields ---

  // A field naming this picker was typed in: take its colour, when it is one.
  #follow(event) {
    const id = this.element.id
    const control = id && event.target.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const hsla = parse(event.target.value)
    if (!hsla || this.#same(hsla)) return
    this.#take(hsla)
    this.#reflect()
  }

  // Shows a picked colour in every field that names this picker.
  #publish(value) {
    const id = this.element.id
    if (!id) return
    for (const control of document.querySelectorAll(`[${FOR}="${CSS.escape(id)}"]`)) {
      if ("value" in control) {
        if (control.value !== value) control.value = value
      } else if (control.textContent !== value) {
        control.textContent = value
      }
    }
  }

  // A morph puts the server's attributes back: take its colour and show it
  // again once the whole picker is morphed.
  #morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => {
      if (!this.#booted) return
      this.#take(this.hslaValue)
      this.#reflect()
    })
  }
}
