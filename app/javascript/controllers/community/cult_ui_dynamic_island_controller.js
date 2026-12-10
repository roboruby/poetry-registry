// Dynamic island: a black pill that springs between size presets and
// shows the content the server rendered for each size. The server renders
// the size the island rests at with every size's content, the others
// hidden. This controller writes the size (data-size and data-previous on
// the root, which the item's stylesheet springs the island to), shows the
// state for it or the fallback when it has none, and marks the state that
// comes in (data-entering: container when the island showed no content
// before, else parts) so its parts play their entrance.
//
// With motion on, the first connect plays what the original plays on
// mount: the island grows from nothing to the start size, then each step
// of the queue waits its delay and sets its size, and the command buttons
// that name the island stay disabled until the last step. Reduced motion
// leaves the server's end state. A button with commandfor the island's id
// and command --cycle steps to the next size of the cycle; --size sets the
// button's value. A size equal to the current or the previous one is
// ignored, as the original's setSize ignores it. An element naming the
// island (data-cult-ui-dynamic-island-for: its id) whose
// data-cult-ui-dynamic-island-show is "size" or "previous" shows that
// size. Each change dispatches change with the size and the one before.
//
// Adapted from cult-ui's dynamic-island (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"

// The original's size presets.
const SIZES = [
  "reset", "empty", "default", "compact", "compactLong", "large", "long", "minimalLeading", "minimalTrailing",
  "compactMedium", "medium", "tall", "ultra", "massive"
]
const COMMANDS = ["--cycle", "--size"]
const FOR = "data-cult-ui-dynamic-island-for"
const SHOW = "data-cult-ui-dynamic-island-show"
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

export default class extends Controller {
  static targets = ["island", "state", "fallback"]
  static events = ["change"]

  static values = {
    // The size the server renders, and the one before it.
    size: String,
    previous: String,
    // The size the queue starts from.
    start: String,
    // The steps played on load: { size, delay } in ms, each after the last.
    queue: Array,
    // The sizes --cycle steps through.
    cycle: Array
  }

  #booted = false
  #arrived = false
  #size = "default"
  #previous = "empty"
  #run = 0
  #timer = null
  #playing = false
  #held = []

