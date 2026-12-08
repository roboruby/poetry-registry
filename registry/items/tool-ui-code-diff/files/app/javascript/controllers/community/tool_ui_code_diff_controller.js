// The code diff's Show full diff toggle: flips data-collapsed on the root
// (CSS clips the content to 200px and swaps the label off it) and the
// toggle's aria-expanded, at once, and dispatches
// community--tool-ui-code-diff:toggle with { expanded }. A Turbo morph puts
// the server's attributes back, so the state is re-applied after one.
//
// A fold of unchanged lines from two files holds its lines hidden in the
// table; its buttons show them, as the original's separators do: a short
// fold all at once, a longer one a hundred lines a press from the end
// pressed (start or end) or all with Expand all. The fold row moves to
// the lines still hidden, its count follows them, and it goes once none
// are left. Each press dispatches community--tool-ui-code-diff:expand
// with { gap, shown, hidden }.
//
// Adapted from tool-ui's code-diff (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const STEP = 100

export default class extends Controller {
  static targets = ["toggle"]
  static values = { expanded: Boolean }
  static events = ["toggle", "expand"]

  connect() {
    this.expanded = this.expandedValue
    this.reapply = () => queueMicrotask(() => this.apply())
    this.element.addEventListener("turbo:morph-element", this.reapply)
    this.apply()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.reapply)
  }

  toggle(event) {
    event.preventDefault()
    this.expanded = !this.expanded
    this.apply()
    this.dispatch("toggle", { detail: { expanded: this.expanded } })
  }

  expand(event) {
    event.preventDefault()
    const button = event.currentTarget
    const fold = button.closest('[data-type="gap"]')
    if (!fold) return
    const hidden = Array.from(this.element.querySelectorAll(`[data-gap-line="${fold.dataset.gap}"]`)).filter((row) => row.hidden)
    const how = button.dataset.expand
    const shown = how === "start" ? hidden.slice(0, STEP) : how === "end" ? hidden.slice(-STEP) : hidden
    shown.forEach((row) => { row.hidden = false })
    const left = hidden.filter((row) => row.hidden)
    if (left.length === 0) {
      fold.hidden = true
      this.element.querySelector('[data-slot="tool-ui-code-diff-content"]')?.focus({ preventScroll: true })
    } else {
      left[0].before(fold)
      const count = fold.querySelector('[data-slot="tool-ui-code-diff-gap-count"]')
      if (count) count.textContent = left.length === 1 ? count.dataset.one : count.textContent.replace(/\d+/, String(left.length))
      button.focus({ preventScroll: true })
    }
    this.dispatch("expand", { detail: { gap: Number(fold.dataset.gap), shown: shown.length, hidden: left.length } })
  }

  // Only a diff with the Show full diff toggle is ever clipped.
  apply() {
    if (!this.hasToggleTarget) return
    this.element.toggleAttribute("data-collapsed", !this.expanded)
    this.toggleTarget.setAttribute("aria-expanded", String(this.expanded))
  }
}
