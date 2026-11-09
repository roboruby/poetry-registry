// The voice bar's local state: a submitted control flips the root's
// data-status, data-muted and data-state at once, so the bar never waits
// for the server. A failed request puts the attributes back; a Turbo morph
// or replace brings the server's state, which is re-read.
//
// Adapted from assistant-ui's voice (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const KEYS = ["status", "muted", "state", "mode"]

export default class extends Controller {
  connect() {
    this.saved = null
    this.onEnd = (event) => this.#ended(event)
    this.onMorph = () => { this.saved = null }
    this.element.addEventListener("turbo:submit-end", this.onEnd)
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:submit-end", this.onEnd)
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  submitted(event) {
    const step = event.params.step
    this.saved = Object.fromEntries(KEYS.map((key) => [key, this.element.dataset[key]]))
    const root = this.element.dataset
    const live = () => (root.mode === "speaking" ? "speaking" : "listening")
    if (step === "connect") this.#set({ status: "starting", state: "connecting" })
    else if (step === "mute") this.#set({ muted: "true", state: "muted" })
    else if (step === "unmute") this.#set({ muted: "false", state: live() })
    else if (step === "disconnect") this.#set({ status: "ended", state: "idle", muted: "false" })
  }

  #ended(event) {
    if (event.detail?.success === false && this.saved) this.#set(this.saved)
    this.saved = null
  }

  #set(values) {
    for (const [key, value] of Object.entries(values)) {
      if (value === undefined) delete this.element.dataset[key]
      else if (this.element.dataset[key] !== value) this.element.dataset[key] = value
    }
  }
}
