// Pixel heading, whole word: the heading wears one of five pixel faces and
// changes it while it is hovered or focused. The server renders the resting
// face; this moves it.
//
//   swap   (hover_font set)  hover or focus shows the hover face, leaving or
//          blurring returns to the resting face
//   cycle  (hover_font unset) hovering steps one face every cycle interval,
//          the first one interval after entering, from the current face;
//          leaving stops and the face stays; focus marks the heading active
//          without starting the steps; Enter or Space steps once
//
// disable_hover ignores hover, focus and the keys; disable_cycling keeps
// swapping but stops the timer and the key step. The label names the face
// and is seen while the heading is active. The timer holds still under
// reduced motion (the visitor's setting, or data-motion on <html>, as
// Poetry's motion policy reads it), off screen and in a hidden tab; a swap
// is not motion and still happens. A new face dispatches change with
// { index, face }.
//
// A control anywhere on the page tunes the heading when it names it
// (data-cult-ui-pixel-heading-word-for: its id) and an option
// (data-cult-ui-pixel-heading-word-option: text, initial_font, hover_font and
// the rest). An <output> naming the same pair shows the setting. A button
// with commandfor: the heading's id and command "--initial" (value: a face)
// or "--hover" (value: a face, or cycle) sets the resting face or the hover
// behavior, and wears aria-pressed for the one in use.
//
// Adapted from cult-ui's pixel-heading-word (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
const FACES = ["square", "grid", "circle", "triangle", "line"]
const LEVELS = ["h1", "h2", "h3", "h4", "h5", "h6"]
const FOR = "data-cult-ui-pixel-heading-word-for"
const OPTION = "data-cult-ui-pixel-heading-word-option"
// Each option a control may name (the helper's), with its value's name.
const OPTIONS = {
  text: "text",
  initial_font: "initialFont",
  default_font_index: "defaultFontIndex",
  hover_font: "hoverFont",
  cycle_interval: "cycleInterval",
  show_label: "showLabel",
  disable_hover: "disableHover",
  disable_cycling: "disableCycling",
  heading_level: "headingLevel"
}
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

export default class extends Controller {
  static targets = ["heading", "label"]
  static events = ["change"]

  static values = {
    // The heading's words.
    text: { type: String, default: "" },
    // The resting face's name, else the index below.
    initialFont: { type: String, default: "" },
    defaultFontIndex: { type: Number, default: 0 },
    // The hover face's name: swap mode; empty is cycle mode.
    hoverFont: { type: String, default: "" },
    // Milliseconds between faces while hovering in cycle mode.
    cycleInterval: { type: Number, default: 300 },
    // Shows the label under the heading.
    showLabel: { type: Boolean, default: false },
    disableHover: { type: Boolean, default: false },
    disableCycling: { type: Boolean, default: false },
    // The heading's element, h1 to h6.
    headingLevel: { type: String, default: "h1" },
    // The label's words for each face, from the server.
    labels: { type: Object, default: {} }
  }

  #booted = false
  #index = 0
  #active = false
  #cycling = false
  #visible = false
  #timer = null
  #restoreQueued = false

  connect() {
    this.#visible = false
    this.#index = this.#restIndex()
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
    this.#paint()
    this.#reflectControls()
  }

  disconnect() {
    this.#booted = false
    this.#halt()
    teardown(this)
  }

  // Pointer enters: the hover face, or the timer in cycle mode.
  start() {
    if (this.disableHoverValue) return
    if (this.#swapping()) {
      this.#show(true, this.#hoverIndex())
    } else if (!this.disableCyclingValue) {
      this.#active = true
      this.#cycling = true
      this.#restartTimer()
      this.#paint()
    }
  }

  // Pointer leaves: back to the resting face, or the timer stops where it is.
  stop() {
    if (this.disableHoverValue) return
    if (this.#swapping()) {
      this.#show(false, this.#restIndex())
    } else {
      this.#active = false
      this.#cycling = false
      this.#halt()
      this.#paint()
    }
  }

