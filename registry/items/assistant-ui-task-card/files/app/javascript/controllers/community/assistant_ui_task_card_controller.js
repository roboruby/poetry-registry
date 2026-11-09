// A task group's Show N more: reveals the next page of lanes at once (the
// server rendered every lane, those past the first page hidden), then
// relabels the button or hides it when none are left. A Turbo morph puts
// the server's page back, so the reader's count is re-applied after one.
//
// Adapted from @assistant-ui/task-card (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["lane", "more"]
  static values = { page: { type: Number, default: 4 } }

  connect() {
    this.shownCount = null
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
    if (this.shownCount === null || !this.element.contains(event.target)) return
    queueMicrotask(() => this.#apply(this.shownCount))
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
