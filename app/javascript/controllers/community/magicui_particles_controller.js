// The particles' canvas. Dots are scattered over the box, each with its own
// size, opacity, slow drift and magnetism. Every frame a dot fades in toward
// its opacity (and out within 20 px of an edge), moves by its drift plus the
// steady vx/vy, and eases its offset toward the mouse's position from the
// box's center, scaled by its magnetism over the staticity. A dot that leaves
// the box is replaced by a new one. The canvas is the poetry-motion canvas
// pattern: sized to its box at the pixel ratio, paused off screen and in
// hidden tabs, and one still frame under reduced motion, drawn at the dots'
// full opacity. The dots are drawn in the canvas's text color, and a new
// field is made whenever the box changes size. The field holds twice
// quantity dots: the original makes quantity when it sizes its canvas and
// quantity more when it first draws, and keeps both, so its page shows
// double what the value asks for.
//
// Adapted from Magic UI's particles (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useCanvas } from "@poetry/motion/behaviors/canvas"
import { prefersReducedMotion } from "@poetry/motion/policy"

// The original steps once per animation frame; deltas are scaled to 60 fps.
const FRAME = 1000 / 60

export default class extends Controller {
  static targets = ["canvas"]
  static values = {
    quantity: { type: Number, default: 100 },
    staticity: { type: Number, default: 50 },
    ease: { type: Number, default: 50 },
    size: { type: Number, default: 0.4 },
    vx: { type: Number, default: 0 },
    vy: { type: Number, default: 0 }
  }

  connect() {
    if (!this.hasCanvasTarget) return

    const canvas = this.canvasTarget
    const mouse = { x: 0, y: 0 }
    let field = null

    scopeOf(this).listen(window, "mousemove", (event) => {
      const rect = canvas.getBoundingClientRect()
      const x = event.clientX - rect.left - rect.width / 2
      const y = event.clientY - rect.top - rect.height / 2
      if (Math.abs(x) < rect.width / 2 && Math.abs(y) < rect.height / 2) {
        mouse.x = x
        mouse.y = y
      }
    }, { passive: true })

    useCanvas(this, canvas, (context, { width, height, delta }) => {
      const still = prefersReducedMotion()
      if (!field || field.width !== width || field.height !== height) {
        field = { width, height, dots: Array.from({ length: this.quantityValue * 2 }, () => this.#dot(width, height, still)) }
      }

      const frames = still ? 0 : Math.min((delta || 0) / FRAME, 4)
      const dots = field.dots
      context.clearRect(0, 0, width, height)
      context.fillStyle = getComputedStyle(canvas).color

      for (let i = 0; i < dots.length; i++) {
        const dot = dots[i]
        const edge = Math.min(
          dot.x + dot.tx - dot.size,
          width - dot.x - dot.tx - dot.size,
          dot.y + dot.ty - dot.size,
          height - dot.y - dot.ty - dot.size
        )
        const fade = Math.max(edge / 20, 0)
        if (fade > 1) {
          dot.alpha = still ? dot.target : Math.min(dot.alpha + 0.02 * frames, dot.target)
        } else {
          dot.alpha = dot.target * fade
        }

        if (frames > 0) {
          dot.x += (dot.dx + this.vxValue) * frames
          dot.y += (dot.dy + this.vyValue) * frames
          const pull = this.staticityValue / dot.magnetism
          const follow = Math.min(frames / this.easeValue, 1)
          dot.tx += (mouse.x / pull - dot.tx) * follow
          dot.ty += (mouse.y / pull - dot.ty) * follow
        }

        context.globalAlpha = dot.alpha
        context.beginPath()
        context.arc(dot.x + dot.tx, dot.y + dot.ty, dot.size, 0, Math.PI * 2)
        context.fill()

        if (dot.x < -dot.size || dot.x > width + dot.size || dot.y < -dot.size || dot.y > height + dot.size) {
          dots[i] = this.#dot(width, height, still)
        }
      }
      context.globalAlpha = 1
    })
  }

  disconnect() {
    teardown(this)
  }

  // A new dot somewhere in the box; it starts transparent and fades in,
  // except in the still frame, where it is drawn at its own opacity.
  #dot(width, height, still) {
    const target = Math.round((Math.random() * 0.6 + 0.1) * 10) / 10
    return {
      x: Math.floor(Math.random() * width),
      y: Math.floor(Math.random() * height),
      tx: 0,
      ty: 0,
      size: Math.floor(Math.random() * 2) + this.sizeValue,
      alpha: still ? target : 0,
      target,
      dx: (Math.random() - 0.5) * 0.1,
      dy: (Math.random() - 0.5) * 0.1,
      magnetism: 0.1 + Math.random() * 4
    }
  }
}
