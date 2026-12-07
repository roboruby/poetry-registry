// The chat panel's entrance fade plays once for each message, as the
// original's does when a message mounts. A Turbo Stream that replaces a
// message (or the whole panel) brings a new element with the same id: its
// fade is finished before it is painted, so the updated bubble stands still
// and only a message new to the page fades in. The typing dots of a panel
// with an id are kept the same way while they stay.
//
// Adapted from @assistant-ui/elements-chat-panel (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const MESSAGE = '[data-slot="assistant-ui-elements-chat-panel-message"]'
const TYPING = '[data-slot="assistant-ui-elements-chat-panel-typing"]'

// What this page has shown, by panel and message id. A Turbo visit brings a
// new body and so a new list: a page visited again fades in as it did first.
const shownOnPages = new WeakMap()
const shownOnPage = () => {
  if (!shownOnPages.has(document.body)) shownOnPages.set(document.body, new Set())
  return shownOnPages.get(document.body)
}

export default class extends Controller {
  #observer = null
  #met = new WeakSet()

  connect() {
    this.#settle()
    this.#observer = new MutationObserver(() => this.#settle())
    this.#observer.observe(this.element, { childList: true, subtree: true })
  }

  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
  }

  #settle() {
    const shown = shownOnPage()
    this.element.querySelectorAll(MESSAGE).forEach((message) => {
      if (message.id) this.#enter(message, `${this.element.id}#${message.id}`, shown)
    })
    if (!this.element.id) return

    const key = `${this.element.id} typing`
    const typing = this.element.querySelector(TYPING)
    if (typing) this.#enter(typing, key, shown)
    else shown.delete(key)
  }

  // The first element met under a key fades in; one that comes back under
  // it finishes its fade at once.
  #enter(element, key, shown) {
    if (this.#met.has(element)) return
    this.#met.add(element)
    if (!shown.has(key)) shown.add(key)
    else element.getAnimations().forEach((animation) => animation.finish())
  }
}
