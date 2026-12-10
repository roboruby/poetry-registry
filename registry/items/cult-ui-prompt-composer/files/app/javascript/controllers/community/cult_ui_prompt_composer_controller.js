// Prompt composer: a message field beside a round AI avatar, on a glowing
// rim. The server renders every state: the draft, whether it is blank
// (data-empty on the root, Send disabled) and whether a reply is on its
// way (data-loading: the field read-only with its text hidden, the
// loading line spelled over it, a spinner in Send's place). This keeps
// them in step in the browser: as the person types it sets data-empty and
// enables or disables Send, grows the field with its text up to the
// ceiling, and quickens the avatar for 420 ms after each keystroke (not
// under reduced motion) by writing its speed value, while the stylesheet
// shortens its breath from the root's data-typing.
//
// Cmd/Ctrl+Enter sends and Enter alone breaks the line; nothing is sent
// while the field is blank or loading. A send dispatches send (detail:
// the text), cancelable: with a form, cancelling it keeps the post back;
// without one the event is the send. Once a post goes the composer shows
// the loading state at once and keeps it until the server renders the
// composer again (a morph, or a new element) or the post fails. The
// paperclip dispatches attach. A Turbo morph puts the server's attributes
// back: the state is read again from the field and the field grown again.
//
// Adapted from cult-ui's prompt-composer (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// The avatar's shader speed at rest, for a moment after a keystroke, and
// while loading.
const REST = 1.15
const TYPING = 2.65
const LOADING = 3.45
// How long a keystroke keeps the avatar quick (ms).
const BURST = 420
const AVATAR = '[data-slot="cult-ui-ai-blob-warp"]'
const AVATAR_SPEED = "data-community--cult-ui-ai-blob-warp-speed-value"
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"

/**
 * Whether motion is reduced, as Poetry's motion policy decides it:
 * data-motion on <html> ("reduce" or "full") over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return window.matchMedia(REDUCE_QUERY).matches
}

/**
 * Sets an attribute, or removes it for null, only when it changes.
 *
 * @param {Element} element
 * @param {string} name
 * @param {?string} value
 * @returns {void}
 */
function write(element, name, value) {
  if (element.getAttribute(name) === value) return
  if (value === null) element.removeAttribute(name)
  else element.setAttribute(name, value)
}

/** The composer: its field, Send, the paperclip and the avatar's pace. */
export default class extends Controller {
  static targets = ["surface", "field", "send", "attach"]
  static events = ["send", "attach"]

  static values = {
    // A reply is on its way, as the server rendered it.
    loading: Boolean,
    // The field grows with its text up to maxHeight (px).
    autoGrow: { type: Boolean, default: true },
    maxHeight: { type: Number, default: 280 }
  }

  #booted = false
  #sending = false
  #typing = false
  #burst = null
  #morphQueued = false

