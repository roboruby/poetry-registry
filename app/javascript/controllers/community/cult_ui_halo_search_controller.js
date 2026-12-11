// Halo search: a one-line search field in a pill, beside a round AI
// avatar, on a glowing rim. The server renders every state: the query,
// whether the field is empty (data-empty on the root, the placeholder and
// Clear) and whether a search is running (data-loading: the field
// read-only with its text hidden, the loading line spelled over it, a
// spinner in Clear's place). This keeps them in step in the browser and
// adds what only the browser does:
//
// - A keystroke quickens the avatar for 420 ms (not under reduced
//   motion) by writing its speed value, while the stylesheet shortens its
//   breath from the root's data-typing.
// - Emptying the field, by Clear or by deleting its text, blurs the old
//   text away letter by letter, its last letter first, in an overlay the
//   server leaves empty; meanwhile data-deleting turns the rim warm and
//   quick and hides the placeholder, which spells itself in again once
//   the overlay is torn down. Not under reduced motion.
// - Enter searches a query that is not blank: it dispatches search
//   (detail: the query), cancelable. With a form, cancelling it keeps the
//   search back; without one the event is the search. The loading state
//   shows at once and lasts until the form's answer (turbo:submit-end),
//   a server render, Clear, the loading timeout, or a script that writes
//   the loading value false.
// - Clear empties the field, ends loading, dispatches clear and puts
//   focus back in the field.
// - The command --toggle-translucent (a page button's commandfor: the
//   root's id) flips the frosted fill; a command button that carries
//   aria-pressed is kept in step.
//
// A Turbo morph puts the server's attributes back: the state is read
// again from the field and written again.
//
// Adapted from cult-ui's halo-search (MIT, Copyright (c) 2023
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
// The deletion's clip length and its sweep, half as long again (ms).
const CLIP = 340
const SWEEP = CLIP + CLIP / 2
// The longest the letters' stagger may spread over (s).
const MAX_STAGGER_SPAN = 0.85
// The overlay outlives its letters by this much (ms), then fades out over
// 120 ms after a 220 ms wait.
const TEARDOWN_PAD = 160
const EXIT = 220 + 120
const TOGGLE_TRANSLUCENT = "--toggle-translucent"
const AVATAR = '[data-slot="cult-ui-ai-blob-warp"]'
const AVATAR_SPEED = "data-community--cult-ui-ai-blob-warp-speed-value"
const LETTER = "cult-ui-halo-search-ghost-letter"
const DURATION = "--cult-ui-halo-search-ghost-duration"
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

/**
 * The cleared text's timing, as the original reckons it: each letter's
 * blur and the step between letters shrink as the text grows longer (an
 * ease-out over the first 60 letters), and the steps are squeezed so the
 * whole stagger never spans more than 0.85 s.
 *
 * @param {{ sweepDurationMs: number, animatedCount: number, staggerGlyphCount: number }} args
 *   the sweep's length, how many letters blur (it drives the speed) and
 *   how many the stagger is spread over
 * @returns {{ glyphDurationSec: number, glyphDelayStepSec: number, staggerSpanSec: number }}
 */
function deletionTiming(args) {
  const sweepDurationSec = args.sweepDurationMs / 1000
  const animatedCount = Math.max(1, args.animatedCount)
  const staggerCount = Math.max(1, args.staggerGlyphCount)

  const normalizedLength = Math.min(1, Math.max(0, (animatedCount - 1) / 60))
  const easeOutLength = 1 - (1 - normalizedLength) ** 3
  const speedFactor = 1 - 0.6 * easeOutLength

  const glyphDurationSec = Math.max(0.12, Math.max(0.22, sweepDurationSec * 0.45) * speedFactor)
  let glyphDelayStepSec = Math.max(0.004, Math.max(0.012, sweepDurationSec * 0.03) * speedFactor)

  const gapCount = Math.max(0, staggerCount - 1)
  const uncappedStaggerSpan = gapCount * glyphDelayStepSec
  if (uncappedStaggerSpan > MAX_STAGGER_SPAN && uncappedStaggerSpan > 0) {
    glyphDelayStepSec *= MAX_STAGGER_SPAN / uncappedStaggerSpan
  }

  const staggerSpanSec = gapCount * glyphDelayStepSec
  return { glyphDurationSec, glyphDelayStepSec, staggerSpanSec }
}

