// Plays an entrance preset on each child of the group, one step after
// the last. The server renders the finished state: each item animates
// from its preset's offset to where it already is. Reduced motion, a
// cache preview and a restore visit leave it alone.
//
// Adapted from Motion-Primitives' animated-group (MIT),
// https://github.com/ibelick/motion-primitives.
import { Controller } from "@hotwired/stimulus"
import { scopeOf } from "@poetry/controllers/helpers/scope"
import { loadEngine } from "@poetry/motion/load_engine"
import { prefersReducedMotion, entranceAllowed, track, release } from "@poetry/motion/policy"

const SPRING = (stiffness, damping) => ({ type: "spring", stiffness, damping })

// property => [from, to], plus the transition the preset plays with.
const PRESETS = {
  fade: { keyframes: {} },
  slide: { keyframes: { y: [20, 0] } },
  scale: { keyframes: { scale: [0.8, 1] } },
  blur: { keyframes: { filter: ["blur(4px)", "blur(0px)"] } },
  "blur-slide": { keyframes: { filter: ["blur(4px)", "blur(0px)"], y: [20, 0] } },
  zoom: { keyframes: { scale: [0.5, 1] }, transition: SPRING(300, 20) },
  flip: { keyframes: { rotateX: [-90, 0] }, transition: SPRING(300, 20) },
  bounce: { keyframes: { y: [-50, 0] }, transition: SPRING(400, 10) },
  rotate: { keyframes: { rotate: [-180, 0] }, transition: SPRING(200, 15) },
  swing: { keyframes: { rotate: [-10, 0] }, transition: SPRING(300, 8) }
}

export default class extends Controller {
  static values = {
    preset: { type: String, default: "fade" },
    step: { type: Number, default: 100 }
  }

  connect() {
    this.playing = []
    this.stopped = false
    scopeOf(this).defer(() => {
      this.stopped = true
      this.playing.forEach((animation) => release(animation))
      this.playing = []
    })

    if (prefersReducedMotion() || !entranceAllowed()) return

    const preset = PRESETS[this.presetValue] || PRESETS.fade
    const items = [...this.element.children]
    const keyframes = { opacity: [0, 1], ...preset.keyframes }
    const properties = Object.keys(keyframes)

    loadEngine().then(({ animate }) => {
      if (this.stopped) return
      items.forEach((element, index) => {
        const transition = { ...(preset.transition || { duration: 0.3 }), delay: (index * this.stepValue) / 1000 }
        this.playing.push(track(animate(element, keyframes, transition), { element, properties }))
      })
    })
  }
}
