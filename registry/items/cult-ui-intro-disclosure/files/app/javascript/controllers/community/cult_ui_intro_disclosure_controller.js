// Intro disclosure: a feature tour in Poetry's dialog from 768 px and in
// Poetry's drawer below (or the one the variant value pins). The server
// renders every step, all but the first hidden, and the tour closed.
//
// A button's command opens it (--open), unless the person chose "Don't
// show this again", kept in localStorage under feature_<id>_<variant> as
// JSON false; --forget clears that choice (for the variant named by the
// button's value, or for both). The root's data-feature-hidden lists the
// variants turned off, of those it shows.
//
// Next marks the step done and goes on, Done on the last step closes the
// tour and dispatches complete; Previous goes back; a tab goes to its
// step, marking every step up to it done when it is ahead; the arrow keys
// go on (right, down) and back (left, up); Skip all closes the tour and
// dispatches skip; an action with no address dispatches action with its
// step. Focus goes to Next when the tour opens and on every step. In the
// dialog, a step change slides the step's controls and its picture out
// and the next ones in (data-transition, which the stylesheet plays),
// and ticking the box makes the next press of Next turn the tour off
// before it moves. In the drawer, the step changes at once, a horizontal
// swipe past 100 px goes on (left) or back (right) while the content
// follows the pointer at half its travel, and ticking the box turns the
// tour off and closes it. Reduced motion changes steps at once.
//
// Adapted from cult-ui's intro-disclosure (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// The width from which the tour is a dialog.
const WIDE = "(min-width: 768px)"
const REDUCE = "(prefers-reduced-motion: reduce)"
// Each presentation's Poetry root and the controller that opens it.
const OPENERS = { desktop: ["dialog", "poetry--core--dialog"], mobile: ["drawer", "poetry--core--drawer"] }
const PREVIEW = '[data-slot="cult-ui-intro-disclosure-preview"]'
const MOVING = '[data-slot="cult-ui-intro-disclosure-block"][data-transition], ' +
  '[data-slot="cult-ui-intro-disclosure-preview"][data-transition]'
// How far a swipe travels before the content follows it, how far it must
// travel to change the step, and how much of it the content follows.
const SLOP = 3
const SWIPE = 100
const ELASTIC = 0.5
const SWIPE_PROPERTY = "--cult-ui-intro-disclosure-swipe"
// How long after a swipe that changed the step its click is ignored (ms).
const CLICK_AFTER_SWIPE = 400
// How long focus may wait for Next to show (ms).
const SETTLE = 1000

export default class extends Controller {
  static targets = ["panel", "tab", "step", "block", "heading", "next", "previous"]

  static values = {
    // Names the localStorage key: feature_<featureId>_<desktop|mobile>.
    featureId: String,
    // "desktop" or "mobile" when one is pinned; by the window's width when empty.
    variant: String,
    // The server's word that the tour opens when the page arrives.
    serverOpen: Boolean
  }

  #step = 0
  #count = 0
  #completed = new Set([0])
  #direction = 1
  // The step the dialog's sliding parts show, which runs behind #step
  // while a slide goes out.
  #shown = 0
  #turn = 0
  #focusTurn = 0
  #remembered = false
  #resetting = false
  #arrived = false
  #pending = false
  #swipe = null
  #swipedAt = -Infinity

