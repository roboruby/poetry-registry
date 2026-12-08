// Keeps the words a paragraph already showed still when a Turbo Stream
// replaces it, as the original's words keep their place between renders: a
// morph keeps the word elements, so only new words fade in; a replace draws
// every word again, so the controller ends the fade at once on each word
// the paragraph with this id showed before (remembered for this page), and
// starts a word that has just stopped being one of the newest two from the
// fresh colour, so it settles into ink as it would in place. Only the words
// past that count fade in. A paragraph without an id fades every word in.
//
// Adapted from assistant-ui's elements-streaming-text (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const WORD = '[data-slot="assistant-ui-elements-streaming-text-word"]'
const INNER = '[data-slot="assistant-ui-elements-streaming-text-word-inner"]'

// What each paragraph showed, by id, for the page in view: a Turbo visit
// brings a new body and so starts afresh.
const pages = new WeakMap()
const shown = () => {
  let paragraphs = pages.get(document.body)
  if (!paragraphs) pages.set(document.body, (paragraphs = new Map()))
  return paragraphs
}

export default class extends Controller {
  connect() {
    if (!this.element.id) return
    const before = shown().get(this.element.id)
    if (before && before.owner !== this) this.#settle(before)
    this.#remember()
  }

  // What this paragraph ends on, unless a newer one with its id has
  // connected already.
  disconnect() {
    if (!this.element.id) return
    const entry = shown().get(this.element.id)
    if (!entry || entry.owner === this) this.#remember()
  }

  #settle({ count, fresh }) {
    this.element.querySelectorAll(WORD).forEach((word, index) => {
      if (index >= count) return
      word.getAnimations().forEach((animation) => animation.finish())
      const inner = word.querySelector(INNER)
      if (inner && fresh.has(index) && !inner.hasAttribute("data-fresh")) this.#settleColour(inner)
    })
  }

  // The colour change the word's own transition would have run in place,
  // from the fresh colour to its own, over the same time and easing; none
  // when the transition is off (reduced motion).
  #settleColour(inner) {
    const style = getComputedStyle(inner)
    const seconds = (value) => (value.trim().endsWith("ms") ? parseFloat(value) / 1000 : parseFloat(value)) || 0
    const duration = seconds(style.transitionDuration.split(",")[0])
    if (duration <= 0) return
    const ink = style.color
    inner.setAttribute("data-fresh", "")
    const fresh = getComputedStyle(inner).color
    inner.removeAttribute("data-fresh")
    if (fresh === ink) return
    inner.animate([{ color: fresh }, { color: ink }],
                  { duration: duration * 1000, easing: style.transitionTimingFunction.match(/^\s*([\w-]+\([^)]*\)|[\w-]+)/)?.[1] ?? "ease" })
  }

  #remember() {
    const fresh = new Set()
    const words = this.element.querySelectorAll(WORD)
    words.forEach((word, index) => {
      if (word.querySelector(`${INNER}[data-fresh]`)) fresh.add(index)
    })
    shown().set(this.element.id, { count: words.length, fresh, owner: this })
  }
}
