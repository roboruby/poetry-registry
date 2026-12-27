// The question flow's steps: a click, Enter or Space toggles an option (one
// in single mode, any number in multi), the arrows, Home and End move a
// roving focus, and Next and Back walk the steps with a slide. Upfront
// flows (total > 0) keep every answer in the browser and dispatch
// community--tool-ui-question-flow:step-change { stepId } and, on the last
// step, :complete { answers }; a progressive step dispatches :select
// { value } and :back for the host to branch on.
//
// Adapted from tool-ui's question-flow (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const SLIDE_MS = 250

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["label", "progress", "segment", "step", "option", "back", "next", "nextLabel"]
  static values = { total: Number }

  #index = 0
  #answers = new Map()
  #active = new Map()
  #leaving = null
  #timer = null
  #reapply = () => this.#reflect()

  connect() {
    this.stepTargets.forEach((step, index) => {
      const options = this.#optionsOf(step)
      this.#answers.set(step.dataset.stepId, new Set(options.filter((o) => o.getAttribute("aria-selected") === "true").map((o) => o.dataset.id)))
      const active = options.findIndex((o) => o.tabIndex === 0)
      this.#active.set(index, active >= 0 ? active : 0)
    })
    this.#reflect()
    this.element.addEventListener("turbo:morph-element", this.#reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
    this.#settle()
  }

  toggle(event) {
    const option = event.currentTarget
    const index = this.#optionsOf(this.#current()).indexOf(option)
    if (index < 0 || this.#leaving) return
    this.#active.set(this.#index, index)
    this.#toggleAt(index)
  }

  focused(event) {
    const index = this.#optionsOf(this.#current()).indexOf(event.currentTarget)
    if (index >= 0) {
      this.#active.set(this.#index, index)
      this.#reflectTabStops()
    }
  }

  key(event) {
    if (this.#leaving || !this.#current()?.contains(event.target)) return
    const options = this.#optionsOf(this.#current())
    if (options.length === 0) return
    const enabled = (o) => o.getAttribute("aria-disabled") !== "true"
    switch (event.key) {
      case "ArrowDown": return this.#move(event, this.#nextEnabled(options, 1))
      case "ArrowUp": return this.#move(event, this.#nextEnabled(options, -1))
      case "Home": return this.#move(event, options.findIndex(enabled))
      case "End": return this.#move(event, options.findLastIndex(enabled))
      case "Enter":
      case " ": {
        event.preventDefault()
        event.stopPropagation()
        const active = this.#active.get(this.#index) ?? 0
        if (options[active] && enabled(options[active])) this.#toggleAt(active)
      }
    }
  }

  next(event) {
    event?.preventDefault()
    const step = this.#current()
    const ids = this.#ids(step)
    if (ids.length === 0 || this.#leaving) return
    if (!this.#upfront()) {
      this.dispatch("select", { detail: { value: ids } })
    } else if (this.#index === this.stepTargets.length - 1) {
      const answers = {}
      this.stepTargets.forEach((s) => { answers[s.dataset.stepId] = this.#ids(s) })
      this.dispatch("complete", { detail: { answers } })
    } else {
      this.#go(this.#index + 1, "forward")
    }
  }

  back(event) {
    event?.preventDefault()
    if (this.#leaving) return
    if (!this.#upfront()) {
      this.dispatch("back")
    } else if (this.#index > 0) {
      this.#go(this.#index - 1, "backward")
    }
  }

  #go(index, direction) {
    this.#settle()
    const from = this.#current()
    this.#index = index
    const to = this.#current()
    const reduced = reducedMotion()
    if (!reduced) {
      this.#leaving = from
      from.dataset.exit = direction
      to.dataset.enter = direction
      this.#timer = setTimeout(() => { this.#settle(); this.#reflect() }, SLIDE_MS)
    }
    this.#reflect()
    this.dispatch("step-change", { detail: { stepId: to.dataset.stepId } })
  }

  #settle() {
    clearTimeout(this.#timer)
    this.#timer = null
    this.#leaving = null
    this.stepTargets.forEach((step) => {
      delete step.dataset.exit
      delete step.dataset.enter
    })
  }

  #toggleAt(index) {
    const step = this.#current()
    const option = this.#optionsOf(step)[index]
    if (!option || option.getAttribute("aria-disabled") === "true") return
    const selected = this.#answers.get(step.dataset.stepId)
    const id = option.dataset.id
    if (selected.has(id)) {
      selected.delete(id)
    } else {
      if (step.dataset.mode !== "multi") selected.clear()
      selected.add(id)
    }
    this.#reflect()
  }

  #move(event, index) {
    event.preventDefault()
    event.stopPropagation()
    if (index < 0) return
    this.#active.set(this.#index, index)
    this.#reflectTabStops()
    this.#optionsOf(this.#current())[index]?.focus()
  }

  #nextEnabled(options, direction) {
    const start = this.#active.get(this.#index) ?? 0
    const len = options.length
    for (let step = 1; step <= len; step++) {
      const index = (start + direction * step + len) % len
      if (options[index].getAttribute("aria-disabled") !== "true") return index
    }
    return start
  }

  #reflect() {
    const total = this.stepTargets.length
    this.stepTargets.forEach((step, index) => {
      const shown = index === this.#index || step === this.#leaving
      step.hidden = !shown
      if (index === this.#index) step.removeAttribute("aria-hidden")
      else step.setAttribute("aria-hidden", "true")
      const selected = this.#answers.get(step.dataset.stepId) ?? new Set()
      this.#optionsOf(step).forEach((o) => o.setAttribute("aria-selected", String(selected.has(o.dataset.id))))
    })
    this.#reflectTabStops()

    const step = this.#current()
    if (!step) return
    const busy = this.#leaving !== null
    if (this.hasNextTarget) this.nextTarget.disabled = busy || this.#ids(step).length === 0
    if (!this.#upfront()) return

    const label = `Step ${this.#index + 1} of ${total}`
    if (this.hasLabelTarget) {
      this.labelTarget.textContent = label
      this.labelTarget.setAttribute("aria-label", label)
    }
    if (this.hasProgressTarget) this.progressTarget.setAttribute("aria-valuenow", String(this.#index + 1))
    this.segmentTargets.forEach((segment, index) => segment.toggleAttribute("data-filled", index <= this.#index))
    if (this.hasBackTarget) {
      this.backTarget.hidden = this.#index === 0
      this.backTarget.disabled = busy
    }
    if (this.hasNextLabelTarget) this.nextLabelTarget.textContent = this.#index === total - 1 ? "Complete" : "Next"
    this.element.setAttribute("aria-labelledby", step.dataset.titleId)
    if (step.dataset.descriptionId) this.element.setAttribute("aria-describedby", step.dataset.descriptionId)
    else this.element.removeAttribute("aria-describedby")
  }

  #reflectTabStops() {
    this.stepTargets.forEach((step, stepIndex) => {
      const active = stepIndex === this.#index ? (this.#active.get(stepIndex) ?? 0) : -1
      this.#optionsOf(step).forEach((option, index) => { option.tabIndex = index === active ? 0 : -1 })
    })
  }

  #current() {
    return this.stepTargets[this.#index]
  }

  #optionsOf(step) {
    return step ? this.optionTargets.filter((o) => step.contains(o)) : []
  }

  #ids(step) {
    const selected = this.#answers.get(step?.dataset.stepId) ?? new Set()
    return this.#optionsOf(step).map((o) => o.dataset.id).filter((id) => selected.has(id))
  }

  #upfront() {
    return this.totalValue > 0
  }
}
