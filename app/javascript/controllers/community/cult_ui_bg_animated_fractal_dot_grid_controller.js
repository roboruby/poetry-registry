// Background animated fractal dot grid: dots on a canvas that ripple in a
// wave round the pointer. The server renders the box, the muted surface,
// the grain and the glow; this sizes the canvas to its box in device
// pixels and draws the grid. A dot within the wave's radius of the pointer
// is pushed along its line from the pointer by a sine of its distance
// that runs outwards with the clock, and is painted as a radial glow that
// grows toward the pointer; every other dot is a plain dot. The pointer is
// read from the window's mousemove, relative to the box (the top-left
// corner until the mouse first moves), and the glow follows it.
//
// The frame loop draws when more than 16 ms have passed since the last
// frame, and runs only while the box is on screen, the tab is visible and
// motion is not reduced; it stops where it is and carries on from there.
// While it runs it counts its frames: each second the rate sets the level
// (under 30 frames a second, every third dot; under 50, every second;
// else every dot). Reduced motion (the visitor's setting, or data-motion
// on <html>, as Poetry's motion policy reads it) draws one still frame,
// drawn again when the pointer moves or a value changes. The responsive
// sizes follow the window: a window under 768 px draws dots three
// quarters as large and half again as far apart, one under 1024 px nine
// tenths as large and a quarter further apart.
//
// Colours are any CSS colour, a theme token included, read where the
// canvas sits; the dots' opacity is applied to it. A control anywhere on
// the page tunes the grid when it names it (data-cult-ui-bg-animated-
// fractal-dot-grid-for: its id) and an option (data-cult-ui-bg-animated-
// fractal-dot-grid-option: dot_size, noise, performance and the rest): a
// Poetry slider as it moves, a switch, a select, an input. A button with
// command "--copy" and commandfor: the grid's id copies the helper call
// that draws the grid as it is, marks itself data-copied for two seconds,
// and the grid dispatches copy with the text.
//
// Adapted from cult-ui's bg-animated-fractal-dot-grid (MIT, Copyright (c)
// 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Changed
// here: the canvas is sized to its own box rather than the window, and
// the clock starts at 0 rather than at the page's age.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// No more than four 1080p screens' worth of device pixels.
const MAX_PIXEL_COUNT = 1920 * 1080 * 4
// The original draws a frame once more than this has passed (ms).
const FRAME_GAP = 16
// How many dots each level steps over.
const SKIP = { low: 3, medium: 2, high: 1 }
// The original's dots and glow, for a colour the browser cannot read.
const FALLBACK = [100, 100, 255, 1]
const FALLBACK_CSS = "#6464ff"
const COPIED_MS = 2000
const FOR = "data-cult-ui-bg-animated-fractal-dot-grid-for"
const OPTION = "data-cult-ui-bg-animated-fractal-dot-grid-option"
const PROPERTY = "--community-cult-ui-bg-animated-fractal-dot-grid"
const HELPER = "cult_ui_bg_animated_fractal_dot_grid"
// Each option a control may name (the helper's), with its value's name.
const OPTIONS = {
  dot_size: "dotSize",
  dot_spacing: "dotSpacing",
  dot_opacity: "dotOpacity",
  wave_intensity: "waveIntensity",
  wave_radius: "waveRadius",
  dot_color: "dotColor",
  glow_color: "glowColor",
  noise: "noise",
  noise_opacity: "noiseOpacity",
  mouse_glow: "mouseGlow",
  performance: "performance"
}
// The events a control may report a new setting with.
const CONTROL_EVENTS = ["input", "change", "poetry:slider:change", "poetry:switch:change", "poetry:select:change"]

let painter = null

/**
 * Whether motion is reduced, as Poetry's motion policy decides it:
 * data-motion on <html> ("reduce" or "full") over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return window.matchMedia?.(REDUCE_QUERY).matches ?? false
}

/**
 * A CSS colour's channels, red, green and blue from 0 to 255 and alpha
 * from 0 to 1: a token is resolved where the canvas sits (its theme, its
 * scheme), then painted on a one-pixel canvas to read it. A colour the
 * browser cannot read is the original's.
 *
 * @param {HTMLCanvasElement} canvas the canvas whose style resolves a var()
 * @param {string} color
 * @returns {number[]}
 */
