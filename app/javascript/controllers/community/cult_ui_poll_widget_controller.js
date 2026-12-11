// Poll widget: the browser half. It lives on the poll's frame, which sits
// in the page, in Poetry's popover (and moves to body with it while open)
// or in Poetry's dialog. The server renders the poll as it stands (the
// chosen values, whether it is voted, every option's vote count); this
// keeps it current. A click on an option chooses it (one at a time, a
// second click clears it) or, with multiple, adds or removes it, and the
// submit button is enabled while something is chosen. Submit runs the
// original's phases: "voting" for 400 ms (the button's words give way to a
// spinner and the loading words), then "results": the person's vote is
// counted into the totals, every option locks and shows its share, the
// bars grow and the submit row goes. auto_collapse_delay later the
// thank-you replaces the poll; success_duration later the inline poll
// returns to its results, and a popover or dialog closes and is reset to
// them. change carries the chosen value(s) on every pick and vote carries
// them when the vote is recorded, both dispatched on the root; with a url:
// form beside the poll the form posts then. The words it counts with come
// from the server. Arrow keys are Poetry's roving focus.
//
// Adapted from cult-ui's poll-widget (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const SUBMIT = "[data-cult-ui-poll-widget-submit]"
const PERCENTAGE = "--cult-ui-poll-widget-percentage"
// The original's pause between Submit and the recorded vote.
const VOTING_MS = 400
// The original's pause between closing the overlay and showing the results again.
const RESET_MS = 300

export default class extends Controller {
  static targets = ["option"]
  static events = ["change", "vote"]

  static values = {
    // The poll's root element id (events go there; the overlay is found from it).
    root: String,
    // inline, popover or dialog.
    mode: { type: String, default: "inline" },
    // The chosen values, as the server rendered them.
    value: Array,
    // Several may be chosen.
    multiple: Boolean,
    // Every option and the submit button are locked.
    disabled: Boolean,
    // The poll is voted on load.
    voted: Boolean,
    // How long the results show before the thank-you, in ms.
    autoCollapseDelay: { type: Number, default: 2500 },
    // How long the thank-you shows, in ms.
    successDuration: { type: Number, default: 1500 },
    // The count words, "%{count}" left in: vote, votes, totalVote, totalVotes.
    labels: Object
  }

  #ready = false
  #chosen = []
  #counts = new Map()
  #voted = false
  #phase = "idle"
  #scope = null
  #home = null
  #queued = false
  #onClick = (event) => this.#click(event)
  #onMorph = () => this.#queueRender()

  connect() {
    // The popover moves this element to body and back: the state is read once.
    if (!this.#ready) {
      this.#chosen = [...new Set(this.valueValue.map(String))]
      this.#voted = this.votedValue
      this.#phase = this.#voted ? "results" : "idle"
      for (const option of this.optionTargets) this.#counts.set(option.dataset.value, Number(option.dataset.votes) || 0)
      this.#ready = true
    }
    this.#bind()
    this.#render()
  }

  disconnect() {
    this.#unbind()
  }

