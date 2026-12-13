// Liquid glass slider: draws a range slider whose thumb is glass. The server renders Poetry's
// slider (a role=slider thumb with its keys and the hidden input a form reads) inside the area
// target, and beside it the canvas target. This draws into that canvas, through the
// liquid-glass-liquid-glass item's controls renderer (glass_canvas.js, one WebGL2 context for the
// page): the track, the fill up to the value and, over them, the glass, a white pill at rest
// that swells into a wide lens of clear glass while held, bending the track and the fill, and
// squashes and stretches with its speed. Once it has drawn, the root carries
// data-liquid-glass-slider-ready and the item's stylesheet clears Poetry's track, fill and
// thumb: the canvas is the look. Without WebGL2 nothing is drawn and Poetry's slider stays.
//
// The value is read from the thumb's aria-valuenow whenever it changes (a key, a drag, a value
// the page sets, a morph), so the glass follows whatever moves it, and the counter beside the
// label is given it, rounded. The press and the drag are the glass's own, on the area: a press
// on the glass takes it from where it is, a press on the track away from it jumps there first,
// and the value is moved with Poetry's slider's setValue (so poetry:slider:change and the
// hidden input follow every move). The glass follows the value on a spring (motionSmoothing)
// and the lens opens on the press spring (pressSpeed, pressBounce); reduced motion (Poetry's
// data-motion, then the visitor's setting, as the renderer reads it) sets both at once. The fill
// is the root's --liquid-glass-slider-fill (the color value, else the theme's primary), the
// track its --liquid-glass-slider-track, and the glass sits on the colour behind the slider. A
// Turbo morph puts the server's attributes back: the glass is mounted again and draws and marks
// the root again on its next frame.
//
// Ported from RangeSlider.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: its hook, its draw and its pointer handlers, with
// the value read from Poetry's slider.
import { Controller } from "@hotwired/stimulus"
import { createGlassCanvas } from "controllers/community/liquid_glass_liquid_glass/glass_canvas"
import { drawTrack, scaleOptics } from "controllers/community/liquid_glass_liquid_glass/draw"
import { PRESS, pressedLens, saturate, sliderOptics, stepSpring } from "controllers/community/liquid_glass_liquid_glass/physics"

// The renderer's engine, loaded with it: the colour an element sits on.
const ENGINE = "controllers/community/liquid_glass_liquid_glass/engine"
const READY = "data-liquid-glass-slider-ready"
const SLIDER = '[data-slot="slider"]'
const THUMB = '[data-slot="slider-thumb"]'
const POETRY_SLIDER = "poetry--core--slider"
const COUNTER = '[data-slot="liquid-glass-liquid-glass-counter"]'
const COUNTER_VALUE = "data-community--liquid-glass-liquid-glass-counter-value-value"

// The hero slider's design units (params.ts / engine.ts).
const TRACK = 32
const LENS = { w: 245, h: 120 }
const REST = { w: 132, h: 68 }
const PRESS_LEAD = 22
/** The smallest `lensScale`: a held lens as tall as the thumb at rest. Above 1 it would leave the canvas. */
const MIN_LENS = REST.h / LENS.h
const MARGIN = { x: 80, top: 80, bottom: 220 }
const trackHeights = { sm: 8, md: 12, lg: 18, xl: 26 }

export default class extends Controller {
  static targets = ["area", "canvas"]

  static values = {
    // sm, md, lg or xl: a track 8, 12, 18 or 26 px tall; the glass scales with it.
    size: { type: String, default: "md" },
    // The range, as Poetry's slider has it.
    min: { type: Number, default: 0 },
    max: { type: Number, default: 100 },
    step: { type: Number, default: 1 },
    // The fill, any CSS colour or var() (the theme's primary when empty).
    color: String,
    // At rest: 1 a white pill, 0 clear glass. Held, it is always clear glass.
    restFrost: { type: Number, default: 1 },
    // The held lens's size, 0.57 to 1; its optics shrink with it.
    lensScale: { type: Number, default: 1 },
    refraction: { type: Number, default: 37 },
    dispersion: { type: Number, default: 0.12 },
    rimIntensity: { type: Number, default: 0.55 },
    magnification: { type: Number, default: 0 },
    motionStretch: { type: Number, default: 3 },
    motionSmoothing: { type: Number, default: 30 },
    pressSpeed: { type: Number, default: PRESS.omega },
    pressBounce: { type: Number, default: 1 - PRESS.zeta }
  }