  // Focus: the hover face, or only marked active in cycle mode.
  activate() {
    if (this.disableHoverValue) return
    if (this.#swapping()) this.#show(true, this.#hoverIndex())
    else this.#show(true, this.#index)
  }

  deactivate() {
    if (this.disableHoverValue) return
    if (this.#swapping()) this.#show(false, this.#restIndex())
    else this.#show(false, this.#index)
  }

  // Enter or Space: one face on, in cycle mode.
  step(event) {
    if (this.disableHoverValue || this.disableCyclingValue) return
    if (event.key !== "Enter" && event.key !== " ") return
    event.preventDefault()
    if (!this.#swapping()) this.#show(this.#active, (this.#index + 1) % FACES.length)
  }

  // A button's command (commandfor this element): --initial with a face as
  // its value, or --hover with a face or cycle.
  command(event) {
    const value = event.source?.value
    if (event.command === "--initial" && FACES.includes(value)) {
      this.initialFontValue = value
      this.#reflectControls()
    } else if (event.command === "--hover" && (value === "cycle" || FACES.includes(value))) {
      this.hoverFontValue = value === "cycle" ? "" : value
    }
  }

  textValueChanged() {
    if (!this.#booted) return
    const heading = this.#heading()
    if (heading && heading.textContent !== this.textValue) heading.textContent = this.textValue
  }

  initialFontValueChanged() { this.#restarted() }
  defaultFontIndexValueChanged() { this.#restarted() }
  hoverFontValueChanged() { this.#restarted() }

  cycleIntervalValueChanged() {
    if (this.#booted && this.#cycling) this.#restartTimer()
  }

  showLabelValueChanged() { this.#tuned() }
  disableHoverValueChanged() { this.#tuned() }
  disableCyclingValueChanged() { this.#tuned() }

  headingLevelValueChanged(level) {
    if (!this.#booted) return
    this.#retag(level)
    this.#reflectControls()
  }

  /**
   * The resting face or the mode changed: back to rest, idle.
   *
   * @returns {void}
   */
  #restarted() {
    if (!this.#booted) return
    this.#active = false
    this.#cycling = false
    this.#halt()
    this.#index = this.#restIndex()
    this.#paint()
    this.#reflectControls()
  }

  /**
   * A setting that only shows changed.
   *
   * @returns {void}
   */
  #tuned() {
    if (!this.#booted) return
    this.#paint()
    this.#reflectControls()
  }

  /**
   * Marks the heading active or idle and moves it to a face.
   *
   * @param {boolean} active
   * @param {number} index
   * @returns {void}
   */
  #show(active, index) {
    this.#active = active
    this.#index = index
    this.#paint()
  }

  /**
   * Shows the face, the state and the label, writing only what differs, and
   * dispatches change when the face is a new one.
   *
   * @returns {void}
   */
  #paint() {
    const heading = this.#heading()
    if (!heading) return
    const face = FACES[this.#index]
    const changed = heading.dataset.face !== face
    if (changed) heading.dataset.face = face
    const state = this.#active ? "active" : "idle"
    if (heading.dataset.state !== state) heading.dataset.state = state
    if (changed && this.#booted) this.dispatch("change", { detail: { index: this.#index, face } })

    if (!this.hasLabelTarget) return
    const label = this.labelTarget
    if (label.hidden !== !this.showLabelValue) label.hidden = !this.showLabelValue
    const word = this.labelsValue[face] ?? face
    if (label.textContent !== word) label.textContent = word
  }

  /**
   * Whether the heading swaps to a hover face rather than cycling.
   *
   * @returns {boolean}
   */
  #swapping() {
    return FACES.includes(this.hoverFontValue)
  }

  /**
   * The hover face's index.
   *
   * @returns {number}
   */
  #hoverIndex() {
    return FACES.indexOf(this.hoverFontValue)
  }

  /**
   * The resting face's index: initial font, else the default index.
   *
   * @returns {number}
   */
  #restIndex() {
    const named = FACES.indexOf(this.initialFontValue)
    if (named >= 0) return named
    const index = Math.round(this.defaultFontIndexValue) || 0
    return Math.min(Math.max(index, 0), FACES.length - 1)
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
   * The heading element, whatever its level.
   *
   * @returns {HTMLElement|null}
   */
  #heading() {
    return this.hasHeadingTarget ? this.headingTarget : null
  }

  /**
   * Runs the timer when the heading is cycling and may move: it is on
   * screen, the tab is visible and motion is not reduced. Stops it
   * otherwise.
   *
   * @returns {void}
   */
  #sync() {
    const run = this.#booted && this.#cycling && this.#visible && !document.hidden && !reducedMotion()
    if (run && this.#timer === null) {
      this.#timer = setInterval(() => this.#tick(), Math.max(this.cycleIntervalValue, 1))
    } else if (!run) {
      this.#halt()
    }
  }

  /**
   * Starts the timer over, so the first step comes a whole interval from now.
   *
   * @returns {void}
   */
  #restartTimer() {
    this.#halt()
    this.#sync()
  }

  /**
   * One step: the next face.
   *
   * @returns {void}
   */
  #tick() {
    this.#index = (this.#index + 1) % FACES.length
    this.#paint()
  }

  /**
   * Stops the timer.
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
      next = String(setting ?? "")
      if (name === "headingLevel" && !LEVELS.includes(next)) return
      if ((name === "initialFont" || name === "hoverFont") && next !== "" && !FACES.includes(next)) return
    }
    if (next !== current) this[`${name}Value`] = next
  }

  /**
   * Shows each setting in the outputs naming it, and the face or behavior
   * in use on the --initial and --hover buttons.
   *
   * @returns {void}
   */
  #reflectControls() {
    const id = this.element.id
    if (!id) return
    const escaped = CSS.escape(id)
    for (const output of document.querySelectorAll(`output[${FOR}="${escaped}"]`)) {
      const name = OPTIONS[output.getAttribute(OPTION)]
      if (!name) continue
      const shown = String(this[`${name}Value`])
      if (output.textContent !== shown) output.textContent = shown
    }
    const rest = FACES[this.#restIndex()]
    const hover = this.#swapping() ? this.hoverFontValue : "cycle"
    for (const [command, current] of [["--initial", rest], ["--hover", hover]]) {
      for (const button of document.querySelectorAll(`[commandfor="${escaped}"][command="${command}"]`)) {
        const pressed = String(button.value === current)
        if (button.getAttribute("aria-pressed") !== pressed) button.setAttribute("aria-pressed", pressed)
      }
    }
  }

  /**
   * A morph touched the heading: once its burst settles, draw again what
   * the controller writes (the words, the face, the state, the label).
   *
   * @returns {void}
   */
  #queueRestore() {
    if (this.#restoreQueued) return
    this.#restoreQueued = true
    queueMicrotask(() => {
      this.#restoreQueued = false
      if (!this.#booted) return
      const heading = this.#heading()
      if (heading && heading.textContent !== this.textValue) heading.textContent = this.textValue
      this.#paint()
    })
  }
}
