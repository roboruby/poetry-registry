// Liquid glass badge: a small glass drop with its word flowing through it ("New ▪ New ▪ ..."). The
// server renders the badge in its own colour with the word moving through it as a CSS marquee.
// In a browser with WebGL2 this draws the glass into the badge's canvas with liquid-glass-liquid-
// glass's engine (one WebGL2 context for every glass on the page): the word is painted beneath
// the glass, so the rim bends the letters as they pass, and what lies behind the badge (the card
// it sits on) is painted under it at a quarter of its resolution, a soft blur, then covered by
// the badge's colour at the tint's opacity. Once the first frame is drawn the badge carries
// data-liquid-glass-ready, and the stylesheet drops its fill and hides the marquee.
//
// The colour is the badge's own CSS background, and the word's its text colour; the square
// between two words takes the colour of the separator the server rendered (the dot target).
// Hovering the badge's positioned parent with a mouse speeds the flow up, easing to 3.5 times its
// pace and back. Reduced motion (Poetry's data-motion on <html>, else the visitor's setting) draws
// the word still and centred; a change of either wakes the glass, so it is drawn again at once.
// Without WebGL2 the engine is never fetched and the marquee runs. A Turbo morph puts the
// server's attributes back: the glass is mounted again, and draws and marks the badge again on its
// next frame. A change of speed or tint mounts it again too.
//
// Ported from glass-badge.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: GlassBadge's effect, line for line, under the
// item's names.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ENGINE = "controllers/community/liquid_glass_liquid_glass/engine"
const SNAPSHOT = "controllers/community/liquid_glass_liquid_glass/dom_snapshot"

/** The engine's and the page snapshot's modules, imported once and only in a browser with WebGL2. */
let loading = null
const loadGlass = () => {
  if (typeof WebGL2RenderingContext === "undefined") return Promise.resolve(null)
  loading ??= Promise.all([import(ENGINE), import(SNAPSHOT)])
    .then(([engine, snapshot]) => ({
      getGlassEngine: engine.getGlassEngine,
      rgbCss: engine.rgbCss,
      surfaceColorOf: engine.surfaceColorOf,
      drawAround: snapshot.drawAround,
      drawDom: snapshot.drawDom
    }))
    .catch((error) => {
      console.warn("Liquid glass unavailable", error)
      return null
    })
  return loading
}

const OPTION_UNITS = 80
const OPTICS = (OPTION_UNITS * 1.35) / 120
const HOVER_SPEED = 3.5
const HOVER_ACCEL = 1.6

/**
 * GlassBadge's effect: the lens the engine draws for the badge whose canvas this is, the word
 * flowing beneath it, and the hover that speeds it up. `children` is the word, `dotColor` answers
 * the separator's colour (the text colour when undefined), `speed` is loops per second at rest and
 * `tint` the opacity of the badge's colour over what lies behind it. Returns null without the
 * engine, else `dispose` (the effect's cleanup), `wake` (draw again on the next frame) and
 * `flow` (where the word is, how fast it goes and whether it is still).
 */
