// Grid beam: soft glowing beams that travel along a grid's dividers. The
// server renders the box, the dividers and the content; this sizes the
// canvas to its box in device pixels and draws the beams on it, frame by
// frame, as the original does: one beam on each inner row line running
// left to right and one on each inner column line running top to bottom,
// each a bright core line with a gradient that lifts toward white in its
// middle, at its own speed and offset; a flare at each crossing that a
// row's beam and a column's beam reach together; the beams' length
// breathing on two sines. The beams fade in over 0.8 s from the first
// frame, and fade out over 0.6 s when active turns off.
//
// The palette is one of four, each with a set for a dark surface and one
// for a light one; theme "auto" takes the dark set under a .dark ancestor
// and follows <html>'s class as it changes. rows and cols redraw the
// dividers too.
//
// The frame loop runs only while the box is on screen, the tab is visible,
// motion is not reduced and there is something to draw (the beams run or
// are fading out); its clock starts at 0 and stops where it is. Reduced
// motion (the visitor's setting, or data-motion on <html>, as Poetry's
// motion policy reads it) draws one still frame of the beams at full
// strength, drawn again when a value changes.
//
// A control anywhere on the page drives the grid when it names it
// (data-cult-ui-grid-beam-for: its id, or several ids separated by spaces)
// and an option (data-cult-ui-grid-beam-option: rows, color_variant,
// active and the rest): a Poetry toggle group, slider, switch or select as
// it changes, an input, or a plain button (its value: sets the option, and
// with no value it flips a true or false option). A bound toggle group
// keeps the option's item pressed, and a bound button wears
// data-cult-ui-grid-beam-on while its option is true or its value is the
// option's.
//
// Adapted from cult-ui's grid-beam (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Changed here:
// the clock runs only while the beams are drawn, the loop rests when the
// beams are off, and "auto" follows the page's .dark rather than the
// visitor's colour-scheme setting.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// No more than four 1080p screens' worth of device pixels.
const MAX_PIXEL_COUNT = 1920 * 1080 * 4
// The fade-in on the first frames and the fade-out when paused (seconds).
const FADE_IN = 0.8
const FADE_OUT = 0.6
const FOR = "data-cult-ui-grid-beam-for"
const OPTION = "data-cult-ui-grid-beam-option"
const ON = "data-cult-ui-grid-beam-on"
const TOGGLE_GROUP = "poetry--core--toggle-group"
const SVG = "http://www.w3.org/2000/svg"
// Each option a control may name (the helper's), with its value's name.
const OPTIONS = {
  rows: "rows",
  cols: "cols",
  color_variant: "colorVariant",
  theme: "theme",
  active: "active",
  duration: "duration",
  strength: "strength",
  breathe: "breathe"
}
// The words a word option takes.
const WORDS = {
  colorVariant: ["colorful", "mono", "ocean", "sunset"],
  theme: ["dark", "light", "auto"]
}
// The events a control may report a new setting with.
const CONTROL_EVENTS = [
  "click", "input", "change", "poetry:toggle-group:change", "poetry:slider:change", "poetry:switch:change",
  "poetry:select:change"
]
// A plain button's click with no value: flip the option.
const FLIP = Symbol("flip")