  connect() {
    const scope = scopeOf(this)
    this.#count = new Set(this.tabTargets.map((tab) => tab.dataset.index)).size
    scope.listen(this.element, "turbo:morph-element", () => this.#morphed())
    for (const panel of this.panelTargets) {
      const dialog = this.#dialogOf(panel)
      if (dialog) scope.listen(dialog, "close", () => this.#closed())
    }
    const mobile = this.#panel("mobile")
    if (mobile) {
      scope.listen(mobile, "pointerdown", (event) => this.#swipeStart(event))
      scope.listen(mobile, "pointermove", (event) => this.#swipeMove(event))
      scope.listen(mobile, "pointerup", (event) => this.#swipeEnd(event))
      scope.listen(mobile, "pointercancel", () => this.#swipeCancel())
      scope.listen(mobile, "click", (event) => this.#swallow(event), { capture: true })
    }
    this.#name()
    this.#mark()
    this.#apply(this.#step)
    this.#reflect()
    if (!this.#arrived) {
      this.#arrived = true
      if (this.serverOpenValue && !document.documentElement.hasAttribute("data-turbo-preview")) {
        this.#openWhenReady(10)
      }
    }
  }

  disconnect() {
    this.#turn++
    this.#focusTurn++
    teardown(this)
  }

  /**
   * A button's command aimed at this element: --open opens the tour,
   * --forget clears "Don't show this again".
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command === "--open") this.open()
    else if (event.command === "--forget") this.forget(event.source?.value || "")
  }

  /**
   * Opens the tour on the step it was on, as the dialog or the drawer by
   * the window's width, unless the person turned it off.
   */
  open() {
    const variant = this.#variant()
    this.#reflect()
    if (this.#hidden(variant) || this.#openPanel()) return

    const panel = this.#panel(variant)
    const opener = this.#opener(panel)
    if (!opener) return

    this.#finish()
    this.#uncheck(panel)
    this.#remembered = false
    opener.open()
    if (variant === "mobile") this.#enter(panel)
    this.#focusNext(panel)
  }

  /** Closes whichever presentation is open. */
  close() {
    const panel = this.#openPanel()
    if (panel) this.#opener(panel)?.close()
  }

  /**
   * Clears "Don't show this again" for one variant, or for every one this
   * tour shows.
   *
   * @param {string} [variant] - "desktop" or "mobile"
   */
  forget(variant = "") {
    const variants = OPENERS[variant] ? [variant] : this.panelTargets.map((panel) => panel.dataset.variant)
    for (const name of variants) {
      try {
        localStorage.removeItem(this.#key(name))
      } catch {
        // No storage (a sandboxed frame): nothing was kept.
      }
    }
    this.#reflect()
  }

  /**
   * Next: in the dialog with the box ticked, the tour is turned off first;
   * then the next step, or Done.
   *
   * @param {Event} event
   */
  next(event) {
    const panel = this.#panelOf(event.currentTarget)
    if (panel?.dataset.variant === "desktop" && this.#remembered) this.#hide("desktop")
    this.#advance()
  }

  /** Previous: the step before, if there is one. */
  previous() {
    this.#go(Math.max(0, this.#step - 1), -1)
  }

  /**
   * A tab: its step, every step up to it marked done when it is ahead.
   *
   * @param {Event} event
   */
  select(event) {
    const index = Number(event.currentTarget.dataset.index)
    if (!Number.isInteger(index)) return

    if (index > this.#step) {
      for (let done = this.#step; done <= index; done++) this.#completed.add(done)
    }
    this.#go(index, index > this.#step ? 1 : -1)
  }

  /** Skip all: closes the tour and dispatches skip. */
  skip() {
    this.close()
    this.dispatch("skip")
  }

  /**
   * An action with no address: dispatches action with its step.
   *
   * @param {Event} event
   */
  act(event) {
    this.dispatch("action", { detail: { step: Number(event.currentTarget.dataset.index) } })
  }

  /**
   * A key inside the open tour: the arrows move between steps.
   *
   * @param {KeyboardEvent} event
   */
  key(event) {
    if (event.isComposing) return

    if (event.key === "ArrowRight" || event.key === "ArrowDown") this.#advance()
    else if (event.key === "ArrowLeft" || event.key === "ArrowUp") this.previous()
  }

  /**
   * The "Don't show this again" box changed: in the dialog it waits for
   * Next; in the drawer it turns the tour off and closes it at once.
   *
   * @param {CustomEvent} event - poetry:checkbox:change
   */
  remember(event) {
    if (this.#resetting) return

    if (event.currentTarget.dataset.variant === "desktop") this.#remembered = Boolean(event.detail?.checked)
    else this.#hide("mobile")
  }

  /** Marks the step done and goes on, or closes on the last step and dispatches complete. */
  #advance() {
    this.#completed.add(this.#step)
    if (this.#step < this.#count - 1) {
      this.#go(this.#step + 1, 1)
      return
    }
    this.#direction = 1
    this.#mark()
    this.close()
    this.dispatch("complete")
  }

  /**
   * Moves to a step. The dialog, when it is open and motion is on, slides
   * its parts; everything else changes at once.
   *
   * @param {number} to
   * @param {1 | -1} direction
   */
  #go(to, direction) {
    // A leaving part goes the way the last change went, as the original's.
    const exit = this.#direction
    this.#direction = direction
    if (to === this.#step) return

    this.#step = to
    this.#mark()
    const panel = this.#openPanel()
    if (panel?.dataset.variant === "desktop" && !this.#reduced()) {
      this.#apply(to, this.panelTargets.filter((other) => other !== panel))
      this.#slide(panel, exit, direction)
    } else {
      this.#finish()
    }
    if (panel) this.#focusNext(panel)
  }

  /**
   * The dialog's step controls and picture go out, then the new step's
   * come in, each half waiting for what the stylesheet plays.
   *
   * @param {HTMLElement} panel
   * @param {1 | -1} exit
   * @param {1 | -1} enter
   */
  async #slide(panel, exit, enter) {
    const turn = ++this.#turn
    this.#settle(panel)
    const block = this.blockTargets.find((part) => panel.contains(part)) || null
    const leaving = [block, this.#preview(panel, this.#shown)].filter(Boolean)
    for (const part of leaving) this.#transition(part, "leaving", exit)
    await this.#played(leaving)
    if (turn !== this.#turn) return

    for (const part of leaving) this.#transition(part, null)
    this.#apply(this.#step, [panel])
    const entering = [block, this.#preview(panel, this.#step)].filter(Boolean)
    for (const part of entering) this.#transition(part, "entering", enter)
    await this.#played(entering)
    if (turn !== this.#turn) return

    for (const part of entering) this.#transition(part, null)
  }

  /**
   * The drawer opened: its picture slides in and its words rise, as the
   * original's mount does.
   *
   * @param {HTMLElement} panel
   */
  async #enter(panel) {
    const part = this.#preview(panel, this.#step)
    if (!part || this.#reduced()) return

    const turn = ++this.#turn
    this.#transition(part, "entering", this.#direction)
    await this.#played([part])
    if (turn === this.#turn) this.#transition(part, null)
  }

  /**
   * Waits a frame, for the stylesheet to start what it plays, then for
   * the parts' animations and their children's to end.
   *
   * @param {HTMLElement[]} parts
   */
  async #played(parts) {
    await new Promise((resolve) => requestAnimationFrame(resolve))
    const animations = parts.flatMap((part) => (typeof part.getAnimations === "function"
      ? part.getAnimations({ subtree: true })
      : []))
    await Promise.allSettled(animations.map((animation) => animation.finished))
  }

  /**
   * Sets or clears a part's place in a slide.
   *
   * @param {HTMLElement} part
   * @param {"leaving" | "entering" | null} state
   * @param {1 | -1} [direction]
   */
  #transition(part, state, direction = 1) {
    if (state) {
      part.setAttribute("data-transition", state)
      part.setAttribute("data-direction", direction < 0 ? "back" : "forward")
    } else {
      part.removeAttribute("data-transition")
      part.removeAttribute("data-direction")
    }
  }

  /**
   * A slide still running in the panel stops where it was: its parts show
   * the step it had reached.
   *
   * @param {HTMLElement} panel
   */
  #settle(panel) {
    for (const part of panel.querySelectorAll(MOVING)) this.#transition(part, null)
    this.#apply(this.#shown, [panel])
  }

  /** Every slide ends, and every presentation shows the current step. */
  #finish() {
    this.#turn++
    for (const part of this.element.querySelectorAll(MOVING)) this.#transition(part, null)
    this.#apply(this.#step)
  }

  /**
   * Shows one step's parts in the panels given: its action, picture,
   * card and title, Previous after the first step, Done on the last.
   *
   * @param {number} index
   * @param {HTMLElement[]} [panels]
   */
  #apply(index, panels = this.panelTargets) {
    const within = (element) => panels.some((panel) => panel.contains(element))
    for (const part of this.stepTargets) {
      if (within(part)) this.#show(part, Number(part.dataset.index) === index)
    }
    for (const button of this.previousTargets) {
      if (within(button)) this.#show(button, index > 0)
    }
    const last = index === this.#count - 1
    for (const button of this.nextTargets) {
      if (!within(button)) continue
      this.#show(button.querySelector('[data-slot="cult-ui-intro-disclosure-next-label"]'), !last)
      this.#show(button.querySelector('[data-slot="cult-ui-intro-disclosure-done-label"]'), last)
    }
    if (panels.some((panel) => panel.dataset.variant === "desktop")) this.#shown = index
  }

  /** The tabs (shown, done, their names) and the progress bars, at once. */
  #mark() {
    for (const tab of this.tabTargets) {
      const index = Number(tab.dataset.index)
      const active = index === this.#step
      const done = this.#completed.has(index)
      this.#flag(tab, "data-active", active)
      this.#flag(tab, "data-completed", done)
      this.#write(tab, "aria-current", active ? "step" : null)
      this.#write(tab, "aria-label", done ? tab.dataset.doneLabel : tab.dataset.label)
    }
    const width = `${((this.#step + 1) / Math.max(1, this.#count)) * 100}%`
    for (const bar of this.element.querySelectorAll('[data-slot="progress"]')) {
      this.#write(bar, "aria-valuenow", String(this.#step + 1))
      const fill = bar.querySelector('[data-slot="progress-indicator"]')
      if (fill && fill.style.width !== width) fill.style.width = width
    }
  }

  /**
   * Turns the tour off for a variant, and closes it if it is open there.
   *
   * @param {"desktop" | "mobile"} variant
   */
  #hide(variant) {
    try {
      localStorage.setItem(this.#key(variant), JSON.stringify(false))
    } catch {
      // No storage (a sandboxed frame): the tour still closes.
    }
    this.#reflect()
    const panel = this.#panel(variant)
    if (panel && this.#isOpen(panel)) this.#opener(panel)?.close()
  }

  /**
   * Whether the person turned the tour off for a variant. A stored value
   * that is not JSON counts as on.
   *
   * @param {string} variant
   */
  #hidden(variant) {
    try {
      const stored = localStorage.getItem(this.#key(variant))
      return stored ? !JSON.parse(stored) : false
    } catch {
      return false
    }
  }

  /** data-feature-hidden on the root: the variants turned off, of those it shows. */
  #reflect() {
    const hidden = this.panelTargets.map((panel) => panel.dataset.variant).filter((variant) => this.#hidden(variant))
    this.#write(this.element, "data-feature-hidden", hidden.length ? hidden.join(" ") : null)
  }

  /**
   * Moves focus to Next in the panel once it shows.
   *
   * @param {HTMLElement} panel
   */
  #focusNext(panel) {
    const target = this.nextTargets.find((button) => panel.contains(button))
    if (!target) return

    const turn = ++this.#focusTurn
    const until = performance.now() + SETTLE
    const step = () => {
      if (turn !== this.#focusTurn || performance.now() > until || !this.#isOpen(panel)) return
      if (target.checkVisibility({ visibilityProperty: true })) {
        if (document.activeElement !== target) target.focus({ preventScroll: true })
        return
      }
      requestAnimationFrame(step)
    }
    step()
  }

  /**
   * Unticks the panel's box, as a new opening of the original starts
   * with it clear, without turning the tour off.
   *
   * @param {HTMLElement} panel
   */
  #uncheck(panel) {
    const box = panel.querySelector('[role="checkbox"]')
    if (!box || box.getAttribute("aria-checked") !== "true") return

    const checked = this.application.getControllerForElementAndIdentifier(box, "poetry--core--checked")
    this.#resetting = true
    try {
      checked?.uncheck()
    } finally {
      this.#resetting = false
    }
  }

  /** The drawer is named by the step's title it shows. */
  #name() {
    const heading = this.headingTargets[0]
    const panel = this.#panel("mobile")
    const dialog = panel ? this.#dialogOf(panel) : null
    if (heading?.id && dialog && dialog.getAttribute("aria-labelledby") !== heading.id) {
      dialog.setAttribute("aria-labelledby", heading.id)
    }
  }

  /** A presentation closed: a swipe or a slide still running ends. */
  #closed() {
    this.#swipe = null
    this.#release()
    this.#finish()
  }

  /**
   * Opens once the Poetry controller underneath has connected.
   *
   * @param {number} tries - frames left to wait
   */
  #openWhenReady(tries) {
    if (this.#opener(this.#panel(this.#variant()))) {
      this.open()
    } else if (tries > 0) {
      requestAnimationFrame(() => this.#openWhenReady(tries - 1))
    }
  }

  /** A morph put the server's first step back: this state is shown again. */
  #morphed() {
    if (this.#pending) return

    this.#pending = true
    queueMicrotask(() => {
      this.#pending = false
      this.#finish()
      this.#mark()
      this.#name()
      this.#reflect()
    })
  }

  /**
   * A press in the drawer may start a swipe; the handle's drag is the
   * drawer's own.
   *
   * @param {PointerEvent} event
   */
  #swipeStart(event) {
    if (!event.isPrimary || (event.pointerType === "mouse" && event.button !== 0)) return
    const panel = this.#panel("mobile")
    if (!panel || !this.#isOpen(panel)) return
    if (event.target instanceof Element && event.target.closest('[data-slot="drawer-swipe-handle"]')) return

    this.#swipe = { id: event.pointerId, x: event.clientX, y: event.clientY, moved: false }
  }

  /**
   * The content follows a horizontal swipe at half its travel; a drag
   * that sets off more up or down than sideways is the drawer's.
   *
   * @param {PointerEvent} event
   */
  #swipeMove(event) {
    const swipe = this.#swipe
    if (!swipe || event.pointerId !== swipe.id) return

    const offset = event.clientX - swipe.x
    if (!swipe.moved) {
      const rise = Math.abs(event.clientY - swipe.y)
      if (Math.abs(offset) < SLOP && rise < SLOP) return
      if (rise > Math.abs(offset)) {
        this.#swipe = null
        return
      }
      swipe.moved = true
      this.#panel("mobile")?.setAttribute("data-swiping", "")
    }
    if (!this.#reduced()) this.#panel("mobile")?.style.setProperty(SWIPE_PROPERTY, `${offset * ELASTIC}px`)
  }

  /**
   * A swipe past 100 px goes on (left) or back (right); the content
   * springs home either way.
   *
   * @param {PointerEvent} event
   */
  #swipeEnd(event) {
    const swipe = this.#swipe
    if (!swipe || event.pointerId !== swipe.id) return

    this.#swipe = null
    this.#release()
    if (!swipe.moved) return

    const offset = event.clientX - swipe.x
    if (Math.abs(offset) <= SWIPE) return

    this.#swipedAt = performance.now()
    if (offset > 0) this.previous()
    else this.#advance()
  }

  #swipeCancel() {
    this.#swipe = null
    this.#release()
  }

  /** The content springs home. */
  #release() {
    const panel = this.#panel("mobile")
    if (!panel) return

    panel.removeAttribute("data-swiping")
    if (panel.style.getPropertyValue(SWIPE_PROPERTY)) panel.style.setProperty(SWIPE_PROPERTY, "0px")
  }

  /**
   * The click that ends a swipe which changed the step is the swipe's,
   * not a press of what it ended on.
   *
   * @param {MouseEvent} event
   */
  #swallow(event) {
    if (performance.now() - this.#swipedAt > CLICK_AFTER_SWIPE) return

    this.#swipedAt = -Infinity
    event.preventDefault()
    event.stopPropagation()
  }

  #variant() {
    if (this.variantValue) return this.variantValue
    return typeof window.matchMedia === "function" && !window.matchMedia(WIDE).matches ? "mobile" : "desktop"
  }

  #key(variant) {
    return `feature_${this.featureIdValue}_${variant}`
  }

  #panel(variant) {
    return this.panelTargets.find((panel) => panel.dataset.variant === variant) || null
  }

  #panelOf(element) {
    return this.panelTargets.find((panel) => panel.contains(element)) || null
  }

  #dialogOf(panel) {
    return panel.querySelector("dialog")
  }

  #preview(panel, index) {
    return panel.querySelector(`${PREVIEW}[data-index="${index}"]`)
  }

  /** Whether the panel's dialog is open and not on its way out. */
  #isOpen(panel) {
    const dialog = this.#dialogOf(panel)
    return Boolean(dialog?.open) && !dialog.hasAttribute("data-closed")
  }

  #openPanel() {
    return this.panelTargets.find((panel) => this.#isOpen(panel)) || null
  }

  /**
   * The Poetry controller that opens and closes the panel.
   *
   * @param {HTMLElement | null} panel
   */
  #opener(panel) {
    const [slot, identifier] = OPENERS[panel?.dataset.variant] || []
    const root = slot ? panel.querySelector(`[data-slot="${slot}"]`) : null
    return root ? this.application.getControllerForElementAndIdentifier(root, identifier) : null
  }

  #show(element, shown) {
    if (element && element.hidden === shown) element.hidden = !shown
  }

  #flag(element, name, on) {
    if (element.hasAttribute(name) !== on) element.toggleAttribute(name, on)
  }

  #write(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  /** The page's motion setting: data-motion on <html> over the media query. */
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia(REDUCE).matches
  }
}
