// The floating 3D particles' canvas. Particles orbit a vertical axis in
// polar coordinates, drift up, and are projected in perspective; they are
// drawn far to near. The canvas is the poetry-motion canvas pattern: sized
// to its box at the pixel ratio, paused off screen and in hidden tabs, and
// one still frame under reduced motion. Particles are drawn in the canvas's
// text color, and a new field is made whenever the box changes size.
//
// Adapted from Magic UI's floating-3d-particles (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown } from "@poetry/controllers/helpers/scope"
import { useCanvas } from "@poetry/motion/behaviors/canvas"
import { prefersReducedMotion } from "@poetry/motion/policy"

const MOBILE_BREAKPOINT = 768
const SPREAD_FACTOR = 1.2
const FRAME = 1000 / 60

export default class extends Controller {
  static targets = ["canvas"]
  static values = {
    quantity: { type: Number, default: 400 },
    size: { type: Number, default: 5 },
    opacity: { type: Number, default: 0.3 },
    drift: { type: Number, default: 0.8 },
    depth: { type: Number, default: 0.5 }
  }

  connect() {
    if (!this.hasCanvasTarget) return

    const canvas = this.canvasTarget
    let field = null

    useCanvas(this, canvas, (context, { width, height, delta }) => {
      if (!field || field.width !== width || field.height !== height) field = this.#field(width, height)

      const { particles } = field
      const { fov, distance, range } = this.#projection()
      const still = prefersReducedMotion()
      const frames = still ? 0 : (delta || 0) / FRAME
      const cx = width / 2
      const cy = height / 2

      for (const p of particles) {
        p.angle += p.angularSpeed * frames
        p.y -= this.driftValue * frames
        if (p.y < -height) {
          p.y = height
          p.radius = Math.random() * Math.max(width, height) * SPREAD_FACTOR
        } else if (p.y > height) {
          p.y = -height
          p.radius = Math.random() * Math.max(width, height) * SPREAD_FACTOR
        }
        const sway = still ? 0 : Math.sin(p.angle) * range
        const scale = fov / Math.max(1, fov + distance + sway)
        p.x = cx + Math.cos(p.angle) * p.radius * scale
        p.screenY = cy + p.y * scale
        p.scale = scale
      }

      context.clearRect(0, 0, width, height)
      context.fillStyle = getComputedStyle(canvas).color
      for (const p of [...particles].sort((a, b) => a.scale - b.scale)) {
        const r = p.size * p.scale
        if (r <= 0) continue
        context.globalAlpha = p.opacity
        context.beginPath()
        context.arc(p.x, p.screenY, r, 0, Math.PI * 2)
        context.fill()
      }
      context.globalAlpha = 1
    })
  }

  disconnect() {
    teardown(this)
  }

  // Perspective constants for the depth value.
  #projection() {
    const t = Math.max(0, Math.min(1, this.depthValue))
    const fov = 800 - t * 600
    const distance = 100 + t * 700
    return { fov, distance, range: t * Math.min(400, fov + distance - 1) }
  }

  // A fresh field for a box, thinner on small screens.
  #field(width, height) {
    const count = window.innerWidth < MOBILE_BREAKPOINT ? Math.round(this.quantityValue * 0.2) : this.quantityValue
    const sizeVariance = this.sizeValue * 0.4
    const particles = Array.from({ length: Math.max(0, count) }, () => ({
      angle: Math.random() * Math.PI * 2,
      radius: Math.random() * Math.max(width, height) * SPREAD_FACTOR,
      y: (Math.random() - 0.5) * height * 2,
      size: Math.max(0.5, this.sizeValue - sizeVariance + Math.random() * sizeVariance * 2),
      angularSpeed: 0.0015 + Math.random() * 0.001,
      opacity: Math.min(1, Math.max(0, this.opacityValue - 0.2 + Math.random() * 0.4)),
      x: 0, screenY: 0, scale: 1
    }))
    return { width, height, particles }
  }
}
