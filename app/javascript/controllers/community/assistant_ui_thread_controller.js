// The thread block's browser work, nothing the server owns: Enter in a
// composer sends its form (Shift+Enter keeps a newline, an IME composition
// keeps its Enter); typing marks the composer non-empty so the starter
// suggestions hide; Edit swaps a user turn for its edit composer at once and
// focuses it, Cancel or Escape swaps back and returns focus to Edit; a
// feedback thumb shows pressed at once while its form posts. A Turbo morph
// puts the server's markup back, so the open edits are re-applied after one.
// With dictation, Poetry's dictation controller listens and presses the
// microphone (aria-pressed); this one gives the microphone's tooltip the
// original's words for each state and keeps a press on it from taking
// focus out of the field. The jump-to-latest button is
// poetry_message_scroller's own.
//
// Adapted from assistant-ui's thread (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.editing = new Set()
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.editing.forEach((id) => this.turn(id)?.setAttribute("data-editing", "true"))
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    // Every write of the microphone's pressed state (a press, the end, a
    // morph put back) brings its tooltip along.
    this.dictateObserver = new MutationObserver((records) => records.forEach((record) => this.#dictateTooltip(record.target)))
    this.dictateObserver.observe(this.element, { subtree: true, attributes: true, attributeFilter: ["aria-pressed"] })
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    this.dictateObserver.disconnect()
  }

  // The microphone's pointerdown: the press leaves focus in the field.
  holdFocus(event) {
    event.preventDefault()
  }

  // The microphone's tooltip for its state, as the original's: "Voice
  // input" at rest, "Stop dictation" while it listens. Its name stays as
  // it is, and aria-pressed says it listens. Written only when it differs.
  #dictateTooltip(button) {
    if (!button.dataset?.dictateTooltips) return

    const tooltips = JSON.parse(button.dataset.dictateTooltips)
    const tooltip = button.getAttribute("aria-pressed") === "true" ? tooltips.stop : tooltips.start
    const bubble = document.getElementById(button.id.replace(/-trigger$/, "-content"))
    const text = bubble && Array.from(bubble.childNodes).find((node) => node.nodeType === Node.TEXT_NODE && node.data.trim() !== "")
    if (text && text.data.trim() !== tooltip) text.data = tooltip
  }

  send(event) {
    if (event.key !== "Enter" || event.shiftKey || event.isComposing || event.keyCode === 229) return

    event.preventDefault()
    event.target.form?.requestSubmit()
  }

  typed(event) {
    this.element.setAttribute("data-composer-empty", event.target.value.trim() === "" ? "true" : "false")
  }

  edit(event) {
    const turn = event.currentTarget.closest("[data-message-id]")
    if (!turn) return

    this.editing.add(turn.dataset.messageId)
    turn.setAttribute("data-editing", "true")
    const field = turn.querySelector("[data-edit-field]")
    if (field) {
      field.focus()
      field.setSelectionRange(field.value.length, field.value.length)
    }
  }

  cancel(event) {
    const turn = event.currentTarget.closest("[data-message-id]")
    if (!turn) return

    this.editing.delete(turn.dataset.messageId)
    turn.removeAttribute("data-editing")
    turn.querySelector("[data-edit-trigger]")?.focus()
  }

  editKey(event) {
    if (event.key === "Escape" && !event.isComposing) {
      event.preventDefault()
      this.cancel(event)
    } else {
      this.send(event)
    }
  }

  feedback(event) {
    const pressed = event.currentTarget
    pressed.closest("form")?.querySelectorAll("[data-submitted]").forEach((button) => {
      button.setAttribute("data-submitted", button === pressed ? "true" : "false")
    })
  }

  turn(id) {
    return Array.from(this.element.querySelectorAll("[data-message-id]")).find((turn) => turn.dataset.messageId === id)
  }
}
