// Toolbar expandable: a bar of numbered step buttons with a panel that
// grows up out of it. Pressing a step opens the panel on that step's
// content; another step swaps the content while the panel springs to the
// new height; the open step again, Escape inside the toolbar or a press
// outside it springs the panel shut and clears the step. A tenth of a
// second after a press the bar glides to centre the pressed step, or the
// one beyond it in the direction of travel, and the bar's edges fade only
// on a side with more to scroll.
//
// Page buttons command it by the root's id: --toggle expands on the step
// it last showed (the first when none) or collapses keeping that step
// marked, --open opens the step whose value the button carries, --reset
// closes and clears. Each change dispatches change with { expanded,
// active }, and page elements naming the root in
// data-cult-ui-toolbar-expandable-for follow it: -when="expanded" or
// "collapsed" shows them only in that state, and -active sets their text
// to the open step's value, or to that attribute's own word when none is.
// A press on one of those command buttons is not a press outside.
//
// The height runs as a CSS transition from a measured pixel value and
// rests at auto once it settles. Reduced motion changes it at once; the
// Turbo cache gets the settled toolbar and a morph gets back what this
// controller wrote.
//
// Adapted from cult-ui's toolbar-expandable (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { isImeKeydown } from "@poetry/controllers/helpers/escape"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { setState } from "@poetry/controllers/helpers/state"
import { prefersReducedMotion } from "@poetry/motion/policy"

const FOR = "data-cult-ui-toolbar-expandable-for"
const WHEN = "data-cult-ui-toolbar-expandable-when"
const ACTIVE = "data-cult-ui-toolbar-expandable-active"
// The spring (bounce 0.1, 0.25 s) settles inside this window: a fallback
// for a transitionend that never arrives.
const SETTLE = 400
// How long after a press the bar glides to its step, as in the original.
const GLIDE_DELAY = 100

export default class extends Controller {
  static targets = ["box", "panel", "inner", "content", "bar", "trigger"]
  static events = ["change"]

  #expanded = false
  #active = -1
  #shown = -1
  #previous = null
  #moving = false
  #generation = 0
  #timer = null
  #glide = null
  #viewport = null
  #morphing = false

