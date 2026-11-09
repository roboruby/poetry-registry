// The tool-call fallback's browser work, on a pending request's controls:
// a question's options press and release at once (one at a time unless
// the question takes several), each pressed option enables its hidden
// field so the answer posts with the form, and Send enables once every
// question has a pick or typed text. An option that asks to be confirmed
// swaps the options for its confirm step and Back swaps them back, with
// focus following. Re-applies the picks after a Turbo morph puts the
// server's markup back.
//
// Adapted from assistant-ui's tool-fallback (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["question", "choice", "typed", "send", "choices", "confirm", "opener"]

  connect() {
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
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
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
