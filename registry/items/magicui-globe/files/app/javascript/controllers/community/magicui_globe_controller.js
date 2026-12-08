// The globe: the original's dotted globe drawn with WebGL on the server-rendered
// canvas, through the kernel poetry-motion ships (loaded on demand). It
// turns 0.3 radians a second while on screen (useFrame pauses it off screen
// and in hidden tabs) and stops while held. A sideways drag pushes a target
// that the turn follows on a spring (mass 1, stiffness 100, damping 30, as
// the original); the arrow keys push it too. The markers sit on the
// surface, as the original's kernel drew them. Under reduced motion it never
// turns on its own and a drag moves it at once. Colours follow a .dark
// ancestor; the markers take the canvas's CSS colour. The config value is
// the original's config prop: the kernel's own options, laid over these,
// and a colour it names holds whatever the scheme.
//
// Adapted from Magic UI's globe (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { useMeasure } from "@poetry/controllers/behaviors/measure"
import { useMutation } from "@poetry/controllers/behaviors/mutation"
import { useFrame } from "@poetry/motion/behaviors/frame"
import { loadGlobe } from "@poetry/motion/load_engine"
import { prefersReducedMotion } from "@poetry/motion/policy"

const MOVEMENT_DAMPING = 1400
const TURN_SPEED = 0.3
const KEY_STEP = 0.25
const SPRING = { mass: 1, stiffness: 100, damping: 30 }

export default class extends Controller {
  static targets = ["canvas"]

  static values = {
    markers: { type: Array, default: [] },
    config: { type: Object, default: {} }
  }

  connect() {
    if (!this.hasCanvasTarget) return

    const canvas = this.canvasTarget
    const scope = scopeOf(this)
    this.phi = this.configValue.phi ?? 0
    this.target = 0
    this.offset = 0
    this.velocity = 0
    this.pointer = null
    let stopped = false
    scope.defer(() => {
      stopped = true
      this.globe?.destroy()
      this.globe = null
    })

    const onMorph = () => this.#showReady()
    this.element.addEventListener("turbo:morph-element", onMorph)
    scope.defer(() => this.element.removeEventListener("turbo:morph-element", onMorph))

    loadGlobe().then(({ createGlobe }) => {
      if (stopped) return
      this.size = canvas.getBoundingClientRect().width
      this.globe = createGlobe(canvas, {
        devicePixelRatio: 2, phi: this.phi, theta: 0.3,
        diffuse: 0.4, mapSamples: 16000, mapBrightness: 1.2, markerElevation: 0,
        markers: this.markersValue.map(({ location, size }) => ({ location, size })),
        ...this.configValue, ...this.#colors(), width: this.size, height: this.size
      })
      this.#draw()
      this.#showReady()
      useMutation(this, document.documentElement, () => this.globe?.update(this.#colors()),
        { attributes: true, attributeFilter: ["class"] })
      useMeasure(this, canvas, ({ width }) => {
        if (!this.globe || width === this.size) return
        this.size = width
        this.globe.update({ width, height: width })
      })
      if (prefersReducedMotion()) {
        this.#settle()
        return
      }
      useFrame(this, canvas, (_timestamp, delta) => this.#tick(Math.min(delta || 16, 64) / 1000))
    })
  }

  disconnect() {
    teardown(this)
  }

  grab(event) {
    this.pointer = event.clientX
    this.canvasTarget.dataset.dragging = ""
  }

  release() {
    this.pointer = null
    delete this.canvasTarget.dataset.dragging
  }

  // As the original: each move adds the distance from where the press began.
  move(event) {
    if (this.pointer === null) return
    this.#push((event.clientX - this.pointer) / MOVEMENT_DAMPING)
  }

  turn(event) {
    const step = { ArrowLeft: -KEY_STEP, ArrowRight: KEY_STEP }[event.key]
    if (!step) return
    event.preventDefault()
    this.#push(step)
  }

  #push(amount) {
    this.target += amount
    if (!prefersReducedMotion()) return
    this.offset = this.target
    this.#draw()
  }

  #tick(seconds) {
    if (this.pointer === null) this.phi += TURN_SPEED * seconds
    const steps = Math.ceil(seconds / 0.004)
    const dt = seconds / steps
    for (let i = 0; i < steps; i++) {
      const force = -SPRING.stiffness * (this.offset - this.target) - SPRING.damping * this.velocity
      this.velocity += (force / SPRING.mass) * dt
      this.offset += this.velocity * dt
    }
    this.#draw()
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
    this.globe?.update({ phi: this.phi + this.offset })
  }

  #showReady() {
    if (this.globe && this.hasCanvasTarget) this.canvasTarget.dataset.ready = ""
  }

  // The scheme's colours, under the ones the config names.
  #colors() {
    const markerColor = toRgb(getComputedStyle(this.canvasTarget).color)
    const scheme = this.element.closest(".dark")
      ? { dark: 1, baseColor: [0.3, 0.3, 0.3], glowColor: [0.2, 0.2, 0.2], markerColor }
      : { dark: 0, baseColor: [1, 1, 1], glowColor: [1, 1, 1], markerColor }
    for (const key of Object.keys(scheme)) {
      if (key in this.configValue) scheme[key] = this.configValue[key]
    }
    return scheme
  }
}

// A computed colour as [r, g, b] from 0 to 1, through a 2D canvas for any
// colour space the browser computes (oklch from the theme tokens).
function toRgb(color) {
  const rgb = color.match(/^rgba?\(\s*([\d.]+)[,\s]+([\d.]+)[,\s]+([\d.]+)/i)
  if (rgb) return [rgb[1] / 255, rgb[2] / 255, rgb[3] / 255]
  const context = document.createElement("canvas").getContext("2d")
  if (!context) return [1, 0.4, 0.08]
  context.fillStyle = color
  context.fillRect(0, 0, 1, 1)
  const [r, g, b] = context.getImageData(0, 0, 1, 1).data
  return [r / 255, g / 255, b / 255]
}
