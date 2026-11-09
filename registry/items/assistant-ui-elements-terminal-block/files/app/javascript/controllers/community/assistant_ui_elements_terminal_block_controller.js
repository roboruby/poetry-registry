// The terminal block's browser work. Copy writes the output lines the
// server handed over (escapes already removed), joined by newlines, to the
// clipboard through Poetry's useClipboard and sets the root's data-copied
// (the copy glyph swaps for a check) until the behaviour's two-second reset.
// Show all / Show less is local state: it un-hides the lines the server
// rendered hidden, flips aria-expanded and the label, writing only on change,
// and re-applies both after a Turbo morph puts the server's markup back.
//
// Adapted from @assistant-ui/elements-terminal-block (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import { teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  static targets = ["copy", "toggle", "extra"]
  static values = { lines: Array, moreLabel: String }

  #copier
  #copying = false
  #expanded = false
  #pending = false

  connect() {
    this.#copier = useClipboard(this, { onChange: (copied) => this.#showCopied(copied) })
    this.#expanded = this.hasToggleTarget && this.toggleTarget.getAttribute("aria-expanded") === "true"
  }

  disconnect() {
    teardown(this)
  }

  async copy() {
    await this.#copier.copy(this.linesValue.join("\n"))
  }

  toggle() {
    this.#expanded = !this.#expanded
    this.#apply()
  }

  morphed() {
    if (this.#pending) return
    this.#pending = true
    queueMicrotask(() => {
      this.#pending = false
      this.#apply()
      if (this.#copying) this.#showCopied(true)
    })
  }

  #apply() {
    if (!this.hasToggleTarget) return
    const toggle = this.toggleTarget
    const expanded = String(this.#expanded)
    if (toggle.getAttribute("aria-expanded") !== expanded) toggle.setAttribute("aria-expanded", expanded)
    const label = this.#expanded ? "Show less" : this.moreLabelValue
    if (toggle.textContent !== label) toggle.textContent = label
    for (const line of this.extraTargets) {
      if (line.hidden === this.#expanded) line.hidden = !this.#expanded
    }
  }

  #showCopied(copied) {
    this.#copying = copied
    const value = String(copied)
    if (this.element.dataset.copied !== value) this.element.dataset.copied = value
  }
}
