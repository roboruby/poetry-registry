// Background animated gradient: a box whose background moves through a
// list of radial gradients and back, over and over. The server renders the
// box with the first gradient painted (a custom property the item's
// stylesheet reads); this controller runs the motion.
//
// Each gradient is written as the original writes it, radial-gradient(
// circle at X% Y%, colour position%, ...), and the background passes
// through them in order, evenly spaced and at a steady pace, in
// animationDuration seconds, then back again the same way. Two gradients
// are mixed as the original's animation library mixes two such strings:
// it reads each as numbers and colours with the text between them, and
// when both hold as many colours, and the first no fewer numbers, it
// mixes them in place (numbers in a straight line, each colour channel as
// the square root of the mixed squares, alpha in a straight line) in the
// second's text, so a word such as transparent is the second's. Two
// gradients of another shape (a stop added or taken away) do not mix: the
// background is the second as soon as it leaves the first.
//
// Hex and rgb() colours are read as written; any other colour function (a
// theme's var(), oklch(), hsl()) is first read as the colour it is where
// the layer sits, so it mixes too, and read again when <html>'s class,
// data-theme or style changes. A colour word (transparent, white) stays a
// word, as in the original.
//
// The motion runs while the box is on screen, the tab is visible and
// motion is not reduced; it stops where it is and carries on from there.
// Reduced motion (the visitor's setting, or data-motion on <html>, as
// Poetry's motion policy reads it) shows the first gradient, still. A
// change of gradients or of the duration takes effect where the motion is.
//
// Controls on the page edit the gradients when they name this element
// (data-cult-ui-bg-animated-gradient-for: its id) and what they set
// (data-cult-ui-bg-animated-gradient-option): animation_duration
// anywhere; center_x or center_y inside a gradient's card (an element
// marked data-cult-ui-bg-animated-gradient-gradient: the id, the nth on
// the page being the nth gradient); color or position inside a stop's row
// (data-cult-ui-bg-animated-gradient-stop, the nth in its card). Buttons
// with commandfor: the id run --add-gradient and --remove-gradient (from
// inside a card), --add-stop (from inside a card) and --remove-stop (from
// inside a row); a new card or row is cloned from the page's <template
// data-cult-ui-bg-animated-gradient-template="gradient" or "stop"> named
// for the id, with fresh ids, and the numbers marked -number and
// -stop-number are written again. --copy copies the helper call that draws
// the background as it is, marks the button data-copied for two seconds,
// and dispatches copy with the text.
//
// Adapted from cult-ui's bg-animated-gradient (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. Changed here:
// a change keeps the motion where it is (the original starts again from
// the first gradient), and theme colours mix.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
const COPIED_MS = 2000
const PREFIX = "data-cult-ui-bg-animated-gradient"
const FOR = `${PREFIX}-for`
const OPTION = `${PREFIX}-option`
const CARD = `${PREFIX}-gradient`
const ROW = `${PREFIX}-stop`
const STOPS = `${PREFIX}-stops`
const TEMPLATE = `${PREFIX}-template`
const NUMBER = `${PREFIX}-number`
const STOP_NUMBER = `${PREFIX}-stop-number`
const IMAGE = "--community-cult-ui-bg-animated-gradient-image"
const HELPER = "cult_ui_bg_animated_gradient"
// What the original's demo adds: a black-to-white gradient round the
// middle, and a black stop at the end.
const NEW_GRADIENT = { stops: [{ color: "#000000", position: 0 }, { color: "#FFFFFF", position: 100 }], centerX: 50, centerY: 50 }
const NEW_STOP = { color: "#000000", position: 100 }
// The events a control may report a new setting with.
const CONTROL_EVENTS = ["input", "change", "poetry:slider:change"]
// The attributes that name an id, rewritten in a clone.
const ID_REFERENCES = ["for", "aria-labelledby", "aria-describedby", "aria-controls"]

