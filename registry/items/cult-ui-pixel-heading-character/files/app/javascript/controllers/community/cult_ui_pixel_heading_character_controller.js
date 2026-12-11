// Pixel heading, character by character: each character wears one of five
// pixel faces and moves through them while the heading runs. The server
// renders the faces at rest; this runs them. A run counts time in 50 ms
// steps from 0, as the original does, and each character's face follows
// from the time and its place among the characters that are not spaces:
//
//   uniform  every character (default + cycles) % 5, worn by the heading
//   multi    (golden(place) + cycles) % 5
//   wave     (place + cycles) % 5
//   random   a multiplicative hash of (cycles, place), golden(place) at 0
//
// where cycles is the time since the character's start (its place times
// the stagger, uniform none) over the interval, rounded down, and
// golden(place) spreads the faces by the golden ratio.
//
// Hovering or focusing the heading starts a run from 0; leaving or
// blurring it stops the run where it is (auto play keeps it running).
// Enter or Space moves it on by one interval. Auto play runs from the
// start. The steps pause while the heading is off screen or the tab is
// hidden, and reduced motion (the visitor's setting, or data-motion on
// <html>, as Poetry's motion policy reads it) holds them still; Enter and
// Space still step. In uniform mode, a new face dispatches change with
// { index, face }.
//
// A control anywhere on the page tunes the heading when it names it
// (data-cult-ui-pixel-heading-character-for: its id) and an option
// (data-cult-ui-pixel-heading-character-option: text, cycle_interval,
// prefix_font and the rest): a Poetry slider as it moves, a switch, a
// select, a field. isolate (a switch), isolate_characters (a field) and
// isolate_font (sans or mono) build the isolated characters together. An
// <output> naming the same pair shows the setting. A button with
// commandfor: the heading's id and command "--mode" (value: the mode) or
// "--restart" starts it again from 0, as the original's demo remounts it;
// the --mode buttons wear aria-pressed for the mode in use.
//
// Adapted from cult-ui's pixel-heading-character (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
const FACES = ["square", "grid", "circle", "triangle", "line"]
const MODES = ["uniform", "multi", "wave", "random"]
const LEVELS = ["h1", "h2", "h3", "h4", "h5", "h6"]
const ISOLATE_FACES = ["sans", "mono"]
// The golden ratio: it keeps neighbouring characters in different faces.
const PHI = (1 + Math.sqrt(5)) / 2
// The step the run's time moves by (ms).
const TICK = 50
const SLOT = "cult-ui-pixel-heading-character"
const FOR = "data-cult-ui-pixel-heading-character-for"
const OPTION = "data-cult-ui-pixel-heading-character-option"
// Each option a control may name (the helper's), with its value's name.
const OPTIONS = {
  text: "text",
  cycle_interval: "cycleInterval",
  stagger_delay: "staggerDelay",
  default_font_index: "defaultFontIndex",
  auto_play: "autoPlay",
  show_label: "showLabel",
  prefix: "prefix",
  prefix_font: "prefixFont",
  heading_level: "headingLevel"
}
// The controls that build the isolated characters together.
const ISOLATE_OPTIONS = ["isolate", "isolate_characters", "isolate_font"]
// The events a control may report a new setting with.
const CONTROL_EVENTS = ["input", "change", "poetry:slider:change", "poetry:switch:change", "poetry:select:change"]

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
 * The face a place takes at rest in multi and random: the golden ratio
 * keeps neighbours apart.
 *
 * @param {number} place
 * @returns {number}
 */
function golden(place) {
  return Math.floor((place * PHI * FACES.length) % FACES.length)
}

/**
 * A face from a multiplicative hash of the cycle and the place, the same
 * for the same pair.
 *
 * @param {number} cycles
 * @param {number} place
 * @returns {number}
 */
