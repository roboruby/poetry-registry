// The Eve chat block's browser work, nothing the server owns: Enter in the
// composer sends the form (Shift+Enter keeps a newline, an IME composition
// keeps its Enter), Edit swaps a user message for its edit composer at once
// and focuses it, Cancel or Escape swaps back and returns focus to Edit. A
// Turbo morph puts the server's markup back, so the open edits are
// re-applied after one.
//
// Adapted from assistant-ui's eve-chat (MIT, Copyright (c) 2026 AgentbaseAI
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
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  send(event) {
    if (event.key !== "Enter" || event.shiftKey || event.isComposing || event.keyCode === 229) return

    event.preventDefault()
    event.target.form?.requestSubmit()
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

  turn(id) {
    return Array.from(this.element.querySelectorAll("[data-message-id]")).find((turn) => turn.dataset.messageId === id)
  }
}