// How the original's animation library reads a value: CSS variables,
// colours and numbers, with the text between them. Its own patterns.
const TOKEN = /var\s*\(\s*--(?:[\w-]+\s*|[\w-]+\s*,(?:\s*[^)(\s]|\s*\((?:[^)(]|\([^)(]*\))*\))+\s*)\)|#[\da-f]{3,8}|(?:rgb|hsl)a?\((?:-?[\d.]+%?[,\s]+){2}-?[\d.]+%?\s*(?:[,/]\s*)?(?:\b\d+(?:\.\d+)?|\.\d+)?%?\)|-?(?:\d+(?:\.\d+)?|\.\d+)/giu
const SINGLE_COLOR = /^(?:#[\da-f]{3,8}|(?:rgb|hsl)a?\((?:-?[\d.]+%?[,\s]+){2}-?[\d.]+%?\s*(?:[,/]\s*)?(?:\b\d+(?:\.\d+)?|\.\d+)?%?\))$/iu
const FLOAT = /-?(?:\d+(?:\.\d+)?|\.\d+)/gu
const SPLIT = "${}"
// Colours kept as written: hex and rgb(), which the reading above takes
// itself, and words.
const AS_WRITTEN = /^(?:#[\dA-Fa-f]{3,8}|rgba?\(.*\)|[A-Za-z]+)$/

let painter = null
let clones = 0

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
 * A number with at most five decimals, as the original's library writes one.
 *
 * @param {number} number
 * @returns {number}
 */
function sanitize(number) {
  return Math.round(number * 100000) / 100000
}

/**
 * A colour as rgba(), with channels clamped and rounded.
 *
 * @param {{ red: number, green: number, blue: number, alpha: number }} color
 * @returns {string}
 */
function rgba({ red, green, blue, alpha }) {
  const channel = (value) => Math.round(Math.min(Math.max(value, 0), 255))
  return `rgba(${channel(red)}, ${channel(green)}, ${channel(blue)}, ${sanitize(Math.min(Math.max(alpha, 0), 1))})`
}

/**
 * A CSS colour read where an element sits, as rgba(): a token resolved in
 * its theme and scheme, then painted on a one-pixel canvas to read it.
 * Null when the browser cannot read it.
 *
 * @param {HTMLElement} element
 * @param {string} color
 * @returns {string|null}
 */
function readColor(element, color) {
  const style = element.style
  const before = style.getPropertyValue("color")
  style.setProperty("color", color)
  const computed = style.getPropertyValue("color") ? getComputedStyle(element).color : ""
  if (before) style.setProperty("color", before)
  else style.removeProperty("color")
  if (!computed) return null

  painter ||= document.createElement("canvas").getContext("2d", { willReadFrequently: true })
  if (!painter) return null
  painter.clearRect(0, 0, 1, 1)
  painter.fillStyle = computed
  painter.fillRect(0, 0, 1, 1)
  const [red, green, blue, alpha] = painter.getImageData(0, 0, 1, 1).data
  return rgba({ red, green, blue, alpha: alpha / 255 })
}

/**
 * A colour token's channels: hex and rgb() as the original's library
 * reads them, anything else read by the browser. Null when unreadable.
 *
 * @param {string} token
 * @param {HTMLElement} element where a colour the browser reads sits
 * @returns {{ red: number, green: number, blue: number, alpha: number }|null}
 */
function parseColor(token, element) {
  if (token.startsWith("#")) {
    const long = token.length > 5
    const pair = (at) => (long ? token.substring(1 + at * 2, 3 + at * 2) : token.charAt(1 + at).repeat(2))
    const alpha = pair(3)
    return { red: parseInt(pair(0), 16), green: parseInt(pair(1), 16), blue: parseInt(pair(2), 16), alpha: alpha ? parseInt(alpha, 16) / 255 : 1 }
  }
  if (token.startsWith("rgb")) {
    const [red, green, blue, alpha] = token.match(FLOAT).map(parseFloat)
    return { red, green, blue, alpha: alpha ?? 1 }
  }
  const read = element && readColor(element, token)
  return read ? parseColor(read, null) : null
}

/**
 * A value read as the original's library reads it: its numbers, colours
 * and variables in order, their kinds, and the text round them.
 *
 * @param {string} text
 * @param {HTMLElement} element where a colour the browser reads sits
 * @returns {{ text: string, values: Array, types: string[], split: string[], indexes: Object<string, number[]> }}
 */
function analyse(text, element) {
  const values = []
  const types = []
  const indexes = { color: [], number: [], var: [] }
  const tokenised = text.replace(TOKEN, (token) => {
    const color = SINGLE_COLOR.test(token) && /^(?:#|rgb|hsl)/.test(token) ? parseColor(token, element) : null
    if (color) {
      types.push("color")
      values.push(color)
    } else if (token.startsWith("var(")) {
      types.push("var")
      values.push(token)
    } else {
      const number = parseFloat(token)
      if (Number.isNaN(number)) return token
      types.push("number")
      values.push(number)
    }
    indexes[types[types.length - 1]].push(values.length - 1)
    return SPLIT
  })
  return { text, values, types, split: tokenised.split(SPLIT), indexes }
}

/**
 * The colour between two, each channel as the square root of the mixed
 * squares and alpha in a straight line, as the original's library mixes.
 *
 * @param {Object} from
 * @param {Object} to
 * @param {number} progress 0 to 1
 * @returns {string}
 */
function mixColor(from, to, progress) {
  const channel = (a, b) => {
    const square = progress * (b * b - a * a) + a * a
    return square < 0 ? 0 : Math.sqrt(square)
  }
  return rgba({
    red: channel(from.red, to.red),
    green: channel(from.green, to.green),
    blue: channel(from.blue, to.blue),
    alpha: from.alpha + (to.alpha - from.alpha) * progress
  })
}

/**
 * How to go from one read value to the next, as the original's library
 * does: in place in the second's text when the two have as many colours
 * and variables and the first no fewer numbers (each matched to the first
 * value of its kind not yet taken), else the second at once.
 *
 * @param {Object} from
 * @param {Object} to
 * @returns {(progress: number) => string}
 */
function mixer(from, to) {
  const mixable = from.indexes.var.length === to.indexes.var.length &&
    from.indexes.color.length === to.indexes.color.length &&
    from.indexes.number.length >= to.indexes.number.length
  if (!mixable) return (progress) => (progress > 0 ? to.text : from.text)

  const taken = { color: 0, number: 0, var: 0 }
  const origin = to.types.map((type) => from.values[from.indexes[type][taken[type]++]] ?? 0)
  return (progress) => {
    let output = ""
    for (let index = 0; index < to.split.length; index++) {
      output += to.split[index]
      if (index >= to.values.length) continue
      const [a, b] = [origin[index], to.values[index]]
      const type = to.types[index]
      if (type === "number") output += sanitize(a + (b - a) * progress)
      else if (type === "color") output += mixColor(a, b, progress)
      else output += progress > 0 ? b : a
    }
    return output
  }
}

/**
 * What a control's event says its setting is now: a slider's first thumb,
 * else the field's own value.
 *
 * @param {Event} event
 * @returns {*}
 */
function reading(event) {
  const detail = event.detail
  if (Array.isArray(detail?.value)) return detail.value[0]
  return event.target?.value
}

/**
 * A number as Ruby writes it, without a float's last-digit noise.
 *
 * @param {number} number
 * @returns {string}
 */
function figure(number) {
  return String(Number(Number(number).toFixed(4)))
}

export default class extends Controller {
  static targets = ["layer"]
  static events = ["copy"]

  static values = {
    // The gradients, as the original takes them: { stops: [{ color,
    // position }], centerX, centerY }, numbers in percent.
    gradients: {
      type: Array,
      default: [
        { stops: [{ color: "#3498DB", position: 0 }, { color: "#2980B9", position: 25 }, { color: "#1ABC9C", position: 50 }, { color: "transparent", position: 75 }], centerX: 30, centerY: 70 },
        { stops: [{ color: "#16A085", position: 0 }, { color: "#2980B9", position: 25 }, { color: "#3498DB", position: 50 }, { color: "transparent", position: 75 }], centerX: 70, centerY: 30 }
      ]
    },
    // Seconds from the first gradient to the last.
    animationDuration: { type: Number, default: 5 }
  }

  #booted = false
  #visible = false
  #time = 0
  #duration = 5
  #last = null
  #frame = null
  #queued = null
  #frames = []
  #mixers = []
  #key = null
  #painted = null
  #colors = new Map()
  #copier = null
  #copySource = null
  #restoreQueued = false

  connect() {
    this.#visible = false
    this.#painted = null
    this.#duration = this.animationDurationValue
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    scope.listen(document, "visibilitychange", () => this.#sync())
    for (const type of CONTROL_EVENTS) scope.listen(document, type, (event) => this.#tune(event))
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#sync())
    // data-motion turns motion on and off; a class or a theme attribute
    // may change what a theme colour reads as.
    const page = new MutationObserver(() => this.#pageChanged())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion", "class", "data-theme", "style"] })
    scope.defer(() => page.disconnect())
    this.#copier = useClipboard(this, { resetAfter: COPIED_MS, onChange: (copied) => this.#markCopied(copied) })
    useInView(this, this.element, (inView) => {
      this.#visible = inView
      this.#sync()
    })
    this.#booted = true
    this.#rebuild()
    this.#paint()
    this.#sync()
  }

  disconnect() {
    this.#booted = false
    this.#markCopied(false)
    teardown(this)
    this.#stop()
    this.#cancelQueued()
  }

  gradientsValueChanged() {
    if (!this.#booted) return
    this.#rebuild()
    this.#sync()
    this.#queuePaint()
  }

  animationDurationValueChanged() {
    if (this.#booted) this.#applyDuration()
  }

  // A button's command (commandfor this element).
  command(event) {
    const source = event.source ?? null
    switch (event.command) {
      case "--copy": return this.#copy(source)
      case "--add-gradient": return this.#addGradient()
      case "--remove-gradient": return this.#removeGradient(source)
      case "--add-stop": return this.#addStop(source)
      case "--remove-stop": return this.#removeStop(source)
    }
  }

  /**
   * The gradients as plain data, a copy safe to change.
   *
   * @returns {Array<{ stops: Array<{ color: string, position: number }>, centerX: number, centerY: number }>}
   */
  #gradients() {
    const list = Array.isArray(this.gradientsValue) ? this.gradientsValue : []
    return list.filter((gradient) => gradient && typeof gradient === "object").map((gradient) => ({
      stops: (Array.isArray(gradient.stops) ? gradient.stops : [])
        .filter((stop) => stop && typeof stop === "object")
        .map((stop) => ({ color: String(stop.color ?? "").trim(), position: Number(stop.position) || 0 })),
      centerX: Number(gradient.centerX) || 0,
      centerY: Number(gradient.centerY) || 0
    }))
  }

  /**
   * Takes new gradients at once: the value, the mixers, the loop and the
   * picture.
   *
   * @param {Array} gradients
   * @returns {void}
   */
  #setGradients(gradients) {
    if (JSON.stringify(gradients) === JSON.stringify(this.#gradients())) return
    this.gradientsValue = gradients
    this.#rebuild()
    this.#sync()
    this.#queuePaint()
  }

  /**
   * Reads every gradient as the original writes it and prepares the
   * mixers between neighbours, unless nothing they hang on changed.
   *
   * @returns {void}
   */
  #rebuild() {
    const gradients = this.#gradients()
    const key = JSON.stringify(gradients)
    if (key === this.#key) return
    this.#key = key
    const element = this.hasLayerTarget ? this.layerTarget : this.element
    this.#frames = gradients.map((gradient) => {
      const stops = gradient.stops.map((stop) => `${this.#color(stop.color)} ${stop.position}%`).join(", ")
      return analyse(`radial-gradient(circle at ${gradient.centerX}% ${gradient.centerY}%, ${stops})`, element)
    })
    this.#mixers = this.#frames.slice(0, -1).map((frame, index) => mixer(frame, this.#frames[index + 1]))
  }

  /**
   * A stop's colour as the gradient string holds it: hex, rgb() and words
   * as written, any other colour read as rgba() where the layer sits.
   *
   * @param {string} color
   * @returns {string}
   */
  #color(color) {
    if (AS_WRITTEN.test(color) || !this.hasLayerTarget) return color
    if (!this.#colors.has(color)) this.#colors.set(color, readColor(this.layerTarget, color) ?? color)
    return this.#colors.get(color)
  }

  /**
   * Where the motion is, 0 at the first gradient and 1 at the last: there
   * and back once per two durations, at a steady pace. 0 under reduced
   * motion.
   *
   * @returns {number}
   */
  #progress() {
    const duration = this.#duration * 1000
    if (!(duration > 0) || reducedMotion()) return 0
    const phase = (this.#time / duration) % 2
    return phase <= 1 ? phase : 2 - phase
  }

  /**
   * The background at a point of the motion: the gradients spread evenly
   * from 0 to 1, and the mixer between the two either side of it.
   *
   * @param {number} progress
   * @returns {string}
   */
  #image(progress) {
    const frames = this.#frames
    if (!frames.length) return "none"
    if (frames.length === 1) return frames[0].text
    if (frames.length === 2 && frames[0].text === frames[1].text) return frames[1].text
    const last = frames.length - 1
    let index = 0
    while (index < last - 1 && progress >= (index + 1) / last) index++
    return this.#mixers[index](progress * last - index)
  }

  /**
   * Paints the background where the motion is, when it changed. A string
   * the browser would refuse (a gradient left with too few stops) is not
   * written, so the last one stays, as an element's style keeps its last
   * good value.
   *
   * @returns {void}
   */
  #paint() {
    if (!this.hasLayerTarget) return
    const image = this.#image(this.#progress())
    if (image === this.#painted) return
    if (image !== "none" && !CSS.supports("background-image", image)) return
    this.#painted = image
    this.layerTarget.style.setProperty(IMAGE, image)
  }

  // One frame of the loop: the clock moves on by the time since the last
  // frame, and the background is painted.
  #tick = (now) => {
    this.#frame = requestAnimationFrame(this.#tick)
    if (this.#last !== null) this.#time += now - this.#last
    this.#last = now
    this.#paint()
  }

  /**
   * Starts the loop when it may run and stops it when it may not: two
   * gradients or more, on screen, the tab visible and motion not reduced.
   * Reduced motion goes back to the first gradient; a stopped background
   * is painted once.
   *
   * @returns {void}
   */
  #sync() {
    if (!this.#booted) return
    const reduced = reducedMotion()
    if (reduced) this.#time = 0
    const run = this.#visible && !document.hidden && !reduced && this.#duration > 0 && this.#frames.length > 1
    if (run && this.#frame === null) {
      this.#cancelQueued()
      this.#last = null
      this.#frame = requestAnimationFrame(this.#tick)
    } else if (!run) {
      this.#stop()
      this.#queuePaint()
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
   * Paints once at the next frame, unless the loop is running and will.
   *
   * @returns {void}
   */
  #queuePaint() {
    if (!this.#booted || this.#frame !== null || this.#queued !== null) return
    this.#queued = requestAnimationFrame(() => {
      this.#queued = null
      this.#paint()
    })
  }

  /**
   * Drops a queued paint.
   *
   * @returns {void}
   */
  #cancelQueued() {
    if (this.#queued !== null) cancelAnimationFrame(this.#queued)
    this.#queued = null
  }

  /**
   * Takes a new duration, keeping the motion where it is: the clock is
   * scaled by the change, so the same point of the way there or back
   * shows.
   *
   * @returns {void}
   */
  #applyDuration() {
    const next = this.animationDurationValue
    if (next === this.#duration) return
    if (next > 0 && this.#duration > 0) this.#time *= next / this.#duration
    this.#duration = next
    this.#sync()
    this.#queuePaint()
  }

  /**
   * A control naming this element moved: take its setting into the
   * duration, or into the gradient or stop its card and row stand for.
   *
   * @param {Event} event
   * @returns {void}
   */
  #tune(event) {
    const id = this.element.id
    const control = id && event.target?.closest?.(`[${OPTION}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const option = control.getAttribute(OPTION)
    const setting = reading(event)
    const number = Number(setting)
    const isNumber = setting !== "" && setting !== null && setting !== undefined && Number.isFinite(number)

    if (option === "animation_duration") {
      if (!isNumber || number <= 0 || number === this.animationDurationValue) return
      this.animationDurationValue = number
      this.#applyDuration()
      return
    }

    const place = this.#place(control)
    const gradients = this.#gradients()
    const gradient = place && gradients[place.gradient]
    if (!gradient) return
    if (option === "center_x" || option === "center_y") {
      if (!isNumber) return
      gradient[option === "center_x" ? "centerX" : "centerY"] = number
    } else if (option === "color" || option === "position") {
      const stop = gradient.stops[place.stop]
      if (!stop) return
      if (option === "position") {
        if (!isNumber) return
        stop.position = number
      } else {
        const color = String(setting ?? "").trim()
        if (!color) return
        stop.color = color
      }
    } else {
      return
    }
    this.#setGradients(gradients)
  }

  /**
   * The cards on the page that stand for this element's gradients, in
   * order.
   *
   * @returns {HTMLElement[]}
   */
  #cards() {
    const id = this.element.id
    if (!id) return []
    return Array.from(document.querySelectorAll(`[${CARD}="${CSS.escape(id)}"]`))
  }

  /**
   * The rows of a card, in order.
   *
   * @param {HTMLElement} card
   * @returns {HTMLElement[]}
   */
  #rows(card) {
    return Array.from(card.querySelectorAll(`[${ROW}]`))
  }

  /**
   * Which gradient, and which stop, an element inside a card stands for.
   *
   * @param {Element} element
   * @returns {{ card: HTMLElement, gradient: number, row: HTMLElement|null, stop: number }|null}
   */
  #place(element) {
    const card = element?.closest?.(`[${CARD}]`)
    const gradient = card ? this.#cards().indexOf(card) : -1
    if (gradient < 0) return null
    const row = element.closest(`[${ROW}]`)
    return { card, gradient, row, stop: row ? this.#rows(card).indexOf(row) : -1 }
  }

  /**
   * The page's template of a kind ("gradient" or "stop") for this element.
   *
   * @param {string} kind
   * @returns {HTMLTemplateElement|null}
   */
  #template(kind) {
    const id = this.element.id
    if (!id) return null
    return document.querySelector(`template[${TEMPLATE}="${kind}"][${FOR}="${CSS.escape(id)}"]`)
  }

  /**
   * A copy of a template's content with fresh ids, and every reference
   * to an id inside it following.
   *
   * @param {HTMLTemplateElement|null} template
   * @returns {DocumentFragment|null}
   */
  #clone(template) {
    if (!template) return null
    const fragment = template.content.cloneNode(true)
    const suffix = `-${++clones}`
    const renamed = new Map()
    for (const node of fragment.querySelectorAll("[id]")) {
      renamed.set(node.id, `${node.id}${suffix}`)
      node.id = `${node.id}${suffix}`
    }
    for (const name of ID_REFERENCES) {
      for (const node of fragment.querySelectorAll(`[${name}]`)) {
        const ids = node.getAttribute(name).split(/\s+/).map((id) => renamed.get(id) ?? id)
        node.setAttribute(name, ids.join(" "))
      }
    }
    return fragment
  }

  /**
   * Writes each card's number and each row's number again, after one was
   * added or taken away.
   *
   * @returns {void}
   */
  #renumber() {
    this.#cards().forEach((card, index) => {
      for (const node of card.querySelectorAll(`[${NUMBER}]`)) {
        if (node.textContent !== String(index + 1)) node.textContent = String(index + 1)
      }
      this.#rows(card).forEach((row, at) => {
        for (const node of row.querySelectorAll(`[${STOP_NUMBER}]`)) {
          if (node.textContent !== String(at + 1)) node.textContent = String(at + 1)
        }
      })
    })
  }

  /**
   * Moves focus off an element about to go, when it holds it, to the first
   * of the given places that is there.
   *
   * @param {HTMLElement} leaving
   * @param {Array<Element|null|undefined>} places
   * @returns {void}
   */
  #handOff(leaving, places) {
    if (!leaving.contains(document.activeElement)) return
    places.find((place) => place && !leaving.contains(place))?.focus()
  }

  /**
   * --add-gradient: the original demo's new gradient at the end, and a
   * card for it from the page's template.
   *
   * @returns {void}
   */
  #addGradient() {
    const gradients = this.#gradients()
    gradients.push(structuredClone(NEW_GRADIENT))
    const template = this.#template("gradient")
    const fragment = this.#clone(template)
    if (fragment) template.parentNode.insertBefore(fragment, template)
    this.#setGradients(gradients)
    this.#renumber()
  }

  /**
   * --remove-gradient: the gradient whose card holds the button, and its
   * card. Focus moves to the next card's same button, else the previous
   * card's, else to Add Gradient.
   *
   * @param {Element|null} source
   * @returns {void}
   */
  #removeGradient(source) {
    const place = this.#place(source)
    if (!place) return
    const gradients = this.#gradients()
    gradients.splice(place.gradient, 1)
    const cards = this.#cards()
    const button = (card) => card?.querySelector('[command="--remove-gradient"]')
    this.#handOff(place.card, [
      button(cards[place.gradient + 1]),
      button(cards[place.gradient - 1]),
      document.querySelector(`[command="--add-gradient"][commandfor="${CSS.escape(this.element.id)}"]`)
    ])
    place.card.remove()
    this.#setGradients(gradients)
    this.#renumber()
  }

  /**
   * --add-stop: the original demo's black stop at the end of the
   * gradient whose card holds the button, and a row for it.
   *
   * @param {Element|null} source
   * @returns {void}
   */
  #addStop(source) {
    const place = this.#place(source)
    if (!place) return
    const gradients = this.#gradients()
    gradients[place.gradient].stops.push({ ...NEW_STOP })
    const fragment = this.#clone(this.#template("stop"))
    const list = place.card.querySelector(`[${STOPS}]`)
    if (fragment && list) list.append(fragment)
    this.#setGradients(gradients)
    this.#renumber()
  }

  /**
   * --remove-stop: the stop whose row holds the button, and its row.
   * Focus moves to the next row's same button, else the previous row's,
   * else to the card's Add Stop.
   *
   * @param {Element|null} source
   * @returns {void}
   */
  #removeStop(source) {
    const place = this.#place(source)
    if (!place || place.stop < 0) return
    const gradients = this.#gradients()
    gradients[place.gradient].stops.splice(place.stop, 1)
    const rows = this.#rows(place.card)
    const button = (row) => row?.querySelector('[command="--remove-stop"]')
    this.#handOff(place.row, [
      button(rows[place.stop + 1]),
      button(rows[place.stop - 1]),
      place.card.querySelector('[command="--add-stop"]')
    ])
    place.row.remove()
    this.#setGradients(gradients)
    this.#renumber()
  }

  /**
   * --copy: copies the helper call that draws the background as it is.
   *
   * @param {Element|null} source
   * @returns {void}
   */
  #copy(source) {
    const text = this.#call()
    this.#markCopied(false)
    this.#copySource = source
    this.#copier?.copy(text).then((copied) => {
      if (copied && this.#booted) this.dispatch("copy", { detail: { text } })
    })
  }

  /**
   * The helper call that draws the background as it is now.
   *
   * @returns {string}
   */
  #call() {
    const gradients = this.#gradients().map((gradient) => {
      const stops = gradient.stops
        .map((stop) => `        { color: ${JSON.stringify(stop.color)}, position: ${figure(stop.position)} }`)
        .join(",\n")
      return `    {\n      center_x: ${figure(gradient.centerX)}, center_y: ${figure(gradient.centerY)},\n` +
        `      stops: [\n${stops}\n      ]\n    }`
    })
    const list = gradients.length ? `[\n${gradients.join(",\n")}\n  ]` : "[]"
    return `<%= ${HELPER}(\n  animation_duration: ${figure(this.animationDurationValue)},\n  gradients: ${list},\n` +
      `  class: "h-screen w-screen"\n) %>\n`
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
   * theme colour may read as another colour.
   *
   * @returns {void}
   */
  #pageChanged() {
    if (!this.#booted) return
    if (this.#colors.size) {
      this.#colors.clear()
      this.#key = null
      this.#rebuild()
    }
    this.#sync()
    this.#queuePaint()
  }

  /**
   * A morph touched the background: once its burst settles, paint again
   * (a morph puts the server's style back on the layer).
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (!this.#booted) return
      this.#rebuild()
      this.#painted = null
      this.#paint()
    })
  }
}
