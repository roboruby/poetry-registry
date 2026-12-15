// A stepper's current step, moved in the browser. The server renders every
// step's progress, the indicators of every form, the narrow form's summary
// entries and Previous and Next; this controller only rewrites what a move
// changes:
//
// - each step's progress (data-progress on the step and the parts that
//   paint it, aria-current="step" on the current one) and its button's
//   name, from the two names the server wrote ("..., completed" or not);
// - which summary entry shows, and whether Previous and Next can be used;
// - on a move of one step forward, which segments grow and in what order:
//   data-fill="leaving" on the step moved from and "arriving" on the step
//   moved to, which the stylesheet times (at once under reduced motion).
//
// A press on a step's button dispatches the cancelable
// community--astryx-component-stepper:step-click with { index } and moves
// there unless a listener cancels it. Previous and Next do the same for
// the nearest enabled step that way, or follow that step's link. A
// button's command "--step" (commandfor the stepper, its value the index)
// moves without dispatching, and so does a host writing the active step
// value. A press on a disabled step, or on Previous or Next with nowhere
// to go, does nothing, and their tooltip stays shut.
//
// A host's script changes a step by writing on its <li>
// data-astryx-component-stepper-status (accent, success, warning or
// error; removed for none), -indicator (auto, number, none, custom for
// the step's own glyph, or a glyph's name from the stepper's template)
// and -disabled. The controller watches those three and re-paints the
// step as the server would have drawn it: data-status, data-indicator and
// data-disabled on the step and the parts that paint them, the indicator's
// forms copied from the stepper's <template>, the status words, the
// button's names and aria-disabled, the "unavailable" word of a narrow
// step, the step's summary entry and Previous and Next. It dispatches
// nothing, as the original's Step takes new props without an event. A
// button's command "--status" or "--indicator", its value "<index>
// <value>", writes the same attributes; one written before the
// controller connects is painted on connect.
//
// Adapted from Astryx's Stepper and Step (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/Stepper/Stepper.tsx (the step it came from, the
// controls' adjacent enabled step) and Step.tsx (progress, the names, the
// connector fill, the indicator's forms and the status words) at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ROOT = '[data-slot="astryx-component-stepper"]'
const STEP = '[data-slot="astryx-component-stepper-step"]'
const TARGET = '[data-slot="astryx-component-stepper-target"]'
const ENTRY = '[data-slot="astryx-component-stepper-summary-entry"]'
const INDICATOR = '[data-slot="astryx-component-stepper-indicator"]'
const LABEL = '[data-slot="astryx-component-stepper-label"]'
const STATUS_TEXT = '[data-slot="astryx-component-stepper-status-text"]'
const NAME = '[data-slot="astryx-component-stepper-name"]'
const PARTS = ':scope > template[data-slot="astryx-component-stepper-parts"]'
const CONTROL = "[data-astryx-component-stepper-control]"
const TRIGGER = '[data-slot="tooltip-trigger"]'
const UNAVAILABLE = '[data-astryx-component-stepper-word="unavailable"]'

// The attributes a host writes on a step, and what each may hold.
const STATUS = "data-astryx-component-stepper-status"
const KIND = "data-astryx-component-stepper-indicator"
const DISABLED = "data-astryx-component-stepper-disabled"
const GLYPH = "data-astryx-component-stepper-glyph"
const STATUSES = [ "accent", "success", "warning", "error" ]
const GLYPHED = [ "success", "warning", "error" ]
const PRESETS = [ "auto", "number", "none" ]

export default class extends Controller {
  static values = { activeStep: Number }

  #active = 0
  #booted = false
  // An indicator's own glyph (a custom one the server drew), kept while
  // another form shows, so "custom" brings it back.
  #own = new WeakMap()

