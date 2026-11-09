// The mobile composer's browser half. The server renders every state from
// value, keyboard_open and running; this keeps the live states the original
// derives from the field's value (the mic shows only while it is empty,
// Send is disabled while it is empty), submits on Enter without Shift
// (never while an IME composes, only when not running, not empty and a
// send URL exists), sets data-keyboard-open="true" while the field has
// focus and restores the server's value when focus leaves the composer,
// and dispatches "community--assistant-ui-elements-mobile-composer:focus"
// and ":attach" (the plus button) for the host to act on.
//
// Adapted from @assistant-ui/elements-mobile-composer (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-mobile-composer"

export default class extends Controller {
  #serverKeyboard = "false"
  #onInput = () => this.#sync()
  #onKeydown = (event) => this.#keydown(event)
  #onFocusin = (event) => this.#focusin(event)
  #onFocusout = (event) => this.#focusout(event)
  #onClick = (event) => this.#click(event)
  #onMorph = () => queueMicrotask(() => this.#reapply())

  connect() {
    this.#serverKeyboard = this.element.getAttribute("data-keyboard-open") ?? "false"
    this.element.addEventListener("input", this.#onInput)
    this.element.addEventListener("keydown", this.#onKeydown)
    this.element.addEventListener("focusin", this.#onFocusin)
    this.element.addEventListener("focusout", this.#onFocusout)
    this.element.addEventListener("click", this.#onClick)
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    this.#reapply()
  }

  disconnect() {
    this.element.removeEventListener("input", this.#onInput)
    this.element.removeEventListener("keydown", this.#onKeydown)
    this.element.removeEventListener("focusin", this.#onFocusin)
    this.element.removeEventListener("focusout", this.#onFocusout)
    this.element.removeEventListener("click", this.#onClick)
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
  }

  #part(name) { return this.element.querySelector(`[data-slot="${SLOT}-${name}"]`) }
  #running() { return this.element.getAttribute("data-running") === "true" }

  // After a morph the server's attributes are back: take its keyboard
  // state as the new baseline and re-apply the focus and the field's state.
  #reapply() {
    this.#serverKeyboard = this.element.getAttribute("data-keyboard-open") ?? "false"
    if (this.element.contains(document.activeElement) && document.activeElement === this.#part("input")) {
      this.#setKeyboard("true")
    }
    this.#sync()
  }

  #sync() {
    const input = this.#part("input")
    if (!input) return
    const empty = input.value === ""
    const mic = this.#part("mic")
    if (mic && mic.hidden !== !empty) mic.hidden = !empty
    const send = this.#part("send")
    if (send && send.dataset.mode === "send") {
      const disabled = send.dataset.canSend !== "true" || empty
      if (send.disabled !== disabled) send.disabled = disabled
    }
  }

  #setKeyboard(value) {
    if (this.element.getAttribute("data-keyboard-open") !== value) this.element.setAttribute("data-keyboard-open", value)
  }

  #keydown(event) {
    const input = this.#part("input")
    if (event.target !== input || event.key !== "Enter") return
    if (event.isComposing || event.keyCode === 229) return
    // A one-line input in a form submits on any Enter (Shift too) through its
    // default button, Stop included: only the original's guard may submit.
    event.preventDefault()
    if (event.shiftKey) return
    const send = this.#part("send")
    if (this.#running() || input.value === "" || !send || send.dataset.mode !== "send" || send.dataset.canSend !== "true") return
    send.disabled = false
    input.form?.requestSubmit(send)
  }

  #focusin(event) {
    if (event.target !== this.#part("input")) return
    this.#setKeyboard("true")
    this.dispatch("focus")
  }

  #focusout(event) {
    const next = event.relatedTarget
    if (next && this.element.contains(next)) return
    this.#setKeyboard(this.#serverKeyboard)
  }

  #click(event) {
    const attach = event.target.closest?.(`[data-slot="${SLOT}-attach"]`)
    if (!attach || attach.disabled || !this.element.contains(attach)) return
    this.dispatch("attach")
  }
}
