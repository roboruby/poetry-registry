// Terminal animation: replays a tab's scenario over the finished terminal
// the server rendered. The command is typed out one character at a time
// under a blinking block, the output (a polite log) appears and each line
// shows after its own delay, then the trailing prompt; when the cursor
// hides on completion, the prompt goes 600 ms after the last line. The
// chosen tab plays when the controller connects, when Poetry's tabs change
// and on a --refresh command, which goes back to the first tab shown. The
// window slides up from 16rem lower when it first comes into view: the
// stylesheet plays the rise, and a window found off screen waits lowered
// until a tenth of it is on screen. Reduced motion, a morph, the Turbo
// cache and teardown leave every tab finished.
//
// Adapted from cult-ui's terminal-animation (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const TABS = ':scope > [data-slot="tabs"]'
const PANEL = '[data-slot="tabs-content"]'
const TRIGGER = '[data-slot="tabs-trigger"]'
const RISE = "data-cult-ui-terminal-animation-rise"
const DELAY = "data-cult-ui-terminal-animation-delay"
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// The original's timings (ms): the pause before the first character; one
// character (the original waits 25 to 60 ms at random, about 42 on
// average); the pause after the command; a line that names no delay; how
// long the prompt stays when the cursor hides on completion.
const START = 300
const STEP = 42
const AFTER_COMMAND = 250
const LINE_DELAY = 100
const LINGER = 600
// The share of the window on screen that starts its rise.
const THRESHOLD = 0.1

/**
 * The selector of one of the item's parts.
 *
 * @param {string} name - the part's name after the root's slot
 * @returns {string}
 */
const part = (name) => `[data-slot="cult-ui-terminal-animation-${name}"]`

/**
 * Whether motion is reduced, as Poetry's motion policy decides it:
 * data-motion on <html> ("reduce" or "full") over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
}

/**
 * Sets an element's hidden property only when it changes.
 *
 * @param {HTMLElement} element
 * @param {boolean} hidden
 */
function hide(element, hidden) {
  if (element && element.hidden !== hidden) element.hidden = hidden
}

export default class extends Controller {
  static targets = ["window"]

  static values = {
    // Whether the prompt goes once the last line has shown.
    hideCursor: { type: Boolean, default: true },
    // The tab shown at load, which --refresh goes back to.
    defaultTab: { type: String, default: "0" }
  }

  #timer = null
  #playing = null
  #shown = null
  #observer = null