  connect() {
    if (!this.#arrived) {
      this.#size = this.#known(this.sizeValue) ?? "default"
      this.#previous = this.#known(this.previousValue) ?? "empty"
    }
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    useBeforeCache(this, () => this.#land())
    this.#render()
    this.#booted = true
    const first = !this.#arrived
    this.#arrived = true
    if (first && !reducedMotion() && !document.documentElement.hasAttribute("data-turbo-preview")) this.#mount()
  }

  disconnect() {
    this.#booted = false
    this.#land()
    teardown(this)
  }

  // The server rendered another size (a morph): the island goes there.
  sizeValueChanged(size) {
    if (!this.#booted || !this.#known(size) || size === this.#size) return
    this.#stop()
    this.#change(size)
  }

  // A button's command (commandfor this element): --cycle steps to the
  // next size of the cycle, --size sets the button's value.
  command(event) {
    let next = null
    if (event.command === "--cycle") {
      const cycle = this.cycleValue.filter((size) => SIZES.includes(size))
      if (!cycle.length) return
      next = cycle[(cycle.indexOf(this.#size) + 1) % cycle.length]
    } else if (event.command === "--size") {
      next = this.#known(event.source?.value)
    }
    if (!next || next === this.#size || next === this.#previous) return
    this.#change(next)
  }

  // On load with motion on: the island starts from nothing and springs to
  // the start size, then the queue plays.
  #mount() {
    const steps = this.queueValue.filter((step) => SIZES.includes(step?.size) && Number(step.delay) >= 0)
    const start = steps.length ? (this.#known(this.startValue) ?? "default") : this.#size
    this.element.setAttribute("data-instant", "")
    this.element.setAttribute("data-size", "empty")
    void this.islandTarget.offsetWidth
    this.element.removeAttribute("data-instant")
    this.#previous = "empty"
    this.#size = start
    this.#render(this.#stateFor(start) ? "container" : null)
    if (steps.length) this.#play(steps)
  }

  // Each step waits its delay after the step before, then sets its size
  // whatever it was (the queue skips setSize's check, as the original's does).
  #play(steps) {
    const run = ++this.#run
    this.#hold(true)
    let index = 0
    const next = () => {
      if (run !== this.#run) return
      if (index === steps.length) {
        this.#timer = null
        this.#hold(false)
        return
      }
      const step = steps[index++]
      this.#timer = setTimeout(() => {
        if (run !== this.#run) return
        this.#change(step.size)
        next()
      }, Number(step.delay))
    }
    next()
  }

  // Stops a queue where it is and gives the buttons back.
  #stop() {
    this.#run++
    clearTimeout(this.#timer)
    this.#timer = null
    if (this.#playing) this.#hold(false)
  }

  // A queue cut short (teardown, the Turbo cache) lands where the server
  // rendered it: the queue's end.
  #land() {
    if (!this.#playing) return
    this.#stop()
    this.#size = this.#known(this.sizeValue) ?? this.#size
    this.#previous = this.#known(this.previousValue) ?? this.#previous
    this.#render()
  }

  #change(size) {
    const before = this.#stateFor(this.#size)
    const after = this.#stateFor(size)
    this.#previous = this.#size
    this.#size = size
    this.#render(after && after !== before ? (before ? "parts" : "container") : null)
    this.dispatch("change", { detail: { size, previous: this.#previous } })
  }

  // Writes the state where the stylesheet and the page read it, touching
  // only what differs; enter marks the state that comes in.
  #render(enter = null) {
    const size = this.#size
    const previous = this.#previous
    this.#write(this.element, "data-size", size)
    this.#write(this.element, "data-previous", previous)
    this.#flag(this.element, "data-same", size === previous)
    const shown = this.#stateFor(size)
    for (const state of this.stateTargets) {
      const on = state === shown
      if (state.hidden === on) state.hidden = !on
      if (!on) state.removeAttribute("data-entering")
    }
    if (this.hasFallbackTarget && this.fallbackTarget.hidden !== Boolean(shown)) this.fallbackTarget.hidden = Boolean(shown)
    if (shown && enter) shown.setAttribute("data-entering", enter)

    const id = this.element.id
    if (!id) return
    for (const label of document.querySelectorAll(`[${FOR}="${CSS.escape(id)}"]`)) {
      const text = label.getAttribute(SHOW) === "previous" ? previous : size
      if (label.textContent !== text) label.textContent = text
    }
  }

  // Disables the command buttons naming the island while the queue plays,
  // and enables the ones it disabled when it ends.
  #hold(on) {
    this.#playing = on
    for (const button of this.#held) button.disabled = false
    this.#held = []
    const id = this.element.id
    if (!on || !id) return
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(id)}"]`)) {
      if (!COMMANDS.includes(button.getAttribute("command")) || button.disabled) continue
      button.disabled = true
      this.#held.push(button)
    }
  }

  #stateFor(size) {
    return this.stateTargets.find((state) => state.dataset.size === size) ?? null
  }

  #known(size) {
    return SIZES.includes(size) ? size : null
  }

  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }

  #flag(element, name, on) {
    if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
  }

  // A morph puts the server's markup back: show the island's own state
  // again, and hold the buttons again while the queue plays.
  #morphed(event) {
    if (event.target !== this.element) return
    this.#render()
    if (this.#playing) this.#hold(true)
  }
}

/**
 * Whether motion is reduced, as Poetry's motion policy decides it:
 * data-motion on <html> ("reduce" or "full") over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return window.matchMedia?.(REDUCE_QUERY).matches ?? false
}
