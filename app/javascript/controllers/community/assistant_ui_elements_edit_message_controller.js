// Edit a sent message: the bubble and the editor both live in the markup and
// the server hides one. Clicking the bubble shows the editor and puts the
// caret at the end of the text; Cancel (or Escape) restores the server's text,
// shows the bubble and returns focus to it. Re-applied on a Turbo morph.
//
// Adapted from @assistant-ui/elements-edit-message (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["bubble", "editor", "input"]

  connect() {
    this.editingNow = this.element.dataset.editing === "true"
    this.apply()
  }

  start() {
    if (this.editingNow) return
    this.editingNow = true
    this.apply()
    const input = this.inputTarget
    input.focus()
    input.setSelectionRange(input.value.length, input.value.length)
    this.dispatch("start")
  }

  cancel() {
    if (!this.editingNow) return
    this.editingNow = false
    this.inputTarget.value = this.inputTarget.defaultValue
    this.apply()
    this.bubbleTarget.querySelector("button")?.focus()
    this.dispatch("cancel")
  }

  morphed() {
    this.editingNow = this.element.dataset.editing === "true"
    this.apply()
  }

  apply() {
    const editing = this.editingNow
    if (this.element.dataset.editing !== String(editing)) this.element.dataset.editing = String(editing)
    if (this.bubbleTarget.hidden !== editing) this.bubbleTarget.hidden = editing
    if (this.editorTarget.hidden !== !editing) this.editorTarget.hidden = !editing
  }
}
