// The terminal's copy and collapse. Copy writes stdout and stderr, as
// shown (their ANSI codes already rendered away), joined by a newline;
// for two seconds the root wears data-copied="true" (CSS swaps the copy
// glyph for a check) and the button's name reads "Copied". The toggle
// flips the root's data-collapsed (CSS caps the height, shows the fade
// and swaps the label) and aria-expanded, and dispatches
// community--tool-ui-terminal:toggle with { expanded }. A Turbo morph
// puts the server's markup back, so both states are re-applied after one.
//
// Adapted from tool-ui's terminal (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  static targets = ["copy", "stdout", "stderr", "toggle"]
  static values = { copyLabel: String, copiedLabel: String }

  #copier
  #copied = false
  #expanded = false
  #morphQueued = false

  connect() {
    this.#expanded = this.element.dataset.collapsed === "false"
    this.#copied = false
    this.#copier = useClipboard(this, { onChange: (copied) => { this.#copied = copied; this.#reflect() } })
    useListen(this, this.element, "turbo:morph-element", () => this.#morphed())
    this.#reflect()
  }

  disconnect() {
    teardown(this)
  }

  async copy(event) {
    event.preventDefault()
    const text = [...this.stdoutTargets, ...this.stderrTargets].map((node) => node.textContent).join("\n")
    if (text === "") return

    await this.#copier.copy(text)
  }

  toggle(event) {
    event.preventDefault()
    this.#expanded = !this.#expanded
    this.#reflect()
    this.dispatch("toggle", { detail: { expanded: this.#expanded } })
  }

  #reflect() {
    this.element.setAttribute("data-copied", String(this.#copied))
    if (this.hasCopyTarget && !this.copyTarget.disabled) {
      this.copyTarget.setAttribute("aria-label", this.#copied ? this.copiedLabelValue : this.copyLabelValue)
    }
    if (!this.element.hasAttribute("data-collapsed")) return

    this.element.dataset.collapsed = this.#expanded ? "false" : "true"
    if (this.hasToggleTarget) this.toggleTarget.setAttribute("aria-expanded", String(this.#expanded))
  }

  // A morph fires once per element it touches; re-apply once per burst.
  #morphed() {
    if (this.#morphQueued) return

    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      this.#reflect()
    })
  }
}