  connect() {
    scopeOf(this).defer(() => this.#endBurst())
    this.#booted = true
    this.#apply()
    this.#grow()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  /** The server's loading changed (a script, or a morph that changed it). */
  loadingValueChanged() {
    if (this.#booted) this.#apply()
  }

  /** The field changed: its state, its height and the avatar's burst. */
  changed() {
    this.#startBurst()
    this.#apply()
    this.#grow()
  }

  /**
   * Cmd/Ctrl+Enter sends; Enter alone is left to the field, which breaks
   * the line. A key another handler took, or one that confirms an input
   * method's composition, is left alone.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.defaultPrevented || event.isComposing) return
    if (event.key !== "Enter" || !(event.metaKey || event.ctrlKey)) return
    event.preventDefault()
    this.#send()
  }

  /**
   * Send pressed. In a form it is a submit button and the form's submit
   * does the rest; without one this is the send.
   */
  press() {
    if (this.#form()) return
    this.#send()
  }

  /**
   * The form is submitting: refused while blank or loading, and held back
   * when the send event is cancelled; otherwise the loading state shows
   * at once.
   *
   * @param {SubmitEvent} event
   */
  submit(event) {
    if (!this.#canSend() || !this.#announce()) {
      event.preventDefault()
      return
    }
    if (event.defaultPrevented) return
    this.#sending = true
    this.#apply()
  }

  /**
   * The post has its answer. A failed one gives the composer back; a
   * successful one waits for the server to render the composer again.
   *
   * @param {CustomEvent} event - turbo:submit-end
   */
  settled(event) {
    if (event.detail?.success) return
    this.#sending = false
    this.#apply()
  }

  /** The paperclip: the host opens its own picker. */
  attach() {
    this.dispatch("attach")
  }

  /**
   * A morph put the server's attributes back, on the root or anything in
   * it: once the burst of events has passed, the server's loading stands
   * and the state is read again from the field.
   */
  morphed() {
    if (this.#morphQueued) return
    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      if (!this.#booted) return
      this.#sending = false
      this.#apply()
      this.#grow()
    })
  }

  /**
   * The surface, when it is the form.
   *
   * @returns {?HTMLFormElement}
   */
  #form() {
    return this.surfaceTarget instanceof HTMLFormElement ? this.surfaceTarget : null
  }

  /**
   * Whether a reply is on its way: the server's word, or a post just sent.
   *
   * @returns {boolean}
   */
  #loading() {
    return this.loadingValue || this.#sending
  }

  /**
   * Whether the field holds nothing but whitespace.
   *
   * @returns {boolean}
   */
  #blank() {
    return this.fieldTarget.value.trim() === ""
  }

  /**
   * Whether a send may go now.
   *
   * @returns {boolean}
   */
  #canSend() {
    return !this.#blank() && !this.#loading() && !this.fieldTarget.disabled
  }

  /** Sends: through the form when there is one, else the event alone. */
  #send() {
    if (!this.#canSend()) return
    const form = this.#form()
    if (form) form.requestSubmit()
    else this.#announce()
  }

  /**
   * Dispatches send with the text.
   *
   * @returns {boolean} false when a listener cancelled it
   */
  #announce() {
    const event = this.dispatch("send", { detail: { value: this.fieldTarget.value }, cancelable: true })
    return !event.defaultPrevented
  }

  /** Writes the state onto the root, the surface, the field, the buttons and the avatar. */
  #apply() {
    const loading = this.#loading()
    const field = this.fieldTarget
    write(this.element, "data-loading", String(loading))
    write(this.element, "data-empty", String(this.#blank()))
    write(this.element, "data-typing", this.#typing ? "true" : null)
    write(this.surfaceTarget, "aria-busy", loading ? "true" : null)
    if (field.readOnly !== loading) field.readOnly = loading
    const sendOff = !this.#canSend()
    if (this.hasSendTarget && this.sendTarget.disabled !== sendOff) this.sendTarget.disabled = sendOff
    const attachOff = loading || field.disabled
    if (this.hasAttachTarget && this.attachTarget.disabled !== attachOff) this.attachTarget.disabled = attachOff
    const avatar = this.element.querySelector(AVATAR)
    if (avatar) write(avatar, AVATAR_SPEED, String(loading ? LOADING : this.#typing ? TYPING : REST))
  }

  /** Grows the field to its text, up to the ceiling. */
  #grow() {
    if (!this.autoGrowValue) return
    const field = this.fieldTarget
    field.style.height = "auto"
    field.style.height = `${Math.min(field.scrollHeight, this.maxHeightValue)}px`
  }

  /** A keystroke: the avatar quickens for a moment, not under reduced motion. */
  #startBurst() {
    if (reducedMotion()) return
    clearTimeout(this.#burst)
    this.#typing = true
    this.#burst = setTimeout(() => {
      this.#burst = null
      this.#typing = false
      if (this.#booted) this.#apply()
    }, BURST)
  }

  /** Drops a pending burst on disconnect. */
  #endBurst() {
    clearTimeout(this.#burst)
    this.#burst = null
    this.#typing = false
  }
}
