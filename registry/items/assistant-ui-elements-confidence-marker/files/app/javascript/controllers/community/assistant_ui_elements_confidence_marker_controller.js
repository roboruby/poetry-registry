// Moves the confidence marker's hovered claim in the browser: pointerenter and
// focus on a claim mark it hovered (data-hovered, aria-describedby, the pill
// rebuilt with its label, basis, level and entrance); pointerleave and blur
// clear it. Each claim carries its own label and basis as data attributes.
//
// Adapted from @assistant-ui/elements-confidence-marker (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const CLAIM = '[data-slot="assistant-ui-elements-confidence-marker-claim"]'

export default class extends Controller {
  static values = { basisId: String, pillClass: String, dotClass: String }

  #hovered = null
  #enter = (event) => { const claim = event.target.closest?.(CLAIM); if (claim && this.element.contains(claim)) this.#set(claim) }
  #leave = (event) => { const claim = event.target.closest?.(CLAIM); if (claim && this.element.contains(claim)) this.#set(null) }
  #onMorph = (event) => { if (this.element.contains(event.target) || event.target.contains?.(this.element)) this.#apply(false) }

  connect() {
    for (const name of ["pointerenter", "focus"]) this.element.addEventListener(name, this.#enter, true)
    for (const name of ["pointerleave", "blur"]) this.element.addEventListener(name, this.#leave, true)
    document.addEventListener("turbo:morph-element", this.#onMorph)
  }

  disconnect() {
    for (const name of ["pointerenter", "focus"]) this.element.removeEventListener(name, this.#enter, true)
    for (const name of ["pointerleave", "blur"]) this.element.removeEventListener(name, this.#leave, true)
    document.removeEventListener("turbo:morph-element", this.#onMorph)
  }

  #set(claim) {
    this.#hovered = claim ? claim.dataset.claimId : null
    this.#apply(true)
  }

  #apply(replay) {
    const row = this.element.querySelector("[data-pill-row]")
    let active = null
    for (const claim of this.element.querySelectorAll(CLAIM)) {
      const on = this.#hovered !== null && claim.dataset.claimId === this.#hovered
      if (on) active = claim
      if (on) { claim.dataset.hovered = "true"; claim.setAttribute("aria-describedby", this.basisIdValue) }
      else { delete claim.dataset.hovered; claim.removeAttribute("aria-describedby") }
    }
    if (!row) return
    const current = row.querySelector('[data-slot="assistant-ui-elements-confidence-marker-basis"]')
    if (!active) { current?.remove(); return }
    const text = `${active.dataset.label} · ${active.dataset.basis}`
    if (current && !replay && current.dataset.confidence === active.dataset.confidence && current.textContent.trim() === text) return
    current?.remove()
    const pill = document.createElement("span")
    pill.id = this.basisIdValue
    pill.setAttribute("role", "status")
    pill.className = `group ${this.pillClassValue}`
    pill.dataset.slot = "assistant-ui-elements-confidence-marker-basis"
    pill.dataset.confidence = active.dataset.confidence
    const dot = document.createElement("span")
    dot.setAttribute("aria-hidden", "true")
    dot.className = this.dotClassValue
    dot.dataset.slot = "assistant-ui-elements-confidence-marker-dot"
    pill.append(dot, document.createTextNode(text))
    row.append(pill)
  }
}
