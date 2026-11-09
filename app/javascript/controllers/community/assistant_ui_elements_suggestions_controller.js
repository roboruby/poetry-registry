// Flips the pressed suggestion the moment a pick is submitted, so the control
// never waits for the server. A failed post puts the server's state back; a
// Turbo morph re-reads the DOM as the new truth.
//
// Adapted from @assistant-ui/elements-suggestions (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.remember()
  }

  morphed() {
    this.remember()
  }

  pick(event) {
    const submitter = event.submitter
    if (!submitter || submitter.tagName !== "BUTTON") return
    this.remember()
    this.buttons().forEach((button) => this.press(button, button === submitter))
  }

  settled(event) {
    if (event.detail && event.detail.success === false) {
      this.buttons().forEach((button, index) => this.press(button, this.serverState[index]))
    } else {
      this.remember()
    }
  }

  buttons() {
    return Array.from(this.element.querySelectorAll('[data-slot="assistant-ui-elements-suggestions-suggestion"]'))
  }

  remember() {
    this.serverState = this.buttons().map((button) => button.getAttribute("aria-pressed") === "true")
  }

  press(button, on) {
    const value = String(on)
    if (button.getAttribute("aria-pressed") !== value) button.setAttribute("aria-pressed", value)
  }
}
