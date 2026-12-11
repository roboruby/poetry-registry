// Wizard expandable: a rail of numbered step tabs with a panel that grows
// out under it. Pressing a tab opens the panel on that step; another tab
// moves to it, the open tab again, Escape inside the wizard or a press
// outside it springs the panel shut and clears the step. A forward move
// (a later tab, Next, ArrowRight) is checked against the step being left:
// each of its fields must pass the browser's constraint validation, a
// field marked aria-required="true" must not be blank, and one carrying
// data-cult-ui-wizard-expandable-min-words must hold that many words. A
// refused move focuses the first invalid field; Next and Finish stay
// disabled while their step is invalid, checked again on every input.
// Backward moves are free unless validateBack is set, and a closed wizard
// opens on any tab with no check.
//
// Moving between open steps fades the old step out, then shows the new
// one with its parts rising in while the panel springs to its height. The
// rail glides, two frames after a move, to centre the step beyond the new
// one in the direction of travel, and its edges fade on a side with more
// to scroll.
//
// Events: navigate (cancelable) before a checked move, blocked when one is
// refused (cancel it to keep the focus), complete from Finish, change on
// every open, close and step change. Inside the wizard, elements carrying
// data-cult-ui-wizard-expandable-echo (a field's id) show that field's
// value when a step shows, and -when="complete" or "incomplete" follow
// Finish. Page buttons command it by the root's id: --toggle, --open (the
// button's value), --reset, --next, --back, --complete.
//
// The height runs as a CSS transition from a measured pixel value and
// rests at auto once it settles. Reduced motion changes everything at
// once; the Turbo cache gets the settled wizard and a morph gets back what
// this controller wrote.
//
// Adapted from cult-ui's wizard-expandable (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { isImeKeydown } from "@poetry/controllers/helpers/escape"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { setState } from "@poetry/controllers/helpers/state"
import { prefersReducedMotion } from "@poetry/motion/policy"

const ECHO = "data-cult-ui-wizard-expandable-echo"
const BLANK = "data-cult-ui-wizard-expandable-blank"
const CASE = "data-cult-ui-wizard-expandable-case"
const WHEN = "data-cult-ui-wizard-expandable-when"
const WORDS = "data-cult-ui-wizard-expandable-min-words"
const MESSAGE = "data-cult-ui-wizard-expandable-message"
const FIELDS = "input, select, textarea"
// The spring (bounce 0, 0.25 s) settles inside this window: a fallback for
// a transitionend that never arrives.
const SETTLE = 400
// The old step's fade out, as in the original's exit.
const EXIT = 160
// The last of the new step's parts has risen in by then.
const ENTER = 460

export default class extends Controller {
  static targets = ["shell", "rail", "panel", "inner", "step", "tab", "next", "finish"]
  static values = { invalid: String, validateBack: Boolean }
  static events = ["navigate", "blocked", "complete", "change"]

  #expanded = false
  #active = -1
  #shown = -1
  #previous = null
  #complete = false
  #moving = false
  #leaving = false
  #generation = 0
  #swap = 0
  #timer = null
  #swapTimer = null
  #enterTimer = null
  #glide = 0
  #viewport = null
  #morphing = false
  #marked = new WeakSet()

