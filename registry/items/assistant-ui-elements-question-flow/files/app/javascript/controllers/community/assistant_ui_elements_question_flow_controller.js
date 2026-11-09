// The question flow in the browser. Every step is on the page, the hidden
// ones carrying `hidden`; this controller steps between them. It listens for
// submit on the flow root in the capture phase, so it runs before the
// composed option list's own submit action on the form. On a step before the
// last it takes the submit over: it stops it (the list never locks or shows
// pending), keeps the answer in the step's markup (a single pick becomes the
// selected row; a multiple selection already is), and shows the next step.
// On the last step it writes every step's answer into that form as hidden
// answers[<step_id>][] inputs and lets the submit go on to the list (pending,
// lock) and Turbo; Back stays disabled until a failed submission reopens it.
// On every step change focus moves to the step's first enabled button.
//
// Receipt focus: remembers the element focused inside the flow, and when the
// server swaps the open flow for the receipt (a Turbo Stream replace by the
// root's id, a morph or any DOM replacement) while focus has fallen to the
// body, focuses the receipt root without scrolling.
//
// Adapted from @assistant-ui/elements-question-flow and
// @assistant-ui/elements-receipt-focus (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-question-flow"
const STEP = `[data-slot="${SLOT}-step"]`
const COUNTER = `[data-slot="${SLOT}-counter"]`
const BACK = `[data-slot="${SLOT}-back"]`
const PROGRESS = `[data-slot="${SLOT}-progress"]`
const FILL = `[data-slot="${SLOT}-progress-fill"]`
const OPTION = '[data-slot="assistant-ui-elements-option-list-option"]'
const FIRST = 'button:not([disabled]):not([aria-disabled="true"])'
const MARK = "data-assistant-ui-elements-question-flow-answer"
const pendingFocus = new Set()

export default class extends Controller {
  connect() {
    this.focused = null
    this.completing = false
    this.onSubmit = (event) => this.#submit(event)
    this.onFocusIn = (event) => { this.focused = event.target }
    // Chrome fires focusout while it removes the focused node, still connected:
    // decide once the removal has settled (the observer runs first).
    this.onFocusOut = (event) => {
      const target = event.target
      setTimeout(() => {
        if (this.focused === target && target.isConnected && !this.element.contains(document.activeElement)) this.focused = null
      }, 0)
    }
    this.element.addEventListener("submit", this.onSubmit, true)
    this.element.addEventListener("focusin", this.onFocusIn, true)
    this.element.addEventListener("focusout", this.onFocusOut, true)
    this.observer = new MutationObserver(() => this.settle())
    this.observer.observe(this.element, { childList: true, subtree: true })
    if (this.element.id && pendingFocus.delete(this.element.id) && this.#focusFell()) this.#focusReceipt()
  }

  disconnect() {
    this.observer?.disconnect()
    this.element.removeEventListener("submit", this.onSubmit, true)
    this.element.removeEventListener("focusin", this.onFocusIn, true)
    this.element.removeEventListener("focusout", this.onFocusOut, true)
    if (this.element.id && this.focused && this.element.contains(this.focused)) pendingFocus.add(this.element.id)
    this.focused = null
  }

  // A morph puts back the server's markup, which is the truth: the step it
  // shows and an enabled Back.
  morphed() {
    if (this.morphQueued) return
    this.morphQueued = true
    queueMicrotask(() => {
      this.morphQueued = false
      this.completing = false
      this.#reflect(this.#index())
      this.settle()
    })
  }

  settle() {
    const focused = this.focused
    if (!focused || focused.isConnected) return
    this.focused = null
    if (this.#focusFell()) this.#focusReceipt()
  }

  back() {
    if (this.completing) return
    const index = this.#index()
    if (index > 0) this.#go(index - 1)
  }

  // A submission the server refused, or that never reached it, reopens Back.
  ended(event) {
    if (!this.completing || event.detail?.success !== false) return
    this.completing = false
    this.#reflect(this.#index())
  }

  #submit(event) {
    if (this.element.getAttribute("data-state") !== "open") return
    const form = event.target
    const steps = this.#steps()
    const step = form.closest?.(STEP)
    const index = steps.indexOf(step)
    if (index < 0) return
    const submitter = event.submitter
    const blocked = !submitter || submitter.getAttribute("aria-disabled") === "true" ||
      submitter.getAttribute("data-unavailable") === "true"
    if (index < steps.length - 1) {
      event.preventDefault()
      event.stopPropagation()
      if (blocked) return
      if (submitter.matches(OPTION)) {
        for (const option of step.querySelectorAll(OPTION)) this.#write(option, "data-selected", String(option === submitter))
      }
      this.#go(index + 1)
      return
    }
    // The list refuses a blocked or second commit itself.
    if (blocked || this.completing) return
    this.completing = true
    this.#answers(form, steps, submitter)
    this.#reflect(index)
  }

  // Every step's answer as answers[<step_id>][], read from its markup; the
  // last step's single pick is the button that submitted.
  #answers(form, steps, submitter) {
    for (const input of form.querySelectorAll(`input[${MARK}]`)) input.remove()
    steps.forEach((step, index) => {
      const ids = index === steps.length - 1 && submitter.matches(OPTION)
        ? [submitter.getAttribute("data-option-id")]
        : [...step.querySelectorAll(OPTION)].filter((option) => option.getAttribute("data-selected") === "true")
          .map((option) => option.getAttribute("data-option-id"))
      for (const id of ids) {
        const input = document.createElement("input")
        input.type = "hidden"
        input.name = `answers[${step.getAttribute("data-step-id")}][]`
        input.value = id
        input.setAttribute(MARK, "")
        form.append(input)
      }
    })
  }

  // Shows step `index`: focus moves into it before the old step hides, so
  // focus never falls to the body on the way.
  #go(index) {
    const steps = this.#steps()
    const target = steps[index]
    if (!target) return
    target.hidden = false
    target.querySelector(FIRST)?.focus()
    for (const step of steps) if (step !== target && !step.hidden) step.hidden = true
    this.#reflect(index)
  }

  #reflect(index) {
    const total = this.#steps().length
    if (total === 0) return
    const n = index + 1
    const counter = this.element.querySelector(COUNTER)
    const text = `${n} of ${total}`
    if (counter && counter.textContent !== text) counter.textContent = text
    const back = this.element.querySelector(BACK)
    if (back) {
      if (back.hidden !== (index === 0)) back.hidden = index === 0
      if (back.disabled !== this.completing) back.disabled = this.completing
    }
    const progress = this.element.querySelector(PROGRESS)
    if (progress) {
      this.#write(progress, "aria-valuenow", String(n))
      this.#write(progress, "aria-valuemax", String(total))
      this.#write(progress, "aria-valuetext", `Question ${n} of ${total}`)
    }
    const fill = this.element.querySelector(FILL)
    const width = `${(n / total) * 100}%`
    if (fill && fill.style.width !== width) fill.style.width = width
  }

  #steps() { return [...this.element.querySelectorAll(STEP)].filter((step) => step.closest(`[data-slot="${SLOT}"]`) === this.element) }

  #index() { return Math.max(0, this.#steps().findIndex((step) => !step.hidden)) }

  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }

  #focusFell() { return !document.activeElement || document.activeElement === document.body }

  #focusReceipt() {
    if (this.element.getAttribute("data-state") === "receipt") this.element.focus({ preventScroll: true })
  }
}
