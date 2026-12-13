// The original's words and tooltip for the copy button of every
// poetry_code_block under the astryx-component-code-block restyle. Put it
// on the element that carries the class, with the copied and failed words
// as values and one <template> target "parts" holding a poetry_tooltip
// (a composed span trigger; its text is the button's name and tooltip)
// and poetry_icon(name: :x). All the words come from the server.
//
// Each copy button inside, now or added later, is wrapped in a copy of
// that tooltip and named by its words. The tooltip opens on hover after
// its delay and on keyboard focus (focus-visible only), as the original's
// does. A click goes through here to Poetry's clipboard-text engine, so
// the outcome is known: a copy names the button with the copied words and
// holds the check for two seconds (the engine announces the same words);
// a refused write names the button and its tooltip with the failed words
// for two seconds, shows the cross and is announced assertively.
//
// Adapted from Astryx's CodeBlock (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/CodeBlock/
// CodeBlock.tsx and hooks/useClipboard.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { announce } from "@poetry/controllers/helpers/announce"

const BLOCK = '[data-slot="code-block"]'
const COPY = '[data-slot="code-block-copy-button"]'
const TOOLTIP = '[data-slot="tooltip"]'
const TRIGGER = '[data-slot="tooltip-trigger"]'
const CONTENT = '[data-slot="tooltip-content"]'
const ICON = 'svg[data-slot="icon"]'
const TOOLTIP_CONTROLLER = "poetry--core--tooltip"
const ENGINE = "poetry--core--clipboard-text"
const ENGINE_COPY = `click->${ENGINE}#copy`
const COPIED_EVENT = "poetry:clipboard-text:copied"
const OWN_COPY = "click->community--astryx-component-code-block#copy"
// The trigger is a span round the button, which never takes focus itself:
// focus inside it opens the tooltip through here, and leaving closes it.
const FOCUS_ACTIONS = /^(focus|blur)->poetry--core--tooltip#/
const OWN_FOCUS = ["focusin->community--astryx-component-code-block#focusIn", "focusout->poetry--core--tooltip#blurClose"]
const STATE = "data-astryx-component-code-block-copy"
const CROSS = "data-astryx-component-code-block-cross"
const MESSAGE = `data-${ENGINE}-message-value`
// The original's useClipboard resets its copied and failed flags after 2s.
const RESET_MS = 2000

let serial = 0

export default class extends Controller {
  static targets = ["parts"]

  static values = {
    copied: String,
    failed: String
  }

  connect() {
    this.timers = new Map()
    this.refresh()
    this.watcher = new MutationObserver(() => this.refresh())
    this.watcher.observe(this.element, { childList: true, subtree: true })
    // A morph puts Poetry's attributes back on the buttons it keeps.
    this.onMorph = () => {
      if (this.morphQueued) return

      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.refresh()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.watcher.disconnect()
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    for (const timer of this.timers.values()) clearTimeout(timer)
    this.timers.clear()
    // Copy goes back to Poetry's engine, so no button is left without it.
    for (const button of this.element.querySelectorAll(COPY)) this.#swapAction(button, OWN_COPY, ENGINE_COPY)
  }

  /** Brings every copy button inside up to date. */
  refresh() {
    if (!this.hasPartsTarget) return

    for (const button of this.element.querySelectorAll(COPY)) this.#enhance(button)
  }

  /**
   * Copy: Poetry's engine writes, announces and stamps its own state; the
   * copied event it dispatches says the write landed.
   *
   * @param {MouseEvent} event
   */
  async copy(event) {
    const button = event.currentTarget
    const block = button.closest(BLOCK)
    const engine = block && this.application.getControllerForElementAndIdentifier(block, ENGINE)
    if (!engine) return

    let landed = false
    const heard = () => { landed = true }
    block.addEventListener(COPIED_EVENT, heard)
    try {
      await engine.copy()
    } finally {
      block.removeEventListener(COPIED_EVENT, heard)
    }
    if (!button.isConnected) return

    this.#show(block, button, landed ? "copied" : "failed")
  }

  /**
   * Keyboard focus on a copy button opens its tooltip at once.
   *
   * @param {FocusEvent} event
   */
  focusIn(event) {
    if (!event.target.matches(COPY) || !event.target.matches(":focus-visible")) return

    this.#tooltipOf(event.target)?.focusOpen()
  }

  #enhance(button) {
    const block = button.closest(BLOCK)
    if (!block) return

    if (!button.parentElement?.matches(TRIGGER)) this.#wrap(button)
    this.#swapAction(button, ENGINE_COPY, OWN_COPY)
    if (!button.querySelector(`[${CROSS}]`)) this.#addCross(button)
    if (this.copiedValue) this.#write(block, MESSAGE, this.copiedValue)
    this.#label(button, block.getAttribute(STATE))
  }

