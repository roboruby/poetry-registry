// The icon cloud's turning. Items sit on a sphere (their coordinates come
// from the server in data-point); each frame the sphere turns toward the
// pointer, faster the farther the pointer is from the center, and every
// item is written its translate, scale and opacity, as the original's
// canvas drew them. A drag turns it by hand, a press on an item eases that
// item to the front, the arrow keys turn it, and the button pauses and
// resumes. The loop is useFrame, so it pauses off screen and in hidden
// tabs; under reduced motion the cloud starts paused, a drag or a key moves
// it at once, and a press on an item jumps there.
//
// Adapted from Magic UI's icon-cloud (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { useFrame } from "@poetry/motion/behaviors/frame"
import { prefersReducedMotion } from "@poetry/motion/policy"

// The original's canvas size, its icon size and its per-pixel drag turn.
const STAGE = 400
const ICON = 40
const DRAG = 0.002
const KEY_STEP = 0.1
const FRAME = 1000 / 60

const easeOutCubic = (t) => 1 - Math.pow(1 - t, 3)

export default class extends Controller {
  static targets = ["stage", "item", "toggle"]

  connect() {
    if (!this.hasStageTarget) return

    this.rotation = { x: 0, y: 0 }
    this.pointer = { x: 0, y: 0 }
    this.last = null
    this.tween = null
    this.paused = prefersReducedMotion()
    this.points = this.itemTargets.map((item) => item.dataset.point.split(" ").map(Number))

    const scope = scopeOf(this)
    let queued = false
    useListen(this, this.element, "turbo:morph-element", () => {
      if (queued) return
      queued = true
      queueMicrotask(() => {
        queued = false
        this.points = this.itemTargets.map((item) => item.dataset.point.split(" ").map(Number))
        this.#reflect()
        this.#render()
      })
    })
    scope.defer(() => cancelAnimationFrame(this.manual))

    this.#reflect()
    this.#render()
    if (!prefersReducedMotion()) {
      useFrame(this, this.stageTarget, (_timestamp, delta) => this.#tick(delta))
    }
  }

  disconnect() {
    teardown(this)
  }

  press(event) {
    const { x, y } = this.#local(event)
    const hit = this.#hit(x, y)
    if (hit) this.#focusOn(hit)

    this.last = { x: event.clientX, y: event.clientY }
    this.stageTarget.dataset.dragging = ""
    try {
      this.stageTarget.setPointerCapture(event.pointerId)
    } catch {
      // The pointer is already gone; the drag ends on the next release.
    }
  }

  move(event) {
    this.pointer = this.#local(event)
    if (!this.last) return

    this.rotation.x += (event.clientY - this.last.y) * DRAG
    this.rotation.y += (event.clientX - this.last.x) * DRAG
    this.last = { x: event.clientX, y: event.clientY }
    if (!this.#looping()) this.#render()
  }

  release(event) {
    this.last = null
    delete this.stageTarget.dataset.dragging
    if (event?.pointerId !== undefined && this.stageTarget.hasPointerCapture?.(event.pointerId)) {
      this.stageTarget.releasePointerCapture(event.pointerId)
    }
  }

  leave(event) {
    if (event.pointerId !== undefined && this.stageTarget.hasPointerCapture?.(event.pointerId)) return
    this.release(event)
  }

  turn(event) {
    const step = {
      ArrowLeft: ["y", -KEY_STEP], ArrowRight: ["y", KEY_STEP], ArrowUp: ["x", -KEY_STEP], ArrowDown: ["x", KEY_STEP]
    }[event.key]
    if (!step) return

    event.preventDefault()
    this.tween = null
    this.rotation[step[0]] += step[1]
    if (!this.#looping()) this.#render()
  }

  toggle(event) {
    event.preventDefault()
    this.paused = !this.paused
    this.#reflect()
    // useFrame never runs under reduced motion, so Play there turns the
    // cloud on a plain frame loop the viewer asked for.
    if (!this.paused && prefersReducedMotion()) this.#manualLoop()
  }

  #looping() {
    return !prefersReducedMotion() || !this.paused
  }

  #manualLoop() {
    let previous = performance.now()
    const step = (now) => {
      if (this.paused || !this.element.isConnected) return
      this.#tick(now - previous)
      previous = now
      this.manual = requestAnimationFrame(step)
    }
    cancelAnimationFrame(this.manual)
    this.manual = requestAnimationFrame(step)
  }

  #tick(delta) {
    const frames = Math.min(delta || FRAME, 64) / FRAME
    const centerX = STAGE / 2
    const centerY = STAGE / 2
    const maxDistance = Math.sqrt(centerX * centerX + centerY * centerY)
    const dx = this.pointer.x - centerX
    const dy = this.pointer.y - centerY
    const speed = 0.003 + (Math.sqrt(dx * dx + dy * dy) / maxDistance) * 0.01

    if (this.tween) {
      const progress = Math.min(1, (performance.now() - this.tween.start) / this.tween.duration)
      const eased = easeOutCubic(progress)
      this.rotation = {
        x: this.tween.from.x + (this.tween.to.x - this.tween.from.x) * eased,
        y: this.tween.from.y + (this.tween.to.y - this.tween.from.y) * eased
      }
      if (progress >= 1) this.tween = null
    } else if (!this.last && !this.paused) {
      this.rotation.x += (dy / STAGE) * speed * frames
      this.rotation.y += (dx / STAGE) * speed * frames
    }
    this.#render()
  }

