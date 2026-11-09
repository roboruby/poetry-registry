// Records a hunk's keep or discard at once, while its form posts: the hunk
// takes its decision, the buttons give way to the decision label, and the
// kept count, the left-to-review text and the Apply button are recounted from
// the hunks' data-decision. A failed post puts the hunk back to pending. The
// DOM is the only state, so a Turbo morph just recounts.
//
// Adapted from @assistant-ui/elements-reviewable-diff (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const S = "assistant-ui-elements-reviewable-diff"
const slot = (name) => `[data-slot="${S}-${name}"]`

export default class extends Controller {
  connect() {
    this.undo = new Map()
    this.recount()
  }

  decide(event) {
    const form = event.target.closest("form")
    const hunk = form?.closest(slot("hunk"))
    if (!hunk || hunk.dataset.decision !== "pending") return
    const decision = form.querySelector(slot("keep")) ? "kept" : form.querySelector(slot("discard")) ? "discarded" : null
    if (!decision) return
    this.undo.set(form, hunk)
    this.setDecision(hunk, decision)
    this.recount()
  }

  settled(event) {
    const form = event.target.closest?.("form")
    const hunk = form && this.undo.get(form)
    if (!hunk) return
    this.undo.delete(form)
    if (event.detail?.success === false) {
      this.setDecision(hunk, "pending")
      this.recount()
    }
  }

  morphed() {
    this.recount()
  }

  setDecision(hunk, decision) {
    if (hunk.dataset.decision !== decision) hunk.dataset.decision = decision
    const pending = decision === "pending"
    hunk.querySelectorAll(`${slot("actions")} form`).forEach((form) => { if (form.hidden !== !pending) form.hidden = !pending })
    const label = hunk.querySelector(slot("decision"))
    if (!label) return
    if (label.dataset.decision !== decision) label.dataset.decision = decision
    if (label.textContent !== decision) label.textContent = decision
    if (label.hidden !== pending) label.hidden = pending
  }

  recount() {
    const hunks = [...this.element.querySelectorAll(slot("hunk"))]
    const kept = hunks.filter((h) => h.dataset.decision === "kept").length
    const pending = hunks.filter((h) => h.dataset.decision === "pending").length
    this.write(slot("kept"), `${kept} of ${hunks.length} kept`)
    this.write(slot("left"), pending > 0 ? `${pending} left to review` : "All reviewed")
    const apply = this.element.querySelector(slot("apply"))
    if (apply) {
      this.write(slot("apply"), `Apply ${kept}`)
      if (apply.disabled !== pending > 0) apply.disabled = pending > 0
    }
  }

  write(selector, text) {
    const el = this.element.querySelector(selector)
    if (el && el.textContent !== text) el.textContent = text
  }
}
