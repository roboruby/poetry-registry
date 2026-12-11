// Lightboard: a board of round lights on a canvas that scrolls a text
// across it. The server renders the box at the board's height and the
// canvas with its name; this builds the pattern, sizes the canvas, draws
// it and scrolls it.
//
// The pattern: the text in capitals, one space before and after and three
// between words, each character a glyph of a five-row font scaled by
// whole steps (rows / 5). A glyph's lit cells take the dim text colour and
// its other cells the bright one; the rows above and below the letters
// take the background colour. Each row repeats until it is at least
// twice the board's columns, which are as many lights as fit the box's
// width, counted again when the box is resized (the pattern is then built
// again, as the original does).
//
// The scroll is time based, at the rate the original runs at 60 Hz: its
// two loops each take a column, one every frame and one every
// updateInterval ms (at most once a frame), so 60 + min(60, 1000 /
// updateInterval) columns a second. It holds while the board is paused
// (a paused value, from the server or a page button), or, with no paused
// value, while the mouse is over it. It runs only while the board is on
// screen, the tab is visible and motion is not reduced (the visitor's
// setting, or data-motion on <html>, as Poetry's motion policy reads it);
// under reduced motion it holds on its first frame.
//
// With drawing on, a press paints the light under it and a drag paints the
// straight line of lights between the pointer's last two places, in the
// draw state's colour, into the pattern, so the marks scroll with the
// words. Release, cancel or leaving the board ends the stroke. Drawing
// works under reduced motion too.
//
// A button anywhere on the page drives boards by id: data-cult-ui-
// lightboard-for lists them, data-cult-ui-lightboard-command says what to
// do. "draw-state" cycles the draw state 0, 1, 2, 3, 0 and writes
// data-cult-ui-lightboard-label with %{state} replaced; "scroll" toggles
// the hold and writes data-cult-ui-lightboard-label-held or -running. The
// first board the button names takes the step from its own state and
// gives it to every board named, so they stay in step.
//
// Adapted from cult-ui's lightboard (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Changed here:
// the scroll is time based rather than per frame, the canvas is drawn at
// the screen's pixel density, and the seven-segment font, which throws
// in the original, draws its two digits.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// The frame rate the original's speed is taken at.
const FRAME_RATE = 60
// The longest gap between frames the scroll counts (ms).
const LONGEST_STEP = 250
// Every glyph's height in both fonts.
const GLYPH_ROWS = 5
// The spaces put between words.
const WORD_SPACING = 3
const FOR = "data-cult-ui-lightboard-for"
const COMMAND = "data-cult-ui-lightboard-command"
const LABEL = "data-cult-ui-lightboard-label"
const LABEL_HELD = "data-cult-ui-lightboard-label-held"
const LABEL_RUNNING = "data-cult-ui-lightboard-label-running"

// The original's fonts, a row of cells to a string ("1" lit).
const DEFAULT_FONT = {
  " ": ["0000", "0000", "0000", "0000", "0000"],
  A: ["0110", "1001", "1111", "1001", "1001"],
  B: ["1110", "1001", "1110", "1001", "1110"],
  C: ["0111", "1000", "1000", "1000", "0111"],
  D: ["1110", "1001", "1001", "1001", "1110"],
  E: ["1111", "1000", "1110", "1000", "1111"],
  F: ["1111", "1000", "1110", "1000", "1000"],
  G: ["0111", "1000", "1011", "1001", "0111"],
  H: ["1001", "1001", "1111", "1001", "1001"],
  I: ["111", "010", "010", "010", "111"],
  J: ["0011", "0001", "0001", "1001", "0110"],
  K: ["1001", "1010", "1100", "1010", "1001"],
  L: ["1000", "1000", "1000", "1000", "1111"],
  M: ["10001", "11011", "10101", "10001", "10001"],
  N: ["1001", "1101", "1011", "1001", "1001"],
  O: ["0110", "1001", "1001", "1001", "0110"],
  P: ["1110", "1001", "1110", "1000", "1000"],
  Q: ["0110", "1001", "1001", "1010", "0101"],
  R: ["1110", "1001", "1110", "1010", "1001"],
  S: ["0111", "1000", "0110", "0001", "1110"],
  T: ["11111", "00100", "00100", "00100", "00100"],
  U: ["1001", "1001", "1001", "1001", "0110"],
  V: ["10001", "10001", "01010", "01010", "00100"],
  W: ["10001", "10001", "10101", "11011", "10001"],
  X: ["1001", "0110", "0000", "0110", "1001"],
  Y: ["10001", "01010", "00100", "00100", "00100"],
  Z: ["1111", "0001", "0010", "0100", "1111"]
}
// The original has these two digits and no space; a character it lacks
// draws as a blank digit.
const SEVEN_SEGMENT_FONT = {
  0: ["111", "101", "101", "101", "111"],
  1: ["001", "001", "001", "001", "001"],
  " ": ["000", "000", "000", "000", "000"]
}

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
 * The text as the board spells it: in capitals, with a space before and
 * after it and three between words.
 *
 * @param {string} text
 * @returns {string}
 */