  #glass = null
  #spec = null
  #geometry = null
  #current = 0
  #areaW = 0
  #sim = { value: { x: 0, v: 0 }, press: { x: 0, v: 0 }, stretch: 0, pressed: false }
  // One pointer at a time (a second finger changes nothing). `before`: the value the press found,
  // put back if the browser takes the touch for a scroll before it has moved the thumb.
  #drag = null
  #surfaceOf = null
  #surface = ""
  #drawn = false
  #mounting = 0
  #morphing = false
  #observers = []
  #onMorph = () => this.#morphed()

  connect() {
    // A page Turbo kept in its cache still carries the ready mark over a blank canvas: Poetry's
    // slider shows until the glass draws again.
    if (this.element.hasAttribute(READY)) this.element.removeAttribute(READY)
    this.#current = this.#read()
    this.#sim = { value: { x: this.#fraction(), v: 0 }, press: { x: 0, v: 0 }, stretch: 0, pressed: false }
    this.#areaW = this.hasAreaTarget ? this.areaTarget.offsetWidth : 0
    this.#build()
    this.#paintColor()
    // Whatever moves the thumb writes aria-valuenow: follow it.
    const moved = new MutationObserver(() => this.#sync())
    moved.observe(this.element, { attributes: true, attributeFilter: ["aria-valuenow"], subtree: true })
    // The area's width is the track's length.
    const sized = new ResizeObserver(() => this.#resized())
    if (this.hasAreaTarget) sized.observe(this.areaTarget)
    this.#observers = [moved, sized]
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    this.#mount()
  }

  disconnect() {
    for (const observer of this.#observers) observer.disconnect()
    this.#observers = []
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
    this.#drag = null
    this.#sim.pressed = false
    this.#unmount()
  }

  sizeValueChanged() { this.#rebuild() }
  restFrostValueChanged() { this.#rebuild() }
  lensScaleValueChanged() { this.#rebuild() }
  refractionValueChanged() { this.#rebuild() }
  dispersionValueChanged() { this.#rebuild() }
  rimIntensityValueChanged() { this.#rebuild() }
  magnificationValueChanged() { this.#rebuild() }

  colorValueChanged() {
    this.#paintColor()
    this.#glass?.invalidate()
  }

  /** A press on the area: on the glass it takes the glass where it is, on the track it jumps there. */
  press(e) {
    if (e.button !== 0 || this.#drag) return
    try {
      e.currentTarget.setPointerCapture(e.pointerId)
    } catch {
      // The pointer is already gone: the drag goes on without capture.
    }
    this.#sim.pressed = true
    const unit = this.#geometry.unit
    const x = this.#localX(e)
    const { lens, x: gx } = this.#glassCenter()
    let start = this.#fraction()
    // Clicked the track rather than the glass: jump there, then drag relative to it.
    if (Math.abs(x / unit - gx) > lens.hx + 8) {
      start = x / this.#areaW
      this.#setFraction(start)
    }
    this.#drag = { id: e.pointerId, startX: x, startFraction: start, before: this.#current, moved: false }
    e.preventDefault()
  }

  /** The drag: the value moves with the pointer from where the press took it. */
  move(e) {
    const d = this.#drag
    if (!d || e.pointerId !== d.id) return
    const dx = this.#localX(e) - d.startX
    if (Math.abs(dx) > 3) d.moved = true
    this.#setFraction(d.startFraction + dx / this.#areaW)
  }

  /** Let go (or the browser took the touch): the lens closes back to the pill. */
  release(e) {
    const d = this.#drag
    if (d && e.pointerId !== d.id) return
    // A touch the page took for a scroll leaves the value as it found it.
    if (d && e.type === "pointercancel" && !d.moved) this.#setCurrent(d.before)
    this.#drag = null
    this.#sim.pressed = false
  }

  /** A click on the label: the thumb takes the focus, as a label's control does. */
  focus() {
    this.element.querySelector(THUMB)?.focus()
  }

  /** The thumb's value. */
  #read() {
    const value = Number(this.element.querySelector(THUMB)?.getAttribute("aria-valuenow"))
    return Number.isFinite(value) ? value : this.minValue
  }

  /** Where the value sits on the track, 0 to 1. */
  #fraction() {
    const { minValue: min, maxValue: max } = this
    return max > min ? saturate((this.#current - min) / (max - min)) : 0
  }

  /** Takes the thumb's value, and draws it and gives it to the counter if it changed. */
  #sync() {
    const value = this.#read()
    if (value === this.#current) return
    this.#current = value
    this.#glass?.invalidate()
    const counter = this.element.querySelector(COUNTER)
    const shown = String(Math.round(value))
    if (counter && counter.getAttribute(COUNTER_VALUE) !== shown) counter.setAttribute(COUNTER_VALUE, shown)
  }

  /** Moves the value to a point of the track, snapped to the step. */
  #setFraction(f) {
    const { minValue: min, maxValue: max, stepValue: step } = this
    const raw = min + saturate(f) * (max - min)
    this.#setCurrent(Math.min(max, Math.max(min, Math.round(raw / step) * step)))
  }

  /** Moves Poetry's slider to a value: the thumb, the hidden input and its events follow. */
  #setCurrent(value) {
    const root = this.element.querySelector(SLIDER)
    const slider = root && this.application.getControllerForElementAndIdentifier(root, POETRY_SLIDER)
    if (!slider) return
    slider.setValue(value)
    this.#sync()
  }

  /** The pointer's x from the area's left edge, in px. */
  #localX(e) {
    return e.clientX - this.areaTarget.getBoundingClientRect().left
  }

  /** The area's width, the track's length: the glass is drawn again for it. */
  #resized() {
    const width = this.hasAreaTarget ? this.areaTarget.offsetWidth : 0
    if (width === this.#areaW) return
    this.#areaW = width
    this.#build()
  }

  /** What the options make of the lens: its size and optics, held (the original's render). */
  #rebuild() {
    if (!this.#spec) return
    this.#build()
  }

  /** The view's spec (GlassViewSpec in runtime.js), the renderer reads it on every frame. */
  #build() {
    const unit = (trackHeights[this.sizeValue] ?? trackHeights.md) / TRACK
    const areaW = this.#areaW
    const length = Math.max(areaW / unit, 1)
    const scale = Math.min(1, Math.max(MIN_LENS, this.lensScaleValue)) || 1
    const full = {
      ...sliderOptics,
      refraction: this.refractionValue,
      dispersion: this.dispersionValue,
      rimIntensity: this.rimIntensityValue,
      magnification: this.magnificationValue
    }
    // At 1 nothing is scaled: the lens and its optics are the ones the slider has always had.
    const optics = scale === 1 ? full : scaleOptics(full, scale)
    const held = scale === 1 ? LENS : { w: LENS.w * scale, h: LENS.h * scale }
    this.#geometry = { unit, areaW, length, scale, optics, held }
    this.#spec = {
      width: areaW + MARGIN.x * 2 * unit,
      height: (MARGIN.top + MARGIN.bottom) * unit,
      unit,
      cursorLight: true,
      step: (dt, reduced) => this.#step(dt, reduced),
      draw: (bg, _fg, tokens) => this.#draw(bg, tokens)
    }
    this.#glass?.invalidate()
  }

  /** The lens now, and where its centre is along the track (design units), kept inside it. */
  #glassCenter() {
    const s = this.#sim
    const { length, scale, optics, held } = this.#geometry
    const lens = pressedLens(s.press.x, REST, held, this.restFrostValue, optics)
    const pc = saturate(s.press.x)
    const inset = lens.hx * (1 - 0.44 * pc)
    return { lens, x: Math.min(length - inset, Math.max(inset, s.value.x * length - PRESS_LEAD * scale * pc)) }
  }

  /** Advances the value and press springs and the stretch; true while any still moves. */
  #step(dt, reduced) {
    const s = this.#sim
    const fraction = this.#fraction()
    const pressTarget = s.pressed ? 1 : 0
    if (reduced) {
      s.value = { x: fraction, v: 0 }
      s.press = { x: pressTarget, v: 0 }
      s.stretch = 0
      return false
    }
    const moving = stepSpring(s.value, fraction, Math.max(this.motionSmoothingValue, 0.01), 1, dt)
    // Velocity-driven squash & stretch
    const speed = s.value.v * this.#geometry.length
    const stretch = Math.max(-0.04, Math.min(0.04, speed * 3e-5 * this.motionStretchValue))
    s.stretch += (stretch - s.stretch) * Math.min(1, dt * 18)
    const zeta = Math.min(1, Math.max(0.05, 1 - this.pressBounceValue))
    const pressing = stepSpring(s.press, pressTarget, Math.max(this.pressSpeedValue, 0.01), zeta, dt)
    return moving || pressing || Math.abs(s.stretch) > 1e-4
  }

  /** The track and the fill under the glass, and the lens over them. */
  #draw(bg, tokens) {
    const s = this.#sim
    const { unit, areaW, length } = this.#geometry
    const paint = this.#palette()
    this.#placeSurface()
    drawTrack(bg, {
      x: MARGIN.x * unit,
      y: MARGIN.top * unit,
      length: areaW,
      height: TRACK * unit,
      fillEnd: (MARGIN.x + s.value.x * length) * unit,
      track: paint.track || tokens.track,
      accent: paint.fill || tokens.accent
    })
    const { lens, x } = this.#glassCenter()
    if (!this.#drawn && areaW > 0) {
      this.#drawn = true
      this.element.setAttribute(READY, "")
    }
    return {
      ...lens,
      x: MARGIN.x + x,
      y: MARGIN.top,
      stretchX: 1 + Math.abs(s.stretch),
      stretchY: 1 - Math.abs(s.stretch) * 0.45,
      shiftX: s.stretch * -60,
      // The resting thumb is a white pill in both themes; it turns to glass only while held.
      frostCenter: "#ffffff",
      frostEdge: "#e9ebef"
    }
  }

  /** The fill and the track as the page resolves them now. */
  #palette() {
    const style = getComputedStyle(this.element)
    return {
      fill: style.getPropertyValue("--liquid-glass-slider-fill").trim(),
      track: style.getPropertyValue("--liquid-glass-slider-track").trim()
    }
  }

  /** color, on the root as the fill's property: written only when it changes. */
  #paintColor() {
    const given = this.colorValue.trim()
    const current = this.element.style.getPropertyValue("--liquid-glass-slider-fill")
    if (given && given !== current) this.element.style.setProperty("--liquid-glass-slider-fill", given)
    else if (!given && current) this.element.style.removeProperty("--liquid-glass-slider-fill")
  }

  /** The colour the slider sits on, as the canvas's --liquid-glass-surface (the glass's ground). */
  #placeSurface() {
    if (!this.#surfaceOf || !this.hasCanvasTarget) return
    const surface = this.#surfaceOf(this.element)
    if (surface === this.#surface) return
    this.#surface = surface
    this.canvasTarget.style.setProperty("--liquid-glass-surface", surface)
  }

  // A browser without WebGL2 never fetches the renderer: Poetry's slider stays.
  #mount() {
    if (!this.hasCanvasTarget || typeof WebGL2RenderingContext === "undefined") return
    const ticket = ++this.#mounting
    import(ENGINE)
      .then(({ surfaceColorOf }) => {
        if (ticket !== this.#mounting || !this.element.isConnected) return
        this.#surfaceOf = surfaceColorOf
        this.#surface = ""
        this.#drawn = false
        const glass = createGlassCanvas(this.canvasTarget, () => this.#spec)
        this.#glass = glass
        glass.ready.then((up) => {
          if (!up && this.#glass === glass) this.#glass = null
        })
      })
      .catch((error) => console.warn("Liquid glass unavailable", error))
  }

  #unmount() {
    this.#mounting++
    this.#glass?.dispose()
    this.#glass = null
  }

  // A morph's burst of events, once: mount the glass again on the server's attributes.
  #morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.element.isConnected) return
      this.#unmount()
      if (this.element.hasAttribute(READY)) this.element.removeAttribute(READY)
      this.#paintColor()
      this.#sync()
      this.#mount()
    })
  }
}