  connect() {
    this.#active = this.triggerTargets.findIndex((trigger) => trigger.hasAttribute("data-active"))
    this.#expanded = this.#active >= 0 && !this.panelTarget.hidden
    this.#shown = this.#expanded ? this.#active : -1
    this.#viewport = this.barTarget.querySelector('[data-slot="scroll-area-viewport"]')
    this.#reflect()
    this.#follow()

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
   * Opens the pressed step, or closes the toolbar when that step is open.
   *
   * @param {Event} event
   */
  toggle(event) {
    const index = this.triggerTargets.indexOf(event.currentTarget)
    if (index < 0) return
    if (this.#expanded && index === this.#active) return this.#close(true)

    this.#open(index)
    this.#glideLater(index, this.#previous)
    this.#previous = index
  }

  /**
   * A page button's command: --toggle, --open (its value names the step)
   * or --reset.
   *
   * @param {Event} event - the command event
   */
  command(event) {
    if (event.command === "--toggle") {
      if (this.#expanded) this.#close(false)
      else this.#open(Math.max(this.#active, 0))
    } else if (event.command === "--open") {
      const value = event.source?.value
      const index = this.triggerTargets.findIndex((trigger) => trigger.dataset.value === value)
      if (index >= 0) this.#open(index)
    } else if (event.command === "--reset") {
      this.#close(true)
    }
  }

  /**
   * Escape inside the toolbar closes it, and a focus inside the panel
   * moves to the open step's button first.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.key !== "Escape" || isImeKeydown(event) || !this.#expanded) return

    event.preventDefault()
    const trigger = this.triggerTargets[this.#active]
    if (this.panelTarget.contains(document.activeElement)) trigger?.focus()
    this.#close(true)
  }

  /**
   * Shows step `index`, springing the panel from its height now.
   *
   * @param {number} index
   */
  #open(index) {
    if (this.#expanded && index === this.#active) return

    const panel = this.panelTarget
    const from = panel.hidden ? 0 : panel.getBoundingClientRect().height
    panel.style.height = `${from}px`
    this.#active = index
    this.#shown = index
    this.#expanded = true
    this.#moving = true
    this.#reflect()
    this.#emit()
    this.#animate(from, this.innerTarget.offsetHeight)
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
   * Ends change `generation`: the height rests at auto, a shut panel hides.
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
   * Glides the bar to the pressed step a moment after the press: to the
   * step beyond it when the press moved forward, the one before it when
   * it moved back.
   *
   * @param {number} index
   * @param {?number} previous
   */
  #glideLater(index, previous) {
    let target = index
    if (previous !== null && index > previous && index + 1 < this.triggerTargets.length) target = index + 1
    else if (previous !== null && index < previous && index > 0) target = index - 1
    clearTimeout(this.#glide)
    this.#glide = setTimeout(() => this.#centre(target), GLIDE_DELAY)
  }

  /**
   * Scrolls the bar so step `index` sits in its middle.
   *
   * @param {number} index
   */
  #centre(index) {
    const viewport = this.#viewport
    const trigger = this.triggerTargets[index]
    if (!viewport || !trigger) return

    const box = viewport.getBoundingClientRect()
    const rect = trigger.getBoundingClientRect()
    const left = viewport.scrollLeft + rect.left + rect.width / 2 - (box.left + box.width / 2)
    viewport.scrollTo({ left, behavior: prefersReducedMotion() ? "auto" : "smooth" })
  }

  /** Marks the bar's sides that have more steps to scroll to. */
  #fade() {
    const viewport = this.#viewport
    if (!viewport) return

    const { scrollLeft, clientWidth, scrollWidth } = viewport
    this.#flag(this.barTarget, "data-fade-left", scrollLeft > 0)
    this.#flag(this.barTarget, "data-fade-right", scrollLeft + clientWidth < scrollWidth - 1)
  }

  /**
   * A press outside the box closes the toolbar and clears its step; a
   * press on a page button that commands it does not count.
   *
   * @param {PointerEvent} event
   */
  #pressed(event) {
    if (event.button > 0 || (!this.#expanded && this.#active < 0)) return

    const target = event.target
    if (!(target instanceof Element) || !target.isConnected) return
    if (event.composedPath().includes(this.boxTarget)) return
    if (this.element.id && target.closest(`[commandfor="${CSS.escape(this.element.id)}"]`)) return
    this.#close(true)
  }

  /** Writes the state; a closing panel keeps its content until it is shut. */
  #reflect() {
    const open = this.#expanded
    const key = open ? "open" : "closed"
    if (!this.element.hasAttribute(`data-${key}`)) setState(this.element, key)
    if (open || !this.#moving) {
      if (this.panelTarget.hidden === open) this.panelTarget.hidden = !open
      this.contentTargets.forEach((content, index) => {
        const hidden = index !== this.#shown
        if (content.hidden !== hidden) content.hidden = hidden
      })
    }
    this.triggerTargets.forEach((trigger, index) => {
      const active = index === this.#active
      this.#flag(trigger, "data-active", active)
      const expanded = String(active && open)
      if (trigger.getAttribute("aria-expanded") !== expanded) trigger.setAttribute("aria-expanded", expanded)
    })
  }

  /** Tells the page: the change event, and the elements that follow it. */
  #emit() {
    this.#follow()
    this.dispatch("change", { detail: { expanded: this.#expanded, active: this.#value() } })
  }

  /** Brings the page's elements bound to this toolbar up to its state. */
  #follow() {
    const id = this.element.id
    if (!id) return

    const state = this.#expanded ? "expanded" : "collapsed"
    const active = this.#value()
    document.querySelectorAll(`[${FOR}]`).forEach((element) => {
      if (!element.getAttribute(FOR).split(/\s+/).includes(id)) return
      if (element.hasAttribute(WHEN)) {
        const hidden = element.getAttribute(WHEN) !== state
        if (element.hidden !== hidden) element.hidden = hidden
      }
      if (element.hasAttribute(ACTIVE)) {
        const text = active ?? element.getAttribute(ACTIVE)
        if (element.textContent !== text) element.textContent = text
      }
    })
  }

  /**
   * The active step's value, or null.
   *
   * @returns {?string}
   */
  #value() {
    return this.triggerTargets[this.#active]?.dataset.value ?? null
  }

  /** A morph puts the server's attributes back: write ours again, once. */
  #morphed() {
    if (this.#morphing) return
    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      this.#reflect()
      this.#follow()
      this.#fade()
    })
  }

  /** Ends any change at once where it was headed: what the Turbo cache keeps. */
  #rest() {
    this.#generation++
    clearTimeout(this.#timer)
    clearTimeout(this.#glide)
    this.#moving = false
    if (!this.#expanded) this.#shown = -1
    this.panelTarget.style.height = ""
    this.#reflect()
  }

  /**
   * Sets or removes a presence attribute, only when it changes.
   *
   * @param {Element} element
   * @param {string} name
   * @param {boolean} on
   */
  #flag(element, name, on) {
    if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
  }
}
