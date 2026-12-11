// Halo select: Poetry's select in a rimmed frame. The item's stylesheet
// draws the rim, the trigger, the thumb's crossfade, the chevron's turn
// and the list's staggered entrance from the root's state and Poetry's
// own; this controller answers a pick and the page's commands.
//
// A pick spells the label in glyph by glyph over the value and, unless
// selection_flash: is false, shows the check in the thumb for 560ms
// before the chevron comes back; neither plays under reduced motion.
// While loading, the thumb shows the spinner, the trigger and the hidden
// native select are disabled and the trigger is aria-busy.
//
// Commands reach it at the trigger's id (commandfor:): --load starts the
// loading state (with a value: in milliseconds it ends then, and the
// button that gave it stays disabled until it does), --ready ends it, and
// --clear brings the placeholder back through the native select, which
// Poetry's select adopts.
//
// A morph that changes loading: is the server's word and is taken; any
// other morph puts back what this controller wrote.
//
// Adapted from cult-ui's halo-select (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const GLYPH_STAGGER_MS = 18
const GLYPH_MS = 160
const GLYPH_TAIL_MS = 80
const FLASH_MS = 560
const EASE_OUT = "cubic-bezier(0, 0, 0.58, 1)"
const TRIGGER = '[data-slot="select-trigger"]'
const NATIVE = '[data-slot="select-native"]'
const GLYPH = "cult-ui-halo-select-glyph"

// Reduced motion: the html element's data-motion first, then the visitor's setting.
function reducedMotion() {
  const motion = document.documentElement.dataset.motion
  if (motion === "reduce") return true
  if (motion === "full") return false
  return window.matchMedia?.("(prefers-reduced-motion: reduce)").matches ?? false
}

export default class extends Controller {
  static targets = ["overlay"]
  static values = {
    loading: Boolean,
    disabled: Boolean,
    selectionFlash: { type: Boolean, default: true }
  }

  #booted = false
  #loading = false
  #flashing = false
  #flashTimer = null
  #spellTimer = null
  #loadTimer = null
  #loadSource = null
  #morphing = false

  connect() {
    this.#loading = this.loadingValue
    this.element.addEventListener("command", this.#command, true)
    this.#render()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    this.element.removeEventListener("command", this.#command, true)
    clearTimeout(this.#flashTimer)
    clearTimeout(this.#loadTimer)
    this.#flashing = false
    this.#endSpell()
    this.#releaseSource()
  }

  // poetry:select:change: a chosen option spells in and flashes the
  // check; a cleared value stops a spelling still running.
  changed(event) {
    const { value, label } = event.detail ?? {}
    if (!value || !label) {
      this.#endSpell()
      return
    }
    if (reducedMotion()) return
    this.#spell(label)
    if (this.selectionFlashValue) this.#flash()
  }

  // turbo:morph-element bubbles from every element a morph touched: act
  // once, after the whole morph.
  morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      this.#render()
    })
  }

  loadingValueChanged(value) {
    if (this.#booted) this.#setLoading(value)
  }

  disabledValueChanged() {
    if (this.#booted) this.#render()
  }

  // Capture: the command is fired at the trigger, inside this root.
  #command = (event) => {
    if (event.command === "--load") this.#load(event.source)
    else if (event.command === "--ready") this.#setLoading(false)
    else if (event.command === "--clear") this.#clear()
  }

  #load(source) {
    const ms = Number(source?.value)
    this.#setLoading(true)
    if (!(ms > 0)) return
    this.#releaseSource()
    if (source && "disabled" in source) {
      this.#loadSource = source
      source.disabled = true
    }
    this.#loadTimer = setTimeout(() => this.#setLoading(false), ms)
  }

  #setLoading(loading) {
    clearTimeout(this.#loadTimer)
    this.#loadTimer = null
    if (!loading) this.#releaseSource()
    this.#loading = loading
    this.#render()
  }

  #releaseSource() {
    if (!this.#loadSource) return
    this.#loadSource.disabled = false
    this.#loadSource = null
  }

  // The native select is the value's truth: Poetry's select adopts its change.
  #clear() {
    const native = this.element.querySelector(NATIVE)
    if (!native || native.value === "") return
    native.value = ""
    native.dispatchEvent(new Event("input", { bubbles: true }))
    native.dispatchEvent(new Event("change", { bubbles: true }))
  }

  #flash() {
    clearTimeout(this.#flashTimer)
    this.#flashing = true
    this.#render()
    this.#flashTimer = setTimeout(() => {
      this.#flashTimer = null
      this.#flashing = false
      this.#render()
    }, FLASH_MS)
  }

  // Each glyph fades in 18ms after the one before it; the value under
  // them is transparent until the last has landed.
  #spell(label) {
    if (!this.hasOverlayTarget) return
    clearTimeout(this.#spellTimer)
    const glyphs = Array.from(label, (char) => {
      const glyph = document.createElement("span")
      glyph.dataset.slot = GLYPH
      glyph.textContent = char
      return glyph
    })
    this.overlayTarget.replaceChildren(...glyphs)
    this.element.setAttribute("data-staggering", "")
    glyphs.forEach((glyph, index) => {
      glyph.animate([{ opacity: 0 }, { opacity: 1 }], {
        duration: GLYPH_MS,
        delay: index * GLYPH_STAGGER_MS,
        easing: EASE_OUT,
        fill: "backwards"
      })
    })
    const ms = (glyphs.length - 1) * GLYPH_STAGGER_MS + GLYPH_MS + GLYPH_TAIL_MS
    this.#spellTimer = setTimeout(() => this.#endSpell(), ms)
  }

  #endSpell() {
    clearTimeout(this.#spellTimer)
    this.#spellTimer = null
    if (this.element.hasAttribute("data-staggering")) this.element.removeAttribute("data-staggering")
    if (this.hasOverlayTarget && this.overlayTarget.firstChild) this.overlayTarget.replaceChildren()
  }

  // Writes only what differs: the thumb's glyph, and the trigger's and
  // native select's disabled and busy state.
  #render() {
    const trailing = this.#loading ? "spinner" : this.#flashing ? "check" : "chevron"
    if (this.element.dataset.trailing !== trailing) this.element.dataset.trailing = trailing

    const off = this.#loading || this.disabledValue
    const trigger = this.element.querySelector(TRIGGER)
    const native = this.element.querySelector(NATIVE)
    if (native && native.disabled !== off) native.disabled = off
    if (!trigger) return
    if (trigger.disabled !== off) trigger.disabled = off
    if (this.#loading && trigger.getAttribute("aria-busy") !== "true") trigger.setAttribute("aria-busy", "true")
    if (!this.#loading && trigger.hasAttribute("aria-busy")) trigger.removeAttribute("aria-busy")
  }
}
