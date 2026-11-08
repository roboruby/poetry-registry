// Terminal: the server renders every line in full; this empties them and
// plays them back. A typing line types a character at a time (its
// data-duration per character); an animated line drops its data-waiting
// and fades in from 5px above over 300ms. In a sequence each line starts
// when the one before it ends, once the terminal is 30% in view (or at
// once without start-on-view); outside one, each line waits its own
// data-delay (and its own view when data-start-on-view is true). The
// finished session comes back at teardown, before Turbo caches the page
// and when a morph replaces the lines. Reduced motion, a cache preview and
// a restore visit never play.
//
// Adapted from Magic UI's terminal (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown, scopeOf } from "@poetry/controllers/helpers/scope"
import { useInterval, useTimeout } from "@poetry/controllers/behaviors/interval"
import { useInView } from "@poetry/controllers/behaviors/in_view"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { prefersReducedMotion, entranceAllowed } from "@poetry/motion/policy"

const FADE = 300

export default class extends Controller {
  static targets = ["item"]

  static values = {
    sequence: { type: Boolean, default: true },
    startOnView: { type: Boolean, default: true }
  }

  connect() {
    if (prefersReducedMotion() || !entranceAllowed()) return

    this.finished = false
    this.lines = this.itemTargets.map((element) => {
      const display = element.querySelector('[data-slot="magicui-terminal-typing-display"]')
      return { element, display, text: display ? display.textContent : null }
    })
    // Hidden at once, with no fade out: the transition is for the entrance.
    for (const line of this.lines) { line.element.style.transition = "none"; this.#hide(line) }
    void this.element.offsetHeight
    for (const line of this.lines) line.element.style.removeProperty("transition")

    const finish = () => this.#finish()
    scopeOf(this).defer(finish)
    useBeforeCache(this, finish)
    this.morphed = finish
    this.element.addEventListener("turbo:morph-element", this.morphed)

    if (this.sequenceValue) {
      const start = () => this.#play(0)
      if (this.startOnViewValue) {
        useInView(this, this.element, (inView) => { if (inView) start() }, { once: true, threshold: 0.3 })
      } else {
        start()
      }
    } else {
      for (const line of this.lines) this.#playAlone(line)
    }
  }

  disconnect() {
    if (this.morphed) this.element.removeEventListener("turbo:morph-element", this.morphed)
    this.morphed = null
    teardown(this)
  }

  // Plays line `index`, then the next when it ends.
  #play(index) {
    if (this.finished) return
    const line = this.lines[index]
    if (!line) return
    this.#run(line, () => this.#play(index + 1))
  }

  // Outside a sequence: the line's own view and delay.
  #playAlone(line) {
    const delay = Number(line.element.dataset.delay) || 0
    const go = () => (delay > 0 ? useTimeout(this, () => this.#run(line), delay) : this.#run(line))
    if (line.element.dataset.startOnView === "true") {
      useInView(this, line.element, (inView) => { if (inView) go() }, { once: true, threshold: 0.3 })
    } else {
      go()
    }
  }

  #run(line, done = () => {}) {
    if (this.finished) return
    if (line.display) this.#type(line, done)
    else this.#reveal(line, done)
  }

  #type(line, done) {
    const speed = Number(line.element.dataset.duration) || 60
    let shown = 0
    delete line.element.dataset.waiting
    line.element.dataset.typing = ""
    const stop = useInterval(this, () => {
      if (this.finished) return stop()
      if (shown < line.text.length) {
        shown += 1
        line.display.textContent = line.text.slice(0, shown)
      } else {
        stop()
        delete line.element.dataset.typing
        done()
      }
    }, speed)
  }

  #reveal(line, done) {
    delete line.element.dataset.waiting
    useTimeout(this, () => { if (!this.finished) done() }, FADE)
  }

  #hide(line) {
    line.element.dataset.waiting = ""
    if (line.display) line.display.textContent = ""
  }

  // Shows every line as the server rendered it and stops the playback.
  #finish() {
    this.finished = true
    for (const line of this.lines || []) {
      delete line.element.dataset.waiting
      delete line.element.dataset.typing
      if (line.display && line.display.isConnected) line.display.textContent = line.text
    }
  }
}