  // Eases the sphere until the item faces the viewer, as the original.
  #focusOn([x, y, z]) {
    const to = { x: -Math.atan2(y, Math.sqrt(x * x + z * z)), y: Math.atan2(x, z) }
    const from = { ...this.rotation }
    if (prefersReducedMotion()) {
      this.rotation = to
      this.#render()
      return
    }
    const distance = Math.sqrt((to.x - from.x) ** 2 + (to.y - from.y) ** 2)
    this.tween = { from, to, start: performance.now(), duration: Math.min(2000, Math.max(800, distance * 1000)) }
  }

  #project([x, y, z]) {
    const cosX = Math.cos(this.rotation.x)
    const sinX = Math.sin(this.rotation.x)
    const cosY = Math.cos(this.rotation.y)
    const sinY = Math.sin(this.rotation.y)
    const rotatedX = x * cosY - z * sinY
    const rotatedZ = x * sinY + z * cosY
    const rotatedY = y * cosX + rotatedZ * sinX
    return { x: rotatedX, y: rotatedY, z: rotatedZ }
  }

  #hit(x, y) {
    return this.points.find((point) => {
      const p = this.#project(point)
      const radius = (ICON / 2) * ((p.z + 200) / 300)
      const dx = x - (STAGE / 2 + p.x)
      const dy = y - (STAGE / 2 + p.y)
      return dx * dx + dy * dy < radius * radius
    })
  }

  // The pointer in the original's 400-unit canvas space.
  #local(event) {
    const rect = this.stageTarget.getBoundingClientRect()
    const ratio = rect.width ? STAGE / rect.width : 1
    return { x: (event.clientX - rect.left) * ratio, y: (event.clientY - rect.top) * ratio }
  }

  #render() {
    this.itemTargets.forEach((item, index) => {
      const point = this.points[index]
      if (!point) return
      const p = this.#project(point)
      item.style.translate = `${(p.x / ICON) * 100}% ${(p.y / ICON) * 100}%`
      item.style.scale = String((p.z + 200) / 300)
      item.style.opacity = String(Math.max(0.2, Math.min(1, (p.z + 150) / 200)))
    })
  }

  #reflect() {
    if (this.paused) this.element.dataset.paused = ""
    else delete this.element.dataset.paused
    if (!this.hasToggleTarget) return
    const button = this.toggleTarget
    button.setAttribute("aria-label", this.paused ? button.dataset.playLabel : button.dataset.pauseLabel)
  }
}
