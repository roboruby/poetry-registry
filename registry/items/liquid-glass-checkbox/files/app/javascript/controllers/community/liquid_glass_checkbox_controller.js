// Liquid glass checkbox: draws a checkbox under a cap of clear glass. The server renders Poetry's
// checkbox (a button[role=checkbox] whose aria-checked is the state, with the hidden inputs a
// form reads) at the box's size, and beside it the canvas target. This draws into that canvas,
// through the liquid-glass-liquid-glass item's controls renderer (glass_canvas.js, one WebGL2
// context for the page): the recessed well, the fill that fades in as the box is ticked, the
// check that strokes itself in with it, and over them a glass cap a little larger than the box,
// which bends what lies under it, lights its rim towards the pointer and swells while pressed.
// Once it has drawn, the root carries data-liquid-glass-checkbox-ready and the item's
// stylesheet clears Poetry's box: the canvas is the look. Without WebGL2 nothing is drawn and
// Poetry's box stays.
//
// The state is read from the control's aria-checked whenever it changes (a click, Space, the
// label, a form reset, a select-all, a morph), so the drawing follows whatever toggles it. A
// press is a primary pointer held on the control. The fill eases in on a critically damped
// spring (omega 18) and the cap on the slider's press spring; reduced motion (Poetry's
// data-motion, then the visitor's setting, as the renderer reads it) sets both at once. The
// fill is the root's --liquid-glass-checkbox-fill (the color value, else the theme's primary),
// the check its --liquid-glass-checkbox-mark (white with a color, else the theme's
// primary-foreground), the well the foreground at 5.5% (6% dark), and the glass sits on the
// colour behind the checkbox. A Turbo morph puts the server's attributes
// back: the glass is mounted again and draws and marks the root again on its next frame.
//
// Ported from Checkbox.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: useGlassCap and the Checkbox's drawMark, with
// the box's state, press and colour read from the page.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { createGlassCanvas } from "controllers/community/liquid_glass_liquid_glass/glass_canvas"
import { roundRect, scaleOptics } from "controllers/community/liquid_glass_liquid_glass/draw"
import { PRESS, pressedLens, saturate, sliderOptics, stepSpring } from "controllers/community/liquid_glass_liquid_glass/physics"

// The renderer's engine, loaded with it: the colour an element sits on.
const ENGINE = "controllers/community/liquid_glass_liquid_glass/engine"
const READY = "data-liquid-glass-checkbox-ready"
const CONTROL = '[role="checkbox"]'

// A 100-unit glass cap over a recessed box.
const BOX = 100
const MARGIN = { x: 40, top: 40, bottom: 120 }
// The cap overhangs the box and bends it at rest too, so the glass always reads as glass.
const CAP = 1.2
const REST_BEND = 0.55
// The well: the foreground at this opacity, by scheme.
const WELL = { light: 0.055, dark: 0.06 }

export default class extends Controller {
  static targets = ["canvas"]

  static values = {
    // The box's side in px: 18, 22 or 28.
    box: { type: Number, default: 22 },
    // rounded (corners at 30% of the box) or circle.
    shape: { type: String, default: "rounded" },
    // How much the cap grows while pressed.
    swell: { type: Number, default: 1.18 },
    // The fill while checked, any CSS colour or var() (the theme's primary when empty).
    color: String
  }

  #glass = null
  #spec = null
  #on = false
  #pressed = false
  #sim = { fill: { x: 0, v: 0 }, press: { x: 0, v: 0 } }
  #surfaceOf = null
  #surface = ""
  #drawn = false
  #mounting = 0
  #morphing = false