// The original's palettes: for each, the dark surface's set and the light
// one's, each a band per row line (h) and per column line (v) as
// [red, green, blue, opacity].
const PALETTES = {
  colorful: {
    dark: {
      h: [[255, 50, 100, 0.38], [40, 180, 220, 0.35], [50, 200, 80, 0.38], [180, 40, 240, 0.35], [255, 160, 30, 0.38], [100, 70, 255, 0.35]],
      v: [[40, 140, 255, 0.38], [240, 50, 180, 0.35], [30, 185, 170, 0.38], [255, 120, 40, 0.38], [100, 70, 255, 0.35], [50, 200, 80, 0.38]]
    },
    light: {
      h: [[200, 30, 70, 0.28], [20, 140, 180, 0.24], [30, 160, 50, 0.28], [140, 20, 200, 0.24], [210, 120, 10, 0.28], [70, 40, 210, 0.24]],
      v: [[20, 100, 210, 0.28], [200, 30, 140, 0.24], [15, 145, 130, 0.28], [210, 90, 20, 0.28], [70, 40, 210, 0.24], [30, 160, 50, 0.28]]
    }
  },
  mono: {
    dark: {
      h: [[200, 200, 200, 0.16], [180, 180, 180, 0.13], [190, 190, 190, 0.16], [175, 175, 175, 0.13], [195, 195, 195, 0.16], [185, 185, 185, 0.13]],
      v: [[185, 185, 185, 0.16], [170, 170, 170, 0.13], [195, 195, 195, 0.16], [180, 180, 180, 0.13], [190, 190, 190, 0.16], [175, 175, 175, 0.13]]
    },
    light: {
      h: [[90, 90, 90, 0.13], [110, 110, 110, 0.1], [80, 80, 80, 0.13], [100, 100, 100, 0.1], [85, 85, 85, 0.13], [95, 95, 95, 0.1]],
      v: [[100, 100, 100, 0.13], [80, 80, 80, 0.1], [90, 90, 90, 0.13], [110, 110, 110, 0.1], [85, 85, 85, 0.13], [95, 95, 95, 0.1]]
    }
  },
  ocean: {
    dark: {
      h: [[100, 80, 255, 0.38], [60, 140, 255, 0.35], [80, 100, 220, 0.38], [130, 70, 255, 0.35], [50, 120, 230, 0.38], [110, 90, 240, 0.35]],
      v: [[70, 130, 255, 0.38], [120, 80, 240, 0.35], [90, 110, 230, 0.38], [60, 100, 255, 0.35], [140, 100, 255, 0.38], [80, 120, 220, 0.35]]
    },
    light: {
      h: [[60, 50, 180, 0.28], [40, 100, 210, 0.24], [50, 70, 190, 0.28], [90, 50, 200, 0.24], [30, 80, 200, 0.28], [70, 60, 210, 0.24]],
      v: [[50, 90, 220, 0.28], [80, 60, 200, 0.24], [60, 80, 210, 0.28], [40, 70, 200, 0.24], [100, 80, 230, 0.28], [55, 85, 195, 0.24]]
    }
  },
  sunset: {
    dark: {
      h: [[255, 100, 60, 0.38], [255, 180, 50, 0.35], [255, 80, 80, 0.38], [255, 140, 40, 0.35], [255, 200, 60, 0.38], [255, 120, 50, 0.35]],
      v: [[255, 160, 70, 0.38], [255, 90, 60, 0.35], [255, 200, 50, 0.38], [255, 70, 70, 0.35], [255, 150, 40, 0.38], [255, 100, 80, 0.35]]
    },
    light: {
      h: [[200, 70, 30, 0.28], [210, 140, 20, 0.24], [190, 50, 50, 0.28], [200, 100, 20, 0.24], [220, 160, 30, 0.28], [195, 80, 25, 0.24]],
      v: [[210, 120, 40, 0.28], [190, 60, 40, 0.24], [220, 160, 25, 0.28], [185, 45, 45, 0.24], [200, 110, 20, 0.28], [195, 75, 50, 0.24]]
    }
  }
}

/**
 * Whether motion is reduced, as Poetry's motion policy decides it:
 * data-motion on <html> ("reduce" or "full") over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return window.matchMedia?.(REDUCE_QUERY).matches ?? false
}

/**
 * @param {number} t from 0 to 1
 * @returns {number}
 */
function smoothstep(t) {
  return t * t * (3 - 2 * t)
}

/**
 * @param {number} x
 * @param {number} s
 * @returns {number}
 */
function gaussian(x, s) {
  return Math.exp(-(x * x) / (2 * s * s))
}

/**
 * A colour as the canvas takes it, its alpha never below 0.
 *
 * @returns {string}
 */
function rgba(r, g, b, a) {
  return `rgba(${r},${g},${b},${Math.max(0, a).toFixed(4)})`
}

/**
 * A channel lifted toward white, at most 255.
 *
 * @param {number} channel
 * @param {number} lift
 * @returns {number}
 */
function lifted(channel, lift) {
  return Math.min(255, channel + lift)
}

/**
 * A divider's place, as the server writes it.
 *
 * @param {number} index
 * @param {number} count
 * @returns {string}
 */
function percent(index, count) {
  return `${Number(((index * 100) / count).toFixed(4))}%`
}

