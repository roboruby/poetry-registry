// The Eve chat block's browser work, nothing the server owns: Enter in the
// composer sends the form (Shift+Enter keeps a newline, an IME composition
// keeps its Enter), Edit swaps a user message for its edit composer at once
// and focuses it, Cancel or Escape swaps back and returns focus to Edit. A
// Turbo morph puts the server's markup back, so the open edits are
// re-applied after one. Files dragged over the composer mark it
// data-dragging="true" (the dashed dropzone look), and dropped there they
// join the files already in the composer's file input, which sends them
// with the message, as the add button's choice does. Load earlier says
// "Loading earlier messages" in its status region while its request runs,
// and a keyboard user on it when the last page takes it away continues
// from the next control, as in the original. With dictation, Poetry's
// dictation controller listens and presses the microphone (aria-pressed);
// this one gives the microphone's tooltip the original's words for each
// state and keeps a press on it from taking focus out of the field.
//
// Adapted from assistant-ui's eve-chat (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const FOCUSABLE = "a[href], button:not([disabled]), input:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex='-1']):not([disabled])"
const EARLIER = '[data-slot="assistant-ui-eve-chat-load-earlier"]'

const nextFocusable = (start) => {
  for (let element = start.nextElementSibling; element; element = element.nextElementSibling) {
    const target = element.matches(FOCUSABLE) ? element : element.querySelector(FOCUSABLE)
    if (target instanceof HTMLElement) return target
  }
  return null
}

export default class extends Controller {
  connect() {
    this.onEarlierFocus = (event) => {
      const slot = event.target.closest?.(EARLIER)
      if (slot) this.earlierFocused = { element: event.target, slot }
    }
    this.element.addEventListener("focusin", this.onEarlierFocus)
    this.earlierObserver = new MutationObserver(() => this.#earlierGone())
    this.earlierObserver.observe(this.element, { childList: true, subtree: true })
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
    this.element.removeEventListener("focusin", this.onEarlierFocus)
    this.earlierObserver.disconnect()
  }

  earlierStart(event) {
    const status = event.currentTarget.closest(EARLIER)?.querySelector('[role="status"]')
    if (status) status.textContent = "Loading earlier messages"
  }

  earlierEnd(event) {
    const status = event.currentTarget.closest(EARLIER)?.querySelector('[role="status"]')
    if (status) status.textContent = ""
  }

  // The button gone with focus on it and focus lost: on to the next control.
  #earlierGone() {
    const focused = this.earlierFocused
    if (!focused || focused.element.isConnected) return
    this.earlierFocused = null
    const status = focused.slot.querySelector('[role="status"]')
    if (status) status.textContent = ""
    const active = document.activeElement
    if (active && active !== document.body) return
    if (focused.slot.isConnected) nextFocusable(focused.slot)?.focus()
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

  dragOver(event) {
    if (!this.carriesFiles(event)) return

    event.preventDefault()
    if (event.currentTarget.dataset.dragging !== "true") event.currentTarget.dataset.dragging = "true"
  }

  dragLeave(event) {
    const shell = event.currentTarget
    if (event.relatedTarget && shell.contains(event.relatedTarget)) return

    delete shell.dataset.dragging
  }

  drop(event) {
    if (!this.carriesFiles(event)) return

    event.preventDefault()
    const shell = event.currentTarget
    delete shell.dataset.dragging
    const input = shell.querySelector('input[type="file"]')
    if (!input || event.dataTransfer.files.length === 0) return

    const files = new DataTransfer()
    for (const file of input.files) files.items.add(file)
    for (const file of event.dataTransfer.files) files.items.add(file)
    input.files = files.files
    input.dispatchEvent(new Event("change", { bubbles: true }))
  }

  // Only a drag that carries files: a text drag into the field keeps the
  // browser's own drop.
  carriesFiles(event) {
    return Array.from(event.dataTransfer?.types || []).includes("Files")
  }

  turn(id) {
    return Array.from(this.element.querySelectorAll("[data-message-id]")).find((turn) => turn.dataset.messageId === id)
  }
}