function bindBadge(canvas, { children, dotColor, speed, tint }, { getGlassEngine, rgbCss, surfaceColorOf, drawAround, drawDom }) {
  const host = canvas?.parentElement
  const ctx = canvas?.getContext("2d")
  const engine = getGlassEngine()
  if (!canvas || !host || !ctx || !engine) return null

  let w = 0
  let h = 0
  let surface = [1, 1, 1]
  let paint = "blue"
  let ink = "white"
  let dot = "white"
  let font = "600 12px sans-serif"
  let offset = 0
  let still = false
  let rate = 1
  let hovered = false
  const snap = { canvas: document.createElement("canvas"), small: document.createElement("canvas"), stale: true, at: 0 }

  const measure = () => {
    w = host.offsetWidth
    h = host.offsetHeight
    const s = engine.resolveColor(surfaceColorOf(host.parentElement))
    surface = [s[0], s[1], s[2]]
    const had = "liquidGlassReady" in host.dataset
    if (had) delete host.dataset.liquidGlassReady
    const st = getComputedStyle(host)
    const p = engine.resolveColor(st.backgroundColor)
    if (had) host.dataset.liquidGlassReady = ""
    paint = rgbCss([p[0], p[1], p[2]])
    ink = st.color
    dot = dotColor() ?? st.color
    font = `${st.fontWeight} ${st.fontSize} ${st.fontFamily}`
    snap.stale = true
  }

  const view = {
    canvas,
    ctx,
    dirty: true,
    visible: false,
    step: (dt, reduced) => {
      still = reduced
      if (reduced || !view.visible) return false
      rate += ((hovered ? HOVER_SPEED : 1) - rate) * Math.min(1, dt * HOVER_ACCEL)
      offset += dt * speed * rate
      return true
    },
    lens: (refresh) => {
      if (refresh || !w) measure()
      if (w < 2 || h < 2) return null
      const padX = 6
      const padTop = 8
      const padBottom = Math.round(h * 0.9 + 6)
      const box = host.getBoundingClientRect()
      return {
        left: -padX,
        top: -padTop,
        width: w + 2 * padX,
        height: h + padTop + padBottom,
        unit: h / OPTION_UNITS,
        cx: padX + w / 2,
        cy: padTop + h / 2,
        hx: w / 2,
        hy: h / 2,
        radius: 999,
        bodyX: 0,
        bevel: OPTION_UNITS * 0.42,
        shadow: 0.1,
        shadowSoftness: 30 * OPTICS,
        shadowOffset: 12 * OPTICS,
        strength: 1,
        color: surface,
        surface,
        edgeClear: 0,
        refraction: {
          paint: (back) => {
            const dpr = back.getTransform().a
            back.translate(padX, padTop)
            // What sits behind the badge, painted at a quarter resolution: a cheap blur.
            const now = performance.now()
            const W = back.canvas.width
            const H = back.canvas.height
            if (snap.stale || now - snap.at > 500) {
              snap.stale = false
              snap.at = now
              const sw = Math.max(1, Math.round(W / 4))
              const sh = Math.max(1, Math.round(H / 4))
              snap.small.width = sw
              snap.small.height = sh
              const sc = snap.small.getContext("2d")
              if (sc) {
                sc.setTransform(dpr / 4, 0, 0, dpr / 4, (padX * dpr) / 4, (padTop * dpr) / 4)
                sc.fillStyle = rgbCss(surface)
                sc.fillRect(-padX, -padTop, W, H)
                const root = host.offsetParent ?? document.body
                drawDom(sc, root, {
                  origin: { left: box.left, top: box.top },
                  region: { left: box.left - padX, top: box.top - padTop, right: box.right + padX, bottom: box.bottom + padBottom },
                  skip: (el) => el === host,
                  onStale: () => {
                    snap.stale = true
                    view.dirty = true
                    engine.wake()
                  }
                })
              }
            }
            back.save()
            back.setTransform(1, 0, 0, 1, 0, 0)
            back.imageSmoothingQuality = "high"
            back.drawImage(snap.small, 0, 0, W, H)
            back.restore()
            back.globalAlpha = tint
            back.fillStyle = paint
            back.fillRect(-padX, -padTop, w + 2 * padX, h + padTop + padBottom)
            back.globalAlpha = 1
            back.font = font
            back.textBaseline = "middle"
            back.fillStyle = ink
            const mid = h / 2 + 0.5
            if (still) {
              back.textAlign = "center"
              back.fillText(children, w / 2, mid)
              return
            }
            const tw = back.measureText(children).width + 12
            back.textAlign = "left"
            for (let x = -((offset % 1) * tw) - tw; x < w + tw; x += tw) {
              back.fillStyle = ink
              back.fillText(children, x + 6, mid)
              back.fillStyle = dot
              back.fillRect(x - 2, h / 2 - 1.5, 4, 4)
            }
          },
          refract: 22 * OPTICS,
          magnify: 0.1,
          dispersion: 0.12,
          blurCenter: 0,
          blurEdge: 2.2,
          frost: 0
        },
        cursorLight: true,
        pointerLight: true,
        // What the rim of a clear badge mirrors: the page around it. A badge in its own
        // colour (`tint` above a clear button's 0.6) mirrors nothing.
        reflection:
          tint > 0.6
            ? undefined
            : {
                height: h,
                paint: (around, reach) => {
                  drawAround(around, document.body, { left: box.left - padX, top: box.top - padTop, width: w + 2 * padX, height: h + padTop + padBottom }, reach, {
                    skip: (el) => el === host || el.hasAttribute("data-liquid-glass-skip"),
                    onStale: dirty
                  })
                }
              },
        screenX: box.left + w / 2,
        screenY: box.top + h / 2
      }
    },
    drawn: () => {
      host.dataset.liquidGlassReady = ""
    },
    lost: () => {
      delete host.dataset.liquidGlassReady
    }
  }

  const dirty = () => {
    view.dirty = true
    engine.wake()
  }
  const io = new IntersectionObserver(([entry]) => {
    view.visible = entry.isIntersecting
    dirty()
  })
  io.observe(host)
  const ro = new ResizeObserver(dirty)
  ro.observe(host)
  const parent = host.offsetParent
  if (parent) ro.observe(parent)
  const enter = (e) => {
    if (e.pointerType === "mouse") hovered = true
  }
  const leave = () => {
    hovered = false
  }
  parent?.addEventListener("pointerenter", enter)
  parent?.addEventListener("pointerleave", leave)
  engine.add(view)
  const dispose = () => {
    engine.remove(view)
    ctx.clearRect(0, 0, canvas.width, canvas.height)
    io.disconnect()
    ro.disconnect()
    parent?.removeEventListener("pointerenter", enter)
    parent?.removeEventListener("pointerleave", leave)
    delete host.dataset.liquidGlassReady
  }
  return { dispose, wake: dirty, flow: () => ({ offset, rate, still, hovered }) }
}