  // An option's click: choose it, clear it, or add it to the rest.
  select(event) {
    const option = event.currentTarget
    if (option.disabled || this.#voted || this.disabledValue || this.#phase !== "idle") return

    const value = option.dataset.value
    const chosen = this.#chosen.includes(value)
    if (this.multipleValue) {
      this.#chosen = chosen ? this.#chosen.filter((other) => other !== value) : [...this.#chosen, value]
    } else {
      this.#chosen = chosen ? [] : [value]
    }
    this.#render()
    this.dispatch("change", { target: this.#root() ?? this.element, detail: { value: this.#detail() } })
  }

  // A click in the frame, or in the dialog that holds the footer's submit.
  #click(event) {
    if (event.target.closest?.(SUBMIT)) this.#submit()
  }

  #submit() {
    if (this.#chosen.length === 0 || this.#voted || this.disabledValue || this.#phase !== "idle") return

    this.#phase = "voting"
    this.#render()
    this.#later(VOTING_MS, () => this.#record())
  }

  // The vote is in: counted, locked, the results shown, then the thank-you.
  #record() {
    const detail = { value: this.#detail() }
    for (const value of this.#chosen) this.#counts.set(value, (this.#counts.get(value) ?? 0) + 1)
    this.#voted = true
    this.#phase = "results"
    this.#holdFocus()
    this.#render()
    this.dispatch("vote", { target: this.#root() ?? this.element, detail })
    this.#post()
    this.#later(this.autoCollapseDelayValue, () => this.#succeed())
  }

  #succeed() {
    this.#phase = "success"
    this.#render()
    if (this.autoCollapseDelayValue > 0) this.#later(this.successDurationValue, () => this.#settle())
  }

  #settle() {
    if (this.modeValue === "inline") return this.#show("results")

    this.#closeOverlay()
    this.#later(RESET_MS, () => this.#show("results"))
  }

  #show(phase) {
    this.#phase = phase
    this.#render()
  }

  #detail() {
    return this.multipleValue ? [...this.#chosen] : (this.#chosen[0] ?? "")
  }

  // A timer that outlives the popover's move to body and back.
  #later(ms, callback) {
    setTimeout(() => {
      if (this.element.isConnected) callback()
    }, ms)
  }

  // The focused submit button or option is about to lock or go: the frame takes focus.
  #holdFocus() {
    const active = document.activeElement
    if (!active || active === this.element || !this.#scopeElement().contains(active)) return
    if (!active.matches(`${SUBMIT}, [role="option"]`)) return

    write(this.element, "tabindex", "-1")
    this.element.focus({ preventScroll: true })
  }

  #closeOverlay() {
    const root = this.#root()
    const [slot, identifier] = this.modeValue === "popover"
      ? ['[data-slot="popover"]', "poetry--core--popover"]
      : ['[data-slot="dialog"]', "poetry--core--dialog"]
    const element = root?.querySelector(slot)
    const overlay = element && this.application.getControllerForElementAndIdentifier(element, identifier)
    overlay?.close()
  }

  // The url: form beside the poll: its fields carry the vote, then it posts.
  #post() {
    const form = this.#root()?.querySelector('form[data-slot="cult-ui-poll-widget-form"]')
    if (!form) return

    const fields = [...form.querySelectorAll("input[data-cult-ui-poll-widget-field]")]
    const name = fields[0]?.name
    if (!name) return

