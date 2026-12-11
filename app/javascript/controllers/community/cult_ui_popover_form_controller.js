// Popover form: a button that grows into a small form. The server renders
// the state (data-open and data-state on the root, the trigger's
// aria-expanded, the surface inert while closed), and the stylesheet
// grows the surface from the trigger's box to the panel's, crossfades the
// trigger's look to the panel's and scales the panel's content with it.
// This moves the state: a click on the trigger opens it and focuses the
// field marked autofocus (else the panel); Escape anywhere, a press
// outside the surface, the close chevron or the end of a send closes it,
// and focus that was inside goes back to the trigger. A button with
// commandfor: the root's id and command "--toggle", "--open" or "--close"
// moves it too and carries aria-expanded; one with command "--scheme" and
// value light, dark or system sets the page's colour scheme (through the
// layout's poetry_color_scheme_script when it is there) and carries
// aria-pressed.
//
// A send is the form's submit, or Cmd/Ctrl+Enter anywhere while open when
// the shortcut value is on (requestSubmit, so the browser refuses an
// empty required field). It dispatches submit (detail.formData),
// cancelable, and the button shows its spinner (data-state loading). With
// a url the post goes (a Turbo form submission) and success follows its
// answer; without one the post is held back and success follows 1.5 s
// later. Success (data-state success) is dispatched, and 1.8 s later the
// surface closes, the form is reset, and once the surface has shrunk the
// state is idle again. Focus in the form moves to the panel as the form
// leaves. The trigger's size over the panel's is written as the custom
// properties the stage scales from. A Turbo morph puts the server's state
// back, which is the server's word; the Turbo cache gets it closed.
//
// Adapted from cult-ui's popover-form (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useEscape } from "@poetry/controllers/behaviors/escape"
import { isImeKeydown } from "@poetry/controllers/helpers/escape"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// From a send to success when nothing is posted (ms).
const SUCCESS_AFTER = 1500
// From success to the close (ms).
const CLOSE_AFTER = 1800
// The layout transition: a close waits this long before the form returns.
const SHRINK = 450
const PROPERTY = "--cult-ui-popover-form-"
const MOVES = ["--toggle", "--open", "--close"]
const SCHEMES = ["light", "dark", "system"]

/**
 * Sets an attribute only when it changes.
 *
 * @param {Element} element
 * @param {string} name
 * @param {string} value
 * @returns {void}
 */
function write(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}

/** The popover form: its state, the send, the success and the close. */
export default class extends Controller {
  static targets = ["trigger", "surface", "stage", "form"]
  static events = ["open", "close", "submit", "success"]

  static values = {
    // Whether the panel is open; the server renders it, this keeps it.
    open: Boolean,
    // The open panel's size in pixels.
    width: { type: Number, default: 364 },
    height: { type: Number, default: 192 },
    // Whether the form posts to a url.
    post: Boolean,
    // Whether Cmd/Ctrl+Enter sends while open.
    shortcut: Boolean
  }

