// Plays an entrance on each child of the group, one step after the last.
// The server renders the finished state: each item animates from its
// preset's offset to where it already is. Given the original's variants
// instead, each item runs from its hidden variant to its visible one on
// the visible variant's transition, the group runs its own container
// variants, and the container's staggerChildren and delayChildren set
// the step and the first delay. Reduced motion, a cache preview and a
// restore visit leave it alone.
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

// A container transition's keys that order the children rather than time the container.
const ORCHESTRATION = ["staggerChildren", "delayChildren", "staggerDirection", "when"]
// The engine's transform shorthands, which it writes into transform.
const TRANSFORMS = /^(x|y|z|scale[XYZ]?|rotate[XYZ]?|skew[XY]?|translate[XYZ]?|transformPerspective)$/

// A variant pair as engine keyframes: each property the visible variant
// names runs from the hidden variant's value, or from where it is.
const keyframesOf = (hidden = {}, visible = {}) => {
  const keyframes = {}
  for (const [name, value] of Object.entries(visible)) {
    if (name === "transition") continue
    keyframes[name] = hidden[name] === undefined || Array.isArray(value) ? value : [hidden[name], value]
  }
  return keyframes
}

// A transition delayed by more seconds, a per-property transition included.
const delayed = (transition, seconds) => {
  const result = { ...transition, delay: (transition.delay || 0) + seconds }
  for (const [name, value] of Object.entries(transition)) {
    if (value && typeof value === "object" && !Array.isArray(value)) result[name] = { ...value, delay: (value.delay || 0) + seconds }
  }
  return result
}

// The CSS properties keyframes write, so the policy can hand the element its own style back.
const written = (keyframes) => [...new Set(Object.keys(keyframes).map((name) => (TRANSFORMS.test(name) ? "transform" : name)))]

export default class extends Controller {
  static values = {
    preset: { type: String, default: "fade" },
    step: { type: Number, default: 100 },
    variants: Object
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

    const plan = this.hasVariantsValue ? this.#custom(this.variantsValue) : this.#preset()
    loadEngine().then(({ animate }) => {
      if (this.stopped) return
      const play = (element, keyframes, transition) => {
        if (Object.keys(keyframes).length === 0) return
        this.playing.push(track(animate(element, keyframes, transition), { element, properties: written(keyframes) }))
      }
      if (plan.container) play(this.element, plan.container.keyframes, plan.container.transition)
      const items = [...this.element.children]
      items.forEach((element, index) => {
        const order = plan.direction < 0 ? items.length - 1 - index : index
        play(element, plan.keyframes, delayed(plan.transition, plan.delay + order * plan.step))
      })
    })
  }

  #preset() {
    const preset = PRESETS[this.presetValue] || PRESETS.fade
    return {
      keyframes: { opacity: [0, 1], ...preset.keyframes },
      transition: preset.transition || { duration: 0.3 },
      step: this.stepValue / 1000,
      delay: 0,
      direction: 1
    }
  }

  // The original's variants, item and container, each hidden and visible.
  // Without item the preset plays; without container the group fades in
  // and staggers its items by step, the original's default container.
  #custom({ item, container }) {
    container ??= { hidden: { opacity: 0 }, visible: { opacity: 1, transition: { staggerChildren: this.stepValue / 1000 } } }
    const { transition: timing = {} } = container.visible || {}
    const own = {}
    for (const [name, value] of Object.entries(timing)) if (!ORCHESTRATION.includes(name)) own[name] = value
    const preset = this.#preset()
    return {
      keyframes: item ? keyframesOf(item.hidden, item.visible) : preset.keyframes,
      transition: item ? item.visible?.transition || {} : preset.transition,
      container: { keyframes: keyframesOf(container.hidden, container.visible), transition: own },
      step: timing.staggerChildren || 0,
      delay: timing.delayChildren || 0,
      direction: timing.staggerDirection || 1
    }
  }
}
