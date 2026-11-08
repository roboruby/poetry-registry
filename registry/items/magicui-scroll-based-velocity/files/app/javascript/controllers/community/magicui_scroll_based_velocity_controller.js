// The scroll's pull on the rows. Each row is a poetry_marquee whose loop is
// CSS; every frame this reads the page's scroll velocity, springs it as the
// original does (stiffness 400, damping 50), maps it to a factor up to 5 at
// 1000 px/s, and sets each row's playback rate to its base rate times
// 1 + |factor|. Scrolling up turns every row around until the scroll goes
// down again. Rows that are short of the viewport get more aria-hidden
// copies, as the original's copy count (two more than fill the row). The
// loop is useFrame, so it never runs under reduced motion, where the
// marquee stands still on its first copy. The button pauses every row.
//
// Adapted from Magic UI's scroll-based-velocity (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { useMeasure } from "@poetry/controllers/behaviors/measure"
import { useFrame } from "@poetry/motion/behaviors/frame"

const STIFFNESS = 400
const DAMPING = 50
const MAX_FACTOR = 5
const STEP = 1 / 240

export default class extends Controller {
  static targets = ["row", "toggle"]

  connect() {
    this.paused = false
    this.lastY = window.scrollY
    this.spring = { value: 0, velocity: 0 }
    this.directions = new Map()

    const scope = scopeOf(this)
    let queued = false
    useListen(this, this.element, "turbo:morph-element", () => {
      if (queued) return
      queued = true
      queueMicrotask(() => {
        queued = false
        this.#fill()
        this.#reflect()
      })
    })
    useMeasure(this, this.element, () => this.#fill())
    scope.defer(() => this.#tracks().forEach((track) => track.getAnimations().forEach((a) => { a.playbackRate = 1 })))

    this.#reflect()
    useFrame(this, this.element, (_timestamp, delta) => this.#tick(delta))
  }

  disconnect() {
    teardown(this)
  }

  toggle(event) {
    event.preventDefault()
    this.paused = !this.paused
    this.#reflect()
  }

  #tick(delta) {
    const dt = Math.min(delta || 16, 100) / 1000
    if (dt <= 0) return
    const y = window.scrollY
    const scrollVelocity = (y - this.lastY) / dt
    this.lastY = y

    // The spring follows the raw velocity, stepped finely so it stays stable.
    for (let left = dt; left > 0; left -= STEP) {
      const h = Math.min(STEP, left)
      const force = STIFFNESS * (scrollVelocity - this.spring.value) - DAMPING * this.spring.velocity
      this.spring.velocity += force * h
      this.spring.value += this.spring.velocity * h
    }
    const v = this.spring.value
    const factor = (v < 0 ? -1 : 1) * Math.min(MAX_FACTOR, (Math.abs(v) / 1000) * MAX_FACTOR)

    this.rowTargets.forEach((row) => {
      const reactive = row.dataset.scrollReactivity !== "false"
      const vf = reactive ? factor : 0
      const absVf = Math.min(MAX_FACTOR, Math.abs(vf))
      let direction = this.directions.get(row) ?? 1
      if (absVf > 0.1) direction = vf >= 0 ? 1 : -1
      this.directions.set(row, direction)

      const rate = direction * (Number(row.dataset.baseRate) || 1) * (1 + absVf)
      row.querySelectorAll('[data-slot="marquee-track"]').forEach((track) => {
        track.getAnimations().forEach((animation) => {
          // Running backward, an infinite loop would end at time 0; keep it
          // whole loops away, which looks the same.
          if (rate < 0) {
            const loop = Number(animation.effect?.getComputedTiming().duration) || 0
            if (loop > 0 && (animation.currentTime ?? 0) < loop * 2) animation.currentTime = (animation.currentTime ?? 0) + loop * 1000
          }
          if (Math.abs(animation.playbackRate - rate) > 0.001) animation.playbackRate = rate
        })
      })
    })
  }

  // Adds aria-hidden, inert copies until they cover the row with two to
  // spare, as the original counts them (at least three).
  #fill() {
    this.rowTargets.forEach((row) => {
      const viewport = row.querySelector('[data-slot="marquee-viewport"]')
      const first = viewport?.querySelector('[data-slot="marquee-track"]')
      if (!first) return
      const width = first.scrollWidth
      if (width <= 0) return
      const wanted = Math.max(3, Math.ceil(viewport.offsetWidth / width) + 2)
      let count = viewport.querySelectorAll('[data-slot="marquee-track"]').length
      while (count < wanted) {
        const copy = first.cloneNode(true)
        copy.setAttribute("aria-hidden", "true")
        copy.setAttribute("inert", "")
        copy.dataset.velocityCopy = ""
        viewport.appendChild(copy)
        // A copy added now starts its loop now; set it to the first copy's time.
        const lead = first.getAnimations()[0]
        copy.getAnimations().forEach((animation) => {
          if (!lead) return
          animation.playbackRate = lead.playbackRate
          animation.currentTime = lead.currentTime
        })
        count += 1
      }
    })
  }

  #tracks() {
    return this.rowTargets.flatMap((row) => [...row.querySelectorAll('[data-slot="marquee-track"]')])
  }

  // Holds every row's marquee still through its own paused value, and
  // names the button for what it will do.
  #reflect() {
    this.element.toggleAttribute("data-paused", this.paused)
    this.rowTargets.forEach((row) => {
      row.querySelectorAll('[data-slot="marquee"]').forEach((marquee) => {
        marquee.setAttribute("data-poetry--motion--marquee-paused-value", String(this.paused))
      })
    })
    if (!this.hasToggleTarget) return
    const button = this.toggleTarget
    button.setAttribute("aria-pressed", String(this.paused))
    button.setAttribute("aria-label", this.paused ? button.dataset.playLabel : button.dataset.pauseLabel)
  }
}
