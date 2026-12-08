// A task group's Show N more: reveals the next page of lanes at once (the
// server rendered every lane, those past the first page hidden), then
// relabels the button or hides it when none are left. A Turbo morph puts
// the server's page back, so the reader's count is re-applied after one.
//
// A waiting task's option with confirm: opens its confirm step in place of
// the choices instead of posting (the server rendered each step hidden),
// focus moving to the step; Back returns to the choices and to the option.
// A morph keeps the step that is open.
//
// Adapted from @assistant-ui/task-card (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["lane", "more", "choices", "confirm", "opener"]
  static values = { page: { type: Number, default: 4 } }

  connect() {
    this.shownCount = null
    this.confirming = null
  }

  confirm(event) {
    event.preventDefault()
    this.confirming = event.currentTarget.dataset.option
    this.#applyConfirm()
    this.#panel(this.confirming)?.focus({ preventScroll: true })
  }

  back() {
    const option = this.confirming
    this.confirming = null
    this.#applyConfirm()
    this.openerTargets.find((button) => button.dataset.option === option)?.focus({ preventScroll: true })
  }

  more() {
    const visible = this.laneTargets.filter((lane) => !lane.hidden).length
    const firstNew = this.laneTargets[visible]
    this.shownCount = visible + this.pageValue
    this.#apply(this.shownCount)
    if (this.hasMoreTarget && this.moreTarget.hidden && firstNew) {
      const focusable = firstNew.querySelector("button:not([disabled]), a[href], [tabindex]")
      if (focusable) focusable.focus()
    }
  }

  morphed(event) {
    if (!this.element.contains(event.target)) return
    queueMicrotask(() => {
      if (this.shownCount !== null) this.#apply(this.shownCount)
      if (this.confirming !== null) this.#applyConfirm()
    })
  }

  #applyConfirm() {
    if (this.confirming !== null && !this.#panel(this.confirming)) this.confirming = null
    if (this.hasChoicesTarget) this.choicesTarget.hidden = this.confirming !== null
    this.confirmTargets.forEach((panel) => { panel.hidden = panel.dataset.option !== this.confirming })
  }

  #panel(option) {
    return this.confirmTargets.find((panel) => panel.dataset.option === option)
  }

  #apply(count) {
    this.laneTargets.forEach((lane, index) => {
      const hide = index >= count
      if (lane.hidden !== hide) lane.hidden = hide
    })
    if (!this.hasMoreTarget) return
    const hidden = Math.max(0, this.laneTargets.length - count)
    this.moreTarget.hidden = hidden === 0
    if (hidden > 0) this.moreTarget.textContent = `Show ${Math.min(hidden, this.pageValue)} more`
  }
}