  /**
   * Reads the server's current step, holds a disabled control's tooltip
   * shut, paints a step a host changed before connect, and watches the
   * steps for the next change.
   */
  connect() {
    this.#active = this.activeStepValue
    const scope = scopeOf(this)
    for (const type of [ "pointermove", "focus" ]) {
      scope.listen(this.element, type, (event) => this.#quiet(event), { capture: true })
    }
    for (const step of this.#steps()) {
      if (this.#asked(step)) this.#paint(step)
    }
    const observer = new MutationObserver((records) => this.#changed(records))
    observer.observe(this.element, { subtree: true, attributeFilter: [ STATUS, KIND, DISABLED ] })
    scope.defer(() => observer.disconnect())
    this.#booted = true
  }

  /** Drops the listeners. */
  disconnect() {
    this.#booted = false
    teardown(this)
  }

  /**
   * A host or a morph wrote the active step: the steps show it, and
   * nothing is dispatched.
   *
   * @param {number} value
   */
  activeStepValueChanged(value) {
    if (!this.#booted || value === this.#active) return

    this.#move(value)
  }

  /**
   * click on the stepper: a step's button, or Previous or Next.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    if (!(event.target instanceof Element)) return

    const control = event.target.closest(CONTROL)
    if (control && this.#owns(control)) {
      if (control.getAttribute("aria-disabled") === "true") return

      const index = this.#adjacent(control.getAttribute("data-astryx-component-stepper-control") === "previous" ? -1 : 1)
      if (index !== null) this.#choose(index)
      return
    }

    const target = event.target.closest(TARGET)
    if (!target || !this.#owns(target)) return
    if (target.tagName === "A" && target.getAttribute("aria-disabled") === "true") event.preventDefault()
    if (target.tagName !== "BUTTON" || target.getAttribute("aria-disabled") === "true") return

    const step = target.closest(STEP)
    this.#request(Number(step.getAttribute("data-index")))
  }

  /**
   * A button's command, commandfor this stepper: "--step" moves to the
   * index in its value; "--status" and "--indicator" write the step's
   * attribute from a value "<index> <value>" ("2 error", "2 none"), and
   * the step shows it at once.
   *
   * @param {Event & { command: string, source: HTMLButtonElement | null }} event
   */
  command(event) {
    if (event.command === "--step") {
      const index = Number(event.source?.value)
      if (Number.isInteger(index)) this.#move(index)
      return
    }
    if (event.command !== "--status" && event.command !== "--indicator") return

    const [ at, value = "" ] = String(event.source?.value ?? "").trim().split(/\s+/)
    const step = Number.isInteger(Number(at)) ? this.#step(Number(at)) : undefined
    if (!step) return

    const status = event.command === "--status"
    const plain = status ? [ "", "none" ] : [ "", "auto" ]
    setAttr(step, status ? STATUS : KIND, plain.includes(value) ? null : value)
    this.#paint(step)
  }

  /**
   * Previous or Next chose a step: its link is followed, or its press is
   * asked for as a step's own would be.
   *
   * @param {number} index
   */
  #choose(index) {
    const target = this.#step(index)?.querySelector(`:scope > ${TARGET}, :scope > * > ${TARGET}`)
    if (target?.tagName === "A") {
      target.click()
      return
    }
    this.#request(index)
  }

  /**
   * Says which step was asked for, and moves there unless a listener
   * cancelled it.
   *
   * @param {number} index
   */
  #request(index) {
    const event = this.dispatch("step-click", { detail: { index }, cancelable: true })
    if (!event.defaultPrevented) this.#move(index)
  }

  /**
   * Makes `index` the current step: the fill's marks first, so a one-step
   * advance meets its timing in the same style change, then every step's
   * progress, names, the summary and the controls.
   *
   * @param {number} index
   */
  #move(index) {
    const previous = this.#active
    if (index === previous) return

    this.#active = index
    if (this.activeStepValue !== index) this.activeStepValue = index

    const steps = this.#steps()
    for (const step of steps) step.removeAttribute("data-fill")
    if (index === previous + 1) {
      this.#step(previous)?.setAttribute("data-fill", "leaving")
      this.#step(index)?.setAttribute("data-fill", "arriving")
    }

    for (const step of steps) this.#show(step, index)
    for (const entry of this.#all(ENTRY)) entry.hidden = Number(entry.getAttribute("data-index")) !== index
    this.#controls()
  }

  /** Previous and Next, aria-disabled when no enabled step lies that way. */
  #controls() {
    for (const control of this.#all(CONTROL)) {
      const way = control.getAttribute("data-astryx-component-stepper-control") === "previous" ? -1 : 1
      this.#flag(control, "aria-disabled", this.#adjacent(way) === null)
    }
  }

  // --- a step a host changed ------------------------------------------------

  /**
   * The steps whose status, indicator or disabled attribute changed, each
   * painted once.
   *
   * @param {MutationRecord[]} records
   */
  #changed(records) {
    const steps = new Set()
    for (const record of records) {
      const step = record.target
      if (step instanceof Element && step.matches(STEP) && this.#owns(step)) steps.add(step)
    }
    for (const step of steps) this.#paint(step)
  }

  /**
   * Whether a step carries an attribute a host wrote that is not painted
   * yet, as a page that set one before the controller connected.
   *
   * @param {HTMLElement} step
   * @returns {boolean}
   */
  #asked(step) {
    if (step.hasAttribute(STATUS) && step.getAttribute(STATUS) !== (step.getAttribute("data-status") ?? "")) return true
    if (step.hasAttribute(DISABLED) !== step.hasAttribute("data-disabled")) return step.hasAttribute(DISABLED)
    if (!step.hasAttribute(KIND)) return false

    const indicator = this.#parts(step, INDICATOR)[0]
    const drawn = indicator ? this.#drawn(indicator) : step.getAttribute("data-indicator")
    return this.#kind(step) !== drawn.replace(/^auto:.*/, "auto")
  }

