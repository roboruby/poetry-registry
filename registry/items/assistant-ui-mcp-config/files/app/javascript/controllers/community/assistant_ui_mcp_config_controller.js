// The MCP servers dialog's add form: Add server folds the button away,
// unfolds the form and moves focus to its Name field; Cancel and the X
// fold it back and return focus to Add server; the Bearer token field
// shows only while Auth is "Bearer token". Submitting leaves the form to
// the host, which renders it open again with add_error: on a failure. A
// Turbo morph gets back what this controller wrote.
//
// Each server card's status region is announced as the original's is: when
// a card comes back from the host (a morph, or a Turbo Stream replace of
// the card or the dialog) with a new error message, the region reads
// "Error: <message>", or else with a new status, the status label; a
// second later it is cleared. What each card last showed is remembered by
// its id for the page in view, so the first render announces nothing.
//
// Adapted from assistant-ui's mcp-config (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { useListen } from "@poetry/controllers/behaviors/listen"

const REGION = '[data-slot="assistant-ui-mcp-config-announcement"]'
const CLEAR_MS = 1000

// The status and error each card last showed, by its id, for the page in
// view: a Turbo visit brings a new body and so starts afresh.
const pages = new WeakMap()
const heard = () => {
  let cards = pages.get(document.body)
  if (!cards) pages.set(document.body, (cards = new Map()))
  return cards
}

export default class extends Controller {
  static targets = ["trigger", "form", "card"]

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

  cardTargetConnected(card) {
    this.#announce(card)
  }

  #reapply() {
    if (this.#formOpen !== null && this.hasFormTarget) this.#show(this.#formOpen)
    this.#syncAuth()
    this.cardTargets.forEach((card) => this.#announce(card))
  }

  // useServerAnnouncement: a new error message wins over a new status.
  #announce(card) {
    const region = card.querySelector(REGION)
    if (!card.id || !region) return
    const now = { status: card.dataset.connectionState, message: region.dataset.error ?? null }
    const seen = heard().get(card.id)
    heard().set(card.id, now)
    if (!seen) return
    let text = ""
    if (now.message && now.message !== seen.message) text = now.message
    else if (now.status !== seen.status) text = region.dataset.status ?? ""
    if (!text) return
    region.textContent = text
    setTimeout(() => { if (region.textContent === text) region.textContent = "" }, CLEAR_MS)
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
