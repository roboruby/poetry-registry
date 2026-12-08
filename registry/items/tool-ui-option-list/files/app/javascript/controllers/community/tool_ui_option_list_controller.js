// The option list's selection: a click, Enter or Space toggles an option
// (one in single mode, up to max in multi), the arrows, Home and End move a
// roving focus, Escape and Clear empty the selection, and Confirm swaps the
// list for its receipt. Each step dispatches community--tool-ui-option-list:
// change, :cancel or :confirm with { value } for the page to act on, and
// every button :action with { id, value }.
//
// The buttons are the original's: one with a confirm label asks for a
// second press (Escape or the timeout puts it back), :before-action can
// refuse an action (preventDefault, or a promise given to waitUntil that
// answers false), and a promise given to waitUntil on :action, :confirm or
// :cancel shows the button's spinner, and holds the other buttons, until
// it settles; Confirm then shows the receipt unless the promise failed.
//
// Adapted from tool-ui's option-list (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["option", "list", "receipt", "row", "button"]
  static values = { mode: String, max: Number, min: Number, label: String, confirmTimeout: { type: Number, default: 3000 } }
  static events = ["change", "cancel", "confirm", "action", "before-action"]

  #selected = new Set()
  #active = 0
  #confirmed = false
  #confirming = null
  #confirmTimer = null
  #running = false
  #executing = null
  #reapply = () => this.#reflect()

  connect() {
    this.#selected = new Set(this.optionTargets.filter((o) => o.getAttribute("aria-selected") === "true").map((o) => o.dataset.id))
    this.#confirmed = this.hasListTarget && this.listTarget.hidden
    const states = this.#states()
    const first = states.findIndex((s) => s.selected && !s.disabled)
    this.#active = first >= 0 ? first : Math.max(0, states.findIndex((s) => !s.disabled))
    this.#reflect()
    this.element.addEventListener("turbo:morph-element", this.#reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
    clearTimeout(this.#confirmTimer)
  }

  toggle(event) {
    const index = this.optionTargets.indexOf(event.currentTarget)
    if (index < 0) return
    this.#active = index
    this.#toggleAt(index)
  }

  focused(event) {
    const index = this.optionTargets.indexOf(event.currentTarget)
    if (index >= 0 && index !== this.#active) {
      this.#active = index
      this.#reflectTabStops()
    }
  }

  key(event) {
    const states = this.#states()
    if (states.length === 0) return
    switch (event.key) {
      case "ArrowDown": return this.#move(event, this.#next(1))
      case "ArrowUp": return this.#move(event, this.#next(-1))
      case "Home": return this.#move(event, states.findIndex((s) => !s.disabled))
      case "End": return this.#move(event, states.findLastIndex((s) => !s.disabled))
      case "Enter":
      case " ":
        event.preventDefault()
        event.stopPropagation()
        if (states[this.#active] && !states[this.#active].disabled) this.#toggleAt(this.#active)
        return
      case "Escape":
        event.preventDefault()
        event.stopPropagation()
        if (this.#selected.size > 0) this.#clearSelection()
    }
  }

  // A button's press: id cancel clears, id confirm confirms, any other id
  // only tells the page.
  async run(event) {
    event.preventDefault()
    const button = event.currentTarget
    if (this.#running || button.disabled || button.hasAttribute("data-loading")) return
    if (button.dataset.confirmLabel && this.#confirming !== button) {
      this.#arm(button)
      return
    }

    const id = button.dataset.actionId
    if (id === "confirm" && (this.#selected.size === 0 || this.#selected.size < this.minValue)) return
    this.#running = true
    try {
      if (!(await this.#allowed(id))) return
      if (id === "cancel") this.#clearSelection()
      const waits = []
      const detail = { value: this.#value(), waitUntil: (promise) => waits.push(promise) }
      if (id === "cancel") this.dispatch("cancel", { detail })
      if (id === "confirm") this.dispatch("confirm", { detail })
      this.dispatch("action", { detail: { id, ...detail } })
      let succeeded = true
      if (waits.length > 0) {
        this.#busy(button, true)
        const results = await Promise.allSettled(waits)
        succeeded = results.every((result) => result.status === "fulfilled")
        this.#busy(button, false)
      }
      if (id === "confirm" && succeeded) this.#confirmed = true
    } finally {
      this.#running = false
      this.#disarm()
      this.#reflect()
    }
  }

  // Escape takes back a first press of a button that asks for a second.
  escape(event) {
    if (event.key === "Escape" && this.#confirming) this.#disarm()
  }

  #clearSelection() {
    this.#selected.clear()
    this.#reflect()
    this.dispatch("change", { detail: { value: this.#value() } })
  }

  // The original's onBeforeAction: a listener refuses with preventDefault,
  // or answers later through waitUntil with a promise of true or false.
  async #allowed(id) {
    const waits = []
    const event = this.dispatch("before-action", {
      cancelable: true,
      detail: { id, value: this.#value(), waitUntil: (promise) => waits.push(promise) }
    })
    if (event.defaultPrevented) return false
    const results = await Promise.allSettled(waits)
    return results.every((result) => result.status === "fulfilled" && result.value !== false)
  }

  // The first press of a button with a confirm label: the label turns to
  // it, a ring pulses round the button, and the timeout puts it back.
  #arm(button) {
    this.#disarm()
    this.#confirming = button
    button.setAttribute("data-confirming", "")
    this.#paintLabel(button)
    this.#confirmTimer = setTimeout(() => this.#disarm(), this.confirmTimeoutValue)
  }

  #disarm() {
    clearTimeout(this.#confirmTimer)
    const button = this.#confirming
    this.#confirming = null
    if (!button) return
    button.removeAttribute("data-confirming")
    this.#paintLabel(button)
  }

  // While an action's promise runs its button spins and the others wait.
  #busy(button, on) {
    this.#executing = on ? button : null
    button.toggleAttribute("data-loading", on)
    if (on) button.setAttribute("aria-busy", "true")
    else button.removeAttribute("aria-busy")
    this.#reflectButtons()
  }

  #toggleAt(index) {
    const option = this.optionTargets[index]
    const id = option.dataset.id
    if (option.getAttribute("aria-disabled") === "true") return
    if (this.#single()) {
      const had = this.#selected.has(id)
      this.#selected.clear()
      if (!had) this.#selected.add(id)
    } else if (this.#selected.has(id)) {
      this.#selected.delete(id)
    } else {
      if (this.maxValue > 0 && this.#selected.size >= this.maxValue) return
      this.#selected.add(id)
    }
    this.#reflect()
    this.dispatch("change", { detail: { value: this.#value() } })
  }

  #move(event, index) {
    event.preventDefault()
    event.stopPropagation()
    if (index < 0) return
    this.#active = index
    this.#reflectTabStops()
    this.optionTargets[index]?.focus()
  }

  #next(direction) {
    const states = this.#states()
    const len = states.length
    for (let step = 1; step <= len; step++) {
      const index = (this.#active + direction * step + len) % len
      if (!states[index].disabled) return index
    }
    return this.#active
  }

  #states() {
    const locked = !this.#single() && this.maxValue > 0 && this.#selected.size >= this.maxValue
    return this.optionTargets.map((option) => {
      const selected = this.#selected.has(option.dataset.id)
      const disabled = option.hasAttribute("data-option-disabled") || (locked && !selected)
      return { selected, disabled }
    })
  }

  #reflect() {
    const states = this.#states()
    this.optionTargets.forEach((option, index) => {
      option.setAttribute("aria-selected", String(states[index].selected))
      option.setAttribute("aria-disabled", String(states[index].disabled))
    })
    if (states[this.#active]?.disabled) {
      this.#active = Math.max(0, states.findIndex((s) => !s.disabled))
    }
    this.#reflectTabStops()

    this.#reflectButtons()

    if (this.hasListTarget) this.listTarget.hidden = this.#confirmed
    if (this.hasReceiptTarget) this.receiptTarget.hidden = !this.#confirmed
    if (this.#confirmed) this.#reflectReceipt()
  }

  // Each button's disabled state (the host's, the selection's, another
  // action running) and its label.
  #reflectButtons() {
    const count = this.#selected.size
    this.buttonTargets.forEach((button) => {
      const id = button.dataset.actionId
      let disabled = button.hasAttribute("data-locked") || (this.#executing !== null && this.#executing !== button)
      if (id === "cancel") disabled ||= count === 0
      if (id === "confirm") disabled ||= count === 0 || count < this.minValue
      button.disabled = disabled
      this.#paintLabel(button)
    })
  }

  // A button's text: its confirm label while it waits for a second press,
  // else its label, Confirm's with the count as the original writes it:
  // "Confirm (2)". A shortcut rides in its name.
  #paintLabel(button) {
    const count = this.#selected.size
    let text = button.dataset.label ?? ""
    if (this.#confirming === button) text = button.dataset.confirmLabel
    else if (button.dataset.actionId === "confirm") text = !this.#single() && count > 0 ? `${this.labelValue} (${count})` : this.labelValue
    const label = button.querySelector('[data-slot="tool-ui-option-list-button-label"]')
    if (label && label.textContent !== text) label.textContent = text
    if (button.dataset.shortcut) {
      const name = `${text} (${button.dataset.shortcut})`
      if (button.getAttribute("aria-label") !== name) button.setAttribute("aria-label", name)
    }
  }

  #reflectTabStops() {
    this.optionTargets.forEach((option, index) => {
      option.tabIndex = index === this.#active ? 0 : -1
    })
  }

  #reflectReceipt() {
    let shown = 0
    this.rowTargets.forEach((row) => {
      const visible = this.#selected.has(row.dataset.id)
      row.hidden = !visible
      const separator = row.querySelector("[data-tool-ui-option-list-separator]")
      if (separator) separator.hidden = !(visible && shown > 0)
      if (visible) shown += 1
    })
  }

  #single() {
    return this.modeValue === "single"
  }

  #value() {
    const ids = this.optionTargets.map((o) => o.dataset.id).filter((id) => this.#selected.has(id))
    return this.#single() ? (ids[0] ?? null) : ids
  }
}
