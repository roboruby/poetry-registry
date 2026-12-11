// Three-d carousel: turns the cylinder of pictures and opens one in a
// dialog. The server renders the cylinder at rest, each face in its place
// on it (the item's stylesheet), so this controller only writes the turn,
// as --cult-ui-three-d-carousel-rotation on the cylinder.
//
// A press on the cylinder starts a drag once the pointer has gone 3 px.
// From then on, every frame while it is held (a frame at 60 Hz, scaled
// by the time a frame takes), the turn grows by 0.05 degrees for each
// pixel the pointer stands from where the drag began, so holding it out to
// one side keeps it spinning. Letting go coasts it on the original's
// spring (stiffness 100, damping 30, mass 0.1, carrying the turn's own
// speed) to where it stands plus 0.05 degrees for each pixel a second the
// pointer was moving over its last 100 ms. A new press stops the coast. A
// drag never opens a picture.
//
// Pressing a face opens its picture in the modal <dialog> (the platform's
// top layer, an inert page, Escape): the stylesheet grows the panel from
// nothing and eases the picture up from half its size. Pressing the panel,
// its close button or Escape shrinks it away, and the dialog closes once
// that has run, with focus back on the face. A face that takes focus from
// the keyboard turns to the front on the same spring; ArrowLeft and
// ArrowRight move focus to the face beside it. Under reduced motion (the
// visitor's setting, or data-motion="reduce" on <html> unless
// data-motion="full") the cylinder stops where it is let go, a focused
// face turns to the front at once, and the panel opens and closes at once.
// A morph puts the server's markup back, and the turn is written again.
//
// Adapted from cult-ui's three-d-carousel (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"

const ROTATION = "--cult-ui-three-d-carousel-rotation"
// Degrees of turn for each pixel of a drag's offset (every frame) and for
// each pixel a second of its last speed (once, on release).
const FACTOR = 0.05
const FRAME_MS = 1000 / 60
// How far the pointer goes before a press is a drag, and the window its
// last speed is read over.
const THRESHOLD = 3
const SPEED_WINDOW_MS = 100
// The original's spring: stiffness 100, damping 30, mass 0.1 (overdamped,
// its damping ratio 4.74), at rest within half a degree moving under two
// degrees a second, as the original's library ends it.
const STIFFNESS = 100
const DAMPING = 30
const MASS = 0.1
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

export default class extends Controller {
  static targets = ["cylinder", "face", "overlay", "template"]

  #rotation = 0
  #drawn = ""
  // Degrees a second the turn is moving, carried into the next spring.
  #speed = 0
  #frame = 0
  #drag = null
  #stopDrag = []
  #draggedAt = -Infinity
  #spring = null
  #face = null
  #turn = 0
  #restoring = false