/**
 * What a control's event says its setting is now: a plain button's value
 * (or a flip when it has none), a slider's first thumb, a switch's state,
 * a toggle group's or a select's value, else the field's own.
 *
 * @param {Event} event
 * @param {Element} control
 * @returns {*}
 */
function reading(event, control) {
  if (event.type === "click") return control.hasAttribute("value") ? control.value : FLIP
  const detail = event.detail
  if (detail && typeof detail === "object") {
    if (Array.isArray(detail.value)) return detail.value[0]
    if (typeof detail.checked === "boolean") return detail.checked
    if ("value" in detail) return detail.value
  }
  const field = event.target
  if (field.type === "checkbox" || field.type === "radio") return field.checked
  return field.value
}

/**
 * Whether a control is the kind whose click carries its setting: a plain
 * button, not a switch, a toggle or a group's item.
 *
 * @param {Element} control
 * @returns {boolean}
 */
function plainButton(control) {
  return control.localName === "button" && !control.hasAttribute("role") && !control.hasAttribute("aria-pressed")
}

export default class extends Controller {
  static targets = ["dividers", "canvas"]

  static values = {
    // The grid's rows and columns, at least 2 each.
    rows: { type: Number, default: 3 },
    cols: { type: Number, default: 4 },
    // colorful, mono, ocean or sunset.
    colorVariant: { type: String, default: "colorful" },
    // dark, light or auto: which set of the palette the beams take.
    theme: { type: String, default: "dark" },
    // Whether the beams run.
    active: { type: Boolean, default: true },
    // Seconds a row's beam takes to cross; a column's takes a fifth longer.
    duration: { type: Number, default: 3 },
    // Multiplies the beams' opacity.
    strength: { type: Number, default: 1 },
    // Whether the beams' length swells and eases.
    breathe: { type: Boolean, default: true }
  }

  #booted = false
  #drawing = null
  #visible = false
  #time = 0
  #last = null
  #frame = null
  #queued = null
  #fadeFrom = null
  #introDone = false
  #reflectQueued = false
  #restoreQueued = false

