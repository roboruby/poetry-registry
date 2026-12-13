// Liquid glass action button: one async action on one glass button. The glass is the core's
// controller (community--liquid-glass-liquid-glass) on the same element; this one runs the
// action and shows where it is. Idle, the arrow is a droplet floating apart from the body (the
// core's droplet value is "apart"). A press melts it in ("merged") and the label changes to the
// pending label with a spinner where the arrow was; on a success the label changes to the
// success label, a check draws itself in and the glass swells once (the core's pulse, held until
// the label and the check are in). A failure splits the droplet off again and the error label
// takes the idle label's place until the next press. The button takes no second press while it
// is pending or done. reset (an action, a --reset command, or a change of the reset-key value)
// splits the droplet off from any state; reset-after does it by itself after a success.
//
// The action is the page's: the controller dispatches :action with detail.waitUntil(promise). A
// promise keeps the button pending until it settles and a rejection is a failure (:error is
// dispatched with the reason); with no promise the action succeeds at once. A result that
// arrives after a reset is dropped. With sweep, the success turns the page behind a wave of
// colour (the core's sweepPage, from the button, loaded only where WebGL2 and view transitions
// are); :turn is dispatched as the page is to turn, inside the view transition, for a listener
// that changes it. Where no sweep can play the button behaves as it does without one.
//
// Every label comes in letter by letter (the core's swapContent), after the first press only; the
// label's box springs to the new text's width, which is measured on an unseen copy.
//
// Ported from glass-action-button.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah
// Gürşen), https://github.com/bilalgursen/liquid-glass.
import { Controller } from "@hotwired/stimulus"

const LAYER = "controllers/community/liquid_glass_liquid_glass/glass_layer"
const SWEEP = "controllers/community/liquid_glass_liquid_glass/glass_sweep"
const GLASS = "community--liquid-glass-liquid-glass"
const DROPLET = `data-${GLASS}-droplet-value`
const PULSE_HOLD = `data-${GLASS}-pulse-hold-value`
/** Seconds: a letter, the gap between letters, a label in one piece, the check's drawing, and how long the swell holds after them. */
const LETTER = { duration: 0.25, gap: 0.01 }
const CHECK = 0.54
const SUCCESS_WAIT = 0.6

export default class extends Controller {
  static targets = ["label", "sizer", "words", "drop", "glyph", "status"]

  static values = {
    pendingLabel: String,
    successLabel: String,
    errorLabel: String,
    // Milliseconds after a success before the droplet splits off again; 0 stays merged.
    resetAfter: { type: Number, default: 0 },
    // Change it to return to idle.
    resetKey: String,
    sweep: Boolean,
    sweepFrom: { type: String, default: "top" },
    sweepColors: { type: Array, default: [] }
  }

  #state = "idle"
  #failed = false
  /** Labels come in animated only after the first press, never for what the server rendered. */
  #touched = false
  #idleLabel = ""
  #shownLabel = ""
  #runId = 0
  #timer = null
  #observer = null
  #swapContent = null
  #sweep = null
  #connected = false