function spelled(text) {
  return ` ${String(text).trim().toUpperCase()} `.replace(/\s+/g, " ".repeat(WORD_SPACING))
}

/**
 * The board's pattern: one Uint8Array of light states a row (0
 * background, 1 dim text, 2 drawn, 3 bright text), each at least twice
 * the columns long.
 *
 * @param {string} text
 * @param {number} rows
 * @param {number} columns
 * @param {string} fontName
 * @returns {Uint8Array[]}
 */
function buildPattern(text, rows, columns, fontName) {
  const font = fontName === "seven_segment" ? SEVEN_SEGMENT_FONT : DEFAULT_FONT
  const scale = Math.max(1, Math.floor(rows / GLYPH_ROWS))
  const band = Array.from({ length: GLYPH_ROWS * scale }, () => [])
  for (const character of spelled(text).split("")) {
    const glyph = font[character] || font[" "]
    glyph.forEach((line, glyphRow) => {
      const cells = []
      for (const cell of line) for (let step = 0; step < scale; step++) cells.push(cell === "1" ? 1 : 3)
      for (let step = 0; step < scale; step++) band[glyphRow * scale + step].push(...cells)
    })
  }

  const width = band[0].length
  const top = Math.max(0, Math.floor((rows - band.length) / 2))
  return Array.from({ length: rows }, (_, row) => {
    let line = band[row - top] || new Array(width).fill(0)
    while (line.length < columns * 2) line = line.concat(line)
    return Uint8Array.from(line)
  })
}

/**
 * A CSS colour as the canvas reads it: a token resolved where the canvas
 * sits. A colour the browser cannot read is the fallback.
 *
 * @param {HTMLCanvasElement} canvas
 * @param {string} color
 * @param {string} fallback
 * @returns {string}
 */
function resolved(canvas, color, fallback) {
  canvas.style.color = String(color)
  const computed = canvas.style.color ? getComputedStyle(canvas).color : ""
  canvas.style.removeProperty("color")
  return computed || fallback
}

export default class extends Controller {
  static targets = ["canvas"]
  static events = ["hover"]

  static values = {
    // The words that scroll.
    text: String,
    // Rows of lights, each light's diameter and the pixels between them.
    rows: { type: Number, default: 5 },
    lightSize: { type: Number, default: 4 },
    gap: { type: Number, default: 1 },
    // Milliseconds between the extra steps on top of one column a frame.
    updateInterval: { type: Number, default: 10 },
    // default or seven_segment.
    font: { type: String, default: "default" },
    // A light's colour by its state: drawn, background, dim text, bright text.
    drawLineColor: { type: String, default: "rgba(160, 160, 200, 0.7)" },
    backgroundColor: { type: String, default: "rgba(30, 30, 40, 0.3)" },
    textDimColor: { type: String, default: "rgba(100, 100, 140, 0.5)" },
    textBrightColor: { type: String, default: "rgba(220, 220, 255, 0.9)" },
    // Whether a press and a drag paint lights, and the state they paint.
    drawing: Boolean,
    drawState: { type: Number, default: 2 },
    // Held still (true) or running (false) whatever the pointer does;
    // absent, hovering holds the board.
    paused: Boolean
  }

  #booted = false
  #canvas = null
  #painter = null
  #resizer = null
  #pattern = null
  #built = ""
  #columns = 0
  #offset = 0
  #travel = 0
  #palette = []
  #hovered = false
  #inView = false
  #stroke = null
  #frame = null
  #queued = null
  #last = null
  #restoring = false

