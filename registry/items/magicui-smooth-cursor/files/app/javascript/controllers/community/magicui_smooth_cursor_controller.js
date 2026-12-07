// Smooth cursor: hides the page's system cursor and springs this fixed
// layer after the mouse (--cursor-x, --cursor-y), turning it to face the
// direction of travel (rotate) and squeezing it to 0.95 while it moves
// (scale), through poetry-motion's useSpring on the original's springs:
// it moves on stiffness 400 and damping 45, turns on the slower 300 and
// 60, and squeezes on 500 and 35 (mass 1 each). Only a fine, hovering
// pointer gets it; touch and coarse pointers keep their own cursor. Under
// reduced motion it follows the mouse exactly, without turning or
// squeezing. A Turbo morph of the body clears its inline cursor, so it is
// written again.
//
// Adapted from Magic UI's smooth-cursor (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown } from "@poetry/controllers/helpers/scope"
import { useSpring } from "@poetry/motion/behaviors/spring"
import { prefersReducedMotion } from "@poetry/motion/policy"

const DESKTOP_POINTER_QUERY = "(any-hover: hover) and (any-pointer: fine)"
// The original's springs, mass 1 each: the move, the turn and the squeeze.
const MOVE_SPRING = { stiffness: 400, damping: 45 }
const TURN_SPRING = { stiffness: 300, damping: 60 }
const SQUEEZE_SPRING = { stiffness: 500, damping: 35 }

export default class extends Controller {
  connect() {
    this.query = window.matchMedia(DESKTOP_POINTER_QUERY)
    this.onQuery = () => this.#sync()
    this.onMorph = () => {
      if (this.queued) return
      this.queued = true
      queueMicrotask(() => {
        this.queued = false
        this.#restore()
      })
    }
    this.query.addEventListener("change", this.onQuery)
    document.addEventListener("turbo:morph", this.onMorph)
    document.addEventListener("turbo:morph-element", this.onMorph)
    this.#sync()
  }

  disconnect() {
    this.query.removeEventListener("change", this.onQuery)
    document.removeEventListener("turbo:morph", this.onMorph)
    document.removeEventListener("turbo:morph-element", this.onMorph)
    this.#stop()
  }

  #sync() {
    if (this.query.matches) this.#start()
    else this.#stop()
  }

  #start() {
    if (this.running) return
    this.running = true
    this.x = useSpring(this, this.element, "--cursor-x", { unit: "px", spring: MOVE_SPRING })
    this.y = useSpring(this, this.element, "--cursor-y", { unit: "px", spring: MOVE_SPRING })
    this.rotation = useSpring(this, this.element, "--cursor-rotate", { unit: "deg", spring: TURN_SPRING })
    // The scale rests at 1 (the stylesheet's fallback): the first squeeze
    // starts there, not from 0.
    this.scale = useSpring(this, this.element, "--cursor-scale", { spring: SQUEEZE_SPRING, from: 1 })
    this.last = null
    this.angle = 0
    this.turned = 0
    this.frame = 0
    this.onMove = (event) => {
      if (event.pointerType === "touch" || this.frame) return
      this.frame = requestAnimationFrame(() => {
        this.frame = 0
        this.#follow(event)
      })
    }
    window.addEventListener("pointermove", this.onMove, { passive: true })
    this.#hideCursor()
  }

  #stop() {
    if (!this.running) return
    this.running = false
    window.removeEventListener("pointermove", this.onMove)
    if (this.frame) cancelAnimationFrame(this.frame)
    clearTimeout(this.settle)
    teardown(this)
    document.body.style.cursor = ""
    this.element.removeAttribute("data-active")
  }

  // A morph puts back the server's attributes (hidden, unplaced) and the
  // body's cursor: put back what the mouse last said.
  #restore() {
    this.#hideCursor()
    if (!this.running || !this.last) return
    this.element.style.setProperty("--cursor-x", `${this.last.x}px`)
    this.element.style.setProperty("--cursor-y", `${this.last.y}px`)
    this.element.style.setProperty("--cursor-rotate", `${this.turned}deg`)
    this.element.setAttribute("data-active", "")
  }

  #hideCursor() {
    if (this.running) document.body.style.cursor = "none"
  }

  #follow(event) {
    const x = event.clientX
    const y = event.clientY
    const now = performance.now()

    if (!this.element.hasAttribute("data-active")) {
      // The first report places the cursor where the mouse is, rather
      // than springing it in from the corner.
      this.element.style.setProperty("--cursor-x", `${x}px`)
      this.element.style.setProperty("--cursor-y", `${y}px`)
      this.element.setAttribute("data-active", "")
    }
    this.x.set(x)
    this.y.set(y)

    const last = this.last
    this.last = { x, y, time: now }
    if (!last || prefersReducedMotion()) return

    const elapsed = now - last.time
    if (elapsed <= 0) return
    const vx = (x - last.x) / elapsed
    const vy = (y - last.y) / elapsed
    if (Math.hypot(vx, vy) <= 0.1) return

    const angle = Math.atan2(vy, vx) * (180 / Math.PI) + 90
    let turn = angle - this.angle
    if (turn > 180) turn -= 360
    if (turn < -180) turn += 360
    this.turned += turn
    this.angle = angle
    this.rotation.set(this.turned)

    this.scale.set(0.95)
    clearTimeout(this.settle)
    this.settle = setTimeout(() => this.scale?.set(1), 150)
  }
}