export default class extends Controller {
  static targets = ["canvas", "text", "dot"]

  static values = {
    // How many times the word passes each second at rest.
    speed: { type: Number, default: 0.4 },
    // How much of the badge's colour covers what lies behind it, 0 to 1 (0.6 or less: clear glass).
    tint: { type: Number, default: 0.82 }
  }

  #badge = null
  #mounting = 0
  #connected = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#remount())
    // Reduced motion changed, the visitor's or the page's: the glass is drawn again at once, still
    // and centred or flowing.
    scope.listen(window.matchMedia("(prefers-reduced-motion: reduce)"), "change", () => this.#badge?.wake())
    const motion = new MutationObserver(() => this.#badge?.wake())
    motion.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
    scope.defer(() => motion.disconnect())
    scope.defer(() => this.#unmount())
    // A page Turbo kept in its cache still carries the ready mark of a glass that is gone: the
    // CSS look shows until the glass draws again.
    if (this.element.hasAttribute("data-liquid-glass-ready")) this.element.removeAttribute("data-liquid-glass-ready")
    this.#connected = true
    this.#mount()
  }

  disconnect() {
    this.#connected = false
    teardown(this)
  }

  /** Where the word is (in loops), how fast it goes, whether it is still and hovered; null without glass. */
  flow() {
    return this.#badge?.flow() ?? null
  }

  speedValueChanged() {
    if (this.#connected) this.#remount()
  }

  tintValueChanged() {
    if (this.#connected) this.#remount()
  }

  /** The glass, once the engine is there: without WebGL2 it is never fetched and the marquee runs. */
  #mount() {
    if (!this.hasCanvasTarget || !this.hasTextTarget) return
    const ticket = ++this.#mounting
    loadGlass().then((glass) => {
      if (!glass || ticket !== this.#mounting || !this.element.isConnected) return
      const options = {
        children: this.textTarget.textContent.trim(),
        dotColor: () => (this.hasDotTarget ? getComputedStyle(this.dotTarget).backgroundColor : undefined),
        speed: this.speedValue,
        tint: this.tintValue
      }
      this.#badge = bindBadge(this.canvasTarget, options, glass)
    })
  }

  /** The glass taken down: the badge keeps its own look. */
  #unmount() {
    this.#mounting++
    this.#badge?.dispose()
    this.#badge = null
  }

  /** Mounted again, as the original's effect runs again on new props. */
  #remount() {
    this.#unmount()
    this.#mount()
  }
}
