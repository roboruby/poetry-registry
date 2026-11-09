// The MCP servers dialog's add form: Add server folds the button away,
// unfolds the form and moves focus to its Name field; Cancel and the X
// fold it back and return focus to Add server; the Bearer token field
// shows only while Auth is "Bearer token". Submitting leaves the form to
// the host, which renders it open again with add_error: on a failure. A
// Turbo morph gets back what this controller wrote.
//
// Adapted from assistant-ui's mcp-config (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { useListen } from "@poetry/controllers/behaviors/listen"

export default class extends Controller {
  static targets = ["trigger", "form"]

  #formOpen = null
  #queued = false

  connect() {
    useListen(this, this.element, "turbo:morph-element", () => {
      if (this.#queued) return
      this.#queued = true
      queueMicrotask(() => {
        this.#queued = false
        this.#reapply()
      })
    })
    this.#syncAuth()
  }

  open(event) {
    event?.preventDefault()
    this.#formOpen = true
    this.#show(true)
    this.formTarget.querySelector("[data-assistant-ui-mcp-config-first]")?.focus()
  }

  close(event) {
    event?.preventDefault()
    this.#formOpen = false
    this.formTarget.reset()
    this.#syncAuth()
    this.#show(false)
    if (this.hasTriggerTarget) this.triggerTarget.focus()
  }

  authChanged() {
    this.#syncAuth()
  }

  // The original closes its form once the add is submitted; a failure
  // comes back from the host already open.
  submitted() {
    this.#formOpen = null
  }

  #reapply() {
    if (this.#formOpen !== null && this.hasFormTarget) this.#show(this.#formOpen)
    this.#syncAuth()
  }

  #show(open) {
    if (!this.hasFormTarget) return
    this.formTarget.hidden = !open
    if (this.hasTriggerTarget) this.triggerTarget.hidden = open
  }

  #syncAuth() {
    if (!this.hasFormTarget) return
    const select = this.formTarget.querySelector("select")
    const auth = select ? select.value : "none"
    this.formTarget.querySelectorAll("[data-assistant-ui-mcp-config-auth]").forEach((field) => {
      const shown = field.dataset.assistantUiMcpConfigAuth === auth
      field.hidden = !shown
      field.querySelectorAll("input").forEach((input) => { input.disabled = !shown })
    })
  }
}
