// The picker's local pick: a click on a row marks it pressed and the others
// not at once (the form still posts, and the host re-renders the picker),
// and dispatches select { id }. Writes only when a value changes.
//
// Adapted from @assistant-ui/elements-model-picker (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  pick(event) {
    const row = event.currentTarget
    this.element.querySelectorAll('[data-slot="assistant-ui-elements-model-picker-row"]').forEach((other) => {
      const value = other === row ? "true" : "false"
      if (other.getAttribute("aria-pressed") !== value) other.setAttribute("aria-pressed", value)
    })
    this.dispatch("select", { detail: { id: row.dataset.modelId } })
  }
}
