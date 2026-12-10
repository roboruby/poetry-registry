// Family drawer: moves a Poetry drawer between the views the server
// rendered, every one but the shown one hidden. A click on a control that
// names a view (data-cult-ui-family-drawer-to) shows it: the old view
// lifts out of the flow and fades to 0 while it shrinks to 96%, the new
// one grows in from 96% and 0 under it, both over |height change| / 500
// seconds held between 0.15 and 0.27, and the box round the views runs
// from the old height to the new one over 0.27 s. Focus moves to the new
// view's title. The dialog's accessible name and description follow the
// shown view's own title and description. A view with an advance-to
// names the view it moves on to, after its advance-after milliseconds.
// Closing the drawer, however it closes, returns it to its default view
// once it has slid away. Opening it focuses the shown view's title.
// Reduced motion switches at once. Each switch dispatches change with the
// view and the one before it.
//
// Adapted from cult-ui's family-drawer (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"

const ROOT = '[data-slot="cult-ui-family-drawer"]'
const VIEW = '[data-slot="cult-ui-family-drawer-view"]'
const TITLE = '[data-slot="cult-ui-family-drawer-title"]'
const DESCRIPTION = '[data-slot="cult-ui-family-drawer-description"]'
const TO = "data-cult-ui-family-drawer-to"
const NAME = "data-cult-ui-family-drawer-view"
const ADVANCE_TO = "data-cult-ui-family-drawer-advance-to"
const ADVANCE_AFTER = "data-cult-ui-family-drawer-advance-after"
const FOCUSABLE = 'button:not([disabled]), [href], input:not([disabled]):not([type="hidden"]), ' +
  'select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])'
// The views' fade and the height's run, as the original times them.
const VIEW_EASE = "cubic-bezier(0.26, 0.08, 0.25, 1)"
const HEIGHT_EASE = "cubic-bezier(0.25, 1, 0.5, 1)"
const HEIGHT_MS = 270
const SHORTEST_S = 0.15
const LONGEST_S = 0.27
// How long focus may wait for the new view to show (ms).
const SETTLE = 1000
const EXIT_POSE = { opacity: 0, transform: "scale(0.96)" }
const REST_POSE = { opacity: 1, transform: "none" }

export default class extends Controller {
  static targets = ["content", "view"]

  static values = {
    // The view the drawer opens on, and returns to when it closes.
    defaultView: { type: String, default: "default" }
  }

  #current = ""
  #serverName = null
  #running = []
  #advance = null
  #focusTurn = 0
  #reapplying = false

  connect() {
    const panel = this.#panel()
    this.#serverName = panel ? panel.getAttribute("aria-labelledby") : null
    const shown = this.viewTargets.find((view) => !view.hidden)
    this.#current = shown ? this.#nameOf(shown) : this.defaultViewValue
    if (panel) {
      useListen(this, panel, "close", () => this.#reset())
      useListen(this, panel, "poetry:state-change", (event) => this.#opened(event))
    }
    useListen(this, this.element, "turbo:morph-element", () => this.#queueReapply())
    this.#label(this.#view(this.#current))
    // A drawer the server opened may have opened before this connected.
    if (panel?.open && panel.contains(document.activeElement)) this.#focusInto(this.#view(this.#current))
  }

  disconnect() {
    this.#stopAdvance()
    this.#finishRunning()
    this.#focusTurn += 1
    teardown(this)
  }

  /**
   * The root's click action: a control inside this drawer that names a
   * view (and not one inside a drawer nested in a view) shows that view.
   *
   * @param {MouseEvent} event
   */
  navigate(event) {
    const control = event.target instanceof Element ? event.target.closest(`[${TO}]`) : null
    if (!control || control.closest(ROOT) !== this.element) return

    this.#show(control.getAttribute(TO))
  }

  /**
   * Shows a view: the named one, or the default view when none has that
   * name, as the original falls back.
   *
   * @param {string} name
   * @param {{ animate?: boolean, focus?: boolean }} [options]
   */
  #show(name, { animate = true, focus = true } = {}) {
    const to = this.#view(name) || this.#view(this.defaultViewValue)
    const from = this.#view(this.#current)
    if (!to || to === from) return

    const content = this.hasContentTarget ? this.contentTarget : null
    // Read where a switch still running has got to before it is ended, so
    // the next one carries on from there.
    const before = content ? content.getBoundingClientRect().height : 0
    const fromPose = this.#pose(from, REST_POSE)
    const toPose = this.#pose(to, EXIT_POSE)
    this.#finishRunning()
    this.#stopAdvance()

    const previous = this.#current
    this.#current = this.#nameOf(to)
    const moving = animate && content !== null && this.#open() && !this.#reduced()
    const holding = focus && from !== null && this.#holdsFocus(from)

    to.hidden = false
    to.inert = false
    to.removeAttribute("data-exiting")
    // Focus goes in before the old view is hidden or made inert, or it
    // falls to the page first.
    if (holding) this.#focusInto(to)
    if (from) {
      if (moving) {
        from.setAttribute("data-exiting", "")
        from.inert = true
      } else {
        from.hidden = true
      }
    }
    this.#label(to)
    if (moving) this.#animate(content, before, from, fromPose, to, toPose)

    this.dispatch("change", { detail: { view: this.#current, previous } })
    this.#armAdvance(to)
  }

  /**
   * Runs one switch: the old view out, the new one in, the height from the
   * old to the new.
   */
  #animate(content, before, from, fromPose, to, toPose) {
    const after = content.getBoundingClientRect().height
    const seconds = Math.min(Math.max(Math.abs(after - before) / 500, SHORTEST_S), LONGEST_S)
    const timing = { duration: seconds * 1000, easing: VIEW_EASE }

    if (from) {
      this.#track(from.animate([fromPose, EXIT_POSE], { ...timing, fill: "forwards" }), () => {
        from.hidden = true
        from.removeAttribute("data-exiting")
        from.inert = false
      })
    }
    this.#track(to.animate([toPose, REST_POSE], timing))
    if (Math.abs(after - before) >= 0.5) {
      this.#track(content.animate([{ height: `${before}px` }, { height: `${after}px` }],
        { duration: HEIGHT_MS, easing: HEIGHT_EASE }))
    }
  }

