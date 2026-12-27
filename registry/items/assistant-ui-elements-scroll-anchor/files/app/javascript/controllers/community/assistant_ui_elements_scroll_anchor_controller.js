// Plays the scroll anchor's run over the rows the server rendered: the first
// three show, one more is revealed every 1300 ms (data-state pending ->
// shown, which starts its entrance) and the view follows the bottom while
// pinned. At the fourth row it unpins (the reader looked away), so later
// rows arrive unseen and the "N new messages" pill shows; the pill jumps
// back down on click, or by itself 2400 ms after two or more are unseen.
// With every row shown and the view pinned it dispatches settled. Under
// reduced motion every row shows at once and settled fires on connect.
//
// Adapted from @assistant-ui/elements-scroll-anchor (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { useInterval, useTimeout } from "@poetry/controllers/behaviors/interval"
import { teardown } from "@poetry/controllers/helpers/scope"

const INITIAL_COUNT = 3
const APPEND_MS = 1300
const JUMP_AFTER_MS = 2400
const SLOT = "assistant-ui-elements-scroll-anchor"

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static values = { paused: Boolean }

  #count = INITIAL_COUNT
  #pinned = true
  #seen = INITIAL_COUNT
  #settled = false
  #cancelJump = null
  #onMorph = (event) => {
    if (this.element.contains(event.target) || event.target.contains?.(this.element)) this.#apply()
  }

  connect() {
    const reduced = reducedMotion()
    this.#count = reduced && !this.pausedValue ? Math.max(INITIAL_COUNT, this.#rows().length) : INITIAL_COUNT
    this.#pinned = true
    this.#seen = this.#count
    this.#settled = false
    this.#apply()
    this.#follow(reduced ? "instant" : undefined)
    this.#checkSettled()
    if (!this.pausedValue && !reduced) useInterval(this, () => this.#tick(), APPEND_MS)
    document.addEventListener("turbo:morph-element", this.#onMorph)
  }

  disconnect() {
    document.removeEventListener("turbo:morph-element", this.#onMorph)
    this.#cancelJump = null
    teardown(this)
  }

  // The pill: scroll smoothly to the bottom, pin again, everything seen.
  jump() {
    this.#viewport()?.scrollTo({ top: this.#viewport().scrollHeight, behavior: "smooth" })
    const wasPinned = this.#pinned
    this.#pinned = true
    this.#seen = this.#count
    this.#checkSettled()
    if (!wasPinned) this.#follow()
    this.#apply()
    this.#scheduleJump()
  }

  #tick() {
    if (this.#count >= this.#rows().length) return
    this.#count += 1
    this.#apply()
    // The original's effects, in their order, for this commit: settled,
    // the unpin at the fourth row, then the pinned follow (the unpin lands
    // one commit later, so the follow still runs for that row).
    this.#checkSettled()
    const unpin = this.#count === INITIAL_COUNT + 1
    if (unpin) {
      this.#seen = this.#count
      this.#viewport()?.scrollTo({ top: 0, behavior: "smooth" })
    }
    if (this.#pinned) this.#follow()
    if (unpin) {
      this.#pinned = false
      this.#apply()
    }
    this.#scheduleJump()
  }

  #scheduleJump() {
    this.#cancelJump?.()
    this.#cancelJump = null
    if (this.pausedValue || this.#pinned || this.#count - this.#seen < 2) return
    this.#cancelJump = useTimeout(this, () => { this.#cancelJump = null; this.jump() }, JUMP_AFTER_MS)
  }

  #checkSettled() {
    const done = this.#count >= this.#rows().length && this.#pinned
    if (done && !this.#settled) this.dispatch("settled")
    this.#settled = done
  }

  #follow(behavior) {
    const viewport = this.#viewport()
    if (viewport) viewport.scrollTo(behavior ? { top: viewport.scrollHeight, behavior } : { top: viewport.scrollHeight })
  }

  // Writes the state to the DOM, only where it changed.
  #apply() {
    this.#rows().forEach((row, index) => {
      const state = index < this.#count ? "shown" : "pending"
      if (row.dataset.state !== state) row.dataset.state = state
    })
    const pinned = String(this.#pinned)
    if (this.element.dataset.pinned !== pinned) this.element.dataset.pinned = pinned

    const fresh = this.#pinned ? 0 : Math.min(this.#count, this.#rows().length) - this.#seen
    const button = this.element.querySelector(`[data-slot="${SLOT}-jump"]`)
    const label = this.element.querySelector(`[data-slot="${SLOT}-jump-count"]`)
    const hidden = this.#pinned || fresh <= 0
    if (button && button.hidden !== hidden) button.hidden = hidden
    const text = `${fresh} new ${fresh === 1 ? "message" : "messages"}`
    if (label && !hidden && label.textContent !== text) label.textContent = text
  }

  #rows() {
    return [...this.element.querySelectorAll(`[data-slot="${SLOT}-message"]`)]
  }

  #viewport() {
    return this.element.querySelector(`[data-slot="${SLOT}-viewport"]`)
  }
}