  connect() {
    this.#inView = false
    this.#hovered = false
    this.#stroke = null
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    scope.listen(document, "visibilitychange", () => this.#sync())
    scope.listen(document, "click", (event) => this.#clicked(event))
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#sync())
    // data-motion turns motion on and off; a class or a theme attribute
    // may change what a token colour resolves to.
    const page = new MutationObserver(() => this.#pageChanged())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion", "class", "data-theme", "style"] })
    scope.defer(() => page.disconnect())
    this.#resizer = new ResizeObserver(() => this.#refit())
    this.#resizer.observe(this.element)
    scope.defer(() => this.#resizer?.disconnect())
    useInView(this, this.element, (inView) => {
      this.#inView = inView
      this.#sync()
    })
    this.#booted = true
    this.#mount()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
    this.#stop()
    this.#cancelQueued()
    this.#resizer = null
    this.#canvas = null
    this.#painter = null
  }

  textValueChanged() { this.#refit() }
  rowsValueChanged() { this.#refit() }
  lightSizeValueChanged() { this.#refit() }
  gapValueChanged() { this.#refit() }
  fontValueChanged() { this.#refit() }
  drawLineColorValueChanged() { this.#recolor() }
  backgroundColorValueChanged() { this.#recolor() }
  textDimColorValueChanged() { this.#recolor() }
  textBrightColorValueChanged() { this.#recolor() }

  pausedValueChanged() {
    if (this.#booted) this.#sync()
  }

  // The mouse came onto the board: an unpaused board holds while it is there.
  enter() {
    if (this.hasPausedValue) return
    this.#hovered = true
    this.dispatch("hover", { detail: { hovered: true } })
    this.#sync()
  }

  // The mouse left the board: it runs again, and a stroke ends.
  leave() {
    this.#stroke = null
    if (this.hasPausedValue) return
    this.#hovered = false
    this.dispatch("hover", { detail: { hovered: false } })
    this.#sync()
  }

  // A press on a board that can be drawn on paints the light under it.
  press(event) {
    if (!this.drawingValue) return
    const point = this.#point(event)
    this.#stroke = { last: null }
    this.#paintLine(point, point)
  }

  // A drag paints the lights between the pointer's last place and this one.
  trace(event) {
    if (!this.#stroke || !this.drawingValue) return
    const point = this.#point(event)
    this.#paintLine(this.#stroke.last || point, point)
    this.#stroke.last = point
  }

  // Release, cancel or leaving the board ends the stroke.
  lift() {
    this.#stroke = null
  }

  /**
   * Takes the canvas target: its 2D context, its size, the colours and
   * the first frame. Nothing is drawn without a context.
   *
   * @returns {void}
   */
  #mount() {
    if (!this.hasCanvasTarget) return
    this.#canvas = this.canvasTarget
    this.#painter = this.#canvas.getContext?.("2d") || null
    if (!this.#painter) return
    this.#applyColors()
    this.#refit()
    this.#sync()
  }

  /**
   * Counts the columns that fit the box, sizes the canvas to them at the
   * screen's pixel density, builds the pattern again when the text, the
   * rows, the font or the columns changed, and draws. Writes only what
   * differs.
   *
   * @returns {void}
   */
  #refit() {
    if (!this.#booted || !this.#painter) return
    const canvas = this.#canvas
    const pitch = this.#pitch()
    const rows = Math.max(Math.floor(this.rowsValue), GLYPH_ROWS)
    const columns = pitch > 0 ? Math.floor(this.element.clientWidth / pitch) : 0
    const width = columns * pitch
    const height = rows * pitch
    const ratio = window.devicePixelRatio || 1
    const pixelWidth = Math.round(width * ratio)
    const pixelHeight = Math.round(height * ratio)
    if (canvas.width !== pixelWidth) canvas.width = pixelWidth
    if (canvas.height !== pixelHeight) canvas.height = pixelHeight
    if (canvas.style.width !== `${width}px`) canvas.style.width = `${width}px`
    if (canvas.style.height !== `${height}px`) canvas.style.height = `${height}px`
    this.#painter.setTransform(ratio, 0, 0, ratio, 0, 0)

    const built = [this.textValue, rows, this.fontValue, columns].join("\u0000")
    if (built !== this.#built) {
      this.#built = built
      this.#pattern = buildPattern(this.textValue, rows, columns, this.fontValue)
      this.#offset %= this.#pattern[0].length
    }
    this.#columns = columns
    this.#draw()
    this.#sync()
  }

  /**
   * The distance from one light to the next, in CSS pixels.
   *
   * @returns {number}
   */
  #pitch() {
    return Math.max(this.lightSizeValue, 0) + Math.max(this.gapValue, 0)
  }

  /**
   * Reads the four colours where the canvas sits. Answers whether any
   * changed.
   *
   * @returns {boolean}
   */
  #applyColors() {
    if (!this.#canvas) return false
    const values = [this.backgroundColorValue, this.textDimColorValue, this.drawLineColorValue, this.textBrightColorValue]
    const fallbacks = ["rgba(30, 30, 40, 0.3)", "rgba(100, 100, 140, 0.5)", "rgba(160, 160, 200, 0.7)", "rgba(220, 220, 255, 0.9)"]
    const palette = values.map((color, state) => resolved(this.#canvas, color, fallbacks[state]))
    const changed = palette.join() !== this.#palette.join()
    this.#palette = palette
    return changed
  }

  /**
   * A colour value changed: read the colours again and draw.
   *
   * @returns {void}
   */
  #recolor() {
    if (!this.#booted) return
    if (this.#applyColors()) this.#queueDraw()
  }

  /**
   * Draws the board at its offset: each state's lights as one path, so a
   * frame is four fills.
   *
   * @returns {void}
   */
  #draw() {
    const painter = this.#painter
    const pattern = this.#pattern
    if (!painter || !pattern) return
    const pitch = this.#pitch()
    const columns = this.#columns
    painter.clearRect(0, 0, columns * pitch, pattern.length * pitch)
    if (!columns) return

    const radius = Math.max(this.lightSizeValue, 0) / 2
    const width = pattern[0].length
    const paths = [new Path2D(), new Path2D(), new Path2D(), new Path2D()]
    const used = [false, false, false, false]
    pattern.forEach((line, row) => {
      const y = row * pitch + radius
      for (let column = 0; column < columns; column++) {
        const state = line[(column + this.#offset) % width]
        const x = column * pitch + radius
        paths[state].moveTo(x + radius, y)
        paths[state].arc(x, y, radius, 0, Math.PI * 2)
        used[state] = true
      }
    })
    paths.forEach((path, state) => {
      if (!used[state]) return
      painter.fillStyle = this.#palette[state]
      painter.fill(path)
    })
  }

  /**
   * Whether the board holds still: its paused value when it has one, else
   * whether the mouse is over it.
   *
   * @returns {boolean}
   */
  #held() {
    return this.hasPausedValue ? this.pausedValue : this.#hovered
  }

  /**
   * Columns a second, as the original moves at 60 frames a second.
   *
   * @returns {number}
   */
  #speed() {
    const interval = this.updateIntervalValue
    const extra = interval > 0 ? Math.min(FRAME_RATE, 1000 / interval) : FRAME_RATE
    return FRAME_RATE + extra
  }

  // One frame of the scroll: the offset moves on by the columns the time
  // since the last frame is worth, and the board is drawn when it moved.
  #tick = (now) => {
    this.#frame = requestAnimationFrame(this.#tick)
    const elapsed = this.#last === null ? 0 : Math.min(now - this.#last, LONGEST_STEP)
    this.#last = now
    this.#travel += (elapsed * this.#speed()) / 1000
    const whole = Math.floor(this.#travel)
    if (!whole || !this.#pattern) return
    this.#travel -= whole
    this.#offset = (this.#offset + whole) % this.#pattern[0].length
    this.#draw()
  }

  /**
   * Starts the scroll when it may run and stops it when it may not: the
   * board has columns, is on screen, the tab is visible, motion is not
   * reduced and the board is not held.
   *
   * @returns {void}
   */
  #sync() {
    if (!this.#booted) return
    const run = this.#columns > 0 && this.#inView && !document.hidden && !reducedMotion() && !this.#held()
    if (run && this.#frame === null) {
      this.#cancelQueued()
      this.#last = null
      this.#frame = requestAnimationFrame(this.#tick)
    } else if (!run && this.#frame !== null) {
      this.#stop()
    }
  }

  /**
   * Cancels the scroll's next frame.
   *
   * @returns {void}
   */
  #stop() {
    if (this.#frame !== null) cancelAnimationFrame(this.#frame)
    this.#frame = null
  }

  /**
   * Draws once at the next frame, unless the scroll will.
   *
   * @returns {void}
   */
  #queueDraw() {
    if (!this.#booted || this.#queued !== null) return
    this.#queued = requestAnimationFrame(() => {
      this.#queued = null
      this.#draw()
    })
  }

  /**
   * Drops a queued frame.
   *
   * @returns {void}
   */
  #cancelQueued() {
    if (this.#queued !== null) cancelAnimationFrame(this.#queued)
    this.#queued = null
  }

  /**
   * Where a pointer event is on the canvas, in whole CSS pixels.
   *
   * @param {PointerEvent} event
   * @returns {{ x: number, y: number }}
   */
  #point(event) {
    const box = this.canvasTarget.getBoundingClientRect()
    return { x: Math.floor(event.clientX - box.left), y: Math.floor(event.clientY - box.top) }
  }

  /**
   * Paints the draw state into every light the straight line between two
   * points crosses, pixel by pixel as the original walks it, and draws
   * when one changed.
   *
   * @param {{ x: number, y: number }} from
   * @param {{ x: number, y: number }} to
   * @returns {void}
   */
  #paintLine(from, to) {
    const pattern = this.#pattern
    if (!pattern || !this.#columns) return
    const state = Math.min(Math.max(Math.round(this.drawStateValue), 0), 3)
    const pitch = this.#pitch()
    const width = pattern[0].length
    const deltaX = Math.abs(to.x - from.x)
    const deltaY = Math.abs(to.y - from.y)
    const stepX = from.x < to.x ? 1 : -1
    const stepY = from.y < to.y ? 1 : -1
    let error = deltaX - deltaY
    let { x, y } = from
    let changed = false
    for (;;) {
      const column = Math.floor(x / pitch)
      const row = Math.floor(y / pitch)
      if (row >= 0 && row < pattern.length && column >= 0 && column < this.#columns) {
        const cell = (column + this.#offset) % width
        if (pattern[row][cell] !== state) {
          pattern[row][cell] = state
          changed = true
        }
      }
      if (x === to.x && y === to.y) break
      const doubled = 2 * error
      if (doubled > -deltaY) {
        error -= deltaY
        x += stepX
      }
      if (doubled < deltaX) {
        error += deltaX
        y += stepY
      }
    }
    if (changed) this.#queueDraw()
  }

  /**
   * A click on a button that names boards: the first board it names takes
   * the step from its own state, gives it to every board named, and
   * writes the button's words.
   *
   * @param {MouseEvent} event
   * @returns {void}
   */
  #clicked(event) {
    const button = event.target?.closest?.(`[${FOR}]`)
    if (!button || !this.element.id) return
    const boards = button.getAttribute(FOR).split(/\s+/).filter(Boolean)
      .map((id) => document.getElementById(id))
      .filter((board) => board?.matches(`[data-controller~="${this.identifier}"]`))
    if (boards[0] !== this.element) return

    const command = button.getAttribute(COMMAND)
    if (command === "draw-state") {
      const next = (Math.min(Math.max(Math.round(this.drawStateValue), 0), 3) + 1) % 4
      for (const board of boards) board.setAttribute(`data-${this.identifier}-draw-state-value`, String(next))
      this.#label(button, button.getAttribute(LABEL)?.replace("%{state}", String(next)))
    } else if (command === "scroll") {
      const held = !this.#held()
      for (const board of boards) board.setAttribute(`data-${this.identifier}-paused-value`, String(held))
      this.#label(button, button.getAttribute(held ? LABEL_HELD : LABEL_RUNNING))
    }
  }

  /**
   * Writes a button's words into its label (a Poetry button's) or itself.
   *
   * @param {HTMLElement} button
   * @param {string|null|undefined} words
   * @returns {void}
   */
  #label(button, words) {
    if (!words) return
    const place = button.querySelector('[data-slot="label"]') || button
    if (place.textContent !== words) place.textContent = words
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
   * A morph touched the board: once its burst settles, mount again on a
   * canvas the morph replaced, or size and draw the one it reset.
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoring) return
    this.#restoring = true
    queueMicrotask(() => {
      this.#restoring = false
      if (!this.#booted) return
      if (this.hasCanvasTarget && this.canvasTarget !== this.#canvas) {
        this.#stop()
        this.#mount()
      } else {
        this.#applyColors()
        this.#refit()
      }
    })
  }
}
