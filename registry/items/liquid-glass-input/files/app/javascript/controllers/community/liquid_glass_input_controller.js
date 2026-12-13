// Glass input: a text field of liquid glass whose clear button is a droplet of it. The element is
// the field (Poetry's input group, the glass's host, drawn by the core's controller beside this
// one); its targets are the input, the clear button and the messages.
//
// The droplet: while the input holds text (and can be edited), the field carries
// data-droplet="apart" and the core's droplet value is "apart": the glass pinches the clear
// button off the field's end as a droplet, the item's stylesheet opens the text's room and
// brings the cross in out of a blur, and the button joins the tab order. As the text goes, all
// of it melts back in. Pressing the button empties the input, reports it with an input event and
// a community--liquid-glass-input:clear event, and puts the caret back in the input. A press on
// the glass beside the text (the start and end addons) focuses the input too.
//
// A value that fails its check (the input's invalid event: a submit, reportValidity) shakes the
// field from side to side, or the whole Poetry field when it is in one, and marks the input
// aria-invalid and the field data-invalid. Each message whose validity flag failed is then shown
// to screen readers (it joins the input's aria-describedby), and its pill rises in under the
// field on a spring, stays hide-after ms, and goes up and out of a blur; a submit that fails again
// brings a new pill as the old one leaves. With messages, the browser's own bubble is held back
// and the input takes the focus, as the original's field does. From the first failed submit on,
// every change is checked again: a message whose check now fails comes in, one whose check
// passes goes, and a right value takes the marks away. aria-invalid turning true by any hand (the
// server's poetry_field invalid:, a morph) shakes the field too, and shows the messages that
// match true. A pill coming in or the last one going sets data-shown on its message and
// dispatches community--liquid-glass-input:shown ({ shown, match }), and the glass of anything
// that moves in the form because of it is kept in step (followGlass).
//
// The motion is the original's INPUT_SHAKE and INPUT_ERROR as Web Animations. Under reduced motion
// (Poetry's data-motion on <html>, else the visitor's setting) the field does not shake and the
// pill only fades.
//
// Adapted from glass-input.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: GlassInput's droplet, clear and shake, and
// GlassInputError's pill.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const LAYER = "controllers/community/liquid_glass_liquid_glass/glass_layer"
const DROPLET = "data-community--liquid-glass-liquid-glass-droplet-value"

/**
 * The shake of a value that fails its check: these steps of translateX (px) in this long (ms),
 * each step on this curve (an ease-in). The original's numbers.
 */
const INPUT_SHAKE = { x: [0, -2, 2, -2, 2, 0], ms: 200, ease: "cubic-bezier(.42,0,1,1)" }

/**
 * The message's pill. It comes in from `from` on a spring (bounce and visual duration), and goes
 * to `leave` in `leave.ms` on `leave.ease` (an ease-out). The original's numbers.
 */
const INPUT_ERROR = {
  from: { y: 20, scale: 0.9, blur: 4 },
  spring: { bounce: 0.2, visualDuration: 0.2 },
  leave: { y: -20, scale: 1.4, blur: 12, ms: 300, ease: "cubic-bezier(0,0,.58,1)" }
}

/**
 * A spring for a bounce and a visual duration, as Web Animations take it: a linear() curve and
 * the time it takes to settle. Stiffness (2π / (1.2 × visualDuration))², damping
 * 2 × (1 − bounce) × √stiffness, mass 1. It overshoots (the pill a little past its place).
 * @param {{ bounce: number, visualDuration: number }} spring
 * @returns {{ ms: number, easing: string }}
 */
function springCurve({ bounce, visualDuration }) {
  const omega = (2 * Math.PI) / (visualDuration * 1.2)
  const zeta = Math.min(1, Math.max(0.05, 1 - bounce))
  const damped = omega * Math.sqrt(Math.max(1e-6, 1 - zeta * zeta))
  const left = (t) => Math.exp(-zeta * omega * t) * (Math.cos(damped * t) + ((zeta * omega) / damped) * Math.sin(damped * t))
  // Settled once what is left of the way is under a thousandth, for good.
  const seconds = Math.log(1000 * Math.hypot(1, (zeta * omega) / damped)) / (zeta * omega)
  const steps = 48
  const points = Array.from({ length: steps + 1 }, (_, i) => (i === steps ? 1 : 1 - left((seconds * i) / steps)).toFixed(4))
  return { ms: Math.round(seconds * 1000), easing: `linear(${points.join(", ")})` }
}