  connect() {
    const written = Number.parseFloat(this.cylinderTarget.style.getPropertyValue(ROTATION))
    this.#rotation = Number.isFinite(written) ? written : 0
    this.#drawn = this.cylinderTarget.style.getPropertyValue(ROTATION)
    useListen(this, this.cylinderTarget, "pointerdown", (event) => this.#press(event))
    useListen(this, this.cylinderTarget, "click", (event) => this.#swallow(event), true)
    useListen(this, this.overlayTarget, "cancel", (event) => {
      event.preventDefault()
      this.close()
    })
    useListen(this, this.overlayTarget, "close", () => this.#closed())
    useListen(this, this.element, "turbo:morph-element", () => queueMicrotask(() => this.#remorph()))
    useBeforeCache(this, () => this.#rest())
  }

  disconnect() {
    this.#rest()
    teardown(this)
  }

  /**
   * Opens the pressed face's picture in the dialog.
   *
   * @param {MouseEvent} event the face's click
   */
  open(event) {
    const face = event.currentTarget
    const image = face.querySelector("img")
    const overlay = this.overlayTarget
    if (!image || overlay.open) return

    this.#halt()
    const picture = this.templateTarget.content.firstElementChild.cloneNode(true)
    picture.src = image.getAttribute("src")
    picture.alt = image.alt
    overlay.prepend(picture)
    overlay.setAttribute("aria-label", image.alt)
    overlay.removeAttribute("data-closing")
    this.#face = face
    this.#turn += 1
    overlay.showModal()
    overlay.querySelector('[data-slot="cult-ui-three-d-carousel-close"]')?.focus({ preventScroll: true })
  }

  /** Shrinks the open picture away; the dialog closes once it has. */
  close() {
    const overlay = this.overlayTarget
    if (!overlay.open || overlay.hasAttribute("data-closing")) return

    const turn = ++this.#turn
    overlay.setAttribute("data-closing", "")
    const running = overlay.getAnimations()
    Promise.allSettled(running.map((animation) => animation.finished)).then(() => {
      if (turn === this.#turn && overlay.open) overlay.close()
    })
  }

  /**
   * ArrowRight and ArrowLeft move focus to the face beside this one, which
   * then turns to the front.
   *
   * @param {KeyboardEvent} event the face's keydown
   */
  step(event) {
    const by = { ArrowRight: 1, ArrowLeft: -1 }[event.key]
    if (!by || event.altKey || event.ctrlKey || event.metaKey) return

    event.preventDefault()
    const faces = this.faceTargets
    const at = faces.indexOf(event.currentTarget)
    faces[(at + by + faces.length) % faces.length].focus({ preventScroll: true })
  }

  /**
   * A face focused from the keyboard turns to the front, the short way round.
   *
   * @param {FocusEvent} event the face's focus
   */
  bring(event) {
    const face = event.currentTarget
    if (this.#restoring || this.#drag || !face.matches(":focus-visible")) return

    const step = 360 / this.faceTargets.length
    const angle = -this.faceTargets.indexOf(face) * step
    this.#springTo(angle + 360 * Math.round((this.#rotation - angle) / 360))
  }

  /** A press on the cylinder: the start of a drag, and the end of a coast. */
  #press(event) {
    if (this.#drag || event.button !== 0 || !event.isPrimary) return

    this.#halt()
    const now = performance.now()
    this.#drag = { pointer: event.pointerId, x0: event.clientX, y0: event.clientY, x: event.clientX, y: event.clientY,
      history: [{ x: event.clientX, time: now }], started: false, pending: false, last: null }
    this.#stopDrag = [
      useListen(this, window, "pointermove", (moved) => this.#move(moved), { capture: true, passive: true }),
      useListen(this, window, "pointerup", (lifted) => this.#release(lifted), { capture: true, passive: true }),
      useListen(this, window, "pointercancel", (lifted) => this.#release(lifted), { capture: true, passive: true }),
    ]
  }

  /** The pointer moved: the next frame reads it, and every frame after it. */
  #move(event) {
    const drag = this.#drag
    if (!drag || event.pointerId !== drag.pointer) return

    drag.x = event.clientX
    drag.y = event.clientY
    drag.pending = true
    if (!this.#frame) this.#frame = requestAnimationFrame((time) => this.#held(time))
  }

  /** A frame of the drag: the turn grows by the offset, while the pointer is held. */
  #held(time) {
    this.#frame = 0
    const drag = this.#drag
    if (!drag) return

    this.#follow(drag, time)
    this.#frame = requestAnimationFrame((next) => this.#held(next))
  }

  /** Adds one frame's worth of the drag's offset to the turn. */
  #follow(drag, time) {
    drag.pending = false
    const offset = drag.x - drag.x0
    if (!drag.started && Math.hypot(offset, drag.y - drag.y0) < THRESHOLD) return

    drag.started = true
    drag.history.push({ x: drag.x, time })
    const elapsed = drag.last === null ? FRAME_MS : Math.min(Math.max(time - drag.last, 1), 100)
    drag.last = time
    const turn = offset * FACTOR * (elapsed / FRAME_MS)
    this.#speed = (turn / elapsed) * 1000
    this.#rotation += turn
    this.#draw()
  }

  /** The pointer let go: a drag coasts on the spring, a press is left to its click. */
  #release(event) {
    const drag = this.#drag
    if (!drag || event.pointerId !== drag.pointer) return

    if (drag.pending) this.#follow(drag, performance.now())
    this.#endDrag()
    if (!drag.started) return

    this.#draggedAt = performance.now()
    const target = this.#rotation + this.#pointerSpeed(drag.history) * FACTOR
    if (this.#reduced()) {
      this.#speed = 0
      return
    }
    this.#springTo(target)
  }

  /** A click that ends a drag opens nothing. */
  #swallow(event) {
    if (performance.now() - this.#draggedAt > 250) return

    this.#draggedAt = -Infinity
    event.preventDefault()
    event.stopPropagation()
  }

  /**
   * The pointer's speed in pixels a second over the drag's last 100 ms of
   * frames, read the way the original's library reads it.
   */
  #pointerSpeed(history) {
    if (history.length < 2) return 0

    const last = history[history.length - 1]
    let index = history.length - 1
    let from = null
    while (index >= 0) {
      from = history[index]
      if (last.time - from.time > SPEED_WINDOW_MS) break
      index -= 1
    }
    if (!from) return 0
    // A press held still before a flick: the press itself would dilute the speed.
    if (from === history[0] && history.length > 2 && last.time - from.time > SPEED_WINDOW_MS * 2) from = history[1]
    const seconds = (last.time - from.time) / 1000
    return seconds > 0 ? (last.x - from.x) / seconds : 0
  }

  /**
   * Springs the turn to `target` from where it is, carrying its speed;
   * under reduced motion it lands there at once.
   */
  #springTo(target) {
    this.#cancelFrame()
    this.#spring = null
    if (this.#reduced()) {
      this.#speed = 0
      this.#rotation = target
      this.#draw()
      return
    }

    const natural = Math.sqrt(STIFFNESS / MASS)
    const ratio = DAMPING / (2 * Math.sqrt(STIFFNESS * MASS))
    const root = Math.sqrt(ratio * ratio - 1)
    const slow = -natural * (ratio - root)
    const fast = -natural * (ratio + root)
    // The distance still to go, delta * e^(slow t) parts: at t = 0 it is
    // the whole distance and falls at the turn's own speed.
    const delta = target - this.#rotation
    const second = (-this.#speed - slow * delta) / (fast - slow)
    const first = delta - second
    const [restSpeed, restDistance] = Math.abs(delta) < 5 ? [0.01, 0.005] : [2, 0.5]
    const spring = { target, start: performance.now() }
    this.#spring = spring
    const frame = (time) => {
      this.#frame = 0
      if (this.#spring !== spring) return

      const t = Math.max(0, time - spring.start) / 1000
      const left = first * Math.exp(slow * t) + second * Math.exp(fast * t)
      const speed = -(first * slow * Math.exp(slow * t) + second * fast * Math.exp(fast * t))
      const done = Math.abs(speed) <= restSpeed && Math.abs(left) <= restDistance
      this.#rotation = done ? target : target - left
      this.#speed = done ? 0 : speed
      this.#draw()
      if (done) {
        this.#spring = null
        return
      }
      this.#frame = requestAnimationFrame(frame)
    }
    this.#frame = requestAnimationFrame(frame)
  }

  /** The dialog closed (after the shrink, or by the platform on its own). */
  #closed() {
    const overlay = this.overlayTarget
    overlay.removeAttribute("data-closing")
    for (const picture of overlay.querySelectorAll("img")) picture.remove()
    const face = this.#face
    this.#face = null
    const active = document.activeElement
    if (face?.isConnected && (!active || active === document.body || overlay.contains(active))) {
      this.#restoring = true
      face.focus({ preventScroll: true })
      this.#restoring = false
    }
  }

  /** Stops a coast and a drag where they are. */
  #halt() {
    this.#endDrag()
    this.#cancelFrame()
    this.#spring = null
    this.#speed = 0
  }

  #endDrag() {
    for (const stop of this.#stopDrag) stop()
    this.#stopDrag = []
    this.#drag = null
    this.#cancelFrame()
  }

  #cancelFrame() {
    if (this.#frame) cancelAnimationFrame(this.#frame)
    this.#frame = 0
  }

  /** Everything at rest at once: what the Turbo cache keeps and a disconnect leaves. */
  #rest() {
    this.#halt()
    this.#turn += 1
    if (this.overlayTarget.open) this.overlayTarget.close()
    this.#closed()
  }

  /** A morph put the server's markup back: the turn is written again. */
  #remorph() {
    this.#drawn = ""
    this.#draw()
    const overlay = this.overlayTarget
    const picture = overlay.querySelector("img")
    if (overlay.open && picture) overlay.setAttribute("aria-label", picture.alt)
  }

  /** Writes the turn when it changed. */
  #draw() {
    const value = `${Math.round(this.#rotation * 1000) / 1000}deg`
    if (value === this.#drawn) return

    this.#drawn = value
    this.cylinderTarget.style.setProperty(ROTATION, value)
  }

  /** The page's motion setting: data-motion on <html> over the media query. */
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
  }
}