  connect() {
    this.#shown = this.#activePanel()
    scopeOf(this).listen(document, "turbo:before-cache", () => this.#stop())
    if (reducedMotion()) return

    this.#watch()
    this.#play(this.#shown)
  }

  disconnect() {
    this.#stop()
    this.#observer?.disconnect()
    this.#observer = null
    teardown(this)
  }

  /**
   * Poetry's tabs chose a tab: play its scenario. The tab already shown
   * plays nothing, as the original ignores choosing it again.
   *
   * @param {CustomEvent} event - poetry:tabs:change, with the tab's value
   */
  change(event) {
    if (event.target !== this.#tabs()) return

    const panel = this.#panelFor(event.detail?.value)
    if (!panel || panel === this.#shown) return

    this.#shown = panel
    if (reducedMotion()) this.#stop()
    else this.#play(panel)
  }

  /**
   * A button's command (commandfor this element): --refresh goes back to
   * the first tab shown and plays it again, the window rising again.
   *
   * @param {Event} event - the command event
   */
  command(event) {
    if (event.command !== "--refresh") return

    const home = this.#panelFor(this.defaultTabValue)
    if (!home) return

    if (home !== this.#shown) this.#select(this.defaultTabValue)
    if (reducedMotion()) return

    this.#rise()
    if (this.#playing?.panel !== home) this.#play(home)
  }

  /**
   * A morph put the server's finished tab back: end any scenario playing
   * and follow the tab it shows.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target !== this.element) return

    this.#stop()
    this.#shown = this.#activePanel()
  }

  /**
   * Plays a panel's scenario from the start: the command typed, the output
   * shown, its lines one by one after their delays, then the prompt.
   *
   * @param {HTMLElement | null} panel
   */
  #play(panel) {
    this.#stop()
    const scene = this.#scene(panel)
    if (!scene) return

    this.#playing = scene
    const { command, typed, cursor, output, lines, prompt } = scene
    typed.textContent = ""
    hide(cursor, false)
    hide(output, true)
    for (const line of lines) hide(line, true)
    hide(prompt, true)

    let index = 0
    const type = () => {
      if (index <= command.length) {
        typed.textContent = command.slice(0, index)
        index += 1
        this.#after(STEP, type)
      } else {
        this.#after(AFTER_COMMAND, () => {
          hide(cursor, true)
          hide(output, false)
          show(0)
        })
      }
    }
    const show = (count) => {
      if (count > 0) hide(lines[count - 1], false)
      if (count < lines.length) {
        this.#after(this.#delayOf(lines[count]), () => show(count + 1))
        return
      }
      hide(prompt, false)
      if (this.hideCursorValue) this.#after(LINGER, () => this.#finish(scene))
      else this.#finish(scene)
    }
    this.#after(START, type)
  }

  /**
   * Ends the scenario playing, if any, leaving its tab finished.
   */
  #stop() {
    clearTimeout(this.#timer)
    this.#timer = null
    const scene = this.#playing
    if (scene) this.#finish(scene)
  }

  /**
   * A scenario's tab as the server renders it: the whole command, every
   * line, and the prompt unless the cursor hides on completion.
   *
   * @param {Object} scene
   */
  #finish(scene) {
    if (this.#playing === scene) this.#playing = null
    if (scene.typed.textContent !== scene.command) scene.typed.textContent = scene.command
    hide(scene.cursor, true)
    hide(scene.output, false)
    for (const line of scene.lines) hide(line, false)
    hide(scene.prompt, this.hideCursorValue)
  }

  /**
   * Runs a step of the scenario after a wait.
   *
   * @param {number} wait - ms
   * @param {Function} step
   */
  #after(wait, step) {
    this.#timer = setTimeout(() => {
      this.#timer = null
      step()
    }, wait)
  }

  /**
   * A line's delay before it shows, from the server (ms).
   *
   * @param {HTMLElement} line
   * @returns {number}
   */
  #delayOf(line) {
    const delay = Number(line.getAttribute(DELAY))
    return Number.isFinite(delay) && delay >= 0 ? delay : LINE_DELAY
  }

  /**
   * The parts a panel's scenario moves, or null for a panel without them.
   *
   * @param {HTMLElement | null} panel
   * @returns {Object | null}
   */
  #scene(panel) {
    const content = panel?.querySelector(part("content"))
    const reader = content?.querySelector(part("reader"))
    const typed = content?.querySelector(part("typed"))
    const output = content?.querySelector(part("output"))
    const prompt = content?.querySelector(part("prompt"))
    if (!reader || !typed || !output || !prompt) return null

    return {
      panel,
      command: reader.textContent,
      typed,
      cursor: content.querySelector(`${part("command")} ${part("cursor")}`),
      output,
      lines: [...output.querySelectorAll(part("line"))],
      prompt
    }
  }

  /**
   * Chooses a tab through Poetry's tabs, which shows its panel and
   * dispatches the change this controller plays.
   *
   * @param {string} value - the tab's value
   */
  #select(value) {
    const tabs = this.#tabs()
    const controller = tabs && this.application.getControllerForElementAndIdentifier(tabs, "poetry--core--tabs")
    if (controller && typeof controller.setValue === "function") {
      controller.setValue(value)
      return
    }
    tabs?.querySelector(`${TRIGGER}[data-value="${CSS.escape(value)}"]`)?.click()
  }

  /**
   * Waits for the window to come into view: a window off screen when the
   * terminal connects is lowered, and rises once a tenth of it shows. One
   * already in view rises from the stylesheet as it is drawn.
   */
  #watch() {
    if (!this.hasWindowTarget || !this.windowTarget.hasAttribute(RISE) || typeof IntersectionObserver !== "function") return

    const pane = this.windowTarget
    this.#observer = new IntersectionObserver((entries) => {
      const entry = entries[entries.length - 1]
      if (!entry) return
      if (!entry.isIntersecting) {
        if (!reducedMotion() && pane.getAttribute(RISE) !== "lowered") pane.setAttribute(RISE, "lowered")
        return
      }
      if (pane.getAttribute(RISE) === "lowered") this.#rise()
      this.#observer?.disconnect()
      this.#observer = null
    }, { threshold: THRESHOLD })
    this.#observer.observe(pane)
  }

  /**
   * Plays the window's rise again from 16rem lower.
   */
  #rise() {
    if (!this.hasWindowTarget || !this.windowTarget.hasAttribute(RISE)) return

    const pane = this.windowTarget
    pane.setAttribute(RISE, "lowered")
    void pane.offsetHeight
    pane.setAttribute(RISE, "")
  }

  #tabs() {
    return this.hasWindowTarget ? this.windowTarget.querySelector(TABS) : null
  }

  #panels() {
    const tabs = this.#tabs()
    return tabs ? [...tabs.querySelectorAll(`:scope > ${PANEL}`)] : []
  }

  #panelFor(value) {
    return this.#panels().find((panel) => panel.dataset.value === String(value)) ?? null
  }

  #activePanel() {
    return this.#panels().find((panel) => !panel.hidden) ?? null
  }
}
