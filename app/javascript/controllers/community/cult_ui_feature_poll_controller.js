// Feature poll: the browser half. The server renders the poll as it stands
// (the chosen values, whether it is voted, every option's percentage);
// this keeps it current as a person picks. A click on an option chooses it
// (one at a time, a second click clears it) or, with multiple, adds or
// removes it, and once max are chosen the others are disabled. The submit
// button is enabled while something is chosen and, with multiple, counts
// it in words the server gave. The vote turns every option to its voted
// look and locks it, drops the submit row, shows "You voted" in the footer
// and, when the results were not already showing, each percentage and the
// bars behind the rows. change carries the chosen value(s) on every pick, vote carries
// them on the vote; in a url: form the hidden fields follow the choice and
// the form posts as usual. Arrow keys are Poetry's roving focus.
//
// Adapted from cult-ui's feature-poll (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["option", "percentage", "track", "confirmation", "submit", "inputs"]
  static events = ["change", "vote"]

  static values = {
    // The chosen values, as the server rendered them.
    value: Array,
    // Several may be chosen.
    multiple: Boolean,
    // With multiple, how many may be chosen (none when absent).
    max: Number,
    // The poll is voted.
    voted: Boolean,
    // The results show from the start; otherwise once voted.
    results: Boolean,
    // Every option is locked.
    disabled: Boolean,
    // The field the hidden inputs post as, in a url: form.
    name: String,
    // The submit button's words, and with multiple the words with the count.
    submitLabel: String,
    countedLabel: String
  }

  #chosen = []
  #voted = false
  #reapply = (event) => {
    if (event.target === this.element) queueMicrotask(() => this.#render())
  }

  connect() {
    this.#chosen = [...new Set(this.valueValue.map(String))]
    this.#voted = this.votedValue
    this.element.addEventListener("turbo:morph-element", this.#reapply)
    this.#render()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
  }

  // An option's click: choose it, clear it, or add it to the rest.
  select(event) {
    const option = event.currentTarget
    if (option.disabled || this.#voted || this.disabledValue) return

    const value = option.dataset.value
    const chosen = this.#chosen.includes(value)
    if (this.multipleValue) {
      if (!chosen && this.#full()) return
      this.#chosen = chosen ? this.#chosen.filter((other) => other !== value) : [...this.#chosen, value]
    } else {
      this.#chosen = chosen ? [] : [value]
    }
    this.#render()
    this.dispatch("change", { detail: { value: this.#detail() } })
  }

  // The submit button's click: the poll is voted at once; a url: form then posts.
  vote(event) {
    if (!event.target.closest("button") || this.#voted || this.#chosen.length === 0) return

    this.#voted = true
    this.#render()
    this.dispatch("vote", { detail: { value: this.#detail() } })
  }

  #detail() {
    return this.multipleValue ? [...this.#chosen] : (this.#chosen[0] ?? "")
  }

  #full() {
    return this.multipleValue && this.hasMaxValue && this.#chosen.length >= this.maxValue
  }

  // Writes the state to every part, touching only what changed.
  #render() {
    const results = this.resultsValue || this.#voted
    const full = this.#full()
    toggle(this.element, "data-voted", this.#voted)
    toggle(this.element, "data-results", results)

    for (const option of this.optionTargets) {
      const chosen = this.#chosen.includes(option.dataset.value)
      const locked = this.disabledValue || this.#voted || option.hasAttribute("data-cult-ui-feature-poll-held") ||
        (full && !chosen)
      write(option, "data-state", this.#voted ? "voted" : chosen ? "selected" : "idle")
      write(option, "aria-selected", String(chosen))
      toggle(option, "data-selected", chosen)
      toggle(option, "data-disabled", locked)
      if (option.disabled !== locked) option.disabled = locked
    }

    for (const part of [...this.percentageTargets, ...this.trackTargets]) toggle(part, "hidden", !results)
    for (const confirmation of this.confirmationTargets) toggle(confirmation, "hidden", !this.#voted)
    if (this.hasSubmitTarget) this.#renderSubmit()
    if (this.hasInputsTarget) this.#renderInputs()
  }

  #renderSubmit() {
    toggle(this.submitTarget, "hidden", this.#voted)
    const button = this.submitTarget.querySelector("button")
    if (!button) return

    const idle = this.#chosen.length === 0 || this.disabledValue || this.#voted
    // A button in the middle of its own click stays enabled, so its form still posts.
    if (button.disabled !== idle && !(idle && this.#voted)) button.disabled = idle
    const words = this.submitTarget.querySelector('[data-slot="cult-ui-feature-poll-submit-label"]')
    const count = this.#chosen.length
    const text = this.multipleValue && count > 0 && this.hasCountedLabelValue
      ? this.countedLabelValue.replace("%{count}", String(count))
      : this.submitLabelValue
    if (words && text && words.textContent !== text) words.textContent = text
  }

  // The hidden fields a url: form posts: name, or a blank name[] and one per value.
  #renderInputs() {
    const name = this.multipleValue ? `${this.nameValue}[]` : this.nameValue
    const values = this.multipleValue ? ["", ...this.#chosen] : [this.#chosen[0] ?? ""]
    const current = [...this.inputsTarget.querySelectorAll("input")]
    if (current.length === values.length && current.every((input, index) => input.value === values[index])) return

    this.inputsTarget.replaceChildren(...values.map((value) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = name
      input.value = value
      input.autocomplete = "off"
      return input
    }))
  }
}

function write(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}

function toggle(element, name, on) {
  if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
}
