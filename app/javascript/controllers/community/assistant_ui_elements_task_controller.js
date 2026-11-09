// The task clock: while a tool call runs, rewrites the element's text every
// second from the started-at value with the same formatting the server uses.
// Stops on disconnect, re-reads on a Turbo morph, and does nothing once the
// server renders no started-at (the call completed).
//
// Adapted from @assistant-ui/elements-task (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

export function formatElapsed(ms) {
  if (ms < 1000) return "<1s"
  const seconds = ms / 1000
  if (seconds < 10) return `${(Math.floor(seconds * 10) / 10).toFixed(1)}s`
  if (seconds < 60) return `${Math.floor(seconds)}s`
  return `${Math.floor(seconds / 60)}m ${Math.floor(seconds % 60)}s`
}

export default class extends Controller {
  static values = { startedAt: Number }

  connect() {
    this.onMorph = () => this.sync()
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.sync()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    this.stop()
  }

  // A morph that adds or drops the started-at value restarts or stops the clock.
  startedAtValueChanged() {
    if (this.onMorph) this.sync()
  }

  sync() {
    this.stop()
    if (!this.hasStartedAtValue) return
    this.tick()
    this.timer = setInterval(() => this.tick(), 1000)
  }

  tick() {
    if (!this.hasStartedAtValue) return this.stop()
    const ms = Math.max(0, Date.now() - this.startedAtValue)
    this.element.textContent = formatElapsed(ms)
  }

  stop() {
    if (this.timer) clearInterval(this.timer)
    this.timer = null
  }
}
