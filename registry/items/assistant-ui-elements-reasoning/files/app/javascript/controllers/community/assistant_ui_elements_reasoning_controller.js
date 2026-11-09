// The reasoning disclosure's browser work. While the root carries
// data-streaming and the panel is open, the text stays pinned to its
// newest line as Turbo Streams grow it, and lets go when the reader
// scrolls up. When the server flips streaming (a morph or an attribute
// change) the panel returns to its resting open value, unless the
// person toggled it, whose choice then holds.
//
// Adapted from assistant-ui's elements-reasoning (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const STATE = "poetry--core--state"

export default class extends Controller {
  static targets = ["collapsible", "trigger", "scroller", "body"]
  static values = { open: Boolean }

  connect() {
    this.userOpen = null
    this.wasStreaming = this.#streaming()
    this.attributeWatch = new MutationObserver(() => this.#streamingChanged())
    this.attributeWatch.observe(this.element, { attributes: true, attributeFilter: ["data-streaming"] })
    this.#sync()
  }

  disconnect() {
    this.attributeWatch?.disconnect()
    this.#release()
  }

  /** A click inside the root: when it was the trigger, the person's choice takes over. */
  toggled(event) {
    if (!this.hasTriggerTarget || !this.triggerTarget.contains(event.target)) return

    this.userOpen = this.#isOpen()
    this.#sync()
  }

  /** A Turbo morph rewrote the root: re-apply the person's choice and re-bind the pin. */
  morphed() {
    this.#streamingChanged()
    if (this.userOpen !== null) this.#apply(this.userOpen)
    this.#release({ keep: true })
    this.#sync()
  }

  #streamingChanged() {
    const streaming = this.#streaming()
    if (streaming === this.wasStreaming) return

    this.wasStreaming = streaming
    this.#apply(this.userOpen ?? (streaming || this.openValue))
    this.#sync()
  }

  #streaming() {
    return this.element.hasAttribute("data-streaming")
  }

  #isOpen() {
    return this.hasCollapsibleTarget && this.collapsibleTarget.hasAttribute("data-open")
  }

  #apply(open) {
    if (!this.hasCollapsibleTarget || this.#isOpen() === open) return

    const state = this.application.getControllerForElementAndIdentifier(this.collapsibleTarget, STATE)
    if (state) open ? state.open() : state.close()
  }

  // The live preview: streaming with the panel open.
  #sync() {
    const preview = this.#streaming() && this.#isOpen()
    if (preview && !this.pinning) this.#follow()
    else if (!preview && this.pinning) this.#release()
  }

  #follow() {
    if (!this.hasScrollerTarget || !this.hasBodyTarget) return

    const scroller = this.scrollerTarget
    const body = this.bodyTarget
    if (!this.keepPinned) this.pinned = true
    this.keepPinned = false
    let lastScrollTop = scroller.scrollTop
    let lastScrollHeight = scroller.scrollHeight
    const atBottom = () =>
      Math.abs(scroller.scrollHeight - scroller.scrollTop - scroller.clientHeight) <= 1 ||
      scroller.scrollHeight <= scroller.clientHeight

    const pin = () => {
      if (this.pinned) scroller.scrollTop = scroller.scrollHeight
    }
    // A pin's own scroll event can arrive after new content grew the
    // height and read as "not at bottom": only an upward move at an
    // unchanged scroll height is the reader's intent.
    const onScroll = () => {
      if (atBottom()) {
        this.pinned = true
      } else if (scroller.scrollTop < lastScrollTop && scroller.scrollHeight === lastScrollHeight) {
        this.pinned = false
      }
      lastScrollTop = scroller.scrollTop
      lastScrollHeight = scroller.scrollHeight
    }

    pin()
    scroller.addEventListener("scroll", onScroll)
    const resize = new ResizeObserver(pin)
    resize.observe(body)
    this.pinning = () => {
      scroller.removeEventListener("scroll", onScroll)
      resize.disconnect()
    }
  }

  // Stops following; keep: true carries the reader's pinned choice into the next follow.
  #release({ keep = false } = {}) {
    this.pinning?.()
    this.pinning = null
    this.keepPinned = keep
  }
}