  connect() {
    const scope = scopeOf(this)
    // A page Turbo kept in its cache still carries the ready mark over a blank canvas: Poetry's
    // box shows until the glass draws again.
    if (this.element.hasAttribute(READY)) this.element.removeAttribute(READY)
    this.#on = this.#read()
    this.#sim = { fill: { x: this.#on ? 1 : 0, v: 0 }, press: { x: 0, v: 0 } }
    this.#build()
    this.#paintColor()
    // Whatever toggles the control writes aria-checked: follow it.
    const observer = new MutationObserver(() => this.#sync())
    observer.observe(this.element, { attributes: true, attributeFilter: ["aria-checked"], subtree: true })
    scope.defer(() => observer.disconnect())
    scope.listen(this.element, "pointerdown", (event) => {
      const control = this.#control()
      if (event.button === 0 && control && !control.disabled && control.contains(event.target)) this.#pressed = true
    })
    for (const type of ["pointerup", "pointercancel"]) scope.listen(this.element, type, () => { this.#pressed = false })
    // pointerleave does not bubble: the root hears it on its way down.
    scope.listen(this.element, "pointerleave", (event) => {
      if (event.target === this.#control()) this.#pressed = false
    }, true)
    scope.listen(this.element, "turbo:morph-element", () => this.#morphed())
    scope.defer(() => this.#unmount())
    this.#mount()
  }

  disconnect() {
    teardown(this)
  }

  boxValueChanged() { this.#build() }
  shapeValueChanged() { this.#build() }
  swellValueChanged() { this.#build() }

  colorValueChanged() {
    this.#paintColor()
    this.#glass?.invalidate()
  }

  /** The control: Poetry's button[role=checkbox]. */
  #control() {
    return this.element.querySelector(CONTROL)
  }

  /** Whether the control is checked. */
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

  /** color, on the root as the fill's property: written only when it changes. */
  #paintColor() {
    const given = this.colorValue.trim()
    const current = this.element.style.getPropertyValue("--liquid-glass-checkbox-fill")
    if (given && given !== current) this.element.style.setProperty("--liquid-glass-checkbox-fill", given)
    else if (!given && current) this.element.style.removeProperty("--liquid-glass-checkbox-fill")
  }

  /** The view's spec (GlassViewSpec in runtime.js), the renderer reads it on every frame. */
  #build() {
    const box = this.boxValue > 0 ? this.boxValue : 22
    const unit = box / BOX
    const radius = this.shapeValue === "circle" ? BOX / 2 : 30
    const swell = this.swellValue > 0 ? this.swellValue : 1.18
    this.#spec = {
      width: (BOX + MARGIN.x * 2) * unit,
      height: (BOX + MARGIN.top + MARGIN.bottom) * unit,
      unit,
      cursorLight: true,
      step: (dt, reduced) => this.#step(dt, reduced),
      draw: (bg, _fg, tokens, theme) => this.#draw(bg, tokens, theme, { box, unit, radius, swell })
    }
    this.#glass?.invalidate()
  }

  /** Advances the fill and press springs; true while either still moves. */
  #step(dt, reduced) {
    const s = this.#sim
    const on = this.#on
    const pressed = this.#pressed
    if (reduced) {
      s.fill = { x: on ? 1 : 0, v: 0 }
      s.press = { x: pressed ? 1 : 0, v: 0 }
      return false
    }
    const a = stepSpring(s.fill, on ? 1 : 0, 18, 1, dt)
    const b = stepSpring(s.press, pressed ? 1 : 0, PRESS.omega, PRESS.zeta, dt)
    return a || b
  }

  /** The layers under the glass, and the lens over them. */
  #draw(bg, tokens, theme, { box, unit, radius, swell }) {
    const s = this.#sim
    const paint = this.#palette()
    this.#placeSurface()
    const x = MARGIN.x * unit
    const y = MARGIN.top * unit
    const r = (radius / BOX) * box
    // Recessed box, accent fill, then the mark — all beneath the glass.
    roundRect(bg, x, y, box, box, r)
    if (paint.foreground) {
      bg.save()
      bg.globalAlpha = WELL[theme] ?? WELL.light
      bg.fillStyle = paint.foreground
      bg.fill()
      bg.restore()
    } else {
      bg.fillStyle = tokens.well
      bg.fill()
    }
    const p = saturate(s.fill.x)
    if (p > 0) {
      bg.save()
      bg.globalAlpha = p
      roundRect(bg, x, y, box, box, r)
      bg.fillStyle = tokens.accent
      bg.fillStyle = paint.fill
      bg.fill()
      this.#drawMark(bg, p, x + box / 2, y + box / 2, box, paint.mark)
      bg.restore()
    }
    const scaled = scaleOptics(sliderOptics, (BOX * CAP * swell) / 120)
    const o = { ...scaled, restRefraction: scaled.refraction * REST_BEND, cornerRadius: radius * CAP * swell }
    const lens = pressedLens(s.press.x, { w: BOX * CAP, h: BOX * CAP }, { w: BOX * CAP * swell, h: BOX * CAP * swell }, 0, o)
    lens.radius = radius * (lens.hy / (BOX / 2))
    if (!this.#drawn) {
      this.#drawn = true
      this.element.setAttribute(READY, "")
    }
    return { ...lens, x: MARGIN.x + BOX / 2, y: MARGIN.top + BOX / 2, stretchX: 1, stretchY: 1, shiftX: 0 }
  }

  /** The check stroke draws itself in as the fill arrives. */
  #drawMark(ctx, progress, cx, cy, b, color) {
    if (progress <= 0.02) return
    const pts = [
      [-0.27, 0.02],
      [-0.08, 0.2],
      [0.29, -0.2]
    ].map(([px, py]) => [cx + px * b, cy + py * b])
    const l1 = Math.hypot(pts[1][0] - pts[0][0], pts[1][1] - pts[0][1])
    const l2 = Math.hypot(pts[2][0] - pts[1][0], pts[2][1] - pts[1][1])
    ctx.save()
    ctx.strokeStyle = "#ffffff"
    ctx.strokeStyle = color
    ctx.lineWidth = b * 0.13
    ctx.lineCap = "round"
    ctx.lineJoin = "round"
    ctx.setLineDash([l1 + l2, l1 + l2])
    ctx.lineDashOffset = (l1 + l2) * (1 - progress)
    ctx.beginPath()
    ctx.moveTo(pts[0][0], pts[0][1])
    ctx.lineTo(pts[1][0], pts[1][1])
    ctx.lineTo(pts[2][0], pts[2][1])
    ctx.stroke()
    ctx.restore()
  }

  /** The fill, the check and the foreground as the page resolves them now. */
  #palette() {
    const style = getComputedStyle(this.element)
    const read = (name) => style.getPropertyValue(name).trim()
    return {
      fill: read("--liquid-glass-checkbox-fill"),
      mark: read("--liquid-glass-checkbox-mark"),
      foreground: read("--foreground")
    }
  }

  /** The colour the checkbox sits on, as the canvas's --liquid-glass-surface (the glass's ground). */
  #placeSurface() {
    if (!this.#surfaceOf || !this.hasCanvasTarget) return
    const surface = this.#surfaceOf(this.element)
    if (surface === this.#surface) return
    this.#surface = surface
    this.canvasTarget.style.setProperty("--liquid-glass-surface", surface)
  }

  // A browser without WebGL2 never fetches the renderer: Poetry's box stays.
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
