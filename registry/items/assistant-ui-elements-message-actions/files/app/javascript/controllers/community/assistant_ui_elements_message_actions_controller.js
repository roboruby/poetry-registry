// The message actions' browser work. Copy writes the text value to the
// clipboard through Poetry's useClipboard and flips the root's data-copied
// (the check swaps in, the button turns success) until the behaviour's
// two-second reset. A helpful or unhelpful submit shows its pressed state
// at once and, once the form has been sent, gives each button the value
// its next press sends (pressing the pressed one clears). A regenerate
// submit spins the icon at once. More dispatches `more` { message_id }.
// The server's re-render is the truth: a morph re-applies only a copy
// still showing.
//
// Adapted from @assistant-ui/elements-message-actions (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import { teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  static targets = ["copy", "up", "down", "regenerateForm"]
  static values = { text: String, messageId: String }

  #copier
  #copying = false

  connect() {
    this.#copier = useClipboard(this, { onChange: (copied) => this.#showCopied(copied) })
  }

  disconnect() {
    teardown(this)
  }

  async copy() {
    await this.#copier.copy(this.textValue)
  }

  more() {
    this.dispatch("more", { detail: { message_id: this.messageIdValue || null } })
  }

  submitted(event) {
    const form = event.target
    const submitter = event.submitter
    if (this.hasRegenerateFormTarget && form === this.regenerateFormTarget) {
      this.#set("regenerating", "true")
      return
    }
    if (!submitter || (submitter !== this.upTarget && submitter !== this.downTarget)) return

    const reaction = submitter.value
    this.#set("reaction", reaction)
    for (const button of [this.upTarget, this.downTarget]) {
      const kind = button === this.upTarget ? "up" : "down"
      const pressed = String(reaction === kind)
      if (button.getAttribute("aria-pressed") !== pressed) button.setAttribute("aria-pressed", pressed)
    }
    // The form data is built after this listener; change the values once it is sent.
    setTimeout(() => {
      for (const button of [this.upTarget, this.downTarget]) {
        const kind = button === this.upTarget ? "up" : "down"
        const next = reaction === kind ? "" : kind
        if (button.value !== next) button.value = next
      }
    }, 0)
  }

  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => { if (this.#copying) this.#showCopied(true) })
  }

  #showCopied(copied) {
    this.#copying = copied
    this.#set("copied", String(copied))
    if (!this.hasCopyTarget) return
    const label = copied ? "Copied response" : "Copy response"
    if (this.copyTarget.getAttribute("aria-label") !== label) this.copyTarget.setAttribute("aria-label", label)
  }

  #set(name, value) {
    if (this.element.dataset[name] !== value) this.element.dataset[name] = value
  }
}
