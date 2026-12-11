// The globe: the original's dotted globe drawn with WebGL on the
// server-rendered canvas, through the globe kernel poetry-motion ships
// (loaded on demand), with its markers and arcs. The kernel places an
// anchor for each place's id and says on :root whether the place faces
// the viewer; the item's stylesheet holds each server-rendered chip at its
// anchor and fades it by that word.
//
// The globe turns 0.18 radians a second (0.003 a frame at sixty frames a
// second, as the original), at 0.8 of that while the pointer is over it,
// and the loop pauses off screen and in a hidden tab (useFrame). A drag
// turns it by the distance across over 300 and tilts it by the distance
// down over 1000; on release it glides on at the last move's speed (at
// most 0.15 a frame), losing a twentieth of it every frame, and a tilt
// past 0.4 either way eases back. The arrow keys turn and tilt it the same
// way. Under reduced motion it never turns on its own and a drag or a key
// moves it at once. The light globe wears the original's fixed colours;
// under a .dark ancestor they come from the theme's --card, --muted,
// --chart-3 and --chart-4, as the original's dark scheme derives them.
//
// Adapted from cult-ui's globe (MIT, Copyright (c) 2023 Jordan-Gilliam),
// https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { useMeasure } from "@poetry/controllers/behaviors/measure"
import { useMutation } from "@poetry/controllers/behaviors/mutation"
import { useFrame } from "@poetry/motion/behaviors/frame"
import { loadGlobe } from "@poetry/motion/load_engine"
import { onReducedMotionChange, prefersReducedMotion } from "@poetry/motion/policy"

// Radians a second, and the share of it while the pointer is over the globe.
const TURN = 0.18
const HOVER_SPEED = 0.8
// Pixels of drag for a radian of turn and of tilt.
const DRAG_TURN = 300
const DRAG_TILT = 1000
// A glide: at most this much a frame, keeping this share of it each frame.
const MAX_GLIDE = 0.15
const KEEP = 0.95
// The resting tilt, how far a tilt may go either way, and the share of the
// way back it eases each frame.
const THETA = 0.2
const TILT_LIMIT = 0.4
const EASE_BACK = 0.1
// What one press of an arrow key turns or tilts the globe by.
const KEY_TURN = 0.25
const KEY_TILT = 0.1

// The original's light globe, whatever the theme.
const LIGHT = {
  dark: 0,
  baseColor: [1, 1, 1],
  markerColor: [0.3, 0.45, 0.85],
  arcColor: [0.3, 0.45, 0.85],
  glowColor: [0.94, 0.93, 0.91],
  mapBrightness: 10,
  opacity: 0.72
}

export default class extends Controller {
  static targets = ["canvas"]

  static values = {
    markers: { type: Array, default: [] },
    arcs: { type: Array, default: [] }
  }