function channels(canvas, color) {
  canvas.style.color = String(color)
  const computed = canvas.style.color ? getComputedStyle(canvas).color : ""
  canvas.style.removeProperty("color")
  if (!canvas.style.length) canvas.removeAttribute("style")
  if (!computed) return FALLBACK

  painter ||= document.createElement("canvas").getContext("2d", { willReadFrequently: true })
  if (!painter) return FALLBACK
  painter.clearRect(0, 0, 1, 1)
  painter.fillStyle = computed
  painter.fillRect(0, 0, 1, 1)
  const [red, green, blue, alpha] = painter.getImageData(0, 0, 1, 1).data
  return [red, green, blue, alpha / 255]
}

/**
 * The sizes the original takes for the window: smaller, sparser dots on a
 * phone, a little of both on a tablet.
 *
 * @returns {{ size: number, spacing: number }}
 */
function responsive() {
  const width = window.innerWidth
  if (width < 768) return { size: 0.75, spacing: 1.5 }
  if (width < 1024) return { size: 0.9, spacing: 1.25 }
  return { size: 1, spacing: 1 }
}

/**
 * What a control's event says its setting is now: a slider's first
 * thumb, a switch's state, a select's value, else the field's own.
 *
 * @param {Event} event
 * @returns {*}
 */
function reading(event) {
  const detail = event.detail
  if (Array.isArray(detail?.value)) return detail.value[0]
  if (typeof detail?.checked === "boolean") return detail.checked
  if (detail && typeof detail.value === "string") return detail.value
  const field = event.target
  if (field.type === "checkbox" || field.type === "radio") return field.checked
  return field.value
}

/**
 * A number as Ruby writes it, without a float's last-digit noise.
 *
 * @param {number} number
 * @returns {string}
 */
function figure(number) {
  return String(Number(number.toFixed(4)))
}

/**
 * The level a frame rate puts the grid at, as the original sets it.
 *
 * @param {number} fps
 * @returns {string}
 */
function levelFor(fps) {
  if (fps < 30) return "low"
  if (fps < 50) return "medium"
  return "high"
}

export default class extends Controller {
  static targets = ["canvas", "noise", "grain", "glow"]
  static events = ["copy"]

  static values = {
    // Each dot's diameter and the pixels between dots, before the window's scale.
    dotSize: { type: Number, default: 4 },
    dotSpacing: { type: Number, default: 20 },
    // The dots' opacity, 0 to 1.
    dotOpacity: { type: Number, default: 0.3 },
    // How far the wave pushes a dot, and how far round the pointer it reaches.
    waveIntensity: { type: Number, default: 30 },
    waveRadius: { type: Number, default: 200 },
    // CSS colours, a theme's var() included.
    dotColor: { type: String, default: "#6464ff" },
    glowColor: { type: String, default: "#6464ff" },
    // The grain over the dots, and its opacity.
    noise: { type: Boolean, default: true },
    noiseOpacity: { type: Number, default: 0.03 },
    // The glow that follows the pointer.
    mouseGlow: { type: Boolean, default: true },
    // The level the grid starts at: low, medium or high.
    performance: { type: String, default: "high" }
  }

  #booted = false
  #drawing = null
  #visible = false
  #level = "high"
  #time = 0
  #last = null
  #frame = null
  #queued = null
  #frames = 0
  #since = null
  #pointer = { x: 0, y: 0 }
  #client = null
  #pointerFrame = null
  #dot = FALLBACK
  #glow = FALLBACK
  #copier = null
  #copySource = null
  #restoreQueued = false

