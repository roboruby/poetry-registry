// The message draft's review flow. Send swaps Cancel and Send for an
// undo countdown at once; when it runs out the draft shows "Sent at ..."
// and dispatches community--tool-ui-message-draft:send for the page to
// deliver. Undo returns to review (:undo); Cancel and Escape remove the
// draft (:cancel). Read more and Show less grow and clamp a body taller
// than 280px.
//
// Adapted from tool-ui's message-draft (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { useInterval, useTimeout } from "@poetry/controllers/behaviors/interval"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"

const COLLAPSED = 280

export default class extends Controller {
  static targets = ["body", "fade", "expand", "more", "less", "chevron", "review", "sending", "countdown", "undo", "sent", "time"]
  static events = ["send", "undo", "cancel"]

  connect() {
    this.state = this.element.dataset.state || "review"
    this.expanded = false
    this.seconds = Number(this.countdownTarget.dataset.seconds) || 5
    useListen(this, this.element, "turbo:morph-element", () => {
      if (this.queued) return
      this.queued = true
      queueMicrotask(() => {
        this.queued = false
        this.#reflect()
      })
    })
    this.#measure()
  }

  disconnect() {
    this.#stopTimers()
    teardown(this)
  }

  toggle(event) {
    event?.preventDefault()
    this.expanded = !this.expanded
    this.#reflectBody()
  }

  start(event) {
    event?.preventDefault()
    if (this.state !== "review") return
    this.#set("sending")
    this.remaining = this.seconds
    this.#reflectCountdown()
    this.undoTarget.focus()
    this.stopTick = useInterval(this, () => {
      this.remaining = Math.max(0, this.remaining - 1)
      this.#reflectCountdown()
    }, 1000)
    this.stopSend = useTimeout(this, () => {
      this.#stopTimers()
      this.timeTarget.textContent = new Date().toLocaleTimeString(undefined, { hour: "numeric", minute: "2-digit" })
      this.#set("sent")
      this.dispatch("send")
    }, this.seconds * 1000)
  }

  undo(event) {
    event?.preventDefault()
    if (this.state !== "sending") return
    this.#stopTimers()
    this.#set("review")
    this.dispatch("undo")
  }

  cancel(event) {
    event?.preventDefault()
    if (this.state !== "review") return
    this.#set("cancelled")
    this.dispatch("cancel")
  }

  escape(event) {
    if (this.state === "review") this.cancel(event)
  }

  #stopTimers() {
    this.stopTick?.()
    this.stopSend?.()
    this.stopTick = this.stopSend = null
  }

  #set(state) {
    this.state = state
    this.#reflect()
  }

  #reflect() {
    this.element.dataset.state = this.state
    this.element.hidden = this.state === "cancelled"
    this.reviewTarget.hidden = this.state !== "review"
    this.sendingTarget.hidden = this.state !== "sending"
    this.sentTarget.hidden = this.state !== "sent"
    this.#reflectCountdown()
    this.#reflectBody()
  }

  #reflectCountdown() {
    if (this.state === "sending") this.countdownTarget.textContent = String(this.remaining)
  }

  #measure() {
    this.collapsible = this.bodyTarget.scrollHeight > COLLAPSED
    this.#reflectBody()
  }

  #reflectBody() {
    const body = this.bodyTarget
    const open = !this.collapsible || this.expanded
    body.style.maxHeight = !this.collapsible ? "" : open ? `${body.scrollHeight}px` : `${COLLAPSED}px`
    this.fadeTarget.hidden = !this.collapsible
    this.expandTarget.hidden = !this.collapsible
    this.expandTarget.setAttribute("aria-expanded", String(this.expanded))
    this.moreTarget.hidden = this.expanded
    this.lessTarget.hidden = !this.expanded
    for (const element of [this.fadeTarget, this.chevronTarget]) element.toggleAttribute("data-expanded", this.expanded)
  }
}
