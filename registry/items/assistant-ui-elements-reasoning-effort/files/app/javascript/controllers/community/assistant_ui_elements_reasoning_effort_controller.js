// The reasoning effort selector's local state: on submit the chosen level is
// pressed at once and the total, meter width and progressbar values follow its
// budget; a failed submit puts the previous level back. Writes only on change.
//
// Adapted from @assistant-ui/elements-reasoning-effort (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-reasoning-effort"
const fmt = (n) => Number(n).toLocaleString("en-US")

export default class extends Controller {
  connect() {
    this.previous = null
    this.onMorph = () => { this.previous = null }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  select(event) {
    const chosen = event.submitter
    if (!chosen || chosen.dataset.slot !== `${SLOT}-level`) return
    const current = this.levels().find((button) => button.getAttribute("aria-pressed") === "true")
    this.previous = current || null
    this.apply(chosen)
  }

  settled(event) {
    if (event.detail && event.detail.success === false && this.previous) this.apply(this.previous)
    this.previous = null
  }

  levels() {
    return Array.from(this.element.querySelectorAll(`[data-slot="${SLOT}-level"]`))
  }

  apply(chosen) {
    this.levels().forEach((button) => {
      const value = String(button === chosen)
      if (button.getAttribute("aria-pressed") !== value) button.setAttribute("aria-pressed", value)
    })
    const spent = Number(this.element.dataset.spent) || 0
    const budget = Number(chosen.dataset.budget) || 0
    const used = budget > 0 ? Math.min(100, Math.max(0, (spent / budget) * 100)) : 0
    this.write(`[data-slot="${SLOT}-total"]`, (el) => { const t = `${fmt(spent)} / ${fmt(budget)}`; if (el.textContent !== t) el.textContent = t })
    this.write(`[data-slot="${SLOT}-meter-fill"]`, (el) => { const w = `${used}%`; if (el.style.width !== w) el.style.width = w })
    this.write(`[data-slot="${SLOT}-meter"]`, (el) => {
      this.attr(el, "aria-valuenow", String(Math.round(used * 10) / 10))
      this.attr(el, "aria-valuetext", `${fmt(spent)} of ${fmt(budget)}`)
    })
  }

  write(selector, fn) {
    const el = this.element.querySelector(selector)
    if (el) fn(el)
  }

  attr(el, name, value) {
    if (el.getAttribute(name) !== value) el.setAttribute(name, value)
  }
}