  connect() {
    this.#active = this.tabTargets.findIndex((tab) => tab.hasAttribute("data-active"))
    this.#expanded = this.#active >= 0 && !this.panelTarget.hidden
    this.#shown = this.#expanded ? this.#active : -1
    this.#complete = this.element.hasAttribute("data-complete")
    this.#viewport = this.railTarget.querySelector('[data-slot="scroll-area-viewport"]')
    this.#reflect()
    this.#check()
    this.#echo()

    useListen(this, document, "pointerdown", (event) => this.#pressed(event))
    useListen(this, this.element, "turbo:morph-element", () => this.#morphed())
    useListen(this, window, "resize", () => this.#fade())
    if (this.#viewport) {
      useListen(this, this.#viewport, "scroll", () => this.#fade(), { passive: true })
      const observer = new ResizeObserver(() => this.#fade())
      observer.observe(this.#viewport)
      if (this.#viewport.firstElementChild) observer.observe(this.#viewport.firstElementChild)
      scopeOf(this).defer(() => observer.disconnect())
    }
    useBeforeCache(this, () => this.#rest())
    this.#fade()
  }

  disconnect() {
    this.#rest()
    teardown(this)
  }

  /**
   * A tab's press: opens its step, or closes the wizard when it is open.
   *
   * @param {Event} event
   */
  select(event) {
    const index = this.tabTargets.indexOf(event.currentTarget)
    if (index < 0) return
    if (this.#expanded && index === this.#active) return this.#close(true)

    this.#go(index)
  }

  /**
   * Arrow keys, Home and End on a tab move to a step (with the same checks
   * as a press) and take the focus there.
   *
   * @param {KeyboardEvent} event
   */
  key(event) {
    if (isImeKeydown(event)) return
    const count = this.tabTargets.length
    const index = this.tabTargets.indexOf(event.currentTarget)
    const target = {
      ArrowRight: (index + 1) % count,
      ArrowLeft: (index - 1 + count) % count,
      Home: 0,
      End: count - 1
    }[event.key]
    if (index < 0 || target === undefined) return

    event.preventDefault()
    if (this.#go(target)) this.tabTargets[target].focus()
  }

  /** Back: the step before, unchecked unless validateBack is set. */
  back() {
    const index = this.#active - 1
    if (!this.#expanded || index < 0) return
    if (this.#go(index)) this.tabTargets[index].focus()
  }

  /** Next: the step after, once the open one is valid. */
  next() {
    const index = this.#active + 1
    if (!this.#expanded || this.#active < 0 || index >= this.tabTargets.length) return
    if (this.#go(index)) this.tabTargets[index].focus()
  }

  /** Finish: on a valid last step, marks the wizard complete and says so. */
  complete() {
    const last = this.tabTargets.length - 1
    if (!this.#expanded || this.#active !== last || this.#invalid(last)) return

    this.#complete = true
    this.#reflect()
    this.dispatch("complete", { detail: { active: this.#value(last) } })
  }

  /** An input or a change inside the wizard: checks the steps again. */
  check() {
    this.#check()
  }

  /**
   * A page button's command: --toggle, --open (its value names the step),
   * --reset, --next, --back or --complete.
   *
   * @param {Event} event - the command event
   */
  command(event) {
    switch (event.command) {
      case "--toggle":
        if (this.#expanded) this.#close(false)
        else this.#open(Math.max(this.#active, 0))
        break
      case "--open": {
        const value = event.source?.value
        const index = this.tabTargets.findIndex((tab) => tab.dataset.value === value)
        if (index >= 0) this.#open(index)
        break
      }
      case "--reset":
        this.#complete = false
        this.#close(true)
        this.#reflect()
        break
      case "--next":
        this.next()
        break
      case "--back":
        this.back()
        break
      case "--complete":
        this.complete()
        break
    }
  }

  /**
   * Escape inside the wizard closes it, after moving the focus to the
   * first tab.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.key !== "Escape" || isImeKeydown(event) || !this.#expanded) return

    event.preventDefault()
    this.tabTargets[0]?.focus()
    this.#close(true)
  }

  /**
   * Moves to step `index` from the open step, checking the step being
   * left on a forward move. Answers whether it moved.
   *
   * @param {number} index
   * @returns {boolean}
   */
  #go(index) {
    const from = this.#expanded ? this.#active : -1
    if (from >= 0 && from !== index && (index > from || this.validateBackValue)) {
      const detail = { from: this.#value(from), to: this.#value(index), fromIndex: from, toIndex: index }
      const field = this.#invalid(from)
      if (field || this.dispatch("navigate", { detail }).defaultPrevented) {
        const blocked = this.dispatch("blocked", { detail: { ...detail, field: field ?? null } })
        if (!blocked.defaultPrevented) field?.focus()
        return false
      }
    }

    this.#open(index)
    this.#glideLater(index, this.#previous)
    this.#previous = index
    return true
  }

  /**
   * Shows step `index`: a closed panel springs open on it, an open one
   * fades its step out first.
   *
   * @param {number} index
   */
  #open(index) {
    if (this.#expanded && index === this.#active) return

    const panel = this.panelTarget
    const switching = this.#expanded && this.#shown >= 0 && this.#shown !== index
    const from = panel.hidden ? 0 : panel.getBoundingClientRect().height
    panel.style.height = `${from}px`
    this.#active = index
    this.#expanded = true
    this.#moving = true
    this.#reflect()
    this.#emit()
    if (switching && !prefersReducedMotion()) return this.#leave()

    this.#endSwap()
    this.#show(index, false)
    this.#animate(from, this.innerTarget.offsetHeight)
  }

  /** Fades the shown step out, then brings in the active one. */
  #leave() {
    if (this.#leaving) return

    const swap = ++this.#swap
    const step = this.stepTargets[this.#shown]
    this.#leaving = true
    clearTimeout(this.#enterTimer)
    this.#flag(step, "data-entering", false)
    this.#flag(step, "data-leaving", true)
    this.#swapTimer = setTimeout(() => this.#arrive(swap), EXIT)
  }

  /**
   * Ends fade `swap`: the active step shows, rising in, and the panel
   * springs to its height.
   *
   * @param {number} swap
   */
  #arrive(swap) {
    if (swap !== this.#swap) return

    this.#leaving = false
    this.#swapTimer = null
    if (!this.#expanded) return
    const panel = this.panelTarget
    const from = panel.getBoundingClientRect().height
    panel.style.height = `${from}px`
    this.#show(this.#active, true)
    this.#animate(from, this.innerTarget.offsetHeight)
  }

  /** Drops a fade under way, keeping what it was fading. */
  #endSwap() {
    this.#swap++
    clearTimeout(this.#swapTimer)
    this.#swapTimer = null
    this.#leaving = false
    this.stepTargets.forEach((step) => this.#flag(step, "data-leaving", false))
  }

  /**
   * Shows step `index` alone, its parts rising in when `entering`.
   *
   * @param {number} index
   * @param {boolean} entering
   */
  #show(index, entering) {
    this.#shown = index
    this.stepTargets.forEach((step, at) => {
      this.#flag(step, "data-leaving", false)
      this.#flag(step, "data-entering", entering && at === index)
    })
    this.#reflect()
    this.#echo()
    clearTimeout(this.#enterTimer)
    if (entering) {
      this.#enterTimer = setTimeout(() => this.stepTargets.forEach((step) => this.#flag(step, "data-entering", false)), ENTER)
    }
  }

  /**
   * Springs the panel shut; `clear` drops the step as well, else it stays
   * marked for the next expand.
   *
   * @param {boolean} clear
   */
  #close(clear) {
    if (!this.#expanded) {
      if (!clear || this.#active < 0) return
      this.#active = -1
      this.#reflect()
      this.#emit()
      return
    }

    this.#endSwap()
    const from = this.panelTarget.getBoundingClientRect().height
    this.#expanded = false
    if (clear) this.#active = -1
    this.#moving = true
    this.#reflect()
    this.#emit()
    this.#animate(from, 0)
  }

  /**
   * Transitions the panel's height from `from` to `to` pixels, then rests.
   *
   * @param {number} from
   * @param {number} to
   */
  #animate(from, to) {
    const panel = this.panelTarget
    const generation = ++this.#generation
    clearTimeout(this.#timer)
    if (prefersReducedMotion() || from === to) return this.#settle(generation)

    panel.style.height = `${from}px`
    void panel.offsetHeight
    panel.style.height = `${to}px`

    const done = (event) => {
      if (event && (event.target !== panel || event.propertyName !== "height")) return
      panel.removeEventListener("transitionend", done)
      this.#settle(generation)
    }
    panel.addEventListener("transitionend", done)
    this.#timer = setTimeout(done, SETTLE)
  }

  /**
   * Ends change `generation`: the height rests at auto, a shut panel hides
   * with its step.
   *
   * @param {number} generation
   */
  #settle(generation) {
    if (generation !== this.#generation) return

    clearTimeout(this.#timer)
    this.#moving = false
    if (!this.#expanded) this.#shown = -1
    this.panelTarget.style.height = ""
    this.#reflect()
  }

  /**
   * Two frames after a move, glides the rail to the step beyond it in the
   * direction of travel (or to it, on a first open).
   *
   * @param {number} index
   * @param {?number} previous
   */
  #glideLater(index, previous) {
    let target = index
    if (previous !== null && index > previous && index + 1 < this.tabTargets.length) target = index + 1
    else if (previous !== null && index < previous && index > 0) target = index - 1
    cancelAnimationFrame(this.#glide)
    this.#glide = requestAnimationFrame(() => {
      this.#glide = requestAnimationFrame(() => this.#centre(target))
    })
  }

  /**
   * Scrolls the rail so tab `index` sits in its middle.
   *
   * @param {number} index
   */
  #centre(index) {
    const viewport = this.#viewport
    const tab = this.tabTargets[index]
    if (!viewport || !tab) return

    const box = viewport.getBoundingClientRect()
    const rect = tab.getBoundingClientRect()
    const most = Math.max(0, viewport.scrollWidth - viewport.clientWidth)
    const left = Math.max(0, Math.min(most, viewport.scrollLeft + rect.left + rect.width / 2 - (box.left + box.width / 2)))
    viewport.scrollTo({ left, behavior: prefersReducedMotion() ? "auto" : "smooth" })
  }

  /** Marks the rail's sides that have more steps to scroll to. */
  #fade() {
    const viewport = this.#viewport
    if (!viewport) return

    const { scrollLeft, clientWidth, scrollWidth } = viewport
    this.#flag(this.railTarget, "data-fade-left", scrollLeft > 0)
    this.#flag(this.railTarget, "data-fade-right", scrollLeft + clientWidth < scrollWidth - 1)
  }

  /**
   * A press outside the box closes the wizard and clears its step; a press
   * on a page button that commands it does not count.
   *
   * @param {PointerEvent} event
   */
  #pressed(event) {
    if (event.button > 0 || (!this.#expanded && this.#active < 0)) return

    const target = event.target
    if (!(target instanceof Element) || !target.isConnected) return
    if (event.composedPath().includes(this.shellTarget)) return
    if (this.element.id && target.closest(`[commandfor="${CSS.escape(this.element.id)}"]`)) return
    this.#close(true)
  }

  /**
   * Step `index`'s first field that fails, after applying the wizard's own
   * rules to every field in it; null when the step is valid.
   *
   * @param {number} index
   * @returns {?Element}
   */
  #invalid(index) {
    const step = this.stepTargets[index]
    if (!step) return null

    let first = null
    step.querySelectorAll(FIELDS).forEach((field) => {
      if (!field.willValidate) return
      this.#rule(field)
      if (!first && !field.validity.valid) first = field
    })
    return first
  }

  /**
   * Sets or clears the wizard's own rules on a field: a required field
   * holding only spaces, and too few words. A custom validity set by
   * anyone else is left alone.
   *
   * @param {Element} field
   */
  #rule(field) {
    const value = String(field.value ?? "").trim()
    const required = field.required || field.getAttribute("aria-required") === "true"
    const words = Number.parseInt(field.getAttribute(WORDS) ?? "", 10)
    const broken = (required && value === "") || (words > 0 && value !== "" && value.split(/\s+/).length < words)
    if (broken) {
      field.setCustomValidity(field.getAttribute(MESSAGE) || this.invalidValue)
      this.#marked.add(field)
    } else if (this.#marked.has(field)) {
      field.setCustomValidity("")
      this.#marked.delete(field)
    }
  }

  /** Disables each step's Next and Finish while that step is invalid. */
  #check() {
    const valid = this.stepTargets.map((_step, index) => !this.#invalid(index))
    ;[...this.nextTargets, ...this.finishTargets].forEach((button) => {
      const index = this.stepTargets.findIndex((step) => step.contains(button))
      const disabled = index >= 0 && !valid[index]
      if (button.disabled !== disabled) button.disabled = disabled
    })
  }

  /** Fills the echoes inside the wizard from the fields they name. */
  #echo() {
    this.element.querySelectorAll(`[${ECHO}]`).forEach((echo) => {
      const field = document.getElementById(echo.getAttribute(ECHO))
      const value = field ? String(field.value ?? "").trim() : ""
      const cases = echo.querySelectorAll(`[${CASE}]`)
      if (cases.length > 0) {
        cases.forEach((option) => {
          const hidden = option.getAttribute(CASE) !== value
          if (option.hidden !== hidden) option.hidden = hidden
        })
        return
      }
      const text = value || echo.getAttribute(BLANK) || ""
      if (echo.textContent !== text) echo.textContent = text
    })
  }

  /** Writes the state; a closing panel keeps its step until it is shut. */
  #reflect() {
    const open = this.#expanded
    const key = open ? "open" : "closed"
    if (!this.element.hasAttribute(`data-${key}`)) setState(this.element, key)
    this.#flag(this.element, "data-complete", this.#complete)
    if (open || !this.#moving) {
      if (this.panelTarget.hidden === open) this.panelTarget.hidden = !open
      this.stepTargets.forEach((step, index) => {
        const hidden = index !== this.#shown
        if (step.hidden !== hidden) step.hidden = hidden
      })
    }
    const stop = Math.max(this.#active, 0)
    this.tabTargets.forEach((tab, index) => {
      const active = index === this.#active
      this.#flag(tab, "data-active", active)
      this.#attribute(tab, "aria-selected", String(active))
      this.#attribute(tab, "tabindex", index === stop ? "0" : "-1")
    })
    this.element.querySelectorAll(`[${WHEN}]`).forEach((element) => {
      const hidden = element.getAttribute(WHEN) !== (this.#complete ? "complete" : "incomplete")
      if (element.hidden !== hidden) element.hidden = hidden
    })
  }

  /** Tells the page the wizard's state changed. */
  #emit() {
    this.dispatch("change", { detail: { expanded: this.#expanded, active: this.#value(this.#active) } })
  }

  /**
   * Step `index`'s value, or null.
   *
   * @param {number} index
   * @returns {?string}
   */
  #value(index) {
    return this.tabTargets[index]?.dataset.value ?? null
  }

  /** A morph puts the server's attributes back: write ours again, once. */
  #morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      this.#reflect()
      this.#check()
      this.#echo()
      this.#fade()
    })
  }

  /** Ends any change at once where it was headed: what the Turbo cache keeps. */
  #rest() {
    this.#generation++
    clearTimeout(this.#timer)
    clearTimeout(this.#enterTimer)
    cancelAnimationFrame(this.#glide)
    if (this.#leaving) {
      this.#endSwap()
      if (this.#expanded) this.#shown = this.#active
    }
    this.stepTargets.forEach((step) => this.#flag(step, "data-entering", false))
    this.#moving = false
    if (!this.#expanded) this.#shown = -1
    this.panelTarget.style.height = ""
    this.#reflect()
  }

  /**
   * Sets an attribute, only when it changes.
   *
   * @param {Element} element
   * @param {string} name
   * @param {string} value
   */
  #attribute(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }

  /**
   * Sets or removes a presence attribute, only when it changes.
   *
   * @param {Element} element
   * @param {string} name
   * @param {boolean} on
   */
  #flag(element, name, on) {
    if (element && element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
  }
}
