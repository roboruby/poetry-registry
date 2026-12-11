// Onboarding: a card that walks a person through a few steps. The server
// renders every step, the current one shown and the rest hidden; this
// controller moves between them.
//
// Next walks the shown step's feature tabs (its sub-steps), then goes on
// to the next step at its first tab; Back walks the tabs back, then goes
// to the step before at its last tab, and is disabled on the first step's
// first tab. Next is disabled while a required choice group in the shown
// step has nothing chosen, and on the last step the complete button takes
// its place. A tab chosen by a click or the arrow keys is the sub-step,
// and its picture shows. A choice in a group that advances moves on after
// 0.3 s: to the next question of its step, or, from the last question or
// a group outside questions, as Next does. A step opens on its first
// question, or on its last when that one is answered; "Back to question"
// shows the question before. The dots, the progress bar's value and name,
// the shown heading and the root's data-state follow the step, and the
// dialog the card sits in is named by the shown step's title.
//
// A step or tab change dispatches change with { step, subStep }; the
// complete button dispatches complete and closes the Poetry dialog, sheet
// or drawer round the card, whose closing brings the card back to its
// first step. Focus that was on a control the change hid or disabled
// moves to the shown question's choice, the chosen tab, or the forward
// button.
//
// Adapted from cult-ui's onboarding (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// How long a choice shows before its question or step moves on (ms).
const ADVANCE_DELAY = 300
// The Poetry overlays the complete button closes.
const OVERLAYS = ["poetry--core--dialog", "poetry--core--sheet", "poetry--core--drawer"]
const ADVANCE = "data-cult-ui-onboarding-advance"
const REQUIRED = "data-cult-ui-onboarding-required"
const RADIO = 'input[type="radio"]'

export default class extends Controller {
  static targets = ["heading", "indicator", "dot", "step", "tab", "image", "question", "group", "back", "next", "complete"]

  #step = 1
  #sub = 0
  #question = 0
  #timer = null
  #dialog = null
  #morphing = false

