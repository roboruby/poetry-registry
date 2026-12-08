// The tool-call fallback's browser work, on a pending request's controls:
// a question's options press and release at once (one at a time unless
// the question takes several), each pressed option enables its hidden
// field so the answer posts with the form, and Send enables once every
// question has a pick or typed text. An option that asks to be confirmed
// swaps the options for its confirm step and Back swaps them back, with
// focus following. Re-applies the picks after a Turbo morph puts the
// server's markup back.
//
// On the trigger it ticks the run time every second while the call runs
// (the started-at value is set), as the original's useToolCallElapsed
// does, and carries focus across a Turbo Stream re-render of the call (by
// its id): focus that was in the pending controls goes to the receipt of
// that decision, or to the new controls while the call still waits, or,
// when the controls are gone with no receipt and focus was lost, to the
// trigger.
//
// Adapted from assistant-ui's tool-fallback (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const ROOT = '[data-slot="assistant-ui-tool-fallback"]'
const TRIGGER = '[data-slot="assistant-ui-tool-fallback-trigger"]'
const APPROVAL = '[data-slot="assistant-ui-tool-fallback-approval"]'
const RECEIPT = '[data-slot="assistant-ui-tool-fallback-receipt"]'
const DURATION = '[data-slot="assistant-ui-tool-fallback-duration"]'

// formatToolDuration: <1s, 4.2s, 12s, 2m 5s.
const formatDuration = (ms) => {
  if (ms < 1000) return "<1s"
  const seconds = ms / 1000
  if (seconds < 10) return `${(Math.floor(seconds * 10) / 10).toFixed(1)}s`
  if (seconds < 60) return `${Math.floor(seconds)}s`
  return `${Math.floor(seconds / 60)}m ${Math.floor(seconds % 60)}s`
}

// Which calls' pending controls hold focus, by the call's root id, for the
// page in view: a Turbo visit brings a new body and so starts afresh.
const pages = new WeakMap()
const held = () => {
  let calls = pages.get(document.body)
  if (!calls) pages.set(document.body, (calls = new Map()))
  return calls
}

const focusLost = () => !document.activeElement || document.activeElement === document.body

export default class extends Controller {
  static targets = ["question", "choice", "typed", "send", "choices", "confirm", "opener"]
  static values = { startedAt: Number }

  connect() {
    if (this.element.matches(TRIGGER)) return this.#connectTrigger()
    this.element.addEventListener("focusin", this.#onFocusIn)
    this.element.addEventListener("focusout", this.#onFocusOut)
    this.picks = new Map()
    this.confirming = null
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.apply()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.choiceTargets.forEach((button) => {
      if (button.getAttribute("aria-pressed") === "true") this.picked(button.dataset.question).add(this.optionOf(button))
    })
    this.apply()
  }

  disconnect() {
    if (this.element.matches(TRIGGER)) return this.#disconnectTrigger()
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    this.element.removeEventListener("focusin", this.#onFocusIn)
    this.element.removeEventListener("focusout", this.#onFocusOut)
  }

  startedAtValueChanged() {
    if (this.tickConnected) this.#startTicking()
  }

  // --- the pending controls: whether they hold focus ---

  #onFocusIn = () => {
    const id = this.element.closest(ROOT)?.id
    if (id) held().set(id, { approval: this.element.dataset.approvalId ?? null, element: this.element })
  }

  // Focus leaving for somewhere else lets go; the controls being removed
  // (a re-render) keeps the hold for the next render to carry.
  #onFocusOut = (event) => {
    const id = this.element.closest(ROOT)?.id
    if (!id || (event.relatedTarget && this.element.contains(event.relatedTarget))) return
    queueMicrotask(() => {
      if (this.element.isConnected && !this.element.contains(document.activeElement) &&
          held().get(id)?.element === this.element) held().delete(id)
    })
  }

  // --- the trigger: the ticking run time and the focus carry ---

  #connectTrigger() {
    this.tickConnected = true
    this.#startTicking()
    this.onDocumentMorph = (event) => {
      if (!event.target.contains?.(this.element)) return
      queueMicrotask(() => {
        this.#tick()
        this.#carryFocus()
      })
    }
    document.addEventListener("turbo:morph-element", this.onDocumentMorph)
    this.#carryFocus()
  }

  #disconnectTrigger() {
    this.tickConnected = false
    clearInterval(this.timer)
    document.removeEventListener("turbo:morph-element", this.onDocumentMorph)
  }

  #startTicking() {
    clearInterval(this.timer)
    if (!this.hasStartedAtValue) return
    this.#tick()
    this.timer = setInterval(() => this.#tick(), 1000)
  }

  #tick() {
    if (!this.hasStartedAtValue) return
    const span = this.element.querySelector(DURATION)
    const text = formatDuration(Math.max(0, Date.now() - this.startedAtValue))
    if (span && span.textContent !== text) span.textContent = text
  }

  #carryFocus() {
    const root = this.element.closest(ROOT)
    const hold = root?.id && held().get(root.id)
    if (!hold) return
    const approval = root.querySelector(APPROVAL)
    if (approval && approval === hold.element) return
    held().delete(root.id)
    if (approval) {
      if (focusLost()) approval.focus({ preventScroll: true })
      return
    }
    const receipt = root.querySelector(RECEIPT)
    if (receipt && receipt.dataset.approvalId === hold.approval) {
      receipt.focus({ preventScroll: true })
    } else if (focusLost()) {
      this.element.focus({ preventScroll: true })
    }
  }

  toggle(event) {
    const button = event.currentTarget
    const question = button.dataset.question
    const option = this.optionOf(button)
    const chosen = this.picked(question)
    if (chosen.has(option)) {
      chosen.delete(option)
    } else {
      if (button.dataset.multiple !== "true") chosen.clear()
      chosen.add(option)
    }
    this.apply()
  }

  refresh() {
    this.apply()
  }

  confirm(event) {
    this.confirming = event.currentTarget.dataset.option
    this.apply()
    this.panelFor(this.confirming)?.focus({ preventScroll: true })
  }

  back() {
    const option = this.confirming
    this.confirming = null
    this.apply()
    this.openerTargets.find((button) => button.dataset.option === option)
      ?.focus({ preventScroll: true })
  }

  apply() {
    this.choiceTargets.forEach((button) => {
      const on = this.picked(button.dataset.question).has(this.optionOf(button))
      button.setAttribute("aria-pressed", String(on))
      const field = button.nextElementSibling
      if (field?.type === "hidden") field.disabled = !on
    })
    if (this.hasSendTarget) this.sendTarget.disabled = !this.complete()
    if (this.hasChoicesTarget) this.choicesTarget.hidden = this.confirming !== null
    this.confirmTargets.forEach((panel) => { panel.hidden = panel.dataset.option !== this.confirming })
  }

  complete() {
    if (this.questionTargets.length === 0) return false
    return this.questionTargets.every((group) => {
      if (this.picked(group.dataset.question).size > 0) return true
      const typed = this.typedTargets.find((field) => group.contains(field))
      return Boolean(typed && typed.value.trim())
    })
  }

  picked(question) {
    if (!this.picks.has(question)) this.picks.set(question, new Set())
    return this.picks.get(question)
  }

  optionOf(button) {
    return button.nextElementSibling?.value ?? ""
  }

  panelFor(option) {
    return this.confirmTargets.find((panel) => panel.dataset.option === option)
  }
}
