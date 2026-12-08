// The preferences panel's local state: every control change re-derives
// whether the panel differs from its defaults (Save Changes is enabled
// only then), Cancel puts every control back, and each action dispatches
// community--tool-ui-preferences-panel:action with { id, value } for the
// page to save. A single toggle never empties: re-pressing the pressed
// pill keeps it pressed, as in the original. A promise the page passes to
// the event's waitUntil shows the pressed button's spinner and holds the
// other buttons until it settles, as the original does while its
// onAction runs.
//
// Adapted from tool-ui's preferences-panel (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const ROW = "[data-slot=tool-ui-preferences-panel-row]"

export default class extends Controller {
  static targets = ["save"]
  static values = { initial: Object }
  static events = ["action"]

  #last = new Map()
  #queued = false
  #executing = null

  connect() {
    this.#sync()
  }

  // A control changed (or a morph put the server's markup back).
  refresh(event) {
    if (event?.type === "turbo:morph-element") {
      if (this.#queued) return
      this.#queued = true
      queueMicrotask(() => {
        this.#queued = false
        this.#sync()
      })
      return
    }
    this.#sync()
  }

  async run(event) {
    const button = event.currentTarget
    if (button.disabled || this.#executing || button.hasAttribute("data-loading")) return
    const id = button.dataset.actionId
    if (id === "cancel") this.#reset()
    const waits = []
    this.dispatch("action", { detail: { id, value: this.#values(), waitUntil: (promise) => waits.push(promise) } })
    if (waits.length === 0) return
    this.#busy(button, true)
    try {
      await Promise.allSettled(waits)
    } finally {
      this.#busy(button, false)
    }
  }

  // While the page works on an action its button spins and the others wait.
  #busy(button, on) {
    this.#executing = on ? button : null
    button.toggleAttribute("data-loading", on)
    if (on) button.setAttribute("aria-busy", "true")
    else button.removeAttribute("aria-busy")
    this.#sync()
  }

  #held(button) {
    return this.#executing !== null && this.#executing !== button
  }

  #sync() {
    for (const row of this.#rows()) {
      if (row.dataset.preferenceType !== "toggle") continue
      const id = row.dataset.preferenceId
      const value = this.#read(row)
      if (value === "" && this.#last.has(id)) this.#group(row)?.setValue(this.#last.get(id))
      else this.#last.set(id, value)
    }
    const values = this.#values()
    const dirty = Object.keys(values).some((id) => values[id] !== this.initialValue[id])
    for (const save of this.saveTargets) save.disabled = save.hasAttribute("data-locked") || !dirty || this.#held(save)
    for (const button of this.element.querySelectorAll("[data-action-id]")) {
      if (!this.saveTargets.includes(button)) button.disabled = button.hasAttribute("data-locked") || this.#held(button)
    }
  }

  #reset() {
    for (const row of this.#rows()) {
      const initial = this.initialValue[row.dataset.preferenceId]
      if (initial === undefined) continue
      switch (row.dataset.preferenceType) {
        case "switch":
          this.#child(row.querySelector("[role=switch]"), "poetry--core--checked")?.set(initial === true)
          break
        case "toggle":
          this.#group(row)?.setValue(initial)
          break
        default:
          this.#child(row.querySelector("[data-slot=select]"), "poetry--core--select")?.setValue(initial)
      }
    }
    this.#sync()
  }

  #values() {
    const values = {}
    for (const row of this.#rows()) values[row.dataset.preferenceId] = this.#read(row)
    return values
  }

  #read(row) {
    switch (row.dataset.preferenceType) {
      case "switch":
        return row.querySelector("[role=switch]")?.getAttribute("aria-checked") === "true"
      case "toggle":
        return row.querySelector("[data-slot=toggle-group-item][data-pressed]")?.dataset.value ?? ""
      default:
        return row.querySelector("[data-slot=select-native]")?.value ?? ""
    }
  }

  #group(row) {
    return this.#child(row.querySelector("[data-slot=toggle-group]"), "poetry--core--toggle-group")
  }

  #child(element, identifier) {
    return element ? this.application.getControllerForElementAndIdentifier(element, identifier) : null
  }

  #rows() {
    return this.element.querySelectorAll(ROW)
  }
}
