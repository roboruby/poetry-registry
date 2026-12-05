// The message pair's copy button: a click writes the reply's shown words to
// the clipboard and names the button "Copied response" for the reset
// period. The words are read at click time, so a reply a Turbo Stream
// replaced is copied as it stands. A press of the regenerate button moves
// focus to the reply before its form posts: the stream that follows takes
// the buttons away, and focus stays in the reply.
//
// Adapted from @assistant-ui/elements-message-pair (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import { teardown } from "@poetry/controllers/helpers/scope"

const WORD = '[data-slot="assistant-ui-elements-streaming-text-word"]'
const COPY = '[data-slot="assistant-ui-elements-message-pair-copy"]'
const REPLY = '[data-slot="assistant-ui-elements-message-pair-assistant"]'

export default class extends Controller {
  #copier
  #copied = false
  #onMorph = () => this.#reapply()

  connect() {
    this.#copier = useClipboard(this, { onChange: (copied) => this.#show(copied) })
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
    teardown(this)
  }

  async copy() {
    const words = [...this.element.querySelectorAll(WORD)].map((word) => word.textContent.trim())
    const text = words.filter(Boolean).join(" ")
    if (text) await this.#copier.copy(text)
  }

  hold() {
    this.element.querySelector(REPLY)?.focus()
  }

  #show(copied) {
    this.#copied = copied
    this.#reapply()
  }

  #reapply() {
    const button = this.element.querySelector(COPY)
    if (!button) return

    const label = this.#copied ? "Copied response" : "Copy response"
    if (button.getAttribute("aria-label") !== label) button.setAttribute("aria-label", label)
  }
}