  connect() {
    const scope = scopeOf(this)
    scope.defer(() => clearTimeout(this.#timer))
    // A morph puts the server's step back: show this one again.
    scope.listen(this.element, "turbo:morph-element", () => this.#morphed())
    this.#dialog = this.element.closest("dialog")
    if (this.#dialog) {
      scope.listen(this.#dialog, "close", () => this.#reset())
      scope.listen(this.#dialog, "turbo:morph-element", (event) => {
        if (event.target === this.#dialog) this.#name()
      })
    }
    this.#read()
    this.#render()
  }

  disconnect() {
    teardown(this)
  }

  // Next: the next tab of the shown step, or the next step.
  next() {
    if (this.#sub < this.#lastTab()) this.#go(this.#step, this.#sub + 1)
    else if (this.#step < this.stepTargets.length) this.#go(this.#step + 1, 0)
  }

  // Back: the tab before, or the step before at its last tab.
  back() {
    if (this.#sub > 0) this.#go(this.#step, this.#sub - 1)
    else if (this.#step > 1) this.#go(this.#step - 1, this.#lastTab(this.#step - 1))
  }

  // The complete button: says so and closes the overlay round the card.
  complete() {
    clearTimeout(this.#timer)
    this.dispatch("complete", { detail: { step: this.#step } })
    this.#overlay()?.close()
  }

  // A feature tab's click: it becomes the sub-step.
  select(event) {
    const tab = event.currentTarget
    if (!this.#current()?.contains(tab)) return
    this.#go(this.#step, Number(tab.dataset.index))
  }

  // The arrow keys move between the shown step's tabs, stopping at the ends.
  key(event) {
    const forward = event.key === "ArrowRight" || event.key === "ArrowDown"
    const backward = event.key === "ArrowLeft" || event.key === "ArrowUp"
    if (!forward && !backward) return
    const tabs = this.#tabs()
    if (tabs.length <= 1) return
    event.preventDefault()
    const index = Math.min(Math.max(this.#sub + (forward ? 1 : -1), 0), tabs.length - 1)
    this.#go(this.#step, index)
    tabs[index].focus()
  }

  // A choice: its card shows it at once, Next follows, and a group that
  // advances moves on after a moment.
  choose(event) {
    const group = event.currentTarget
    if (!(event.target instanceof HTMLInputElement) || event.target.type !== "radio") return
    clearTimeout(this.#timer)
    this.#render()
    if (!group.hasAttribute(ADVANCE)) return
    const step = this.#step
    this.#timer = setTimeout(() => this.#advance(group, step), ADVANCE_DELAY)
  }

  // "Back to question": the question before.
  previousQuestion() {
    if (this.#question === 0) return
    clearTimeout(this.#timer)
    this.#question -= 1
    this.#render()
  }

  // The state the page shows: the step not hidden, its chosen tab and its
  // shown question.
  #read() {
    const shown = this.stepTargets.findIndex((step) => !step.hidden)
    this.#step = shown >= 0 ? shown + 1 : 1
    const tabs = this.#tabs()
    this.#sub = Math.max(0, tabs.findIndex((tab) => tab.getAttribute("aria-selected") === "true"))
    this.#question = Math.max(0, this.#questions().findIndex((question) => !question.hidden))
  }

  // Moves to a step and tab, opening a new step on its question.
  #go(step, sub) {
    clearTimeout(this.#timer)
    const changed = step !== this.#step || sub !== this.#sub
    if (step !== this.#step) {
      this.#step = step
      this.#question = this.#openingQuestion()
    }
    this.#sub = sub
    this.#render()
    if (changed) this.dispatch("change", { detail: { step: this.#step, subStep: this.#sub } })
  }

  // After a choice's moment: the next question, or on as Next goes.
  #advance(group, step) {
    if (step !== this.#step || !this.element.isConnected) return
    const questions = this.#questions()
    const index = questions.findIndex((question) => question.contains(group))
    if (index >= 0 && index < questions.length - 1) {
      this.#question = index + 1
      this.#render()
    } else {
      this.next()
    }
  }

  // The dialog closed: the next opening starts at the first step.
  #reset() {
    if (this.#step === 1 && this.#sub === 0) return
    this.#go(1, 0)
  }

  #morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (this.element.isConnected) this.#render()
    })
  }

  // Shows the state on every part.
  #render() {
    const active = document.activeElement
    const total = this.stepTargets.length
    const step = this.#step
    this.#set(this.element, "data-state", `step-${step}`)
    this.stepTargets.forEach((element, index) => {
      const shown = index + 1 === step
      this.#show(element, shown)
      this.#set(element, "data-state", shown ? "active" : "inactive")
    })
    this.headingTargets.forEach((heading) => this.#show(heading, Number(heading.dataset.step) === step))
    this.dotTargets.forEach((dot, index) => {
      const state = index + 1 === step ? "active" : index + 1 < step ? "completed" : "inactive"
      this.#set(dot, "data-state", state)
      this.#set(dot, "aria-current", state === "active" ? "step" : null)
    })
    const label = this.dotTargets[step - 1]?.dataset.label
    this.indicatorTargets.forEach((bar) => {
      this.#set(bar, "aria-valuenow", String(step))
      if (label) this.#set(bar, "aria-label", label)
    })
    this.#renderTabs()
    this.#renderQuestions()
    this.groupTargets.forEach((group) => this.#renderChoices(group))
    this.#renderNavigation(step === total)
    this.#name()
    this.#rescue(active)
  }

  #renderTabs() {
    const current = this.#current()
    this.#tabs().forEach((tab, index) => {
      const chosen = index === this.#sub
      this.#set(tab, "aria-selected", String(chosen))
      this.#set(tab, "tabindex", chosen ? "0" : "-1")
      this.#set(tab, "data-state", chosen ? "active" : "inactive")
    })
    this.imageTargets
      .filter((image) => current?.contains(image))
      .forEach((image) => this.#show(image, Number(image.dataset.index) === this.#sub))
  }

  #renderQuestions() {
    this.#questions().forEach((question, index) => this.#show(question, index === this.#question))
  }

  #renderChoices(group) {
    group.querySelectorAll(RADIO).forEach((input) => {
      const card = input.closest("label")
      if (card) this.#set(card, "data-state", input.checked ? "selected" : "unselected")
    })
  }

  #renderNavigation(last) {
    const gated = this.groupTargets.some((group) =>
      group.hasAttribute(REQUIRED) && this.#current()?.contains(group) && !group.querySelector(`${RADIO}:checked`))
    const first = this.#step === 1 && this.#sub === 0
    this.backTargets.forEach((button) => this.#able(button, !first))
    this.nextTargets.forEach((button) => {
      this.#show(button, !last)
      this.#able(button, !gated)
    })
    this.completeTargets.forEach((button) => this.#show(button, last))
  }

  // Names the dialog round the card by the shown step's title and
  // description.
  #name() {
    if (!this.#dialog) return
    const heading = this.headingTargets.find((element) => Number(element.dataset.step) === this.#step)
    const title = heading?.querySelector('[data-slot="cult-ui-onboarding-title"]')
    const description = heading?.querySelector('[data-slot="cult-ui-onboarding-description"]')
    if (title?.id) this.#set(this.#dialog, "aria-labelledby", title.id)
    if (description?.id) this.#set(this.#dialog, "aria-describedby", description.id)
  }

  // Focus that was on a control now hidden or disabled moves to the shown
  // question's choice, the chosen tab, or the forward button.
  #rescue(active) {
    if (!active || active === document.body || !this.element.contains(active)) return
    if (!active.disabled && active.checkVisibility()) return
    const scope = this.#questions()[this.#question] || this.#current()
    const candidates = [
      scope?.querySelector(`${RADIO}:checked`),
      scope?.querySelector(RADIO),
      this.#tabs()[this.#sub],
      ...this.completeTargets,
      ...this.nextTargets,
      ...this.backTargets
    ]
    candidates.find((element) => element && !element.disabled && !element.closest("[hidden]"))?.focus()
  }

  // The step's opening question: its last when that one is answered, else
  // its first.
  #openingQuestion() {
    const questions = this.#questions()
    const last = questions[questions.length - 1]
    return last?.querySelector(`${RADIO}:checked`) ? questions.length - 1 : 0
  }

  #current() {
    return this.stepTargets[this.#step - 1]
  }

  #tabs(step = this.#step) {
    const element = this.stepTargets[step - 1]
    return element ? this.tabTargets.filter((tab) => element.contains(tab)) : []
  }

  #lastTab(step = this.#step) {
    return Math.max(0, this.#tabs(step).length - 1)
  }

  #questions() {
    const current = this.#current()
    return current ? this.questionTargets.filter((question) => current.contains(question)) : []
  }

  // The Poetry overlay controller round the card, if any.
  #overlay() {
    for (let node = this.element.parentElement; node; node = node.parentElement) {
      const names = (node.getAttribute("data-controller") || "").split(/\s+/)
      const name = OVERLAYS.find((identifier) => names.includes(identifier))
      if (name) return this.application.getControllerForElementAndIdentifier(node, name)
    }
    return null
  }

  #show(element, shown) {
    if (element.hidden === !shown) return
    element.hidden = !shown
  }

  #able(button, enabled) {
    if (button.disabled === !enabled) return
    button.disabled = !enabled
  }

  #set(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }
}