/** Reduced motion: Poetry's data-motion on <html> decides ("reduce" or "full"), else the visitor's setting. */
function reduced() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return typeof matchMedia === "function" && matchMedia("(prefers-reduced-motion: reduce)").matches
}

/**
 * Starts an animation on the frame it was asked for (its time counts from that frame's start),
 * not on the next one, where Web Animations would begin it: a frame sooner.
 * @param {Animation} animation
 * @returns {Animation}
 */
function now(animation) {
  const time = document.timeline.currentTime
  if (time !== null) animation.startTime = time
  return animation
}

/** The glass field's droplet, clear button, shake and message pills. */
export default class extends Controller {
  static targets = ["input", "clear", "error"]

  static values = {
    // Shake when the value fails its check.
    shake: { type: Boolean, default: true }
  }

  #shaking = null
  #submitted = false
  #serverInvalid = false
  #written = null
  #invalidWas = false
  #quiet = false
  #morphing = false
  #matched = new WeakMap()
  #born = new WeakMap()
  #arrivals = new WeakMap()
  #leaving = new WeakSet()
  #timers = new Set()

  connect() {
    const scope = scopeOf(this)
    scope.defer(() => this.#stop())
    if (!this.hasInputTarget) return
    const input = this.inputTarget
    this.#written = input.getAttribute("aria-invalid")
    this.#serverInvalid = this.#written === "true"
    this.#invalidWas = this.#serverInvalid
    const watch = new MutationObserver(() => this.#invalidChanged())
    watch.observe(input, { attributes: true, attributeFilter: ["aria-invalid"] })
    scope.defer(() => watch.disconnect())
    if (input.form) scope.listen(input.form, "reset", () => requestAnimationFrame(() => this.#reset()))
    this.#sync()
    // A field the server marked invalid: its messages that match true come in now.
    if (this.#serverInvalid) this.#check(false)
  }

  disconnect() {
    teardown(this)
  }

  /** The input changed: the droplet follows the text, and after a failed submit the value is checked again. */
  changed() {
    this.#sync()
    if (this.#submitted) this.#check(false)
  }

  /**
   * The input failed its check (a submit, reportValidity): the field shakes, the input is marked,
   * and the messages for what is wrong come in. With messages, the browser's bubble is held back
   * and the input takes the focus when it is the form's first invalid field.
   * @param {Event} event
   */
  failed(event) {
    this.#submitted = true
    if (this.hasErrorTarget) {
      event.preventDefault()
      if (this.#first()) this.inputTarget.focus()
    }
    this.#play()
    this.#check(true)
  }

  /** The clear button: the text goes, the caret stays in the input. */
  clear() {
    if (!this.hasInputTarget) return
    const input = this.inputTarget
    if (input.value === "" || input.disabled || input.readOnly) return
    // Focus first: the button leaves the tab order as the text goes.
    input.focus()
    input.value = ""
    input.dispatchEvent(new Event("input", { bubbles: true }))
    this.dispatch("clear", { target: input })
  }

  /**
   * A press on the glass beside the text (an addon, the padding) puts the caret in the input.
   * @param {MouseEvent} event
   */
  press(event) {
    if (!this.hasInputTarget || event.button !== 0) return
    const input = this.inputTarget
    if (input.disabled || event.target === input || event.target.closest?.("button, a, input, textarea, select")) return
    event.preventDefault()
    input.focus()
  }

  /** A Turbo morph put the server's attributes back: the droplet and the marks are written again. */
  morphed() {
    // Attribute changes of the morph reach the observer after it; none of them shakes.
    this.#quiet = true
    setTimeout(() => {
      this.#quiet = false
    }, 0)
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.hasInputTarget) return
      this.#sync()
      for (const error of this.errorTargets) {
        if (!this.#pills(error)?.children.length) error.removeAttribute("data-shown")
      }
      if (this.#submitted || this.#serverInvalid) this.#check(false)
    })
  }

  /** The droplet out while there is text to clear; written only when it changes. */
  #sync() {
    if (!this.hasClearTarget || !this.hasInputTarget) return
    const input = this.inputTarget
    const out = input.value !== "" && !input.disabled && !input.readOnly
    const state = out ? "apart" : "merged"
    const button = this.clearTarget
    // The button may hold the focus as it goes: hand it to the input first.
    if (!out && document.activeElement === button) input.focus()
    if (this.element.dataset.droplet !== state) this.element.dataset.droplet = state
    if (this.element.getAttribute(DROPLET) !== state) this.element.setAttribute(DROPLET, state)
    if (out && button.hasAttribute("aria-hidden")) {
      button.removeAttribute("aria-hidden")
      button.removeAttribute("tabindex")
    } else if (!out && !button.hasAttribute("aria-hidden")) {
      button.setAttribute("aria-hidden", "true")
      button.setAttribute("tabindex", "-1")
    }
  }

  /**
   * Marks the input and its field, and brings each message in or out as its check now stands. A
   * submit brings a new pill for every message whose check failed (unless one came in a moment
   * ago); otherwise a message comes in when its check starts failing and goes when it passes.
   * @param {boolean} submitted
   */
  #check(submitted) {
    const input = this.inputTarget
    this.#mark(this.#serverInvalid || (this.#submitted && !input.validity.valid))
    const at = performance.now()
    for (const error of this.errorTargets) {
      const flag = error.dataset.match ?? ""
      const matches = this.#matches(flag)
      const was = this.#matched.get(error) === true
      this.#matched.set(error, matches)
      this.#describe(error, matches)
      const since = at - (this.#born.get(error) ?? -Infinity)
      // (One submit can send invalid twice: the browser's check, and a script's reportValidity.)
      if (submitted && flag !== "true" && matches && since > 100) {
        this.#replace(error, true)
      } else if (matches !== was) {
        if (!matches) this.#replace(error, false)
        else if (since > 150) this.#replace(error, true)
      }
    }
  }

  /**
   * Whether a message's check fails: true follows the server's mark; a validity flag, or any
   * problem when empty, counts from the first failed submit on.
   * @param {string} flag
   * @returns {boolean}
   */
  #matches(flag) {
    if (flag === "true") return this.#serverInvalid
    if (!this.#submitted) return false
    const validity = this.inputTarget.validity
    return flag ? validity[flag] === true : !validity.valid
  }

  /**
   * aria-invalid on the input, and data-invalid on the Poetry field around it.
   * @param {boolean} invalid
   */
  #mark(invalid) {
    const input = this.inputTarget
    const value = invalid ? "true" : null
    if (input.getAttribute("aria-invalid") !== value) {
      this.#written = value
      if (value) input.setAttribute("aria-invalid", value)
      else input.removeAttribute("aria-invalid")
    }
    const field = this.#field()
    if (field?.hasAttribute("data-invalid") && field.getAttribute("data-invalid") !== String(invalid)) {
      field.setAttribute("data-invalid", String(invalid))
    }
  }

  /**
   * A message describes the input while its check fails (first in aria-describedby, as a field's
   * error is); the pill is only a picture of it.
   * @param {HTMLElement} error
   * @param {boolean} matches
   */
  #describe(error, matches) {
    const message = error.querySelector('[data-slot="liquid-glass-input-message"]')
    if (!message?.id) return
    if (message.hidden === matches) message.hidden = !matches
    const input = this.inputTarget
    const ids = (input.getAttribute("aria-describedby") ?? "").split(/\s+/).filter(Boolean)
    const has = ids.includes(message.id)
    if (matches && !has) {
      input.setAttribute("aria-describedby", [message.id, ...ids].join(" "))
    } else if (!matches && has) {
      const rest = ids.filter((id) => id !== message.id)
      if (rest.length) input.setAttribute("aria-describedby", rest.join(" "))
      else input.removeAttribute("aria-describedby")
    }
  }

  /**
   * Every pill of a message showing goes, and with bring a new one comes in its place.
   * @param {HTMLElement} error
   * @param {boolean} bring
   */
  #replace(error, bring) {
    const layer = this.#pills(error)
    if (!layer) return
    for (const pill of [...layer.children]) if (!this.#leaving.has(pill)) this.#leave(pill)
    const template = error.querySelector("template")?.content.firstElementChild
    if (bring && template) {
      const pill = template.cloneNode(true)
      layer.append(pill)
      this.#born.set(error, performance.now())
      this.#arrive(pill)
      const stay = Number(error.dataset.hideAfter ?? 2000)
      if (stay > 0) {
        const timer = setTimeout(() => {
          this.#timers.delete(timer)
          if (!pill.isConnected || this.#leaving.has(pill)) return
          this.#leave(pill)
          this.#tell(error)
        }, stay)
        this.#timers.add(timer)
      }
    }
    this.#tell(error)
  }

  /**
   * In: from below, a little small and blurred, on the spring.
   * @param {HTMLElement} pill
   */
  #arrive(pill) {
    const { from, spring } = INPUT_ERROR
    if (reduced()) {
      this.#arrivals.set(pill, pill.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 150, easing: "ease-out" }))
      return
    }
    const curve = springCurve(spring)
    const frames = [
      { opacity: 0, transform: `translateY(${from.y}px) scale(${from.scale})`, filter: `blur(${from.blur}px)` },
      { opacity: 1, transform: "translateY(0px) scale(1)", filter: "blur(0px)" }
    ]
    this.#arrivals.set(pill, now(pill.animate(frames, { duration: curve.ms, easing: curve.easing })))
  }

  /**
   * Out: up, larger and into a blur, from wherever it is (also halfway in); then it is removed.
   * @param {HTMLElement} pill
   */
  #leave(pill) {
    this.#leaving.add(pill)
    const coming = this.#arrivals.get(pill)
    if (coming && coming.playState !== "finished") coming.commitStyles()
    coming?.cancel()
    const { leave } = INPUT_ERROR
    const out = reduced()
      ? pill.animate([{ opacity: 0 }], { duration: 150, easing: "ease-out", fill: "forwards" })
      : now(pill.animate(
          [{ opacity: 0, transform: `translateY(${leave.y}px) scale(${leave.scale})`, filter: `blur(${leave.blur}px)` }],
          { duration: leave.ms, easing: leave.ease, fill: "forwards" }
        ))
    out.onfinish = () => pill.remove()
  }

  /**
   * Whether a pill of the message is in (not on its way out), told as it changes: data-shown, the
   * shown event, and the glass of what moves in the form kept in step.
   * @param {HTMLElement} error
   */
  #tell(error) {
    const shown = [...(this.#pills(error)?.children ?? [])].some((pill) => !this.#leaving.has(pill))
    if (shown === error.hasAttribute("data-shown")) return
    error.toggleAttribute("data-shown", shown)
    this.dispatch("shown", { target: error, detail: { shown, match: error.dataset.match ?? "" } })
    this.#follow()
  }

  /** What moves to make room for a pill moves the next frames: its glass follows (the layer's followGlass). */
  #follow() {
    const root = this.element.closest("form") ?? this.element.parentElement
    if (!root || typeof WebGL2RenderingContext === "undefined" || !root.querySelector("[data-liquid-glass-ready]")) return
    import(LAYER)
      .then(({ followGlass }) => followGlass(root))
      .catch(() => {})
  }

  /** The shake: on the Poetry field the input is in, else on the glass; let go if one has only just begun. */
  #play() {
    if (!this.shakeValue || reduced()) return
    const running = this.#shaking
    if (running?.playState === "running" && Number(running.currentTime ?? 0) < 60) return
    running?.cancel()
    const steps = INPUT_SHAKE.x.map((x) => ({ transform: `translateX(${x}px)`, easing: INPUT_SHAKE.ease }))
    this.#shaking = now((this.#field() ?? this.element).animate(steps, { duration: INPUT_SHAKE.ms }))
  }

  /** aria-invalid changed: turning true shakes the field; a change this controller did not write is the server's mark. */
  #invalidChanged() {
    const current = this.inputTarget.getAttribute("aria-invalid")
    const invalid = current === "true"
    if (invalid && !this.#invalidWas && !this.#quiet) this.#play()
    this.#invalidWas = invalid
    if (current === this.#written) return
    this.#written = current
    if (this.#serverInvalid !== invalid) {
      this.#serverInvalid = invalid
      this.#check(false)
    }
  }

  /** A form reset: the text, the marks and the messages go back to how the page began. */
  #reset() {
    if (!this.hasInputTarget) return
    this.#submitted = false
    this.#sync()
    this.#check(false)
  }

  /** Whether the input is the first field of its form that fails its check (it takes the focus). */
  #first() {
    const input = this.inputTarget
    const form = input.form
    if (!form) return true
    return [...form.elements].find((element) => element.willValidate && !element.validity.valid) === input
  }

  /**
   * The Poetry field the input is in, or null.
   * @returns {HTMLElement | null}
   */
  #field() {
    return this.element.closest('[data-slot="field"]')
  }

  /**
   * Where a message's pills lie.
   * @param {HTMLElement} error
   * @returns {HTMLElement | null}
   */
  #pills(error) {
    return error.querySelector('[data-slot="liquid-glass-input-pills"]')
  }

  /** Disconnect: the shake, the pills' timers and their motion end. */
  #stop() {
    this.#shaking?.cancel()
    for (const timer of this.#timers) clearTimeout(timer)
    this.#timers.clear()
  }
}
