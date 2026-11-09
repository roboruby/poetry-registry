// The canvas's copy button: a click writes the document body's text, one
// line per paragraph, to the clipboard. The body is read at click time,
// so lines a Turbo Stream appended are copied too.
//
// Adapted from @assistant-ui/elements-canvas-split (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import { teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  static targets = ["body"]

  #copier

  connect() {
    this.#copier = useClipboard(this)
  }

  disconnect() {
    teardown(this)
  }

  async copy() {
    if (!this.hasBodyTarget) return

    const lines = [...this.bodyTarget.querySelectorAll('[data-slot="assistant-ui-elements-canvas-split-line"]')]
    const text = lines.map((line) => line.textContent.trim()).filter(Boolean).join("\n")
    if (text) await this.#copier.copy(text)
  }
}