  connect() {
    this.#visible = false
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    scope.listen(document, "visibilitychange", () => this.#sync())
    for (const type of CONTROL_EVENTS) scope.listen(document, type, (event) => this.#tune(event))
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#sync())
    // data-motion turns motion on and off; the class or a theme attribute
    // may carry .dark, which "auto" follows.
    const page = new MutationObserver(() => this.#pageChanged())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion", "class", "data-theme"] })
    scope.defer(() => page.disconnect())
    useInView(this, this.element, (inView) => {
      this.#visible = inView
      this.#sync()
    })
    this.#booted = true
    this.#drawDividers()
    this.#queueReflect()
    this.#mountCanvas()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
    this.#stop()
    this.#cancelQueued()
    this.#drawing?.resizer?.disconnect()
    this.#drawing = null
  }

  rowsValueChanged() { this.#gridChanged() }
  colsValueChanged() { this.#gridChanged() }

  colorVariantValueChanged(variant) {
    if (!this.#booted) return
    if (this.element.getAttribute("data-color-variant") !== variant) this.element.setAttribute("data-color-variant", variant)
    this.#changed()
  }

  themeValueChanged() { this.#changed() }
  durationValueChanged() { this.#changed() }
  strengthValueChanged() { this.#changed() }
  breatheValueChanged() { this.#changed() }

  // Turned off, the beams fade out from where the clock stands; turned
  // on, they show at once (after the first 0.8 s, as the original's do).
  activeValueChanged(active, previous) {
    if (!this.#booted) return
    if (!active && previous !== false) this.#fadeFrom = this.#time
    if (active) this.#fadeFrom = null
    this.#changed()
    this.#sync()
  }

  /**
   * Sizes the canvas target and draws the first frame, then starts the
   * loop if it may run. Nothing happens without a 2D context: the
   * dividers stay.
   *
   * @returns {void}
   */
  #mountCanvas() {
    if (!this.hasCanvasTarget) return
    const canvas = this.canvasTarget
    const context = canvas.getContext?.("2d", { alpha: true })
    if (!context) return

    const drawing = { canvas, context, width: 0, height: 0, resizer: null }
    this.#drawing = drawing
    drawing.resizer = new ResizeObserver(() => {
      if (this.#resize()) this.#render()
    })
    drawing.resizer.observe(canvas)
    if (this.#resize()) this.#render()
    this.#sync()
  }

  /**
   * Sizes the drawing buffer to the canvas's box in device pixels and
   * draws in CSS pixels on it. Answers whether the box has a size.
   *
   * @returns {boolean}
   */
  #resize() {
    const drawing = this.#drawing
    if (!drawing) return false
    const { canvas, context } = drawing
    const width = canvas.clientWidth
    const height = canvas.clientHeight
    if (!width || !height) return false

    const ratio = window.devicePixelRatio || 1
    const scale = ratio * Math.min(1, Math.sqrt(MAX_PIXEL_COUNT / (width * ratio * height * ratio)))
    const pixelWidth = Math.round(width * scale)
    const pixelHeight = Math.round(height * scale)
    if (canvas.width !== pixelWidth) canvas.width = pixelWidth
    if (canvas.height !== pixelHeight) canvas.height = pixelHeight
    context.setTransform(pixelWidth / width, 0, 0, pixelHeight / height, 0, 0)
    drawing.width = width
    drawing.height = height
    return true
  }

  /**
   * The grid's rows and columns, at least 2 each.
   *
   * @returns {{ rows: number, cols: number }}
   */
  #grid() {
    return {
      rows: Math.max(2, Math.round(this.rowsValue) || 0),
      cols: Math.max(2, Math.round(this.colsValue) || 0)
    }
  }

  /**
   * The palette's set for the surface: the theme's, or under "auto" the
   * dark set beneath a .dark ancestor. An unknown palette is colorful's
   * dark set, as in the original.
   *
   * @returns {{ h: number[][], v: number[][] }}
   */
  #palette() {
    let scheme = this.themeValue
    if (scheme === "auto") scheme = this.element.closest(".dark") ? "dark" : "light"
    return PALETTES[this.colorVariantValue]?.[scheme] ?? PALETTES.colorful.dark
  }

  /**
   * How strongly the beams show now: 0 when off and faded out, falling
   * over 0.6 s from when they were turned off, rising over the first
   * 0.8 s of the clock, else 1. A still frame under reduced motion shows
   * the finished state.
   *
   * @returns {number}
   */
  #fade() {
    const still = reducedMotion()
    if (!this.activeValue) {
      if (still || this.#fadeFrom === null) return 0
      return Math.max(0, 1 - (this.#time - this.#fadeFrom) / FADE_OUT)
    }
    if (still) this.#introDone = true
    if (this.#introDone) return 1
    const fade = smoothstep(Math.min(1, this.#time / FADE_IN))
    if (fade >= 1) this.#introDone = true
    return fade
  }

  /**
   * Draws one frame at the clock's time.
   *
   * @returns {void}
   */
  #render() {
    const drawing = this.#drawing
    if (!drawing?.width) return
    const { context: ctx, width: w, height: h } = drawing
    ctx.clearRect(0, 0, w, h)

    const fade = this.#fade()
    if (fade <= 0) return

    const elapsed = this.#time
    const { rows, cols } = this.#grid()
    const palette = this.#palette()
    const duration = this.durationValue > 0 ? this.durationValue : 3
    const cellW = w / cols
    const cellH = h / rows
    const gs = fade * this.strengthValue
    const br = this.breatheValue ? 0.85 + 0.3 * Math.sin(elapsed * 1.4) + 0.1 * Math.sin(elapsed * 2.3) : 1

    for (let r = 1; r < rows; r++) {
      const y = r * cellH
      const [cr, cg, cb, op] = palette.h[r % palette.h.length]
      const speed = 1 + (r % 3) * 0.12
      const offset = r * 0.21 + (r % 2) * 0.35
      const t = ((elapsed * speed) / duration + offset) % 1
      const x = t * w

      const bloomLen = cellW * 0.6 * br
      const bloomH = 4
      const bloomGrad = ctx.createRadialGradient(x, y, 0, x, y, bloomLen)
      bloomGrad.addColorStop(0, rgba(cr, cg, cb, op * 0.3 * gs))
      bloomGrad.addColorStop(0.4, rgba(cr, cg, cb, op * 0.12 * gs))
      bloomGrad.addColorStop(1, "transparent")
      ctx.save()
      ctx.scale(1, bloomH / bloomLen)
      ctx.fillStyle = bloomGrad
      ctx.beginPath()
      ctx.arc(x, (y * bloomLen) / bloomH, bloomLen, 0, Math.PI * 2)
      ctx.fill()
      ctx.restore()

      const coreLen = cellW * 0.55 * br
      ctx.strokeStyle = this.#coreGradient(ctx, x - coreLen, y, x + coreLen, y, cr, cg, cb, op, gs)
      ctx.lineWidth = 1.5
      ctx.beginPath()
      ctx.moveTo(x - coreLen, y)
      ctx.lineTo(x + coreLen, y)
      ctx.stroke()
    }

    for (let c = 1; c < cols; c++) {
      const x = c * cellW
      const [cr, cg, cb, op] = palette.v[c % palette.v.length]
      const speed = 1 + (c % 3) * 0.1
      const offset = c * 0.26 + (c % 2) * 0.4
      const t = ((elapsed * speed) / (duration * 1.2) + offset) % 1
      const y = t * h

      const bloomLen = cellH * 0.6 * br
      const bloomW = 4
      const bloomGrad = ctx.createRadialGradient(x, y, 0, x, y, bloomLen)
      bloomGrad.addColorStop(0, rgba(cr, cg, cb, op * 0.3 * gs))
      bloomGrad.addColorStop(0.4, rgba(cr, cg, cb, op * 0.12 * gs))
      bloomGrad.addColorStop(1, "transparent")
      ctx.save()
      ctx.scale(bloomW / bloomLen, 1)
      ctx.fillStyle = bloomGrad
      ctx.beginPath()
      ctx.arc((x * bloomLen) / bloomW, y, bloomLen, 0, Math.PI * 2)
      ctx.fill()
      ctx.restore()

      const coreLen = cellH * 0.55 * br
      ctx.strokeStyle = this.#coreGradient(ctx, x, y - coreLen, x, y + coreLen, cr, cg, cb, op, gs)
      ctx.lineWidth = 1.5
      ctx.beginPath()
      ctx.moveTo(x, y - coreLen)
      ctx.lineTo(x, y + coreLen)
      ctx.stroke()
    }

    for (let r = 1; r < rows; r++) {
      for (let c = 1; c < cols; c++) {
        const ix = c * cellW
        const iy = r * cellH
        const hSpeed = 1 + (r % 3) * 0.12
        const hOffset = r * 0.21 + (r % 2) * 0.35
        const ht = ((elapsed * hSpeed) / duration + hOffset) % 1
        const hx = ht * w
        const vSpeed = 1 + (c % 3) * 0.1
        const vOffset = c * 0.26 + (c % 2) * 0.4
        const vt = ((elapsed * vSpeed) / (duration * 1.2) + vOffset) % 1
        const vy = vt * h

        const prox = gaussian((hx - ix) / cellW, 0.25) * gaussian((vy - iy) / cellH, 0.25)
        if (prox <= 0.05) continue

        const pH = palette.h[r % palette.h.length]
        const pV = palette.v[c % palette.v.length]
        const mr = Math.floor((pH[0] + pV[0]) / 2)
        const mg = Math.floor((pH[1] + pV[1]) / 2)
        const mb = Math.floor((pH[2] + pV[2]) / 2)
        const fr = 3.5 * Math.sqrt(prox)
        const fop = prox * 0.6 * gs

        const fg = ctx.createRadialGradient(ix, iy, 0, ix, iy, fr)
        fg.addColorStop(0, rgba(lifted(mr, 140), lifted(mg, 140), lifted(mb, 140), fop))
        fg.addColorStop(0.5, rgba(mr, mg, mb, fop * 0.4))
        fg.addColorStop(1, "transparent")
        ctx.fillStyle = fg
        ctx.beginPath()
        ctx.arc(ix, iy, fr, 0, Math.PI * 2)
        ctx.fill()
      }
    }
  }

  /**
   * A beam's core: transparent at its ends, its colour, then lifted 60
   * and 100 toward white at its middle.
   *
   * @returns {CanvasGradient}
   */
  #coreGradient(ctx, x0, y0, x1, y1, cr, cg, cb, op, gs) {
    const gradient = ctx.createLinearGradient(x0, y0, x1, y1)
    gradient.addColorStop(0, "transparent")
    gradient.addColorStop(0.12, rgba(cr, cg, cb, op * 0.4 * gs))
    gradient.addColorStop(0.35, rgba(lifted(cr, 60), lifted(cg, 60), lifted(cb, 60), op * 0.8 * gs))
    gradient.addColorStop(0.5, rgba(lifted(cr, 100), lifted(cg, 100), lifted(cb, 100), op * 1.0 * gs))
    gradient.addColorStop(0.65, rgba(lifted(cr, 60), lifted(cg, 60), lifted(cb, 60), op * 0.8 * gs))
    gradient.addColorStop(0.88, rgba(cr, cg, cb, op * 0.4 * gs))
    gradient.addColorStop(1, "transparent")
    return gradient
  }

  // One frame of the loop: the clock moves on by the time since the last
  // frame and the beams are drawn; the loop goes on while it may run.
  #tick = (now) => {
    this.#frame = null
    this.#time += this.#last === null ? 0 : (now - this.#last) / 1000
    this.#last = now
    this.#render()
    if (this.#mayRun()) this.#frame = requestAnimationFrame(this.#tick)
    else this.#last = null
  }

  /**
   * Whether the loop may run: the canvas is sized, the grid is on screen,
   * the tab is visible, motion is not reduced, and the beams run or are
   * still fading out.
   *
   * @returns {boolean}
   */
  #mayRun() {
    if (!this.#drawing?.width || !this.#visible || document.hidden || reducedMotion()) return false
    if (this.activeValue) return true
    return this.#fadeFrom !== null && this.#time - this.#fadeFrom < FADE_OUT
  }

  /**
   * Starts the loop when it may run and stops it when it may not; a
   * stopped grid is drawn once, still.
   *
   * @returns {void}
   */
  #sync() {
    const run = this.#mayRun()
    if (run && this.#frame === null) {
      this.#cancelQueued()
      this.#last = null
      this.#frame = requestAnimationFrame(this.#tick)
    } else if (!run && this.#frame !== null) {
      this.#stop()
      this.#queueDraw()
    }
  }

  /**
   * Cancels the loop's next frame.
   *
   * @returns {void}
   */
  #stop() {
    if (this.#frame !== null) cancelAnimationFrame(this.#frame)
    this.#frame = null
    this.#last = null
  }

  /**
   * Draws once at the next frame, unless the loop is running and will.
   *
   * @returns {void}
   */
  #queueDraw() {
    if (!this.#booted || this.#frame !== null || this.#queued !== null) return
    this.#queued = requestAnimationFrame(() => {
      this.#queued = null
      this.#render()
    })
  }

  /**
   * Drops a queued still frame.
   *
   * @returns {void}
   */
  #cancelQueued() {
    if (this.#queued !== null) cancelAnimationFrame(this.#queued)
    this.#queued = null
  }

  /**
   * A value the beams draw with changed: draw again, and bring the bound
   * controls in line.
   *
   * @returns {void}
   */
  #changed() {
    if (!this.#booted) return
    this.#queueDraw()
    this.#queueReflect()
  }

  /**
   * rows or cols changed: the dividers follow, and the beams.
   *
   * @returns {void}
   */
  #gridChanged() {
    if (!this.#booted) return
    this.#drawDividers()
    this.#changed()
  }

  /**
   * Writes the dividers for the grid's rows and columns, unless the SVG
   * already holds them: a line across at each inner row, one down at
   * each inner column.
   *
   * @returns {void}
   */
  #drawDividers() {
    if (!this.hasDividersTarget) return
    const svg = this.dividersTarget
    const { rows, cols } = this.#grid()
    const lines = []
    for (let r = 1; r < rows; r++) lines.push(["0", "100%", percent(r, rows), percent(r, rows)])
    for (let c = 1; c < cols; c++) lines.push([percent(c, cols), percent(c, cols), "0", "100%"])
    const wanted = lines.map((line) => line.join()).join(" ")
    const drawn = Array.from(svg.querySelectorAll("line"), (line) =>
      ["x1", "x2", "y1", "y2"].map((name) => line.getAttribute(name)).join()).join(" ")
    if (drawn === wanted) return

    svg.replaceChildren(...lines.map(([x1, x2, y1, y2]) => {
      const line = document.createElementNS(SVG, "line")
      line.setAttribute("x1", x1)
      line.setAttribute("x2", x2)
      line.setAttribute("y1", y1)
      line.setAttribute("y2", y2)
      line.setAttribute("stroke-width", "1")
      return line
    }))
  }

  /**
   * Whether a control names this grid among the ids it drives.
   *
   * @param {Element} control
   * @returns {boolean}
   */
  #names(control) {
    const id = this.element.id
    return Boolean(id) && (control.getAttribute(FOR) || "").split(/\s+/).includes(id)
  }

  /**
   * A control naming this grid and one of its options moved: take its
   * setting, as a number, a word or true and false as the option is, then
   * bring the bound controls in line (a toggle group let go of its only
   * pressed item is pressed again).
   *
   * @param {Event} event
   * @returns {void}
   */
  #tune(event) {
    const control = event.target?.closest?.(`[${FOR}]`)
    if (!control || !this.#names(control)) return
    if (event.type === "click" && !plainButton(control)) return
    const name = OPTIONS[control.getAttribute(OPTION)]
    if (!name) return

    const setting = reading(event, control)
    const current = this[`${name}Value`]
    let next
    if (typeof current === "number") {
      next = Number(setting)
      if (setting === "" || setting === null || setting === FLIP || !Number.isFinite(next)) next = undefined
    } else if (typeof current === "boolean") {
      next = setting === FLIP ? !current : setting === true || setting === "true" || setting === "1"
    } else {
      next = setting === FLIP ? undefined : String(setting ?? "").trim()
      if (!WORDS[name]?.includes(next)) next = undefined
    }
    if (next !== undefined && next !== current) this[`${name}Value`] = next
    this.#queueReflect()
  }

  /**
   * Brings the bound controls in line with the values before the next
   * paint.
   *
   * @returns {void}
   */
  #queueReflect() {
    if (this.#reflectQueued) return
    this.#reflectQueued = true
    queueMicrotask(() => {
      this.#reflectQueued = false
      if (this.#booted) this.#reflectControls()
    })
  }

  /**
   * Each bound control shows its option's value: a toggle group's item
   * for it is pressed (through the group's own controller), and a plain
   * button wears data-cult-ui-grid-beam-on while its option is true or
   * equals its value. Each is written only when it differs.
   *
   * @returns {void}
   */
  #reflectControls() {
    for (const control of document.querySelectorAll(`[${FOR}]`)) {
      if (!this.#names(control)) continue
      const name = OPTIONS[control.getAttribute(OPTION)]
      if (!name) continue
      const value = this[`${name}Value`]
      if (control.dataset.slot === "toggle-group") {
        this.#pressOnly(control, String(value))
      } else if (plainButton(control)) {
        const on = control.hasAttribute("value") ? control.value === String(value) : value === true
        if (control.hasAttribute(ON) !== on) control.toggleAttribute(ON, on)
      }
    }
  }

  /**
   * Presses the toggle group's item whose value is the option's, or none.
   *
   * @param {Element} group
   * @param {string} value
   * @returns {void}
   */
  #pressOnly(group, value) {
    const items = Array.from(group.querySelectorAll('[data-slot="toggle-group-item"]'))
    const pressed = items.find((item) => item.hasAttribute("data-pressed"))?.dataset.value ?? ""
    const wanted = items.some((item) => item.dataset.value === value) ? value : ""
    if (pressed === wanted) return
    this.application.getControllerForElementAndIdentifier(group, TOGGLE_GROUP)?.setValue(wanted)
  }

  /**
   * The page's root changed: motion may have turned on or off, and .dark
   * may have come or gone.
   *
   * @returns {void}
   */
  #pageChanged() {
    if (!this.#booted) return
    this.#queueDraw()
    this.#sync()
  }

  /**
   * A morph touched the grid: once its burst settles, put back the
   * dividers and the palette mark, and mount again on a canvas the morph
   * replaced, or size and draw the one it reset.
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (!this.#booted) return
      this.#drawDividers()
      const variant = this.colorVariantValue
      if (this.element.getAttribute("data-color-variant") !== variant) this.element.setAttribute("data-color-variant", variant)
      if (this.hasCanvasTarget && this.#drawing?.canvas !== this.canvasTarget) {
        this.#stop()
        this.#drawing?.resizer?.disconnect()
        this.#drawing = null
        this.#mountCanvas()
      } else {
        if (this.#resize()) this.#render()
        this.#sync()
      }
    })
  }
}