function scramble(cycles, place) {
  return ((cycles * 2654435761 + place * 340573321) >>> 0) % FACES.length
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
 * A control's setting read from the page: a switch's state, a field's or
 * a select's value.
 *
 * @param {Element|null} control
 * @returns {*}
 */
function settingOf(control) {
  if (!control) return null
  if (control.getAttribute("role") === "switch") return control.getAttribute("aria-checked") === "true"
  if (control.matches("input[type=checkbox], input[type=radio]")) return control.checked
  if (control.matches("input, textarea, select")) return control.value
  return control.querySelector("select")?.value ?? null
}

export default class extends Controller {
  static targets = ["heading", "label"]
  static events = ["change"]

  static values = {
    // The heading's words, and the still prefix before them.
    text: { type: String, default: "" },
    prefix: { type: String, default: "" },
    // uniform, multi, wave or random.
    mode: { type: String, default: "multi" },
    // Milliseconds between faces, and between one character's start and the next.
    cycleInterval: { type: Number, default: 150 },
    staggerDelay: { type: Number, default: 50 },
    // The face uniform starts on, 0 to 4.
    defaultFontIndex: { type: Number, default: 0 },
    // Runs from the start, with no hover or focus.
    autoPlay: { type: Boolean, default: false },
    // Shows the label under the heading.
    showLabel: { type: Boolean, default: false },
    // The prefix's face: none or a pixel face.
    prefixFont: { type: String, default: "none" },
    // Characters that keep a sans or mono face: { "x": "sans" }.
    isolate: { type: Object, default: {} },
    // The heading's element, h1 to h6.
    headingLevel: { type: String, default: "h1" },
    // The label's words for each mode and face, from the server.
    labels: { type: Object, default: {} }
  }

  #booted = false
  #elapsed = 0
  #active = false
  #visible = false
  #timer = null
  #cells = []
  #uniform = null
  #restoreQueued = false

  connect() {
    this.#visible = false
    this.#elapsed = 0
    this.#active = this.autoPlayValue
    this.#uniform = this.#defaultIndex()
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#queueRestore())
    scope.listen(document, "visibilitychange", () => this.#sync())
    for (const type of CONTROL_EVENTS) scope.listen(document, type, (event) => this.#tune(event))
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#sync())
    const page = new MutationObserver(() => this.#sync())
    page.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
    scope.defer(() => page.disconnect())
    scope.defer(() => this.#halt())
    useInView(this, this.element, (inView) => {
      this.#visible = inView
      this.#sync()
    })
    this.#booted = true
    this.#build()
    this.#paint()
    this.#reflectControls()
    this.#sync()
  }

  disconnect() {
    this.#booted = false
    this.#halt()
    teardown(this)
  }

  // Hover or focus: a run from the beginning.
  start() {
    this.#elapsed = 0
    this.#active = true
    this.#restartTimer()
    this.#paint()
  }

  // Leave or blur: the run stops where it is, unless auto play keeps it.
  stop() {
    if (this.autoPlayValue) {
      this.#active = true
      return
    }
    this.#active = false
    this.#sync()
    this.#paint()
  }

  // Enter or Space on the heading: one interval on.
  step(event) {
    if (event.key !== "Enter" && event.key !== " ") return
    event.preventDefault()
    this.#elapsed += this.#interval()
    this.#paint()
  }

  // A button's command (commandfor this element): --mode with the mode as
  // its value, or --restart; either starts again from 0.
  command(event) {
    if (event.command === "--mode") {
      const mode = event.source?.value
      if (!MODES.includes(mode)) return
      if (mode !== this.modeValue) {
        this.modeValue = mode
        this.#build()
        this.#reflectControls()
      }
      this.#reset()
    } else if (event.command === "--restart") {
      this.#reset()
    }
  }

  textValueChanged() { this.#rebuilt() }
  prefixValueChanged() { this.#rebuilt() }
  prefixFontValueChanged() { this.#rebuilt() }
  isolateValueChanged() { this.#rebuilt() }

  modeValueChanged() {
    if (!this.#booted) return
    this.#build()
    this.#paint()
    this.#reflectControls()
  }

  cycleIntervalValueChanged() { this.#tuned() }
  staggerDelayValueChanged() { this.#tuned() }
  defaultFontIndexValueChanged() { this.#tuned() }
  showLabelValueChanged() { this.#tuned() }

  autoPlayValueChanged() {
    if (!this.#booted) return
    this.#reset()
    this.#reflectControls()
  }

  headingLevelValueChanged(level) {
    if (!this.#booted) return
    this.#retag(level)
    this.#reflectControls()
  }

  /**
   * Starts again from 0, as the original's demo remounts the heading:
   * running when auto play is on, else at rest.
   *
   * @returns {void}
   */
  #reset() {
    this.#elapsed = 0
    this.#active = this.autoPlayValue
    this.#restartTimer()
    this.#paint()
  }

  /**
   * The words, the prefix or the isolated characters changed: draw the
   * characters again.
   *
   * @returns {void}
   */
  #rebuilt() {
    if (!this.#booted) return
    this.#build()
    this.#paint()
    this.#reflectControls()
  }

  /**
   * A timing, the default face or the label changed: show it.
   *
   * @returns {void}
   */
  #tuned() {
    if (!this.#booted) return
    this.#paint()
    this.#reflectControls()
  }

  /**
   * Draws the heading's content: the prefix (one span per character when
   * characters are isolated) and a space, then one aria-hidden span per
   * character with plain spans for spaces; uniform keeps the words as
   * they are, in the heading's face. Names the heading by its whole text.
   *
   * @returns {void}
   */
  #build() {
    const heading = this.#heading()
    if (!heading) return
    const isolate = this.#isolated()
    const parts = []
    const prefix = this.prefixValue
    if (prefix) {
      const still = FACES.includes(this.prefixFontValue) ? this.prefixFontValue : null
      const pieces = Object.keys(isolate).length ? Array.from(prefix) : [prefix]
      for (const piece of pieces) parts.push(this.#span(piece, "prefix", isolate[piece] ?? still))
      parts.push(this.#space())
    }

    this.#cells = []
    if (this.modeValue === "uniform") {
      parts.push(document.createTextNode(this.textValue))
    } else {
      let place = 0
      for (const char of Array.from(this.textValue)) {
        if (char === " ") {
          parts.push(this.#space())
          continue
        }
        const span = this.#span(char, "character", isolate[char] ?? null)
        if (!isolate[char]) this.#cells.push({ span, place })
        parts.push(span)
        place++
      }
    }
    heading.replaceChildren(...parts)

    const name = prefix ? `${prefix} ${this.textValue}` : this.textValue
    if (heading.getAttribute("aria-label") !== name) heading.setAttribute("aria-label", name)
    if (heading.dataset.mode !== this.modeValue) heading.dataset.mode = this.modeValue
  }

  /**
   * One aria-hidden span of the heading.
   *
   * @param {string} words
   * @param {string} part prefix or character
   * @param {string|null} face
   * @returns {HTMLSpanElement}
   */
  #span(words, part, face) {
    const span = document.createElement("span")
    span.dataset.slot = `${SLOT}-${part}`
    if (face) span.dataset.face = face
    span.setAttribute("aria-hidden", "true")
    span.textContent = words
    return span
  }

  /**
   * A plain span holding a space, between words.
   *
   * @returns {HTMLSpanElement}
   */
  #space() {
    const span = document.createElement("span")
    span.textContent = " "
    return span
  }

  /**
   * Shows the run's time: each character's face (or the heading's, in
   * uniform), the state, and the label's words and presence, writing only
   * what differs.
   *
   * @returns {void}
   */
  #paint() {
    const heading = this.#heading()
    if (!heading) return
    const mode = this.modeValue

    if (mode === "uniform") {
      const index = (this.#defaultIndex() + this.#cycles(this.#elapsed)) % FACES.length
      if (heading.dataset.face !== FACES[index]) heading.dataset.face = FACES[index]
      if (index !== this.#uniform) {
        this.#uniform = index
        this.dispatch("change", { detail: { index, face: FACES[index] } })
      }
    } else {
      if (heading.hasAttribute("data-face")) heading.removeAttribute("data-face")
      for (const { span, place } of this.#cells) {
        const face = FACES[this.#faceAt(mode, place)]
        if (span.dataset.face !== face) span.dataset.face = face
      }
    }

    const state = this.#active ? "active" : "idle"
    if (heading.dataset.state !== state) heading.dataset.state = state

    if (!this.hasLabelTarget) return
    const label = this.labelTarget
    if (label.hidden !== !this.showLabelValue) label.hidden = !this.showLabelValue
    const word = this.labelsValue[mode === "uniform" ? heading.dataset.face : mode] ?? ""
    if (label.textContent !== word) label.textContent = word
  }

  /**
   * The face a character at a place shows now, in multi, wave or random.
   *
   * @param {string} mode
   * @param {number} place
   * @returns {number}
   */
  #faceAt(mode, place) {
    const cycles = this.#cycles(Math.max(0, this.#elapsed - place * Math.max(this.staggerDelayValue, 0)))
    if (mode === "wave") return (place + cycles) % FACES.length
    if (mode === "random") return cycles > 0 ? scramble(cycles, place) : golden(place)
    return (golden(place) + cycles) % FACES.length
  }

  /**
   * Whole intervals in a span of time.
   *
   * @param {number} time
   * @returns {number}
   */
  #cycles(time) {
    return Math.floor(time / this.#interval())
  }

  /**
   * The interval, never below a millisecond.
   *
   * @returns {number}
   */
  #interval() {
    return Math.max(this.cycleIntervalValue, 1)
  }

  /**
   * The face uniform starts on, 0 to 4.
   *
   * @returns {number}
   */
  #defaultIndex() {
    const index = Math.round(this.defaultFontIndexValue) || 0
    return Math.min(Math.max(index, 0), FACES.length - 1)
  }

  /**
   * The isolated characters, single characters to sans or mono.
   *
   * @returns {Object<string, string>}
   */
  #isolated() {
    const isolated = {}
    for (const [char, face] of Object.entries(this.isolateValue ?? {})) {
      if (Array.from(char).length === 1 && ISOLATE_FACES.includes(face)) isolated[char] = face
    }
    return isolated
  }

  /**
   * The heading element, whatever its level.
   *
   * @returns {HTMLElement|null}
   */
  #heading() {
    return this.hasHeadingTarget ? this.headingTarget : null
  }

  /**
   * Gives the heading another element (h1 to h6) with the same
   * attributes and content, keeping focus on it.
   *
   * @param {string} level
   * @returns {void}
   */
  #retag(level) {
    const heading = this.#heading()
    if (!heading || !LEVELS.includes(level) || heading.localName === level) return
    const next = document.createElement(level)
    for (const { name, value } of heading.attributes) next.setAttribute(name, value)
    next.replaceChildren(...heading.childNodes)
    const focused = document.activeElement === heading
    heading.replaceWith(next)
    if (focused) next.focus({ preventScroll: true })
  }

  /**
   * Runs the steps when the heading runs and may move: it is on screen,
   * the tab is visible and motion is not reduced. Stops them otherwise,
   * keeping the time where it is.
   *
   * @returns {void}
   */
  #sync() {
    const run = this.#booted && this.#active && this.#visible && !document.hidden && !reducedMotion()
    if (run && this.#timer === null) {
      this.#timer = setInterval(() => this.#tick(), TICK)
    } else if (!run) {
      this.#halt()
    }
  }

  /**
   * Starts the steps over, so the first comes a whole step after now.
   *
   * @returns {void}
   */
  #restartTimer() {
    this.#halt()
    this.#sync()
  }

  /**
   * One step: the time moves on by 50 ms.
   *
   * @returns {void}
   */
  #tick() {
    this.#elapsed += TICK
    this.#paint()
  }

  /**
   * Stops the steps.
   *
   * @returns {void}
   */
  #halt() {
    if (this.#timer !== null) clearInterval(this.#timer)
    this.#timer = null
  }

  /**
   * A control naming this heading and one of its options moved: take its
   * setting, as a number, a switch or words as the option is.
   *
   * @param {Event} event
   * @returns {void}
   */
  #tune(event) {
    const id = this.element.id
    const control = id && event.target?.closest?.(`[${FOR}]`)
    if (!control || control.getAttribute(FOR) !== id) return
    const option = control.getAttribute(OPTION)
    if (ISOLATE_OPTIONS.includes(option)) {
      this.#isolateFromPage(option, reading(event))
      return
    }
    const name = OPTIONS[option]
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
      next = String(setting ?? "")
      if (name === "prefixFont" && next !== "none" && !FACES.includes(next)) return
      if (name === "headingLevel" && !LEVELS.includes(next)) return
    }
    if (next !== current) this[`${name}Value`] = next
  }

  /**
   * The isolate controls: the switch, the characters and the face build
   * the isolated characters together; the one that moved gives its new
   * setting, the others are read from the page.
   *
   * @param {string} option the control that moved
   * @param {*} setting its new setting
   * @returns {void}
   */
  #isolateFromPage(option, setting) {
    const read = (name) => (name === option ? setting : settingOf(this.#control(name)))
    const on = read("isolate")
    const characters = String(read("isolate_characters") ?? "")
    const face = ISOLATE_FACES.includes(read("isolate_font")) ? read("isolate_font") : "sans"
    const isolate = on === true || on === "true" ? Object.fromEntries(Array.from(characters).map((char) => [char, face])) : {}
    if (JSON.stringify(isolate) !== JSON.stringify(this.isolateValue)) this.isolateValue = isolate
  }

  /**
   * The control on the page naming this heading and an option.
   *
   * @param {string} option
   * @returns {Element|null}
   */
  #control(option) {
    const id = this.element.id
    if (!id) return null
    return document.querySelector(`[${FOR}="${CSS.escape(id)}"][${OPTION}="${option}"]:not(output)`)
  }

  /**
   * Shows each setting in the outputs naming it, and the mode in use on
   * the --mode buttons.
   *
   * @returns {void}
   */
  #reflectControls() {
    const id = this.element.id
    if (!id) return
    for (const output of document.querySelectorAll(`output[${FOR}="${CSS.escape(id)}"]`)) {
      const name = OPTIONS[output.getAttribute(OPTION)]
      if (!name) continue
      const shown = String(this[`${name}Value`])
      if (output.textContent !== shown) output.textContent = shown
    }
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(id)}"][command="--mode"]`)) {
      const pressed = String(button.value === this.modeValue)
      if (button.getAttribute("aria-pressed") !== pressed) button.setAttribute("aria-pressed", pressed)
    }
  }

  /**
   * A morph touched the heading: once its burst settles, draw again what
   * the controller writes (the characters, their faces, the state, the
   * label).
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (!this.#booted) return
      this.#build()
      this.#paint()
    })
  }
}