  connect() {
    this.#idleLabel = this.hasSizerTarget ? this.sizerTarget.textContent : ""
    this.#shownLabel = this.#idleLabel
    this.#state = this.element.getAttribute("data-state") || "idle"
    this.#seat()
    this.#loadGlassLayer()
    this.#loadSweep()
    if (this.hasSizerTarget && this.hasLabelTarget) {
      // (Written in a frame of its own: the box's width is read by what this observes.)
      this.#observer = new ResizeObserver(() => requestAnimationFrame(() => this.#connected && this.#fit()))
      this.#observer.observe(this.sizerTarget)
    }
    this.element.addEventListener("turbo:morph-element", this.#morphed)
    this.#connected = true
  }

  disconnect() {
    this.#connected = false
    this.#runId++
    clearTimeout(this.#timer)
    this.#observer?.disconnect()
    this.#observer = null
    this.element.removeEventListener("turbo:morph-element", this.#morphed)
  }

  /** A morph puts the server's idle attributes back: what the controller wrote is written again. */
  #morphed = () => {
    queueMicrotask(() => {
      if (!this.#connected) return
      this.#seat()
      this.#render()
    })
  }

  /** The glass looks for its droplet among the button's own children, and Poetry's label wraps the content: the droplet moves out to the button. */
  #seat() {
    if (this.hasDropTarget && this.dropTarget.parentElement !== this.element) this.element.append(this.dropTarget)
  }

  /** A new reset-key returns to idle; the one the page rendered is no change. */
  resetKeyValueChanged() {
    if (this.#connected) this.reset()
  }

  /** The press: the action runs, once, from idle. */
  press(event) {
    if (this.#state !== "idle" || this.element.disabled) {
      event.preventDefault()
      return
    }
    this.#run()
  }

  /** Splits the droplet off again from any state; a running action's result is dropped. */
  reset() {
    this.#runId++
    clearTimeout(this.#timer)
    this.#failed = false
    this.#setState("idle")
  }

  /** A button's command (command: "--reset", commandfor: this button's id). */
  command(event) {
    if (event.command === "--reset") this.reset()
  }

  async #run() {
    const id = ++this.#runId
    const current = () => this.#connected && id === this.#runId
    this.#touched = true
    this.#failed = false
    clearTimeout(this.#timer)
    this.#setState("pending")
    const waits = []
    // (A listener that throws, and a promise that rejects, are failures alike.)
    const work = new Promise((done) => {
      this.dispatch("action", { detail: { waitUntil: (promise) => void waits.push(promise) } })
      done(Promise.all(waits))
    })
    const land = () => {
      if (!current()) return
      this.#setState("success")
      this.#pulse()
      if (this.resetAfterValue > 0) this.#timer = setTimeout(() => current() && this.reset(), this.resetAfterValue)
    }
    const fail = (error) => {
      if (current()) {
        this.#failed = true
        this.#setState("idle")
      }
      this.dispatch("error", { detail: { error } })
    }
    // The page turns on the success, behind the wave: the success lands inside the change.
    const change = () => {
      land()
      if (this.#state === "success") this.dispatch("turn")
    }
    work.catch(() => {})
    if (this.sweepValue && (await this.#playSweep(work, change, fail))) return
    work.then(change, fail)
  }

  /** The core's sweepPage from the button: true where a wave plays. */
  async #playSweep(work, change, fail) {
    const sweep = await this.#sweep
    if (!sweep) return false
    const from = sweep.sweepFrom(this.element, this.sweepFromValue)
    // Clear glass shows the page, so the ring crosses it as it crosses the page.
    if (this.element.getAttribute("data-material") === "clear") from.under = null
    const colors = this.sweepColorsValue.length ? this.sweepColorsValue : null
    if (!sweep.sweepPage({ ...from, colors, work, change })) return false
    work.catch(fail)
    return true
  }

  /** The glass swells once, held until the label and the check are in. */
  #pulse() {
    const letters = Array.from(this.#shownLabel).length
    const entrance = !this.#touched ? 0 : LETTER.duration + LETTER.gap * Math.max(0, letters - 1)
    const hold = (Math.max(entrance, CHECK) + SUCCESS_WAIT).toFixed(3)
    if (this.element.getAttribute(PULSE_HOLD) !== hold) this.element.setAttribute(PULSE_HOLD, hold)
    this.application.getControllerForElementAndIdentifier(this.element, GLASS)?.pulse()
  }

  #setState(state) {
    this.#state = state
    this.#render()
  }

  /** What the state shows, written where it changed. */
  #render() {
    const root = this.element
    const state = this.#state
    const set = (name, value) => {
      if (value === null) {
        if (root.hasAttribute(name)) root.removeAttribute(name)
      } else if (root.getAttribute(name) !== value) root.setAttribute(name, value)
    }
    set("data-state", state)
    set("aria-busy", String(state === "pending"))
    set("aria-disabled", state === "idle" ? null : "true")
    set(DROPLET, state === "idle" ? "apart" : "merged")
    const label = this.#labelFor(state)
    this.#showLabel(label)
    for (const glyph of this.glyphTargets) {
      const hidden = glyph.getAttribute("data-for") !== state
      if (glyph.hidden === hidden) continue
      glyph.hidden = hidden
      if (!hidden && this.#touched) this.#rise(glyph)
    }
    if (this.hasStatusTarget) {
      const said = state === "pending" ? this.pendingLabelValue : state === "success" ? this.successLabelValue : this.#failed ? this.errorLabelValue : ""
      if (this.statusTarget.textContent !== said) this.statusTarget.textContent = said
    }
  }

  #labelFor(state) {
    if (state === "pending") return this.pendingLabelValue || this.#idleLabel
    if (state === "success") return this.successLabelValue || this.#idleLabel
    return this.#failed && this.errorLabelValue ? this.errorLabelValue : this.#idleLabel
  }

  /** The label's new words: letter by letter once the button has been pressed, at once before. */
  #showLabel(label) {
    if (label === this.#shownLabel) return
    this.#shownLabel = label
    if (this.hasSizerTarget) this.sizerTarget.textContent = label
    if (!this.hasWordsTarget) return
    if (this.#touched && this.#swapContent) this.#swapContent(this.wordsTarget, label)
    else this.wordsTarget.textContent = label
  }

  /** The mark comes in out of a soft blur: the animation is played again. */
  #rise(glyph) {
    glyph.removeAttribute("data-liquid-glass-in")
    void glyph.offsetWidth
    glyph.setAttribute("data-liquid-glass-in", "")
  }

  /** The label's box takes the new text's width. */
  #fit() {
    const width = `${this.sizerTarget.offsetWidth}px`
    if (this.labelTarget.style.width !== width) this.labelTarget.style.width = width
  }

  /** The core's swapContent, for the letters: loaded on the glass's terms, with no request of its own. */
  #loadGlassLayer() {
    if (typeof WebGL2RenderingContext === "undefined" || this.element.disabled) return
    import(LAYER).then(({ swapContent }) => (this.#swapContent = swapContent)).catch(() => {})
  }

  /** The core's sweep module, a promise of it or of null where nothing can play. */
  #loadSweep() {
    const can = this.sweepValue && typeof document.startViewTransition === "function" && typeof WebGL2RenderingContext !== "undefined"
    this.#sweep = can ? import(SWEEP).catch(() => null) : Promise.resolve(null)
  }
}
