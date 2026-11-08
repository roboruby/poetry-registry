// The magic card follows a fine pointer: each move writes its position to
// the root's custom properties, where the item's css draws the border
// gradient and the glow. In orb mode the orb springs after the pointer and
// fades in while it is over the card. Leaving, a window blur or a hidden
// tab puts the card back at rest. Touch, coarse pointers and reduced
// motion leave it at rest throughout (usePointer is inert there).
//
// Adapted from Magic UI's magic-card (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { usePointer } from "@poetry/motion/behaviors/pointer"
import { useSpring } from "@poetry/motion/behaviors/spring"

export default class extends Controller {
  static targets = ["orb"]
  static values = { mode: String, glowOpacity: Number, size: Number }

  connect() {
    const scope = scopeOf(this)
    this.point = null
    this.over = false
    if (this.modeValue === "orb" && this.hasOrbTarget) {
      this.orbX = useSpring(this, this.orbTarget, "--magicui-magic-card-orb-x", { unit: "px" })
      this.orbY = useSpring(this, this.orbTarget, "--magicui-magic-card-orb-y", { unit: "px" })
      this.orbOpacity = useSpring(this, this.orbTarget, "opacity")
    }
    usePointer(this, this.element, ({ x, y }) => {
      const { width, height } = this.element.getBoundingClientRect()
      this.#move({ x: ((x + 1) / 2) * width, y: ((y + 1) / 2) * height })
    }, { onLeave: () => this.#rest() })
    const rest = () => this.#rest()
    scope.listen(window, "blur", rest)
    scope.listen(document, "visibilitychange", () => {
      if (document.visibilityState !== "visible") rest()
    })
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#apply()))
  }

  disconnect() {
    teardown(this)
  }

  #move(point) {
    this.point = point
    if (this.orbX) {
      this.orbX.set(point.x)
      this.orbY.set(point.y)
      if (!this.over) this.orbOpacity.set(this.glowOpacityValue)
    }
    this.over = true
    this.#apply()
  }

  // Gradient mode moves the gradient off the card; orb mode fades the orb
  // and leaves the border lit where the pointer left, as the original does.
  #rest() {
    this.over = false
    if (this.orbOpacity) {
      this.orbOpacity.set(0)
      return
    }
    this.point = null
    this.#apply()
  }

  #apply() {
    const style = this.element.style
    const off = -this.sizeValue
    style.setProperty("--magicui-magic-card-x", `${this.point ? this.point.x : off}px`)
    style.setProperty("--magicui-magic-card-y", `${this.point ? this.point.y : off}px`)
  }
}