/** The search: its field, Clear, the cleared text, and the avatar's pace. */
export default class extends Controller {
  static targets = ["surface", "field", "clear", "ghost", "ghostText"]
  static events = ["search", "clear"]

  static values = {
    // A search is running: the server's word, then the browser's.
    loading: Boolean,
    // Seconds after which a search started here gives the field back; 0 waits.
    loadingTimeout: Number
  }

  #booted = false
  #previous = ""
  #typing = false
  #deleting = false
  #burst = null
  #timeout = null
  #teardown = null
  #exit = null
  #morphQueued = false

  connect() {
    scopeOf(this).defer(() => this.#stop())
    this.#previous = this.fieldTarget.value
    this.#booted = true
    this.#apply()
    this.#reflect()
  }

  disconnect() {
    this.#booted = false
    teardown(this)
  }

  /** The loading value changed (a script, a morph, or this controller). */
  loadingValueChanged() {
    if (!this.#booted) return
    if (!this.loadingValue) this.#clearTimeout()
    this.#apply()
  }

  /**
   * The field changed. Emptied (it held text a moment ago), its old text
   * blurs away; any other change quickens the avatar for a moment.
   */
  changed() {
    const previous = this.#previous
    const next = this.fieldTarget.value
    this.#previous = next
    const reduce = reducedMotion()
    const emptied = next.length === 0 && previous.length > 0 && !reduce
    if (emptied) this.#delete(previous)
    if (!reduce && !emptied) this.#startBurst()
    this.#apply()
  }

  /**
   * Enter searches; the field's own Enter (a form's implicit submit) is
   * replaced by it. A key another handler took, or one that confirms an
   * input method's composition, is left alone.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.defaultPrevented || event.isComposing || event.key !== "Enter") return
    event.preventDefault()
    this.#search()
  }

  /**
   * The form is submitting: refused while blank or loading, and held back
   * when the search event is cancelled; otherwise the loading state shows
   * at once.
   *
   * @param {SubmitEvent} event
   */
  submit(event) {
    if (!this.#canSearch() || !this.#announce()) {
      event.preventDefault()
      return
    }
    if (event.defaultPrevented) return
    this.#begin()
  }

  /** The form has its answer, whatever it was: the field is given back. */
  settled() {
    this.#setLoading(false)
  }

  /**
   * Clear: the field's text blurs away, the field is emptied, a running
   * search ends, clear is dispatched and focus goes back to the field.
   */
  clear() {
    const field = this.fieldTarget
    this.#endBurst()
    if (field.value.length > 0 && !reducedMotion()) this.#delete(field.value)
    field.value = ""
    this.#previous = ""
    this.#setLoading(false)
    this.dispatch("clear")
    field.focus()
  }

  /**
   * A page button's command: --toggle-translucent flips the frosted fill.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command !== TOGGLE_TRANSLUCENT) return
    const on = this.element.getAttribute("data-translucent") !== "true"
    write(this.element, "data-translucent", String(on))
    this.#reflect()
  }

  /**
   * A morph put the server's attributes back, on the root or anything in
   * it: once the burst of events has passed, the state is read again from
   * the field and written again.
   */
  morphed() {
    if (this.#morphQueued) return
    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      if (!this.#booted) return
      this.#previous = this.fieldTarget.value
      this.#apply()
      this.#reflect()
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
   * Whether a search may start now: a query that is not blank, no search
   * running, and the field enabled.
   *
   * @returns {boolean}
   */
  #canSearch() {
    const field = this.fieldTarget
    return field.value.trim() !== "" && !this.loadingValue && !field.disabled
  }

  /** Searches: through the form when there is one, else the event alone. */
  #search() {
    if (!this.#canSearch()) return
    const form = this.#form()
    if (form) form.requestSubmit()
    else if (this.#announce()) this.#begin()
  }

  /**
   * Dispatches search with the query.
   *
   * @returns {boolean} false when a listener cancelled it
   */
  #announce() {
    const event = this.dispatch("search", { detail: { value: this.fieldTarget.value }, cancelable: true })
    return !event.defaultPrevented
  }

  /** A search started here: loading at once, given back after the timeout if one is set. */
  #begin() {
    this.#setLoading(true)
    const seconds = this.loadingTimeoutValue
    if (seconds > 0) this.#timeout = setTimeout(() => this.#setLoading(false), seconds * 1000)
  }

  /**
   * Sets loading and shows it at once, without waiting for the value's
   * callback.
   *
   * @param {boolean} on
   * @returns {void}
   */
  #setLoading(on) {
    this.#clearTimeout()
    if (this.loadingValue !== on) this.loadingValue = on
    this.#apply()
  }

  /** Drops a pending loading timeout. */
  #clearTimeout() {
    clearTimeout(this.#timeout)
    this.#timeout = null
  }

  /** Writes the state onto the root, the surface, the field and the avatar. */
  #apply() {
    const loading = this.loadingValue
    const field = this.fieldTarget
    write(this.element, "data-loading", String(loading))
    write(this.element, "data-empty", String(field.value.length === 0))
    write(this.element, "data-typing", this.#typing ? "true" : null)
    write(this.element, "data-deleting", this.#deleting ? "true" : null)
    write(this.surfaceTarget, "aria-busy", loading ? "true" : null)
    if (field.readOnly !== loading) field.readOnly = loading
    const avatar = this.element.querySelector(AVATAR)
    if (avatar) write(avatar, AVATAR_SPEED, String(loading ? LOADING : this.#typing ? TYPING : REST))
  }

  /** The command buttons for this root that carry aria-pressed follow its frosted fill. */
  #reflect() {
    const id = this.element.id
    if (!id) return
    const on = String(this.element.getAttribute("data-translucent") === "true")
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(id)}"][aria-pressed]`)) {
      if (button.getAttribute("command") === TOGGLE_TRANSLUCENT) write(button, "aria-pressed", on)
    }
  }

  /**
   * The cleared text blurs away: one span per letter in the overlay, the
   * last letter first, and the overlay torn down once every letter has
   * run. A clear during another starts it over.
   *
   * @param {string} text - what the field held
   * @returns {void}
   */
  #delete(text) {
    this.#stopDeletion()
    const glyphs = Array.from(text)
    const { glyphDurationSec, glyphDelayStepSec } = deletionTiming({
      sweepDurationMs: SWEEP, animatedCount: text.length, staggerGlyphCount: glyphs.length
    })
    const letters = glyphs.map((char, index) => {
      const span = document.createElement("span")
      span.dataset.slot = LETTER
      span.textContent = char === " " ? " " : char
      span.style.animationDelay = `${(glyphs.length - 1 - index) * glyphDelayStepSec}s`
      return span
    })
    this.ghostTarget.style.setProperty(DURATION, `${glyphDurationSec}s`)
    this.ghostTextTarget.replaceChildren(...letters)

    const run = deletionTiming({ sweepDurationMs: SWEEP, animatedCount: text.length, staggerGlyphCount: text.length })
    const wait = Math.max(SWEEP, (run.staggerSpanSec + run.glyphDurationSec) * 1000) + TEARDOWN_PAD
    this.#deleting = true
    this.#teardown = setTimeout(() => this.#endDeletion(), wait)
  }

  /** The letters have run: the rim and the placeholder come back while the overlay fades out. */
  #endDeletion() {
    this.#teardown = null
    this.#deleting = false
    this.ghostTarget.setAttribute("data-leaving", "")
    this.#exit = setTimeout(() => this.#emptyGhost(), EXIT + 40)
    this.#apply()
  }

  /** Cuts a running deletion short and empties its overlay. */
  #stopDeletion() {
    clearTimeout(this.#teardown)
    this.#teardown = null
    this.#emptyGhost()
  }

  /** Empties the overlay and readies it for the next clear. */
  #emptyGhost() {
    clearTimeout(this.#exit)
    this.#exit = null
    this.ghostTextTarget.replaceChildren()
    this.ghostTarget.removeAttribute("data-leaving")
  }

  /** A keystroke: the avatar quickens for a moment. */
  #startBurst() {
    clearTimeout(this.#burst)
    this.#typing = true
    this.#burst = setTimeout(() => {
      this.#burst = null
      this.#typing = false
      if (this.#booted) this.#apply()
    }, BURST)
  }

  /** Ends a burst at once. */
  #endBurst() {
    clearTimeout(this.#burst)
    this.#burst = null
    this.#typing = false
  }

  /** Drops every pending timer on disconnect. */
  #stop() {
    this.#endBurst()
    this.#clearTimeout()
    clearTimeout(this.#teardown)
    clearTimeout(this.#exit)
    this.#teardown = null
    this.#exit = null
    this.#deleting = false
  }
}