  /**
   * Paints one step from its three attributes: its status, its indicator
   * and whether it is disabled, on the step and on its summary entry.
   *
   * @param {HTMLElement} step
   */
  #paint(step) {
    const status = STATUSES.includes(step.getAttribute(STATUS)) ? step.getAttribute(STATUS) : ""
    const disabled = step.hasAttribute(DISABLED)
    const kind = this.#kind(step)
    const index = Number(step.getAttribute("data-index"))
    const entry = this.#all(ENTRY).find((each) => Number(each.getAttribute("data-index")) === index)

    setAttr(step, "data-status", status || null)
    setAttr(step, "data-indicator", PRESETS.includes(kind) ? kind : "custom")
    setAttr(step, "data-disabled", disabled ? "" : null)
    for (const scope of [ step, entry ]) {
      if (!scope) continue

      const progress = scope === step ? step.getAttribute("data-progress") : "in-progress"
      // The forms first: what an indicator shows is read off its status.
      for (const indicator of this.#parts(scope, INDICATOR)) this.#look(indicator, kind, status, index)
      for (const part of this.#parts(scope, `${INDICATOR}, ${LABEL}`)) {
        setAttr(part, "data-status", status || null)
        setAttr(part, "data-disabled", disabled ? "" : null)
      }
      for (const text of this.#parts(scope, STATUS_TEXT)) {
        setText(text, this.#word(status === "error" || status === "warning" ? status : "completed"))
        setAttr(text, "data-progress", status === "" || status === "accent" ? progress : null)
      }
    }

    for (const target of this.#parts(step, TARGET)) {
      if (!target.hasAttribute("data-name")) continue

      setAttr(target, "data-name", this.#name(step, status, false))
      setAttr(target, "data-completed-name", this.#name(step, status, true))
      setAttr(target, "aria-label", target.getAttribute(step.getAttribute("data-progress") === "completed" ? "data-completed-name" : "data-name"))
      setAttr(target, "aria-disabled", disabled ? "true" : null)
    }
    for (const name of this.#parts(step, NAME)) this.#unavailable(name, disabled)
    this.#controls()
  }

  /**
   * The indicator a step asks for: a preset, its own glyph, or a glyph the
   * template holds; anything else, and "custom" with no glyph of its own,
   * is auto.
   *
   * @param {HTMLElement} step
   * @returns {string}
   */
  #kind(step) {
    const asked = step.getAttribute(KIND) || "auto"
    if (PRESETS.includes(asked)) return asked
    if (asked === "custom") {
      const indicator = this.#parts(step, INDICATOR)[0]
      return indicator && (this.#own.has(indicator) || this.#drawn(indicator) === "custom") ? "custom" : "auto"
    }
    return this.#template()?.content.querySelector(`[${GLYPH}="${CSS.escape(asked)}"]`) ? asked : "auto"
  }

  /**
   * What an indicator shows now, read from its own attributes: a preset
   * ("auto:error" while auto draws a status glyph), "custom" for the
   * step's own glyph, or a template glyph's name.
   *
   * @param {HTMLElement} indicator
   * @returns {string}
   */
  #drawn(indicator) {
    const kind = indicator.getAttribute("data-indicator") ?? "auto"
    if (kind === "custom") return indicator.getAttribute(GLYPH) ?? "custom"
    const status = indicator.getAttribute("data-status")
    return kind === "auto" && GLYPHED.includes(status) ? `auto:${status}` : kind
  }

  /**
   * One indicator's attributes and forms: its children are copied from the
   * template only when what it shows changes.
   *
   * @param {HTMLElement} indicator
   * @param {string} kind
   * @param {string} status
   * @param {number} index
   */
  #look(indicator, kind, status, index) {
    const wanted = kind === "auto" && GLYPHED.includes(status) ? `auto:${status}` : kind
    const drawn = this.#drawn(indicator)
    if (drawn === "custom" && !this.#own.has(indicator)) this.#own.set(indicator, Array.from(indicator.childNodes))

    setAttr(indicator, "data-indicator", PRESETS.includes(kind) ? kind : "custom")
    setAttr(indicator, GLYPH, PRESETS.includes(kind) || kind === "custom" ? null : kind)
    if (indicator.hidden !== (kind === "none")) indicator.hidden = kind === "none"
    if (wanted === drawn || kind === "none") return

    const number = () => {
      const form = this.#form("number")
      if (form) form.textContent = String(index + 1)
      return form
    }
    let forms
    if (kind === "custom") forms = this.#own.get(indicator) ?? []
    else if (kind === "number") forms = [ number() ]
    else if (kind === "auto") {
      forms = GLYPHED.includes(status) ? [ this.#form(status), this.#form("current") ] : [ this.#form("check"), number(), this.#form("current") ]
    } else {
      forms = Array.from(this.#template()?.content.querySelector(`[${GLYPH}="${CSS.escape(kind)}"]`)?.childNodes ?? [], (node) => node.cloneNode(true))
    }
    indicator.replaceChildren(...forms.filter(Boolean))
  }

  /**
   * Adds or takes away the "unavailable" a narrow step's name ends with.
   *
   * @param {HTMLElement} name
   * @param {boolean} disabled
   */
  #unavailable(name, disabled) {
    const word = name.querySelector(UNAVAILABLE)
    if (disabled && !word) {
      const entry = this.#template()?.content.querySelector('[data-astryx-component-stepper-part="unavailable"]')
      if (entry) name.append(...Array.from(entry.childNodes, (node) => node.cloneNode(true)))
    } else if (!disabled && word) {
      const space = word.previousSibling
      if (space?.nodeType === Node.TEXT_NODE && space.textContent.trim() === "") space.remove()
      word.remove()
    }
  }

  /**
   * A button's name: "Go to step 3: Payment", with the status word a
   * screen reader hears, from the formats the template holds.
   *
   * @param {HTMLElement} step
   * @param {string} status
   * @param {boolean} completed
   * @returns {string}
   */
  #name(step, status, completed) {
    const word = status === "error" || status === "warning" ? this.#word(status) : status === "success" || completed ? this.#word("completed") : null
    const values = { step_number: Number(step.getAttribute("data-index")) + 1, label: this.#parts(step, LABEL)[0]?.textContent ?? "", status: word }
    return fill(this.#part(word ? "go-to-step-with-status" : "go-to-step")?.textContent ?? "", values)
  }

  /**
   * A status word: completed, warning or error.
   *
   * @param {string} key
   * @returns {string}
   */
  #word(key) {
    return this.#part(`word-${key}`)?.textContent ?? key
  }

  /**
   * A copy of one indicator form from the template.
   *
   * @param {string} name
   * @returns {Element | null}
   */
  #form(name) {
    return this.#part(name)?.firstElementChild?.cloneNode(true) ?? null
  }

  /**
   * One entry of the template.
   *
   * @param {string} name
   * @returns {Element | null}
   */
  #part(name) {
    return this.#template()?.content.querySelector(`[data-astryx-component-stepper-part="${name}"]`) ?? null
  }

  /** @returns {HTMLTemplateElement | null} this stepper's template of glyphs and words. */
  #template() {
    return this.element.querySelector(PARTS)
  }

  /**
   * The parts of a step, or of its summary entry, that match `selector`,
   * not those of a stepper nested in its content.
   *
   * @param {HTMLElement} scope
   * @param {string} selector
   * @returns {HTMLElement[]}
   */
  #parts(scope, selector) {
    return Array.from(scope.querySelectorAll(selector)).filter((element) => element.closest(`${STEP}, ${ENTRY}`) === scope)
  }

