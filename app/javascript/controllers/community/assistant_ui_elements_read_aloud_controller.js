// The read-aloud card's browser work. On the play/pause form's submit it
// flips the root's data-playing, the button's aria-label and its next value
// at once; a failed submit puts them back; a Turbo morph re-reads the
// server's state. The host owns speech and timing.
//
// Adapted from @assistant-ui/elements-read-aloud (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "toggle"]

  connect() {
    this.onMorph = () => queueMicrotask(() => this.sync())
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.sync()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  // The server's state is whatever the button would send next, inverted.
  sync() {
    if (!this.hasToggleTarget) return
    const playing = this.toggleTarget.value === "false"
    this.serverPlaying = playing
    this.apply(playing)
  }

  submitted() {
    this.apply(!this.currentlyPlaying())
  }

  settled(event) {
    if (event.detail && event.detail.success === false) this.apply(this.serverPlaying)
  }

  currentlyPlaying() {
    return this.element.dataset.playing === "true"
  }

  apply(playing) {
    const value = playing ? "true" : "false"
    if (this.element.dataset.playing !== value) this.element.dataset.playing = value
    if (!this.hasToggleTarget) return
    const label = playing ? "Pause" : "Play"
    if (this.toggleTarget.getAttribute("aria-label") !== label) this.toggleTarget.setAttribute("aria-label", label)
    const next = playing ? "false" : "true"
    if (this.toggleTarget.value !== next) this.toggleTarget.value = next
  }
}
