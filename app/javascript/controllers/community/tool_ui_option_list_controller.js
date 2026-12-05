// The option list's selection: a click, Enter or Space toggles an option
// (one in single mode, up to max in multi), the arrows, Home and End move a
// roving focus, Escape and Clear empty the selection, and Confirm swaps the
// list for its receipt. Each step dispatches community--tool-ui-option-list:
// change, :cancel or :confirm with { value } for the page to act on.
//
// Adapted from tool-ui's option-list (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["option", "clear", "confirm", "confirmLabel", "list", "receipt", "row"]
  static values = { mode: String, max: Number, min: Number, label: String }
  static events = ["change", "cancel", "confirm"]

  #selected = new Set()
  #active = 0
  #confirmed = false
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
        if (this.#selected.size > 0) this.clear()
    }
  }

  clear(event) {
    event?.preventDefault()
    this.#selected.clear()
    this.#reflect()
    this.dispatch("change", { detail: { value: this.#value() } })
    if (event) this.dispatch("cancel", { detail: { value: this.#value() } })
  }

  confirm(event) {
    event?.preventDefault()
    if (this.#selected.size === 0 || this.#selected.size < this.minValue) return
    this.#confirmed = true
    this.#reflect()
    this.dispatch("confirm", { detail: { value: this.#value() } })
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

    const count = this.#selected.size
    if (this.hasClearTarget) this.clearTarget.disabled = count === 0
    if (this.hasConfirmTarget) this.confirmTarget.disabled = count === 0 || count < this.minValue
    if (this.hasConfirmLabelTarget) {
      // One text with the label, as the original writes it: "Confirm (2)".
      const text = !this.#single() && count > 0 ? `${this.labelValue} (${count})` : this.labelValue
      if (this.confirmLabelTarget.textContent !== text) this.confirmLabelTarget.textContent = text
    }

    if (this.hasListTarget) this.listTarget.hidden = this.#confirmed
    if (this.hasReceiptTarget) this.receiptTarget.hidden = !this.#confirmed
    if (this.#confirmed) this.#reflectReceipt()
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