  connect() {
    if (!this.hasCanvasTarget) return

    const canvas = this.canvasTarget
    const scope = scopeOf(this)
    this.turned = 0
    this.offset = { phi: 0, theta: 0 }
    this.pull = { phi: 0, theta: 0 }
    this.glide = { phi: 0, theta: 0 }
    this.press = null
    this.last = null
    this.speed = 1
    this.loop = null
    let stopped = false
    scope.defer(() => {
      stopped = true
      this.globe?.destroy()
      this.globe = null
    })
    scope.listen(this.element, "turbo:morph-element", () => this.#showReady())

    loadGlobe().then(({ createGlobe }) => {
      if (stopped) return
      this.size = canvas.getBoundingClientRect().width
      this.globe = createGlobe(canvas, {
        devicePixelRatio: Math.min(window.devicePixelRatio || 1, window.innerWidth < 640 ? 1.8 : 2),
        width: this.size, height: this.size, phi: this.#phi(), theta: this.#theta(),
        diffuse: 1.5, mapSamples: 16000, scale: 1, offset: [0, 0],
        markers: this.markersValue, arcs: this.arcsValue,
        arcWidth: 0.5, arcHeight: 0.25, markerElevation: 0.01,
        ...this.#colors()
      })
      this.#showReady()
      useMutation(this, document.documentElement, () => this.globe?.update(this.#colors()),
        { attributes: true, attributeFilter: ["class"] })
      useMeasure(this, canvas, ({ width }) => {
        if (!this.globe || width === this.size) return
        this.size = width
        this.globe.update({ width, height: width })
      })
      // The loop starts now, or once motion stops being reduced; useFrame
      // itself stops and starts it as reduced motion comes and goes.
      const start = () => {
        this.loop ??= useFrame(this, canvas, (_timestamp, delta) => this.#tick(Math.min(delta || 16, 64) / 1000))
      }
      if (!prefersReducedMotion()) return start()
      this.#settle()
      scope.defer(onReducedMotionChange((reduced) => reduced || start()))
    })
  }

  disconnect() {
    teardown(this)
  }

  grab(event) {
    this.press = { x: event.clientX, y: event.clientY }
    try {
      this.canvasTarget.setPointerCapture(event.pointerId)
    } catch {
      // A pointer that is already gone cannot be captured; the drag still reads its moves.
    }
    this.canvasTarget.dataset.dragging = ""
  }

  // As the original: the pull is the distance from where the press began,
  // and the glide is the speed of the last move.
  drag(event) {
    if (!this.press) return
    this.pull = { phi: (event.clientX - this.press.x) / DRAG_TURN, theta: (event.clientY - this.press.y) / DRAG_TILT }
    if (this.last) {
      const ms = Math.max(event.timeStamp - this.last.t, 1)
      this.glide = {
        phi: clamp(((event.clientX - this.last.x) / ms) * 0.3, MAX_GLIDE),
        theta: clamp(((event.clientY - this.last.y) / ms) * 0.08, MAX_GLIDE)
      }
    }
    this.last = { x: event.clientX, y: event.clientY, t: event.timeStamp }
    if (!this.#moving()) this.#draw()
  }

  release(event) {
    if (!this.press) return
    this.offset.phi += this.pull.phi
    this.offset.theta += this.pull.theta
    this.pull = { phi: 0, theta: 0 }
    this.press = null
    this.last = null
    delete this.canvasTarget.dataset.dragging
    if (this.canvasTarget.hasPointerCapture?.(event.pointerId)) this.canvasTarget.releasePointerCapture(event.pointerId)
    if (this.#moving()) return
    this.glide = { phi: 0, theta: 0 }
    this.#easeTilt(1)
    this.#draw()
  }

  slow() {
    this.speed = HOVER_SPEED
  }

  resume() {
    this.speed = 1
  }

  turn(event) {
    const [phi, theta] = { ArrowLeft: [-KEY_TURN, 0], ArrowRight: [KEY_TURN, 0], ArrowUp: [0, -KEY_TILT], ArrowDown: [0, KEY_TILT] }[event.key] || []
    if (phi === undefined) return
    event.preventDefault()
    if (this.#moving()) {
      // A glide that travels the whole step: the sum of every frame's share.
      this.glide = { phi: this.glide.phi + phi * (1 - KEEP), theta: this.glide.theta + theta * (1 - KEEP) }
      return
    }
    this.offset.phi += phi
    this.offset.theta = Math.max(-TILT_LIMIT, Math.min(TILT_LIMIT, this.offset.theta + theta))
    this.#draw()
  }

  // One frame, by the time since the last: the original's per-frame steps
  // taken as many sixtieths of a second as have passed.
  #tick(seconds) {
    const frames = seconds * 60
    if (!this.press) {
      this.turned += TURN * this.speed * seconds
      if (Math.abs(this.glide.phi) > 0.0001 || Math.abs(this.glide.theta) > 0.0001) {
        const kept = KEEP ** frames
        const travel = (1 - kept) / (1 - KEEP)
        this.offset.phi += this.glide.phi * travel
        this.offset.theta += this.glide.theta * travel
        this.glide = { phi: this.glide.phi * kept, theta: this.glide.theta * kept }
      }
      this.#easeTilt(1 - (1 - EASE_BACK) ** frames)
    }
    this.#draw()
  }

  // Moves a tilt past the limit back toward it by the share given.
  #easeTilt(share) {
    const { theta } = this.offset
    const bound = Math.max(-TILT_LIMIT, Math.min(TILT_LIMIT, theta))
    if (bound !== theta) this.offset.theta += (bound - theta) * share
  }

  #moving() {
    return Boolean(this.loop?.running())
  }

  #phi() {
    return this.turned + this.offset.phi + this.pull.phi
  }

  #theta() {
    return THETA + this.offset.theta + this.pull.theta
  }

  // The kernel takes its land in once the map image has decoded and draws
  // nothing by itself then: with no frame loop running (reduced motion),
  // draw again over the first second, so the land shows once it is in.
  #settle() {
    let frames = 60
    const step = () => {
      if (!this.globe || frames-- <= 0) return
      this.#draw()
      requestAnimationFrame(step)
    }
    requestAnimationFrame(step)
  }

  #draw() {
    this.globe?.update({ phi: this.#phi(), theta: this.#theta() })
  }

  #showReady() {
    if (this.globe && this.hasCanvasTarget) this.canvasTarget.dataset.ready = ""
  }

  // The light globe's fixed colours, or the dark one's from the theme where
  // the globe sits, as the original's dark scheme derives them.
  #colors() {
    if (!this.element.closest(".dark")) return LIGHT
    const card = this.#token("--card")
    const muted = this.#token("--muted")
    return {
      dark: 1,
      baseColor: [card[0] * 0.52 + 0.03, card[1] * 0.55 + 0.05, Math.min(0.96, card[2] * 0.6 + 0.1)],
      markerColor: saturate(this.#token("--chart-3"), 1.28),
      arcColor: saturate(this.#token("--chart-4"), 1.18),
      glowColor: muted.map((channel) => Math.min(1, channel * 0.55)),
      mapBrightness: 6.8,
      opacity: 0.88
    }
  }

  #token(name) {
    return toRgb(getComputedStyle(this.element).getPropertyValue(name).trim())
  }
}

function clamp(value, limit) {
  return Math.max(-limit, Math.min(limit, value))
}

// Pushes a colour away from its own grey (its luminance) by the amount.
function saturate(rgb, amount) {
  const luminance = 0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2]
  return rgb.map((channel) => Math.min(1, Math.max(0, luminance + (channel - luminance) * amount)))
}

// A CSS colour as [r, g, b] from 0 to 1, through a 2D canvas for any colour
// space the theme writes (oklch included); mid grey when there is none.
function toRgb(color) {
  const context = color && document.createElement("canvas").getContext("2d", { willReadFrequently: true })
  if (!context) return [0.5, 0.5, 0.5]
  context.fillStyle = "rgb(128 128 128)"
  context.fillStyle = color
  context.fillRect(0, 0, 1, 1)
  const [r, g, b] = context.getImageData(0, 0, 1, 1).data
  return [r / 255, g / 255, b / 255]
}
