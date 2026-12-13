// Liquid glass switch: draws a switch whose knob swells into a clear lens while it crosses the
// track. The server renders Poetry's switch (a button[role=switch] whose aria-checked is the
// state, with the hidden inputs a form reads) at the track's size, and beside it the canvas
// target. This draws into that canvas, through the liquid-glass-liquid-glass item's controls
// renderer (glass_canvas.js, one WebGL2 context for the page): a flat track that fills with
// colour as the knob arrives, and over it a frosted knob that is a clear glass lens while it is
// held or travelling, which bends the track, lights its rim towards the pointer and overshoots
// as it settles. Once it has drawn, the root carries data-liquid-glass-switch-ready and the
// item's stylesheet clears Poetry's track and thumb: the canvas is the look. Without WebGL2
// nothing is drawn and Poetry's switch stays.
//
// The state is read from the control's aria-checked whenever it changes (a tap, Space, the
// label, a form reset, a morph), so the drawing follows whatever toggles it. A tap toggles on
// pointer up, as the original does; holding the knob and dragging moves it with the pointer
// (a spring of omega 40) and lets go on whichever side is nearer, or the side of a flick (at
// least 0.11 px per ms over the last 80 ms). A pointer press is answered by the controller, not
// by Poetry's own click, which is held back; the keyboard and the label go through Poetry
// unchanged. Reduced motion (Poetry's data-motion, then the visitor's setting, as the renderer
// reads it) sets the knob and the press at once. The track while on is the root's
// --liquid-glass-switch-fill (the color value, else the theme's primary); a Turbo morph puts the
// server's attributes back: the glass is mounted again and draws and marks the root again on
// its next frame.
//
// Ported from Switch.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: its pointer handlers, its sim and its draw, with
// the state, the press and the colour read from the page.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { createGlassCanvas } from "controllers/community/liquid_glass_liquid_glass/glass_canvas"
import { drawTrack, scaleOptics } from "controllers/community/liquid_glass_liquid_glass/draw"
import { PRESS, pressedLens, saturate, sliderOptics, stepSpring } from "controllers/community/liquid_glass_liquid_glass/physics"

// The renderer's engine, loaded with it: the colour an element sits on.
const ENGINE = "controllers/community/liquid_glass_liquid_glass/engine"
const READY = "data-liquid-glass-switch-ready"
const CONTROL = '[role="switch"]'

// Design units: a 60-unit-tall track with a 51-unit frosted knob (iOS proportions).
const TRACK = { w: 137, h: 60 }
const KNOB = { w: 81, h: 51 }
const PAD = (TRACK.h - KNOB.h) / 2
const MARGIN = { x: 60, top: 50, bottom: 130 }
// A flick: let go while the knob still moves at least `speed` px per ms (over the last `window` ms), and it goes the way it was flicked.
const FLICK = { speed: 0.11, window: 80 }

export default class extends Controller {
  static targets = ["canvas"]

  static values = {
    // The track's height in px: 22, 28 or 36.
    height: { type: Number, default: 28 },
    // The track while on, any CSS colour or var() (the theme's primary when empty).
    color: String,
    // Pressed lens size relative to the resting knob.
    lensScale: { type: Number, default: 1.55 },
    refraction: { type: Number, default: 26 },
    knobBounce: { type: Number, default: 0.3 }
  }

  #glass = null
  #spec = null
  #on = false
  #sim = { pos: { x: 0, v: 0 }, press: { x: 0, v: 0 }, pressed: false, dragPos: null }
  #drag = null
  // The click that follows a pointer press is held back; a toggle the controller makes itself passes.
  #swallow = false
  #passing = false
  #surfaceOf = null
  #surface = ""
  #drawn = false
  #mounting = 0
  #morphing = false

