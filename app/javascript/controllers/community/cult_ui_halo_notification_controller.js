// Halo notification: the server renders every message, the first shown.
// The item's stylesheet slides the notification in and fades its glyphs
// in whenever it starts to show; this controller plays the exit (the root
// marked data-closed until its transition ends), then hides the root. A
// button with commandfor the root's id and command --hide plays the exit,
// --show brings it back, --next plays the exit and shows the message after
// the shown one (wrapping round), and --slide flips the side it slides
// from, playing the exit toward the old side and the entrance from the
// new one, as the original does when its message or side changes. A
// command given during an exit waits for it. An element with
// data-cult-ui-halo-notification-for the root's id and
// data-cult-ui-halo-notification-side "bottom" or "top" is shown only for
// that side. The dismiss button dispatches dismiss (cancelable) and hides
// the notification unless it was cancelled.
//
// A Turbo morph that brings the same words puts back what the person did
// (hidden, the message shown, the side); one that brings other words is a
// new notification: its state is the server's and its words spell in
// again.
//
// Adapted from cult-ui's halo-notification (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { exitPresence } from "@poetry/controllers/helpers/presence"

const FOR = "data-cult-ui-halo-notification-for"
const SIDE = "data-cult-ui-halo-notification-side"

export default class extends Controller {
  static targets = ["message"]
  static events = ["dismiss"]

  // The side the next entrance comes from, and the one the root shows.
  #side = "bottom"
  #shownSide = "bottom"
  // Whether the root is drawn (it still is while the exit plays), the
  // message shown, the steps --next asked for that the next entrance
  // takes, and the words the server rendered.
  #shown = true
  #index = 0
  #ahead = 0
  #words = ""
  // A running exit's cancel, and what follows it.
  #exiting = null
  #after = null
  #morphing = false

  connect() {
    this.#adopt()
  }

  // An exit cut short by leaving the page ends at once, so a cached or
  // moved notification is not left half closed.
  disconnect() {
    if (!this.#exiting) return
    this.#exiting()
    this.#left()
  }

  command(event) {
    if (event.command === "--show") this.show()
    else if (event.command === "--hide") this.hide()
    else if (event.command === "--next") this.next()
    else if (event.command === "--slide") this.slide()
  }

  // A hide's exit turns back from where it is; after any other exit the
  // notification enters again anyway.
  show() {
    if (this.#exiting) {
      if (!this.#after) this.#turnBack()
      return
    }
    if (!this.#shown) this.#enter()
  }

  hide() {
    if (this.#shown) this.#leave(null)
  }

  next() {
    this.#ahead += 1
    if (this.#shown) this.#leave(() => this.#enter())
    else this.#enter()
  }

  slide() {
    this.#side = this.#side === "top" ? "bottom" : "top"
    this.#labels()
    if (!this.#shown) this.#showSide(this.#side)
    else if (!this.#exiting) this.#leave(() => this.#enter())
  }

  dismiss() {
    const event = this.dispatch("dismiss", { cancelable: true })
    if (!event.defaultPrevented) this.hide()
  }

  // turbo:morph-element bubbles from every element a morph touched: act
  // once, after the whole morph.
  morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      this.#restore()
    })
  }

  // Plays the exit, then hides the root and runs then(). Asked again
  // during the exit, the newest then() is the one that runs.
  #leave(then) {
    this.#after = then
    if (this.#exiting) return
    let done = false
    const cancel = exitPresence(this.element, {
      onRemove: () => {
        done = true
        this.#left()
      }
    })
    if (!done) this.#exiting = cancel
  }

  #left() {
    this.#exiting = null
    this.#shown = false
    this.element.hidden = true
    this.element.removeAttribute("data-closed")
    const then = this.#after
    this.#after = null
    then?.()
  }

  #turnBack() {
    this.#exiting()
    this.#exiting = null
    this.element.removeAttribute("data-closed")
  }

  // Shows the root from hidden: the style is read once while it is still
  // hidden, so its slide and its glyphs start over.
  #enter() {
    if (this.#ahead) this.#select(this.#index + this.#ahead)
    this.#ahead = 0
    this.#showSide(this.#side)
    this.element.hidden = true
    void this.element.offsetHeight
    this.element.hidden = false
    this.#shown = true
  }

  #showSide(side) {
    this.#shownSide = side
    if (this.element.dataset.slideFrom !== side) this.element.dataset.slideFrom = side
  }

  #select(index) {
    const messages = this.messageTargets
    if (!messages.length) return
    this.#index = ((index % messages.length) + messages.length) % messages.length
    messages.forEach((message, at) => {
      const hidden = at !== this.#index
      if (message.hidden !== hidden) message.hidden = hidden
    })
  }

  #labels() {
    const id = this.element.id
    if (!id) return
    for (const label of document.querySelectorAll(`[${FOR}="${CSS.escape(id)}"][${SIDE}]`)) {
      const hidden = label.getAttribute(SIDE) !== this.#side
      if (label.hidden !== hidden) label.hidden = hidden
    }
  }

  // Takes the state the page shows.
  #adopt() {
    this.#side = this.element.dataset.slideFrom === "top" ? "top" : "bottom"
    this.#shownSide = this.#side
    this.#shown = !this.element.hidden
    this.#index = Math.max(0, this.messageTargets.findIndex((message) => !message.hidden))
    this.#ahead = 0
    this.#words = this.#text()
    this.#labels()
  }

  #restore() {
    if (this.#text() !== this.#words) {
      if (this.#exiting) this.#turnBack()
      this.#after = null
      this.#adopt()
      const message = this.messageTargets[this.#index]
      if (this.#shown && message) {
        message.hidden = true
        void message.offsetHeight
        message.hidden = false
      }
      return
    }
    if (this.element.hidden !== !this.#shown) this.element.hidden = !this.#shown
    if (this.#exiting && !this.element.hasAttribute("data-closed")) this.element.setAttribute("data-closed", "")
    this.#showSide(this.#shownSide)
    this.#select(this.#index)
    this.#labels()
  }

  #text() {
    return this.messageTargets.map((message) => message.textContent).join("\u0000")
  }
}