  connect() {
    this.#visible = false
    this.#level = SKIP[this.performanceValue] ? this.performanceValue : "high"
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    scope.listen(document, "visibilitychange", () => this.#sync())
    scope.listen(window, "mousemove", (event) => this.#pointed(event), { passive: true })
    for (const type of CONTROL_EVENTS) scope.listen(document, type, (event) => this.#tune(event))
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#sync())
    // data-motion turns motion on and off; a class or a theme attribute
    // may change what a token colour resolves to.
    const page = new MutationObserver(() => this.#pageChanged())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion", "class", "data-theme", "style"] })
    scope.defer(() => page.disconnect())
    scope.defer(() => {
      if (this.#pointerFrame !== null) cancelAnimationFrame(this.#pointerFrame)
      this.#pointerFrame = null
    })
    this.#copier = useClipboard(this, { resetAfter: COPIED_MS, onChange: (copied) => this.#markCopied(copied) })
    useInView(this, this.element, (inView) => {
      this.#visible = inView
      this.#sync()
    })
    this.#booted = true
    this.#applyLayers()
    this.#mountCanvas()
  }

  disconnect() {
    this.#booted = false
    this.#markCopied(false)
    teardown(this)
    this.#stop()
    this.#cancelQueued()
    this.#drawing?.resizer?.disconnect()
    this.#drawing = null
  }

  dotSizeValueChanged() { this.#changed() }
  dotSpacingValueChanged() { this.#changed() }
  dotOpacityValueChanged() { this.#changed() }
  waveIntensityValueChanged() { this.#changed() }
  waveRadiusValueChanged() { this.#changed() }

  dotColorValueChanged() {
    if (!this.#booted) return
    this.#applyColors()
    this.#queueDraw()
  }

  glowColorValueChanged() {
    if (!this.#booted) return
    this.#applyColors()
    this.#queueDraw()
  }

  noiseValueChanged() { this.#applyLayers() }
  noiseOpacityValueChanged() { this.#applyLayers() }
  mouseGlowValueChanged() { this.#applyLayers() }

  performanceValueChanged(level) {
    if (!this.#booted || !SKIP[level]) return
    this.#level = level
    this.#since = null
    this.#queueDraw()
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
   * Sizes the canvas target, reads the colours and draws the first frame,
   * then starts the loop if it may run. Nothing happens without a 2D
   * context: the muted surface stays.
   *
   * @returns {void}
   */
  #mountCanvas() {
    if (!this.hasCanvasTarget) return
    const canvas = this.canvasTarget
    const context = canvas.getContext?.("2d")
    if (!context) return

    const drawing = { canvas, context, width: 0, height: 0, resizer: null }
    this.#drawing = drawing
    drawing.resizer = new ResizeObserver(() => {
      if (this.#resize()) this.#draw()
    })
    drawing.resizer.observe(canvas)
    this.#applyColors()
    if (this.#resize()) this.#draw()
    this.#sync()
  }

  /**
   * Sizes the drawing buffer to the canvas's box in device pixels and
   * draws in CSS pixels on it. Answers whether the box has a size.
   *
   * @returns {boolean}
   */
  #resize() {
    const drawing = this.#drawing
    if (!drawing) return false
    const { canvas, context } = drawing
    const width = canvas.clientWidth
    const height = canvas.clientHeight
    if (!width || !height) return false

    const ratio = window.devicePixelRatio || 1
    const scale = ratio * Math.min(1, Math.sqrt(MAX_PIXEL_COUNT / (width * ratio * height * ratio)))
    const pixelWidth = Math.round(width * scale)
    const pixelHeight = Math.round(height * scale)
    if (canvas.width !== pixelWidth) canvas.width = pixelWidth
    if (canvas.height !== pixelHeight) canvas.height = pixelHeight
    context.setTransform(pixelWidth / width, 0, 0, pixelHeight / height, 0, 0)
    drawing.width = width
    drawing.height = height
    return true
  }

  /**
   * Reads the dot and glow colours where the canvas sits, and hands the
   * glow's to the stylesheet. Answers whether either changed.
   *
   * @returns {boolean}
   */
  #applyColors() {
    const glowColor = this.glowColorValue || FALLBACK_CSS
    if (this.element.style.getPropertyValue(`${PROPERTY}-glow`) !== glowColor) {
      this.element.style.setProperty(`${PROPERTY}-glow`, glowColor)
    }
    const drawing = this.#drawing
    if (!drawing) return false
    const dot = channels(drawing.canvas, this.dotColorValue)
    const glow = channels(drawing.canvas, glowColor)
    const changed = dot.join() !== this.#dot.join() || glow.join() !== this.#glow.join()
    this.#dot = dot
    this.#glow = glow
    return changed
  }

  /**
   * Shows or hides the grain and the glow, and sets the grain's opacity,
   * writing only what differs.
   *
   * @returns {void}
   */
  #applyLayers() {
    if (!this.#booted) return
    if (this.hasNoiseTarget && this.noiseTarget.hidden !== !this.noiseValue) this.noiseTarget.hidden = !this.noiseValue
    if (this.hasGlowTarget && this.glowTarget.hidden !== !this.mouseGlowValue) this.glowTarget.hidden = !this.mouseGlowValue
    if (this.hasGrainTarget) {
      const opacity = String(Math.min(Math.max(this.noiseOpacityValue, 0), 1))
      if (this.grainTarget.getAttribute("opacity") !== opacity) this.grainTarget.setAttribute("opacity", opacity)
    }
    this.#placeGlow()
  }

  /**
   * Draws one frame of the grid at the clock's time.
   *
   * @returns {void}
   */
  #draw() {
    const drawing = this.#drawing
    if (!drawing?.width) return
    const { context, width, height } = drawing
    context.clearRect(0, 0, width, height)

    const scale = responsive()
    const size = Math.max(this.dotSizeValue, 0) * scale.size
    const spacing = Math.max(this.dotSpacingValue * scale.spacing, 1)
    const opacity = this.dotOpacityValue
    const intensity = this.waveIntensityValue
    const radius = this.waveRadiusValue
    const skip = SKIP[this.#level] ?? 1
    const time = this.#time
    const columns = Math.ceil(width / spacing)
    const rows = Math.ceil(height / spacing)
    const centerX = this.#pointer.x * width
    const centerY = this.#pointer.y * height
    const [red, green, blue, alpha] = this.#dot
    const [glowRed, glowGreen, glowBlue, glowAlpha] = this.#glow
    const plain = `rgba(${red}, ${green}, ${blue}, ${alpha * opacity})`
    const faded = `rgba(${glowRed}, ${glowGreen}, ${glowBlue}, 0)`

    for (let column = 0; column < columns; column += skip) {
      for (let row = 0; row < rows; row += skip) {
        let x = column * spacing
        let y = row * spacing
        const distanceX = x - centerX
        const distanceY = y - centerY
        const distance = Math.sqrt(distanceX * distanceX + distanceY * distanceY)

        if (distance < radius) {
          const strength = (1 - distance / radius) ** 2
          const angle = Math.atan2(distanceY, distanceX)
          const offset = Math.sin(distance * 0.05 - time * 0.005) * intensity * strength
          x += Math.cos(angle) * offset
          y += Math.sin(angle) * offset
          const gradient = context.createRadialGradient(x, y, 0, x, y, size * (1 + strength))
          gradient.addColorStop(0, `rgba(${glowRed}, ${glowGreen}, ${glowBlue}, ${Math.min(glowAlpha * opacity * (1 + strength), 1)})`)
          gradient.addColorStop(1, faded)
          context.fillStyle = gradient
        } else {
          context.fillStyle = plain
        }

        context.beginPath()
        context.arc(x, y, size / 2, 0, Math.PI * 2)
        context.fill()
      }
    }
  }

  // One frame of the loop: the frame rate is counted, and once more than
  // 16 ms have passed since the last frame the clock moves on by them and
  // the grid is drawn.
  #tick = (now) => {
    this.#frame = requestAnimationFrame(this.#tick)
    this.#measure(now)
    if (this.#last !== null && now - this.#last <= FRAME_GAP) return
    this.#time += this.#last === null ? 0 : now - this.#last
    this.#last = now
    this.#draw()
  }

  /**
   * Counts a frame; each second, the rate sets the level.
   *
   * @param {number} now
   * @returns {void}
   */
  #measure(now) {
    if (this.#since === null) {
      this.#since = now
      this.#frames = 0
      return
    }
    this.#frames++
    const elapsed = now - this.#since
    if (elapsed <= 1000) return
    this.#level = levelFor(Math.round((this.#frames * 1000) / elapsed))
    this.#frames = 0
    this.#since = now
  }

  /**
   * Starts the loop when it may run and stops it when it may not: the
   * canvas is sized, the grid is on screen, the tab is visible and motion
   * is not reduced. A stopped grid is drawn once, still.
   *
   * @returns {void}
   */
  #sync() {
    const run = Boolean(this.#drawing?.width) && this.#visible && !document.hidden && !reducedMotion()
    if (run && this.#frame === null) {
      this.#cancelQueued()
      this.#last = null
      this.#since = null
      this.#frame = requestAnimationFrame(this.#tick)
    } else if (!run && this.#frame !== null) {
      this.#stop()
      this.#queueDraw()
    }
  }

  /**
   * Cancels the loop's next frame.
   *
   * @returns {void}
   */
  #stop() {
    if (this.#frame !== null) cancelAnimationFrame(this.#frame)
    this.#frame = null
  }

  /**
   * Draws once at the next frame, unless the loop is running and will.
   *
   * @returns {void}
   */
  #queueDraw() {
    if (!this.#booted || this.#frame !== null || this.#queued !== null) return
    this.#queued = requestAnimationFrame(() => {
      this.#queued = null
      this.#draw()
    })
  }

  /**
   * Drops a queued still frame.
   *
   * @returns {void}
   */
  #cancelQueued() {
    if (this.#queued !== null) cancelAnimationFrame(this.#queued)
    this.#queued = null
  }

  /**
   * A value the grid draws with changed: draw again.
   *
   * @returns {void}
   */
  #changed() {
    if (this.#booted) this.#queueDraw()
  }

  /**
   * The mouse moved somewhere in the window: at the next frame, read where
   * it is against the grid's box.
   *
   * @param {MouseEvent} event
   * @returns {void}
   */
  #pointed(event) {
    this.#client = { x: event.clientX, y: event.clientY }
    if (this.#pointerFrame !== null) return
    this.#pointerFrame = requestAnimationFrame(() => {
      this.#pointerFrame = null
      const box = this.element.getBoundingClientRect()
      if (!box.width || !box.height || !this.#client) return
      this.#pointer = { x: (this.#client.x - box.left) / box.width, y: (this.#client.y - box.top) / box.height }
      this.#placeGlow()
      this.#queueDraw()
    })
  }

  /**
   * Puts the glow where the pointer is, as fractions of the box.
   *
   * @returns {void}
   */
  #placeGlow() {
    const style = this.element.style
    const x = `${this.#pointer.x * 100}%`
    const y = `${this.#pointer.y * 100}%`
    if (style.getPropertyValue(`${PROPERTY}-x`) !== x) style.setProperty(`${PROPERTY}-x`, x)
    if (style.getPropertyValue(`${PROPERTY}-y`) !== y) style.setProperty(`${PROPERTY}-y`, y)
  }

  /**
   * A control naming this grid and one of its options moved: take its
   * setting, as a number, a switch or a word as the option is.
   *
   * @param {Event} event
   * @returns {void}
   */
  #tune(event) {
    const id = this.element.id
    const control = id && event.target?.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const name = OPTIONS[control.getAttribute(OPTION)]
    if (!name) return

    const setting = reading(event)
    const current = this[`${name}Value`]
    let next
    if (typeof current === "number") {
      next = Number(setting)
      if (setting === "" || !Number.isFinite(next)) return
    } else if (typeof current === "boolean") {
      next = setting === true || setting === "true" || setting === "1"
    } else {
      next = String(setting ?? "").trim()
      if (!next || (name === "performance" && !SKIP[next])) return
    }
    if (next === current) return
    this[`${name}Value`] = next
  }

  /**
   * The helper call that draws the grid as it is now.
   *
   * @returns {string}
   */
  #call() {
    const options = [
      `dot_size: ${figure(this.dotSizeValue)}`,
      `dot_spacing: ${figure(this.dotSpacingValue)}`,
      `dot_opacity: ${figure(this.dotOpacityValue)}`,
      `wave_intensity: ${figure(this.waveIntensityValue)}`,
      `wave_radius: ${figure(this.waveRadiusValue)}`,
      `dot_color: ${JSON.stringify(this.dotColorValue)}`,
      `glow_color: ${JSON.stringify(this.glowColorValue)}`,
      `noise: ${this.noiseValue}`,
      `noise_opacity: ${figure(this.noiseOpacityValue)}`,
      `mouse_glow: ${this.mouseGlowValue}`,
      `performance: :${SKIP[this.performanceValue] ? this.performanceValue : "high"}`,
      `class: "h-screen"`
    ]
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
   * The page's root changed: motion may have turned on or off, and a
   * token colour may resolve to another colour.
   *
   * @returns {void}
   */
  #pageChanged() {
    if (!this.#booted) return
    if (this.#applyColors()) this.#queueDraw()
    this.#sync()
  }

  /**
   * A morph touched the grid: once its burst settles, put back what the
   * controller wrote (the glow's place and colour, the layers' state) and
   * mount again on a canvas the morph replaced, or size and draw the one
   * it reset.
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (!this.#booted) return
      this.#applyLayers()
      if (this.hasCanvasTarget && this.#drawing?.canvas !== this.canvasTarget) {
        this.#stop()
        this.#drawing?.resizer?.disconnect()
        this.#drawing = null
        this.#mountCanvas()
      } else {
        this.#applyColors()
        if (this.#resize()) this.#draw()
      }
    })
  }
}
