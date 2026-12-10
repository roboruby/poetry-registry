// Canvas fractal grid: dots on a canvas that ripple round the pointer, over
// an optional layer of drifting radial gradients. The server renders the
// box with both parts inside it: the dots are the
// cult-ui-bg-animated-fractal-dot-grid controller's (target "dots") and the
// gradients the cult-ui-bg-animated-gradient controller's (target
// "background"), each running itself. This shows the gradient layer
// (target "gradient", the gradients and the white light over them) while
// enableGradient is true and hides it otherwise; a hidden layer is off
// screen, so its motion pauses.
//
// A button with command "--copy" and commandfor: the grid's id copies the
// helper call that draws the grid as it is, reading the dots' and the
// gradients' current values from their controllers, marks itself
// data-copied for two seconds, and the grid dispatches copy with the text.
//
// Adapted from cult-ui's canvas-fractal-grid (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"

const COPIED_MS = 2000
const HELPER = "cult_ui_canvas_fractal_grid"
const DOTS = "community--cult-ui-bg-animated-fractal-dot-grid"
const GRADIENT = "community--cult-ui-bg-animated-gradient"
const LEVELS = ["low", "medium", "high"]

/**
 * A number as Ruby writes it, without a float's last-digit noise.
 *
 * @param {number} number
 * @returns {string}
 */
function figure(number) {
  return String(Number(Number(number).toFixed(4)))
}

/**
 * The gradients as the helper takes them, one stop to a line.
 *
 * @param {Array<{ stops: Array<{ color: string, position: number }>, centerX: number, centerY: number }>} gradients
 * @returns {string}
 */
function gradientList(gradients) {
  const list = (Array.isArray(gradients) ? gradients : []).filter((gradient) => gradient && typeof gradient === "object")
  if (!list.length) return "[]"
  const entries = list.map((gradient) => {
    const stops = (Array.isArray(gradient.stops) ? gradient.stops : [])
      .map((stop) => `        { color: ${JSON.stringify(String(stop.color ?? ""))}, position: ${figure(stop.position || 0)} }`)
      .join(",\n")
    return `    {\n      center_x: ${figure(gradient.centerX || 0)}, center_y: ${figure(gradient.centerY || 0)},\n` +
      `      stops: [\n${stops}\n      ]\n    }`
  })
  return `[\n${entries.join(",\n")}\n  ]`
}

export default class extends Controller {
  static targets = ["gradient", "dots", "background"]
  static events = ["copy"]

  static values = {
    // Whether the gradient layer shows under the dots.
    enableGradient: { type: Boolean, default: false }
  }

  #booted = false
  #copier = null
  #copySource = null
  #restoreQueued = false

  connect() {
    scopeOf(this).listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    this.#copier = useClipboard(this, { resetAfter: COPIED_MS, onChange: (copied) => this.#markCopied(copied) })
    this.#booted = true
    this.#applyGradient()
  }

  disconnect() {
    this.#booted = false
    this.#markCopied(false)
    teardown(this)
  }

  enableGradientValueChanged() {
    if (this.#booted) this.#applyGradient()
  }

  // A button's command (commandfor this element): --copy copies the
  // helper call that draws the grid as it is now.
  command(event) {
    if (event.command !== "--copy") return
    const text = this.#call()
    this.#markCopied(false)
    this.#copySource = event.source ?? null
    this.#copier?.copy(text).then((copied) => {
      if (copied && this.#booted) this.dispatch("copy", { detail: { text } })
    })
  }

  /**
   * Shows the gradient layer while enableGradient is true, writing only
   * what differs.
   *
   * @returns {void}
   */
  #applyGradient() {
    if (!this.hasGradientTarget) return
    const hidden = !this.enableGradientValue
    if (this.gradientTarget.hidden !== hidden) this.gradientTarget.hidden = hidden
  }

  /**
   * The controller a composed part runs, once it has connected.
   *
   * @param {Element|null} element
   * @param {string} identifier
   * @returns {Controller|null}
   */
  #part(element, identifier) {
    return element ? this.application.getControllerForElementAndIdentifier(element, identifier) : null
  }

  /**
   * The helper call that draws the grid as it is now.
   *
   * @returns {string}
   */
  #call() {
    const options = []
    const dots = this.#part(this.hasDotsTarget ? this.dotsTarget : null, DOTS)
    if (dots) {
      const level = LEVELS.includes(dots.performanceValue) ? dots.performanceValue : "high"
      options.push(
        `dot_size: ${figure(dots.dotSizeValue)}`,
        `dot_spacing: ${figure(dots.dotSpacingValue)}`,
        `dot_opacity: ${figure(dots.dotOpacityValue)}`,
        `wave_intensity: ${figure(dots.waveIntensityValue)}`,
        `wave_radius: ${figure(dots.waveRadiusValue)}`,
        `dot_color: ${JSON.stringify(dots.dotColorValue)}`,
        `glow_color: ${JSON.stringify(dots.glowColorValue)}`,
        `noise: ${dots.noiseValue}`,
        `noise_opacity: ${figure(dots.noiseOpacityValue)}`,
        `mouse_glow: ${dots.mouseGlowValue}`,
        `performance: :${level}`
      )
    }
    options.push(`enable_gradient: ${this.enableGradientValue}`)
    const background = this.#part(this.hasBackgroundTarget ? this.backgroundTarget : null, GRADIENT)
    if (background) {
      options.push(
        `gradient_animation_duration: ${figure(background.animationDurationValue)}`,
        `gradients: ${gradientList(background.gradientsValue)}`
      )
    }
    options.push(`class: "h-screen w-screen"`)
    return `<%= ${HELPER}(\n  ${options.join(",\n  ")}\n) %>\n`
  }

  /**
   * Marks the button that asked for the copy, for as long as the copied
   * state lasts.
   *
   * @param {boolean} copied
   * @returns {void}
   */
  #markCopied(copied) {
    const source = this.#copySource
    if (!source) return
    source.toggleAttribute("data-copied", copied)
    if (!copied) this.#copySource = null
  }

  /**
   * A morph touched the grid: once its burst settles, show or hide the
   * gradient layer by the value again.
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (this.#booted) this.#applyGradient()
    })
  }
}
