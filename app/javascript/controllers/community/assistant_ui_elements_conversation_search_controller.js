// The conversation search's browser work: Previous and Next step the active
// match with wrap-around, update the count, show that match's snippet (its
// fade replays as it leaves display:none) and set the ticks' data-active,
// then dispatch community--assistant-ui-elements-conversation-search:step
// with the hit id so a host can scroll to it. State is read from the
// markup's data-active, so a server render and a morph are the truth.
//
// Adapted from @assistant-ui/elements-conversation-search (MIT, Copyright
// (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-conversation-search"
const SNIPPET = `[data-slot="${SLOT}-snippet"]`
const TICK = `[data-slot="${SLOT}-tick"]`
const COUNT = `[data-slot="${SLOT}-count"]`
const BUTTON = `[data-slot="${SLOT}-prev"], [data-slot="${SLOT}-next"]`

export default class extends Controller {
  static events = ["step"]

  step(event) {
    const button = event.target.closest?.(BUTTON)
    if (!button || !this.element.contains(button)) return

    const snippets = this.#snippets()
    if (snippets.length === 0) return

    const current = Math.max(snippets.findIndex((s) => s.dataset.active === "true"), 0)
    const delta = Number(button.dataset.delta) || 0
    const next = (current + delta + snippets.length) % snippets.length
    this.#show(next)
    this.dispatch("step", { detail: { id: snippets[next].dataset.hitId, index: next } })
  }

  #snippets() {
    return Array.from(this.element.querySelectorAll(SNIPPET))
  }

  #show(index) {
    const snippets = this.#snippets()
    snippets.forEach((snippet, i) => { snippet.dataset.active = String(i === index) })
    this.element.querySelectorAll(TICK).forEach((tick, i) => { tick.dataset.active = String(i === index) })
    const count = this.element.querySelector(COUNT)
    if (count) count.textContent = `${index + 1}/${snippets.length}`
  }
}