  /**
   * One step's progress against the current one, on the step and on every
   * part of it that paints its progress, with its button's name.
   *
   * @param {HTMLElement} step
   * @param {number} active
   */
  #show(step, active) {
    const at = Number(step.getAttribute("data-index"))
    const progress = at === active ? "in-progress" : at < active ? "completed" : "not-started"
    if (step.getAttribute("data-progress") !== progress) step.setAttribute("data-progress", progress)
    for (const part of step.querySelectorAll("[data-progress]")) {
      if (part.closest(STEP) === step && part.getAttribute("data-progress") !== progress) part.setAttribute("data-progress", progress)
    }
    if (progress === "in-progress") step.setAttribute("aria-current", "step")
    else step.removeAttribute("aria-current")

    for (const target of step.querySelectorAll(TARGET)) {
      if (target.closest(STEP) !== step || !target.hasAttribute("data-name")) continue

      const name = target.getAttribute(progress === "completed" ? "data-completed-name" : "data-name")
      if (target.getAttribute("aria-label") !== name) target.setAttribute("aria-label", name)
    }
  }

  /**
   * The nearest enabled step before (-1) or after (1) the current one.
   *
   * @param {number} way
   * @returns {number | null}
   */
  #adjacent(way) {
    let found = null
    for (const step of this.#steps()) {
      if (step.hasAttribute("data-disabled")) continue

      const at = Number(step.getAttribute("data-index"))
      if (way < 0 ? at < this.#active && (found === null || at > found) : at > this.#active && (found === null || at < found)) {
        found = at
      }
    }
    return found
  }

  /**
   * Holds a disabled control's tooltip shut: its pointer moves and focus
   * never reach the tooltip.
   *
   * @param {Event} event
   */
  #quiet(event) {
    const trigger = event.target instanceof Element ? event.target.closest(TRIGGER) : null
    if (trigger && trigger.getAttribute("aria-disabled") === "true" && this.#owns(trigger)) event.stopPropagation()
  }

  /**
   * Sets or removes a "true" attribute, writing only on a change.
   *
   * @param {Element} element
   * @param {string} name
   * @param {boolean} on
   */
  #flag(element, name, on) {
    if (on && element.getAttribute(name) !== "true") element.setAttribute(name, "true")
    else if (!on && element.hasAttribute(name)) element.removeAttribute(name)
  }

  /** @returns {HTMLElement[]} this stepper's steps. */
  #steps() {
    return this.#all(STEP)
  }

  /**
   * This stepper's step at `index`.
   *
   * @param {number} index
   * @returns {HTMLElement | undefined}
   */
  #step(index) {
    return this.#steps().find((step) => Number(step.getAttribute("data-index")) === index)
  }

  /**
   * This stepper's elements matching `selector`, not a nested stepper's.
   *
   * @param {string} selector
   * @returns {HTMLElement[]}
   */
  #all(selector) {
    return Array.from(this.element.querySelectorAll(selector)).filter((element) => this.#owns(element))
  }

  /**
   * Whether an element belongs to this stepper and not to one inside it.
   *
   * @param {Element} element
   * @returns {boolean}
   */
  #owns(element) {
    return element.closest(ROOT) === this.element
  }
}

/**
 * Sets an attribute, or removes it for null, writing only on a change.
 *
 * @param {Element} element
 * @param {string} name
 * @param {string | null} value
 */
function setAttr(element, name, value) {
  if (value === null) {
    if (element.hasAttribute(name)) element.removeAttribute(name)
  } else if (element.getAttribute(name) !== value) {
    element.setAttribute(name, value)
  }
}

/**
 * Sets an element's text, writing only on a change.
 *
 * @param {Element} element
 * @param {string} text
 */
function setText(element, text) {
  if (element.textContent !== text) element.textContent = text
}

/**
 * A format's %{key} places filled from `values`.
 *
 * @param {string} format
 * @param {Object} values
 * @returns {string}
 */
function fill(format, values) {
  return format.replace(/%\{(\w+)\}/g, (_, key) => String(values[key] ?? ""))
}
