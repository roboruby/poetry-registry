// Flips the schedule card's switch at once: on the toggle form's submit it
// sets the root's data-enabled, the switch's aria-checked and aria-label and
// the submit's value, without waiting for the server. A failed submit puts
// the previous state back; the server's markup (a Turbo Stream or a morph)
// is the truth, so a morph only forgets the remembered state.
//
// Adapted from @assistant-ui/elements-schedule-card (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-schedule-card"

export default class extends Controller {
  toggled(event) {
    if (!event.target.closest("form") || !this.#switch()) return
    const before = this.#enabled()
    this.before = before
    // Turbo reads the form's fields during this event: flip a tick later.
    setTimeout(() => this.#apply(!before), 0)
  }

  settled(event) {
    if (event.detail?.success === false && this.before !== undefined) this.#apply(this.before)
    this.before = undefined
  }

  morphed() { this.before = undefined }

  #enabled() { return this.element.dataset.enabled === "true" }

  #switch() { return this.element.querySelector(`[data-slot="${SLOT}-switch"]`) }

  #apply(enabled) {
    const root = this.element
    const toggle = this.#switch()
    const name = root.querySelector(`[data-slot="${SLOT}-name"]`)?.textContent ?? ""
    const set = (el, attr, value) => { if (el && el.getAttribute(attr) !== value) el.setAttribute(attr, value) }
    set(root, "data-enabled", String(enabled))
    set(toggle, "aria-checked", String(enabled))
    set(toggle, "aria-label", `${enabled ? "Pause" : "Resume"} ${name}`)
    if (toggle && toggle.tagName === "BUTTON" && toggle.type === "submit") {
      const value = String(!enabled)
      if (toggle.value !== value) toggle.value = value
    }
  }
}