  // A copy of the template's tooltip takes the button's place, the button
  // inside its trigger, under ids of its own.
  #wrap(button) {
    const source = this.partsTarget.content.querySelector(TOOLTIP)
    if (!source) return

    const tooltip = source.cloneNode(true)
    const trigger = tooltip.querySelector(TRIGGER)
    const content = tooltip.querySelector(CONTENT)
    if (!trigger || !content) return

    serial += 1
    const stem = `${trigger.id.replace(/-trigger$/, "") || "astryx-component-code-block-tooltip"}-${serial}`
    trigger.id = `${stem}-trigger`
    content.id = `${stem}-content`
    const actions = (trigger.getAttribute("data-action") || "").split(/\s+/).filter((token) => token && !FOCUS_ACTIONS.test(token))
    trigger.setAttribute("data-action", [...actions, ...OWN_FOCUS].join(" "))
    trigger.replaceChildren()
    button.replaceWith(tooltip)
    trigger.append(button)
  }

  // The template's icon, hidden until a write is refused.
  #addCross(button) {
    const source = Array.from(this.partsTarget.content.children).find((child) => child.matches(ICON))
    const stack = button.querySelector(ICON)?.parentElement
    if (!source || !stack) return

    const cross = source.cloneNode(true)
    cross.setAttribute(CROSS, "")
    stack.append(cross)
  }

  #show(block, button, state) {
    clearTimeout(this.timers.get(block))
    block.setAttribute(STATE, state)
    this.#label(button, state)
    if (state === "failed" && this.failedValue) announce(this.failedValue, "assertive")

    this.timers.set(block, setTimeout(() => {
      this.timers.delete(block)
      block.removeAttribute(STATE)
      if (button.isConnected) this.#label(button, null)
    }, RESET_MS))
  }

  // The name follows the state; the tooltip keeps the resting words after
  // a copy and says the failure while one shows, as the original's does.
  #label(button, state) {
    const rest = this.#restWords()
    if (!rest) return

    const failed = this.failedValue || rest
    const name = state === "copied" ? (this.copiedValue || rest) : state === "failed" ? failed : rest
    this.#write(button, "aria-label", name)

    const content = this.#contentOf(button)
    if (content) this.#setWords(content, state === "failed" ? failed : rest)
  }

  #restWords() {
    if (this.rest === undefined) {
      const content = this.partsTarget.content.querySelector(CONTENT)
      this.rest = content ? this.#wordsOf(content) : ""
    }
    return this.rest
  }

  #wordsOf(content) {
    return Array.from(content.childNodes)
      .filter((node) => node.nodeType === Node.TEXT_NODE)
      .map((node) => node.data)
      .join("")
      .replace(/\s+/g, " ")
      .trim()
  }

  #setWords(content, words) {
    if (this.#wordsOf(content) === words) return

    const nodes = Array.from(content.childNodes).filter((node) => node.nodeType === Node.TEXT_NODE)
    if (nodes.length === 0) {
      content.prepend(document.createTextNode(words))
      return
    }
    nodes.forEach((node, index) => { node.data = index === 0 ? words : "" })
  }

  #swapAction(button, from, to) {
    const tokens = (button.getAttribute("data-action") || "").split(/\s+/).filter(Boolean)
    if (!tokens.includes(from)) return

    this.#write(button, "data-action", tokens.map((token) => (token === from ? to : token)).join(" "))
  }

  #contentOf(button) {
    const trigger = button.parentElement?.matches(TRIGGER) ? button.parentElement : null
    if (!trigger) return null

    const byId = trigger.id && document.getElementById(trigger.id.replace(/-trigger$/, "-content"))
    return byId || trigger.closest(TOOLTIP)?.querySelector(CONTENT) || null
  }

  #tooltipOf(button) {
    const root = button.closest(TOOLTIP)
    return root ? this.application.getControllerForElementAndIdentifier(root, TOOLTIP_CONTROLLER) : null
  }

  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }
}