  /**
   * Keeps an animation until it ends; then its cleanup runs and the
   * animation lets go of the element.
   *
   * @param {Animation} animation
   * @param {() => void} [done]
   */
  #track(animation, done = null) {
    const entry = { animation, done }
    this.#running.push(entry)
    animation.finished.then(() => {
      if (!this.#running.includes(entry)) return
      this.#running = this.#running.filter((other) => other !== entry)
      entry.done?.()
      animation.cancel()
    }, () => {})
  }

  /** Ends every running switch at its end state. */
  #finishRunning() {
    const running = this.#running
    this.#running = []
    for (const { animation, done } of running) {
      done?.()
      animation.cancel()
    }
  }

  /**
   * Where a view is in its fade while a switch moves it, or its rest pose.
   *
   * @param {HTMLElement | null} view
   * @param {{ opacity: number, transform: string }} rest
   */
  #pose(view, rest) {
    if (!view || view.hidden || view.getAnimations().length === 0) return rest

    const style = getComputedStyle(view)
    return { opacity: Number(style.opacity), transform: style.transform }
  }

  /**
   * Moves focus to the view's title, or its first control, on the first
   * frame it shows.
   *
   * @param {HTMLElement} view
   */
  #focusInto(view) {
    const target = this.#own(view, TITLE) || view.querySelector(FOCUSABLE)
    if (!target) return

    const turn = ++this.#focusTurn
    const until = performance.now() + SETTLE
    const step = () => {
      if (turn !== this.#focusTurn || performance.now() > until) return
      if (target.checkVisibility({ visibilityProperty: true })) {
        target.focus({ preventScroll: true })
        return
      }
      requestAnimationFrame(step)
    }
    step()
  }

  /**
   * Points the dialog's name and description at the view's own title and
   * description.
   *
   * @param {HTMLElement | null} view
   */
  #label(view) {
    const panel = this.#panel()
    if (!panel || !view) return

    const name = this.#own(view, TITLE)?.id || this.#serverName
    if (name && panel.getAttribute("aria-labelledby") !== name) panel.setAttribute("aria-labelledby", name)
    const description = this.#own(view, DESCRIPTION)?.id
    if (description) {
      if (panel.getAttribute("aria-describedby") !== description) panel.setAttribute("aria-describedby", description)
    } else if (panel.hasAttribute("aria-describedby")) {
      panel.removeAttribute("aria-describedby")
    }
  }

  /** Starts the shown view's own move to the next view, when it has one. */
  #armAdvance(view) {
    const target = view.getAttribute(ADVANCE_TO)
    const after = Number(view.getAttribute(ADVANCE_AFTER))
    if (!target || !Number.isFinite(after)) return

    const name = this.#nameOf(view)
    this.#advance = setTimeout(() => {
      this.#advance = null
      if (this.#open() && this.#current === name) this.#show(target)
    }, after)
  }

  #stopAdvance() {
    clearTimeout(this.#advance)
    this.#advance = null
  }

  /**
   * The dialog opened: focus goes to the shown view's title, not to the
   * close button, the first control the browser would give it to.
   *
   * @param {CustomEvent} event - poetry:state-change from the dialog
   */
  #opened(event) {
    if (event.target !== this.#panel() || event.detail?.state !== "open") return

    const view = this.#view(this.#current)
    if (view) this.#focusInto(view)
  }

  /** The dialog closed: back to the default view, with nothing to see. */
  #reset() {
    this.#stopAdvance()
    this.#finishRunning()
    this.#show(this.defaultViewValue, { animate: false, focus: false })
  }

  /**
   * A morph put the server's markup back (the default view shown): once
   * the burst is over, the view the drawer is on shows again.
   */
  #queueReapply() {
    if (this.#reapplying) return

    this.#reapplying = true
    queueMicrotask(() => {
      this.#reapplying = false
      this.#finishRunning()
      const current = this.#view(this.#current) || this.#view(this.defaultViewValue)
      if (!current) return

      this.#current = this.#nameOf(current)
      for (const view of this.viewTargets) {
        const hidden = view !== current
        if (view.hidden !== hidden) view.hidden = hidden
        if (view.hasAttribute("data-exiting")) view.removeAttribute("data-exiting")
      }
      this.#label(current)
    })
  }

  #holdsFocus(view) {
    const active = document.activeElement
    return Boolean(active) && (view.contains(active) || active === this.#panel())
  }

  #open() {
    return Boolean(this.#panel()?.open)
  }

  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia("(prefers-reduced-motion: reduce)").matches
  }

  /** The <dialog> Poetry's drawer opens, a child of this root's drawer. */
  #panel() {
    return this.element.querySelector(':scope > [data-slot="drawer"] > [data-slot="drawer-content"]')
  }

  #view(name) {
    return this.viewTargets.find((view) => this.#nameOf(view) === name) || null
  }

  #nameOf(view) {
    return view.getAttribute(NAME) || ""
  }

  /** The first element in a view that belongs to it, not to a drawer nested in it. */
  #own(view, selector) {
    return Array.from(view.querySelectorAll(selector)).find((element) => element.closest(VIEW) === view) || null
  }
}