    fields.forEach((input) => input.remove())
    const values = this.multipleValue ? ["", ...this.#chosen] : [this.#chosen[0] ?? ""]
    form.append(...values.map((value) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = name
      input.value = value
      input.autocomplete = "off"
      input.setAttribute("data-cult-ui-poll-widget-field", "")
      return input
    }))
    form.requestSubmit()
  }

  // --- state to DOM, writing only what changed ---

  #queueRender() {
    if (this.#queued) return

    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      this.#render()
    })
  }

  #render() {
    const frame = this.element
    write(frame, "data-phase", this.#phase)
    toggle(frame, "data-voted", this.#voted)
    // Voted, the options lock: the frame is what holds focus in the overlay.
    if (this.#voted) write(frame, "tabindex", "-1")

    const total = [...this.#counts.values()].reduce((sum, count) => sum + count, 0)
    for (const option of this.optionTargets) {
      const value = option.dataset.value
      const chosen = this.#chosen.includes(value)
      const locked = this.#voted || this.disabledValue || option.hasAttribute("data-cult-ui-poll-widget-held")
      write(option, "data-state", this.#voted ? "voted" : chosen ? "selected" : "idle")
      write(option, "aria-selected", String(chosen))
      toggle(option, "data-selected", chosen)
      toggle(option, "data-disabled", locked)
      if (option.disabled !== locked) option.disabled = locked

      const share = total ? Math.round(((this.#counts.get(value) ?? 0) / total) * 100) : 0
      write(option, "data-percentage", String(share))
      if (option.style.getPropertyValue(PERCENTAGE) !== `${share}%`) option.style.setProperty(PERCENTAGE, `${share}%`)
      setText(option.querySelector('[data-slot="cult-ui-poll-widget-percentage"]'), `${share}%`)
    }

    setText(frame.querySelector("[data-cult-ui-poll-widget-total-text]"), this.#words(total, "vote", "votes"))
    setText(frame.querySelector('[data-slot="cult-ui-poll-widget-success-total"]'), this.#words(total, "totalVote", "totalVotes"))
    const names = this.optionTargets.filter((option) => this.#chosen.includes(option.dataset.value))
      .map((option) => option.querySelector('[data-slot="cult-ui-poll-widget-label"]')?.firstChild?.textContent?.trim() ?? "")
    setText(frame.querySelector("[data-cult-ui-poll-widget-chosen]"), names.join(", "))
    const choice = frame.querySelector('[data-slot="cult-ui-poll-widget-success-choice"]')
    if (choice && choice.hidden !== (names.length === 0)) choice.hidden = names.length === 0

    const count = this.#root()?.querySelector('[data-slot="cult-ui-poll-widget-count"]')
    if (count) {
      setText(count, this.#number(total))
      if (count.hidden !== (total === 0)) count.hidden = total === 0
    }

    const submitting = this.#phase === "voting"
    const off = !submitting && (this.#chosen.length === 0 || this.disabledValue || this.#voted)
    for (const button of this.#scopeElement().querySelectorAll(SUBMIT)) {
      if (button.disabled !== off) button.disabled = off
      toggle(button, "data-submitting", submitting)
      if (submitting) write(button, "aria-disabled", "true")
      else if (button.hasAttribute("aria-disabled")) button.removeAttribute("aria-disabled")
    }

    const poll = frame.querySelector(':scope > [data-slot="cult-ui-poll-widget-poll"]')
    const success = frame.querySelector(':scope > [data-slot="cult-ui-poll-widget-success"]')
    const [shown, leaving] = this.#phase === "success" ? [success, poll] : [poll, success]
    if (shown?.hidden) shown.hidden = false
    if (leaving) this.#leave(leaving, this.#phase)
  }

  // A part on its way out plays its leaving keyframes (absolutely placed,
  // so the frame takes the incoming part's height at once), then hides,
  // unless the phase changed back meanwhile.
  #leave(part, phase) {
    if (part.hidden) return

    const animations = part.getAnimations()
    const hide = () => {
      if (this.#phase === phase) part.hidden = true
    }
    if (animations.length === 0) return hide()

    Promise.all(animations.map((animation) => animation.finished)).then(hide, () => {})
  }

  #words(count, one, many) {
    const template = (count === 1 ? this.labelsValue[one] : this.labelsValue[many]) ?? "%{count}"
    return template.replace("%{count}", this.#number(count))
  }

  #number(count) {
    return new Intl.NumberFormat(document.documentElement.lang || undefined).format(count)
  }

  // --- the parts, portal-safe ---

  #root() {
    return this.rootValue ? document.getElementById(this.rootValue) : null
  }

  // The dialog holds the footer's submit; elsewhere the frame holds it.
  #scopeElement() {
    return this.element.closest("dialog") ?? this.element
  }

  #bind() {
    const scope = this.#scopeElement()
    if (scope !== this.#scope) {
      this.#scope?.removeEventListener("click", this.#onClick)
      this.#scope?.removeEventListener("turbo:morph-element", this.#onMorph)
      this.#scope = scope
      scope.addEventListener("click", this.#onClick)
      scope.addEventListener("turbo:morph-element", this.#onMorph)
    }
    const home = this.#root()
    if (home !== this.#home) {
      this.#home?.removeEventListener("turbo:morph-element", this.#onMorph)
      this.#home = home
      home?.addEventListener("turbo:morph-element", this.#onMorph)
    }
  }

  #unbind() {
    this.#scope?.removeEventListener("click", this.#onClick)
    this.#scope?.removeEventListener("turbo:morph-element", this.#onMorph)
    this.#home?.removeEventListener("turbo:morph-element", this.#onMorph)
    this.#scope = null
    this.#home = null
  }
}

function write(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}

function toggle(element, name, on) {
  if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
}

function setText(element, text) {
  if (element && element.textContent !== text) element.textContent = text
}
