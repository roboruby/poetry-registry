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
// Adapted from Astryx's Stepper and Step (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/Stepper/Stepper.tsx (the step it came from, the
// controls' adjacent enabled step) and Step.tsx (progress, the names and
// the connector fill) at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ROOT = '[data-slot="astryx-component-stepper"]'
const STEP = '[data-slot="astryx-component-stepper-step"]'
const TARGET = '[data-slot="astryx-component-stepper-target"]'
const ENTRY = '[data-slot="astryx-component-stepper-summary-entry"]'
const CONTROL = "[data-astryx-component-stepper-control]"
const TRIGGER = '[data-slot="tooltip-trigger"]'

export default class extends Controller {
  static values = { activeStep: Number }

  #active = 0
  #booted = false

  /** Reads the server's current step and holds a disabled control's tooltip shut. */
  connect() {
    this.#active = this.activeStepValue
    const scope = scopeOf(this)
    for (const type of [ "pointermove", "focus" ]) {
      scope.listen(this.element, type, (event) => this.#quiet(event), { capture: true })
    }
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
    if (!target || target.tagName !== "BUTTON" || !this.#owns(target)) return
    if (target.getAttribute("aria-disabled") === "true") return

    const step = target.closest(STEP)
    this.#request(Number(step.getAttribute("data-index")))
  }

  /**
   * A button's command, commandfor this stepper: "--step" moves to the
   * index in its value.
   *
   * @param {Event & { command: string, source: HTMLButtonElement | null }} event
   */
  command(event) {
    if (event.command !== "--step") return

    const index = Number(event.source?.value)
    if (Number.isInteger(index)) this.#move(index)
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
    for (const control of this.#all(CONTROL)) {
      const way = control.getAttribute("data-astryx-component-stepper-control") === "previous" ? -1 : 1
      this.#flag(control, "aria-disabled", this.#adjacent(way) === null)
    }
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
