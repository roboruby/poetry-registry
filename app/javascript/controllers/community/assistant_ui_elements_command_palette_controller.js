import { Controller } from "@hotwired/stimulus"

// The palette's two browser jobs around poetry_command: a picked command
// (Enter or a click, poetry:command:select) posts its id through the
// hidden form when the host gave a run_url, and the empty message follows
// the live query (poetry:command:filter). Filtering, arrow keys and the
// highlight stay poetry_command's own.
//
// Adapted from @assistant-ui/elements-command-palette (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
export default class extends Controller {
  static targets = ["form", "query"]

  run(event) {
    if (!this.hasFormTarget) return

    const id = event.detail?.value
    if (!id) return

    const input = this.formTarget.querySelector('input[name="id"]')
    if (input) input.value = id
    this.formTarget.requestSubmit()
  }

  filter(event) {
    const query = event.detail?.query ?? ""

    // The query span sits inside command-list, which poetry_command watches
    // with a MutationObserver: with no match left, a mutation re-runs its
    // filter pass, which fires this event again. Write only on a change.
    for (const target of this.queryTargets) {
      if (target.textContent !== query) target.textContent = query
    }
  }
}
