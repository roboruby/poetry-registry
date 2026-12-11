// Text animate: the server renders the heading finished and playing. On
// connect the controller numbers each letter (--i, its place in the
// heading, or in its word) and each word (--w), which the item's
// stylesheet turns into the letter's delay. A button plays it again:
// data-cult-ui-text-animate-for names the heading's id, or the id of an
// element holding several headings, and a button's command "--replay"
// with commandfor does the same for one.
//
// Adapted from cult-ui's text-animate (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const FOR = "data-cult-ui-text-animate-for"

export default class extends Controller {
  connect() {
    this.#number()
    const scope = scopeOf(this)
    scope.listen(document, "click", (event) => this.#clicked(event))
    scope.listen(this.element, "turbo:morph-element", () => this.#number())
  }

  disconnect() {
    teardown(this)
  }

  // A button's command (commandfor this heading).
  command(event) {
    if (event.command === "--replay") this.#replay()
  }

  #clicked(event) {
    const button = event.target?.closest?.(`[${FOR}]`)
    if (!button) return
    const scope = document.getElementById(button.getAttribute(FOR))
    if (scope && scope.contains(this.element)) this.#replay()
  }

  // Numbers the words and letters, writing only what changed.
  #number() {
    const words = this.element.querySelectorAll('[data-slot="cult-ui-text-animate-word"]')
    if (words.length) {
      words.forEach((word, w) => {
        this.#set(word, "--w", w)
        this.#letters(word)
      })
    } else {
      this.#letters(this.element)
    }
  }

  #letters(scope) {
    scope.querySelectorAll('[data-slot="cult-ui-text-animate-letter"]').forEach((letter, i) => this.#set(letter, "--i", i))
  }

  #set(element, name, value) {
    if (element.style.getPropertyValue(name) !== String(value)) element.style.setProperty(name, String(value))
  }

  // Stops the animations and starts them from the first frame.
  #replay() {
    this.element.dataset.state = "idle"
    void this.element.offsetWidth
    this.element.dataset.state = "playing"
  }
}