  #booted = false
  #shown = false
  #state = "idle"
  #timers = new Map()
  #morphQueued = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(document, "pointerdown", (event) => this.#press(event), true)
    scope.listen(document, "keydown", (event) => this.#shortcut(event))
    useEscape(this, (event) => this.#escape(event))
    useBeforeCache(this, () => this.#rest())
    if (typeof ResizeObserver === "function") {
      const observer = new ResizeObserver(() => this.#measure())
      observer.observe(this.triggerTarget)
      observer.observe(this.stageTarget)
      scope.defer(() => observer.disconnect())
    }
    scope.defer(() => this.#stop())
    this.#shown = this.openValue
    this.#size()
    this.#apply()
    this.#measure()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  /** A script or a morph changed the state. */
  openValueChanged(open) {
    if (this.#booted && open !== this.#shown) this.#move(open)
  }

  /** A script or a morph changed the width. */
  widthValueChanged() {
    if (this.#booted) this.#resize()
  }

  /** A script or a morph changed the height. */
  heightValueChanged() {
    if (this.#booted) this.#resize()
  }

  /** The trigger's click: the panel opens and its field takes focus. */
  open() {
    if (!this.#shown) this.#set(true, { focus: true })
  }

  /** The close chevron's click. */
  close() {
    this.#set(false)
  }

  /**
   * A button's command: --toggle, --open, --close, or --scheme with the
   * button's value.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command === "--toggle") this.#set(!this.#shown)
    else if (event.command === "--open") this.#set(true, { focus: true })
    else if (event.command === "--close") this.#set(false)
    else if (event.command === "--scheme") this.#scheme(event.source?.value)
  }

  /**
   * The form is sending: dispatches submit, cancelable, and shows the
   * spinner. Without a url the post is held back and success comes 1.5 s
   * later. A send while one is running is held back.
   *
   * @param {SubmitEvent} event
   */
  submit(event) {
    if (this.#state !== "idle") {
      event.preventDefault()
      return
    }
    const sent = this.dispatch("submit", { detail: { formData: new FormData(this.formTarget) }, cancelable: true })
    if (sent.defaultPrevented) {
      event.preventDefault()
      return
    }
    this.#setState("loading")
    if (this.postValue) return
    event.preventDefault()
    this.#later("success", SUCCESS_AFTER, () => this.#succeed())
  }

  /**
   * The post has its answer: a successful one is a success, any other
   * puts the form back.
   *
   * @param {CustomEvent} event - turbo:submit-end
   */
  posted(event) {
    if (this.#state !== "loading") return
    if (event.detail?.success) this.#succeed()
    else this.#setState("idle")
  }

  /**
   * A morph put the server's attributes back, on the root or anything in
   * it: once the burst has passed, the server's open state stands and the
   * rest is written again.
   */
  morphed() {
    if (this.#morphQueued) return
    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      if (!this.#booted) return
      this.#size()
      if (this.openValue !== this.#shown) this.#move(this.openValue)
      else this.#apply()
      this.#measure()
    })
  }

  /**
   * Opens or closes, writing the value the page reads.
   *
   * @param {boolean} open
   * @param {{ focus?: boolean }} [options] - focus: the panel's field takes focus
   */
  #set(open, { focus = false } = {}) {
    if (open === this.#shown) return
    this.openValue = open
    this.#move(open, { focus })
  }

  /**
   * Shows the new state. Closing with focus inside gives it back to the
   * trigger, which shows again before the surface is made inert; opening
   * again after a finished send brings the form back at once.
   *
   * @param {boolean} open
   * @param {{ focus?: boolean }} [options]
   */
  #move(open, { focus = false } = {}) {
    const returning = !open && this.surfaceTarget.contains(document.activeElement)
    if (open && this.#timers.has("reset")) {
      this.#clear("reset")
      this.#state = "idle"
    }
    this.#shown = open
    write(this.element, "data-open", String(open))
    if (returning) this.triggerTarget.focus({ preventScroll: true })
    this.#apply()
    if (open && focus) this.#focusInside()
    this.dispatch(open ? "open" : "close")
  }

  /** Focuses the field the content marks autofocus, else the panel. */
  #focusInside() {
    const field = Array.from(this.surfaceTarget.querySelectorAll("[autofocus]"))
      .find((element) => !element.disabled && element.checkVisibility({ visibilityProperty: true }))
    ;(field || this.surfaceTarget).focus({ preventScroll: true })
  }

  /** A send went: the success shows, and 1.8 s later the surface closes. */
  #succeed() {
    if (this.#state === "success") return
    if (this.formTarget.contains(document.activeElement)) this.surfaceTarget.focus({ preventScroll: true })
    this.#setState("success")
    this.dispatch("success")
    this.#later("close", CLOSE_AFTER, () => this.#finish())
  }

  /** Closes after a success, resets the form, and goes idle once shrunk. */
  #finish() {
    this.#set(false)
    this.formTarget.reset()
    this.#later("reset", SHRINK, () => this.#setState("idle"))
  }

  /**
   * Moves the send's state and writes it.
   *
   * @param {"idle" | "loading" | "success"} state
   */
  #setState(state) {
    this.#state = state
    if (this.#booted) this.#apply()
  }

  /** Writes the state where the stylesheet and assistive technology read it. */
  #apply() {
    const open = this.#shown
    write(this.element, "data-open", String(open))
    write(this.element, "data-state", this.#state)
    write(this.triggerTarget, "aria-expanded", String(open))
    if (this.surfaceTarget.inert === open) this.surfaceTarget.inert = !open
    for (const button of this.#commanders()) {
      if (MOVES.includes(button.getAttribute("command"))) write(button, "aria-expanded", String(open))
    }
  }

  /**
   * Sets the page's colour scheme, as the original's theme example does,
   * and presses the scheme buttons that name it.
   *
   * @param {string | undefined} mode - light, dark or system
   */
  #scheme(mode) {
    if (!SCHEMES.includes(mode)) return
    const scheme = window.Poetry?.colorScheme
    if (typeof scheme?.set === "function") {
      scheme.set(mode === "system" ? null : mode)
    } else {
      const dark = mode === "dark" ||
        (mode === "system" && typeof window.matchMedia === "function" && window.matchMedia("(prefers-color-scheme: dark)").matches)
      document.documentElement.classList.toggle("dark", dark)
    }
    for (const button of this.#commanders()) {
      if (button.getAttribute("command") === "--scheme") write(button, "aria-pressed", String(button.value === mode))
    }
  }

  /**
   * The buttons that command the root by its id.
   *
   * @returns {HTMLButtonElement[]}
   */
  #commanders() {
    const id = this.element.id
    return id ? Array.from(document.querySelectorAll(`[commandfor="${CSS.escape(id)}"]`)) : []
  }

  /**
   * Escape anywhere closes the open panel; one that ends an input
   * method's composition is filtered out before this.
   *
   * @param {KeyboardEvent} event
   */
  #escape(event) {
    if (!this.#shown) return
    event.preventDefault()
    this.#set(false)
  }

  /**
   * Cmd/Ctrl+Enter anywhere sends the open form, when the shortcut is on
   * and no send is running.
   *
   * @param {KeyboardEvent} event
   */
  #shortcut(event) {
    if (!this.shortcutValue || !this.#shown || this.#state !== "idle") return
    if (event.key !== "Enter" || !(event.metaKey || event.ctrlKey) || event.defaultPrevented || isImeKeydown(event)) return
    event.preventDefault()
    this.formTarget.requestSubmit()
  }

  /**
   * A press anywhere: one outside the open surface closes it, leaving
   * focus where the press puts it. A button that commands the root is not
   * outside: its command moves it.
   *
   * @param {PointerEvent} event
   */
  #press(event) {
    if (!this.#shown || !(event.target instanceof Node) || !event.target.isConnected) return
    const path = event.composedPath()
    if (path.includes(this.surfaceTarget)) return
    const id = this.element.id
    if (id && path.some((node) => node instanceof Element && node.getAttribute("commandfor") === id)) return
    this.#set(false)
  }

  /** Writes the open size for the stylesheet, which a content security policy allows. */
  #size() {
    this.#property("width", this.widthValue > 0 ? `${this.widthValue}px` : "")
    this.#property("height", this.heightValue > 0 ? `${this.heightValue}px` : "")
  }

  /** The size changed: written again, and the stage's scale measured again. */
  #resize() {
    this.#size()
    this.#measure()
  }

  /** Writes the trigger's size over the stage's: the scale the stage grows from. */
  #measure() {
    const width = this.stageTarget.offsetWidth
    const height = this.stageTarget.offsetHeight
    if (!width || !height) return
    this.#property("from-x", String(Math.round((this.triggerTarget.offsetWidth / width) * 10000) / 10000))
    this.#property("from-y", String(Math.round((this.triggerTarget.offsetHeight / height) * 10000) / 10000))
  }

  /**
   * Sets one of the item's custom properties on the root, or removes it.
   *
   * @param {string} name
   * @param {string} value
   */
  #property(name, value) {
    const style = this.element.style
    const key = `${PROPERTY}${name}`
    if (style.getPropertyValue(key) === value) return
    if (value) style.setProperty(key, value)
    else style.removeProperty(key)
  }

  /**
   * Runs a step after a delay, replacing a pending step of that name.
   *
   * @param {string} name
   * @param {number} delay - ms
   * @param {() => void} step
   */
  #later(name, delay, step) {
    this.#clear(name)
    this.#timers.set(name, setTimeout(() => {
      this.#timers.delete(name)
      if (this.#booted) step()
    }, delay))
  }

  /**
   * Cancels a pending step.
   *
   * @param {string} name
   */
  #clear(name) {
    clearTimeout(this.#timers.get(name))
    this.#timers.delete(name)
  }

  /** What the Turbo cache keeps: closed, idle, the form reset. */
  #rest() {
    this.#stop()
    this.#state = "idle"
    this.#shown = false
    this.openValue = false
    this.formTarget.reset()
    this.#apply()
  }

  /** Cancels every pending step. */
  #stop() {
    for (const name of Array.from(this.#timers.keys())) this.#clear(name)
  }
}
