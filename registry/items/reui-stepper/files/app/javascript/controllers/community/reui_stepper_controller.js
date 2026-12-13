// Stepper: steps as tabs over the current step's panel. The server renders
// the current step (the value) and every step's state; this controller
// only rewrites what a new value changes: data-state on the nav, the
// panel, each item and its trigger, indicator, separator, title and
// description (completed before the value or when marked, active on it,
// inactive after it), data-loading on a loading item while it is current,
// aria-selected and the Tab stop on the tabs, and which panel shows.
//
// A click, Enter or Space on a tab makes its step current. The arrows move
// focus along the tabs, wrapping and passing over disabled ones, and Home
// and End go to the first and last; focus alone chooses nothing. A
// button's command "--next" or "--previous" (commandfor: the stepper's
// id) moves it by one step, and such a button is disabled where there is
// no step to move to. Each of these is a person's pick and dispatches
// change with { value } when the step changes. A value written by a
// script or a morph repaints with no event. An element naming the stepper
// (data-reui-stepper-for: its id) shows the current step.
//
// Adapted from ReUI's stepper (MIT, Copyright (c) 2025 Keenthemes Inc),
// https://github.com/keenthemes/reui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ITEM = '[data-slot="reui-stepper-item"]'
const PARTS = [ "trigger", "indicator", "separator", "title", "description" ]
  .map((part) => `[data-slot="reui-stepper-${part}"]`).join(", ")
const FOR = "data-reui-stepper-for"

export default class extends Controller {
  static targets = [ "nav", "item", "trigger", "panel", "content" ]
  static events = [ "change" ]

  static values = {
    // The current step, by its item's step number.
    value: Number
  }

  #booted = false
  #morphing = false

  connect() {
    scopeOf(this).listen(this.element, "turbo:morph-element", () => this.#morphed())
    this.#booted = true
    this.#reflect()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  // A script or a morph wrote the value: show it, and say nothing.
  valueValueChanged() {
    if (this.#booted) this.#reflect()
  }

  // A click on a tab (Enter and Space on a focused tab click it too).
  pick(event) {
    const trigger = event.currentTarget
    const item = trigger.closest(ITEM)
    if (!item || trigger.disabled) return
    this.#choose(this.#stepOf(item))
  }

  // The arrows move focus to the next or previous tab that can take it,
  // wrapping; Home and End to the first and last.
  navigate(event) {
    const triggers = this.triggerTargets
    const from = triggers.indexOf(event.currentTarget)
    if (from === -1) return
    let next
    switch (event.key) {
      case "ArrowRight":
      case "ArrowDown":
        next = this.#along(triggers, from, 1)
        break
      case "ArrowLeft":
      case "ArrowUp":
        next = this.#along(triggers, from, -1)
        break
      case "Home":
        next = triggers.find((trigger) => !trigger.disabled)
        break
      case "End":
        next = triggers.findLast((trigger) => !trigger.disabled)
        break
      default:
        return
    }
    event.preventDefault()
    next?.focus()
  }

  // A button's command, commandfor this stepper: --next or --previous.
  command(event) {
    const next = this.#after(event.command)
    if (next !== null) this.#choose(next)
  }

  // A person's pick: make it current and say so when it changed.
  #choose(step) {
    if (step === this.valueValue) return
    this.valueValue = step
    this.#reflect()
    this.dispatch("change", { detail: { value: step } })
  }

  // Where a command would take the stepper; null for another command or
  // past the first or last step.
  #after(command) {
    const steps = this.itemTargets.map((item) => this.#stepOf(item))
    if (!steps.length) return null
    let next
    if (command === "--next") next = this.valueValue + 1
    else if (command === "--previous") next = this.valueValue - 1
    else return null
    return next < Math.min(...steps) || next > Math.max(...steps) ? null : next
  }

  // Every state the value decides, written where it changed.
  #reflect() {
    const current = this.valueValue
    const value = String(current)
    for (const element of [ ...this.navTargets, ...this.panelTargets ]) this.#write(element, "data-state", value)
    for (const item of this.itemTargets) {
      const step = this.#stepOf(item)
      const state = item.hasAttribute("data-reui-stepper-completed") || step < current
        ? "completed"
        : step === current ? "active" : "inactive"
      const loading = item.hasAttribute("data-reui-stepper-loading") && step === current
      this.#write(item, "data-state", state)
      this.#write(item, "data-loading", loading ? "true" : null)
      for (const part of item.querySelectorAll(PARTS)) {
        if (part.closest(ITEM) !== item) continue
        this.#write(part, "data-state", state)
        if (part.dataset.slot === "reui-stepper-trigger") {
          this.#write(part, "aria-selected", String(step === current))
          this.#write(part, "tabindex", step === current ? "0" : "-1")
          this.#write(part, "data-loading", String(loading))
        } else if (part.dataset.slot === "reui-stepper-indicator") {
          this.#write(part, "data-loading", loading ? "" : null)
        }
      }
    }
    for (const content of this.contentTargets) {
      this.#write(content, "data-state", value)
      const shown = Number(content.dataset.step) === current
      if (content.hidden === shown) content.hidden = !shown
    }
    this.#unlink()
    this.#guard()
    this.#publish(value)
  }

  // A tab whose step has no panel on the page names none.
  #unlink() {
    for (const trigger of this.triggerTargets) {
      const id = trigger.getAttribute("aria-controls")
      if (id && !document.getElementById(id)) trigger.removeAttribute("aria-controls")
    }
  }

  // Disables each command button that has no step to move to.
  #guard() {
    const id = this.element.id
    if (!id) return
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(id)}"]`)) {
      const command = button.getAttribute("command")
      if (command !== "--next" && command !== "--previous") continue
      const blocked = this.#after(command) === null
      if (button.disabled !== blocked) button.disabled = blocked
    }
  }

  // Shows the current step in every element that names this stepper.
  #publish(value) {
    const id = this.element.id
    if (!id) return
    for (const output of document.querySelectorAll(`[${FOR}="${CSS.escape(id)}"]`)) {
      if ("value" in output && output.tagName !== "OUTPUT") {
        if (output.value !== value) output.value = value
      } else if (output.textContent !== value) {
        output.textContent = value
      }
    }
  }

  // A morph puts the server's attributes back on every element it keeps:
  // once it is done, show the value again.
  #morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (this.#booted) this.#reflect()
    })
  }

  // The next tab from one that can take focus, a step at a time, wrapping.
  #along(triggers, from, direction) {
    const count = triggers.length
    for (let offset = 1; offset < count; offset++) {
      const candidate = triggers[(((from + direction * offset) % count) + count) % count]
      if (!candidate.disabled) return candidate
    }
    return null
  }

  // Sets an attribute only when it differs; null removes it.
  #write(element, name, text) {
    if (text === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== text) {
      element.setAttribute(name, text)
    }
  }

  #stepOf(item) {
    return Number(item.dataset.step)
  }
}
