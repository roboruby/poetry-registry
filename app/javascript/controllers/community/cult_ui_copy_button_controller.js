// The copy button: a click writes the text value to the clipboard (the
// Clipboard API, else a hidden textarea), then for two seconds the root
// wears data-copied="true" (CSS swaps the glyphs off it), the button's
// name reads "Copied to clipboard" and the live region says "Copied". A
// Turbo morph during those two seconds puts the server's resting markup
// back, so the copied state is re-applied after one.
//
// Adapted from cult-ui's copy-button (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const RESET_MS = 2000

export default class extends Controller {
  static targets = ["status"]
  static values = { text: String, label: String, copiedLabel: String, message: String }

  #copier
  #copied = false
  #frame = 0
  #morphQueued = false

  connect() {
    // A Turbo snapshot taken mid-copy, or a reconnect, brings the copied
    // markup back with no timer to clear it: start at rest.
    if (this.#copied || this.element.getAttribute("data-copied") === "true") this.#set(false)
    this.#copier = useClipboard(this, { resetAfter: RESET_MS, onChange: (copied) => this.#set(copied) })
    useListen(this, this.element, "turbo:morph-element", () => this.#morphed())
    scopeOf(this).defer(() => cancelAnimationFrame(this.#frame))
  }

  disconnect() {
    teardown(this)
  }

  async copy() {
    if (this.textValue === "") return

    await this.#copier.copy(this.textValue)
  }

  #set(copied) {
    this.#copied = copied
    this.#reflect()
    this.#announce(copied ? this.messageValue : "")
  }

  #reflect() {
    this.element.setAttribute("data-copied", String(this.#copied))
    this.element.setAttribute("aria-label", this.#copied ? this.copiedLabelValue : this.labelValue)
  }

  // Cleared at once, written on the next frame, so a repeat is heard again.
  #announce(message) {
    cancelAnimationFrame(this.#frame)
    if (!this.hasStatusTarget) return

    this.statusTarget.textContent = ""
    if (message) this.#frame = requestAnimationFrame(() => { this.statusTarget.textContent = message })
  }

  // A morph fires once per element it touches; re-apply once per burst.
  #morphed() {
    if (this.#morphQueued) return

    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      if (this.#copied) this.#reflect()
    })
  }
}
