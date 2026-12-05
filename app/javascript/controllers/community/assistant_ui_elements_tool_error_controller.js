// The tool failure's browser work. Submitting Retry shows the retrying state
// at once: the root's data-retrying turns "true" and the button disables. A
// failed submit puts back what the server rendered; a Turbo morph re-reads it.
// A card whose attempts are used up (data-exhausted) keeps Retry disabled.
//
// Adapted from @assistant-ui/elements-tool-error (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["retryForm", "retry"]

  #served = "false"

  connect() {
    this.#served = this.element.dataset.retrying || "false"
  }

  submitted(event) {
    if (!this.hasRetryFormTarget || event.target !== this.retryFormTarget) return
    this.#show("true")
    // The form data is built after this listener; disable once it is sent.
    setTimeout(() => this.#disable(true), 0)
  }

  ended(event) {
    if (!this.hasRetryFormTarget || event.target !== this.retryFormTarget) return
    if (event.detail && event.detail.success === false) this.#show(this.#served)
  }

  morphed(event) {
    if (event.target !== this.element) return
    this.#served = this.element.dataset.retrying || "false"
    this.#show(this.#served)
  }

  #show(state) {
    if (this.element.dataset.retrying !== state) this.element.dataset.retrying = state
    this.#disable(state === "true")
  }

  #disable(disabled) {
    const off = disabled || this.element.dataset.exhausted === "true"
    if (this.hasRetryTarget && this.retryTarget.disabled !== off) this.retryTarget.disabled = off
  }
}
