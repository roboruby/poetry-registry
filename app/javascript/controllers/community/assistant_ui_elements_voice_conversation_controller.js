// Flips the mute state in the DOM the moment the mute form is submitted, so
// the control never waits for the server: the root's data-muted, the button's
// aria-pressed and aria-label, and the hidden field's next value. A failed
// submit puts them back; a Turbo morph re-reads the server's markup.
//
// Adapted from @assistant-ui/elements-voice-conversation (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "mute", "field"]

  disconnect() {
    clearTimeout(this.pending)
  }

  /** On submit: flip after the form's data is read (the field holds the new value). */
  toggle() {
    const before = this.element.dataset.muted === "true"
    this.before = before
    clearTimeout(this.pending)
    this.pending = setTimeout(() => this.#apply(!before), 0)
  }

  /** A failed submit restores the state from before the click. */
  settle(event) {
    if (event.detail?.success === false && this.before !== undefined) this.#apply(this.before)
  }

  /** After a morph the server's markup is the truth; re-apply the derived bits. */
  reread() {
    this.#apply(this.element.dataset.muted === "true")
  }

  #apply(muted) {
    const value = String(muted)
    if (this.element.dataset.muted !== value) this.element.dataset.muted = value
    if (this.hasMuteTarget) {
      const label = muted ? "Turn the microphone on" : "Turn the microphone off"
      if (this.muteTarget.getAttribute("aria-pressed") !== value) this.muteTarget.setAttribute("aria-pressed", value)
      if (this.muteTarget.getAttribute("aria-label") !== label) this.muteTarget.setAttribute("aria-label", label)
    }
    if (this.hasFieldTarget) {
      const next = String(!muted)
      if (this.fieldTarget.value !== next) this.fieldTarget.value = next
    }
  }
}