  connect() {
    const scope = scopeOf(this)
    // A page Turbo kept in its cache still carries the ready mark over a blank canvas: Poetry's
    // switch shows until the glass draws again.
    if (this.element.hasAttribute(READY)) this.element.removeAttribute(READY)
    this.#on = this.#read()
    this.#sim = { pos: { x: this.#on ? 1 : 0, v: 0 }, press: { x: 0, v: 0 }, pressed: false, dragPos: null }
    this.#drag = null
    this.#build()
    this.#paintColor()
    // Whatever toggles the control writes aria-checked: follow it.
    const observer = new MutationObserver(() => this.#sync())
    observer.observe(this.element, { attributes: true, attributeFilter: ["aria-checked"], subtree: true })
    scope.defer(() => observer.disconnect())
    scope.listen(this.element, "pointerdown", (event) => this.#down(event))
    scope.listen(this.element, "pointermove", (event) => this.#move(event))
    scope.listen(this.element, "pointerup", (event) => this.#up(event))
    scope.listen(this.element, "pointercancel", (event) => this.#up(event))
    // Poetry's switch toggles on click: a click that ends a pointer press was answered on pointer up.
    scope.listen(this.element, "click", (event) => this.#click(event), true)
    scope.listen(this.element, "turbo:morph-element", () => this.#morphed())
    scope.defer(() => this.#unmount())
    this.#mount()
  }

  disconnect() {
    teardown(this)
  }

  heightValueChanged() { this.#build() }
  lensScaleValueChanged() { this.#build() }
  refractionValueChanged() { this.#build() }
  knobBounceValueChanged() { this.#build() }

  colorValueChanged() {
    this.#paintColor()
    this.#glass?.invalidate()
  }

  /** The control: Poetry's button[role=switch]. */
  #control() {
    return this.element.querySelector(CONTROL)
  }

  /** Whether the control is on. */
  #read() {
    return this.#control()?.getAttribute("aria-checked") === "true"
  }

  /** Takes the control's state, and draws it if it changed. */
  #sync() {
    const on = this.#read()
    if (on === this.#on) return
    this.#on = on
    this.#glass?.invalidate()
  }

  /** color, on the root as the track's property: written only when it changes. */
  #paintColor() {
    const given = this.colorValue.trim()
    const current = this.element.style.getPropertyValue("--liquid-glass-switch-fill")
    if (given && given !== current) this.element.style.setProperty("--liquid-glass-switch-fill", given)
    else if (!given && current) this.element.style.removeProperty("--liquid-glass-switch-fill")
  }

  /** x of a pointer event from the control's left edge. */
  #localX(event) {
    return event.clientX - this.#control().getBoundingClientRect().left
  }

  #unit() {
    return (this.heightValue > 0 ? this.heightValue : 28) / TRACK.h
  }

  #down(event) {
    const control = this.#control()
    if (!control || control.disabled || event.button !== 0 || this.#drag || !control.contains(event.target)) return
    try { control.setPointerCapture(event.pointerId) } catch { /* a synthetic pointer */ }
    this.#sim.pressed = true
    this.#drag = { id: event.pointerId, startX: this.#localX(event), startPos: this.#on ? 1 : 0, moved: false, trail: [{ x: this.#localX(event), t: event.timeStamp }] }
    this.#glass?.invalidate()
  }

  #move(event) {
    const d = this.#drag
    if (!d || event.pointerId !== d.id) return
    d.trail.push({ x: this.#localX(event), t: event.timeStamp })
    while (d.trail.length > 2 && event.timeStamp - d.trail[0].t > FLICK.window) d.trail.shift()
    const dx = this.#localX(event) - d.startX
    if (!d.moved && Math.abs(dx) < 3) return
    d.moved = true
    const travel = TRACK.w - KNOB.w - PAD * 2
    this.#sim.dragPos = saturate(d.startPos + dx / (travel * this.#unit()))
    this.#glass?.invalidate()
  }

  #up(event) {
    const d = this.#drag
    if (d && event.pointerId !== d.id) return
    this.#drag = null
    const s = this.#sim
    s.pressed = false
    this.#glass?.invalidate()
    if (!d) return
    // Taken by the browser (a scroll, a system gesture): nothing is toggled.
    if (event.type === "pointercancel") {
      s.dragPos = null
      return
    }
    const first = d.trail[0]
    const span = event.timeStamp - first.t
    const speed = span > 0 && span <= FLICK.window * 2 ? (this.#localX(event) - first.x) / span : 0
    const next = !d.moved ? !this.#on : Math.abs(speed) >= FLICK.speed ? speed > 0 : (s.dragPos ?? 0) > 0.5
    s.dragPos = null
    // The click the browser sends after this pointer up is Poetry's to answer only from the keyboard or a label.
    this.#swallow = true
    setTimeout(() => { this.#swallow = false })
    if (next !== this.#on) {
      this.#passing = true
      try { this.#control().click() } finally { this.#passing = false }
    }
  }

  #click(event) {
    if (this.#passing || event.target.closest(CONTROL) !== this.#control()) return
    if (this.#swallow) {
      this.#swallow = false
      event.stopImmediatePropagation()
      event.preventDefault()
    }
  }

  /** The view's spec (GlassViewSpec in runtime.js), the renderer reads it on every frame. */
  #build() {
    const unit = this.#unit()
    this.#spec = {
      width: (TRACK.w + MARGIN.x * 2) * unit,
      height: (TRACK.h + MARGIN.top + MARGIN.bottom) * unit,
      unit,
      cursorLight: true,
      step: (dt, reduced) => this.#step(dt, reduced),
      draw: (bg, _fg, tokens) => this.#draw(bg, tokens, unit)
    }
    this.#glass?.invalidate()
  }

  /** Advances the knob and press springs; true while either still moves. */
  #step(dt, reduced) {
    const s = this.#sim
    const target = s.dragPos ?? (this.#on ? 1 : 0)
    if (reduced) {
      s.pos = { x: target, v: 0 }
      s.press = { x: s.pressed ? 1 : 0, v: 0 }
      return false
    }
    // The knob swells into the clear lens while it crosses the track, then settles.
    const travelling = s.dragPos === null && Math.abs(s.pos.x - target) > 0.08
    const bounce = this.knobBounceValue
    const a = s.dragPos !== null ? stepSpring(s.pos, target, 40, 1, dt) : stepSpring(s.pos, target, 15, 1 - bounce, dt)
    const b = stepSpring(s.press, s.pressed || travelling ? 1 : 0, PRESS.omega, PRESS.zeta, dt)
    return a || b
  }

  /** The track under the glass, and the lens over it. */
  #draw(bg, tokens, unit) {
    const s = this.#sim
    this.#placeSurface()
    drawTrack(bg, {
      x: MARGIN.x * unit,
      y: (MARGIN.top + TRACK.h / 2) * unit,
      length: TRACK.w * unit,
      height: TRACK.h * unit,
      fillEnd: (MARGIN.x + TRACK.w) * unit,
      track: tokens.track,
      accent: this.#fill(tokens),
      fillOpacity: saturate(s.pos.x)
    })
    const lensScale = this.lensScaleValue > 0 ? this.lensScaleValue : 1.55
    const k = (KNOB.h * lensScale) / 120
    const o = { ...scaleOptics(sliderOptics, k), refraction: this.refractionValue, cornerRadius: 999 }
    const lens = pressedLens(s.press.x, KNOB, { w: KNOB.w * lensScale, h: KNOB.h * lensScale }, 1, o)
    const travel = TRACK.w - KNOB.w - PAD * 2
    if (!this.#drawn) {
      this.#drawn = true
      this.element.setAttribute(READY, "")
    }
    return {
      ...lens,
      x: MARGIN.x + PAD + KNOB.w / 2 + s.pos.x * travel,
      y: MARGIN.top + TRACK.h / 2,
      stretchX: 1,
      stretchY: 1,
      shiftX: 0,
      // The resting knob is a white pill, unless the stylesheet gives it another colour (a default-filled switch that is on, in the dark scheme).
      frostCenter: this.#property("--liquid-glass-switch-knob") || "#ffffff",
      frostEdge: this.#property("--liquid-glass-switch-knob-edge") || "#e9ebef"
    }
  }

  /** The track's colour while on, as the page resolves it now. */
  #fill(tokens) {
    return this.#property("--liquid-glass-switch-fill") || tokens.accent
  }

  /** A custom property of the root as the page resolves it now; empty when unset. */
  #property(name) {
    return getComputedStyle(this.element).getPropertyValue(name).trim()
  }

  /** The colour the switch sits on, as the canvas's --liquid-glass-surface (the glass's ground). */
  #placeSurface() {
    if (!this.#surfaceOf || !this.hasCanvasTarget) return
    const surface = this.#surfaceOf(this.element)
    if (surface === this.#surface) return
    this.#surface = surface
    this.canvasTarget.style.setProperty("--liquid-glass-surface", surface)
  }

  // A browser without WebGL2 never fetches the renderer: Poetry's switch stays.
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
