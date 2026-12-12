// Top nav: a bar menu, a mega menu or a heading menu that opens on hover.
// The menu is Poetry's dropdown menu, or its popover for a mega menu; this
// opens it when the pointer rests on its trigger (the heading, for a
// heading's menu) for the delay value, without moving focus, and closes it
// hideDelay ms after the pointer leaves both the trigger and the panel.
// A click on a shut menu opens it as Poetry does. A click that lands
// within half a second of a hover's opening keeps the menu open and moves
// focus in; a later one closes it. Enter or Space on the trigger of a menu
// the hover opened moves focus in. A pick made with the keyboard, a finger
// or a pen closes the menu and returns focus to its trigger; a mouse pick
// leaves it open. In a mega menu the arrows, Home and End move between its
// links. A close never takes focus from where it now is. Each opening and
// closing dispatches open-change with { open }. A menu moved into a dialog
// (a shell's drawer) opens its panel in that dialog (a mega menu's under
// its own trigger, since the bar is under the backdrop), and the Escape that
// closes the menu leaves the dialog open.
//
// Adapted from Astryx's TopNavMenu, TopNavMegaMenu and TopNavHeading (MIT,
// Copyright (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx:
// packages/core/src/TopNav/TopNavMenu.tsx, TopNavMegaMenu.tsx,
// TopNavHeading.tsx and TopNavContext.ts, and hooks/useMenuHover.ts at
// v0.7.22.
import { Controller } from "@hotwired/stimulus"

const MENU = "poetry--core--menu"
const POPOVER = "poetry--core--popover"
const POPPER = "poetry--core--popper"
const TRIGGER = '[data-slot="dropdown-menu-trigger"], [data-slot="popover-trigger"]'
const HOVER_ROOT = "[data-astryx-component-top-nav-hover]"
const KEEP_OPEN = "[data-astryx-component-top-nav-keep-open]"
const MOUNT = "poetry--core--focus-scope:mount-auto-focus"
const UNMOUNT = "poetry--core--focus-scope:unmount-auto-focus"
const OPENED = ["poetry:menu:open", "poetry:popover:open"]
const CLOSED = ["poetry:menu:closed", "poetry:popover:closed"]
const MENU_ITEMS = '[role="menuitem"]:not([aria-disabled="true"])'
const PANEL_ITEMS = 'a[href], button:not([disabled]), [tabindex]:not([tabindex="-1"])'
const PORTAL_CONTAINER = "data-poetry-portal-container"
// A click this soon after a hover's opening confirms the menu.
const CLICK_GUARD = 500
// A pointer entering the trigger this soon after a close does not reopen it.
const REOPEN_SUPPRESS = 300

export default class extends Controller {
  static values = { delay: { type: Number, default: 150 }, hideDelay: { type: Number, default: 200 } }

  connect() {
    this.listeners = []
    this.trigger = this.element.querySelector(TRIGGER)
    if (!this.trigger) return

    this.root = this.trigger.closest('[data-slot="dropdown-menu"], [data-slot="popover"]')
    this.kind = this.trigger.matches('[data-slot="popover-trigger"]') ? POPOVER : MENU
    this.panel = document.getElementById(this.trigger.getAttribute("aria-controls"))
    this.hoverRoot = this.element.querySelector(HOVER_ROOT) || this.trigger
    this.#placePanel()
    this.hoverMode = false
    this.hoverOpening = false
    this.hoverOpenedAt = 0
    this.closedAt = 0
    this.lastInput = null
    this.keepFocus = false
    this.closeReason = null

    const dialog = this.element.closest("dialog")
    if (dialog) this.#listen(dialog, "cancel", (event) => this.#dialogCancel(event), true)
    this.#listen(this.hoverRoot, "mouseenter", () => this.#enter())
    this.#listen(this.hoverRoot, "mouseleave", () => this.#leave())
    this.#listen(this.element, "click", (event) => this.#triggerClick(event), true)
    this.#listen(this.element, "keydown", (event) => this.#triggerKeydown(event), true)
    for (const name of OPENED) this.#listen(this.element, name, () => this.#opened())
    for (const name of CLOSED) this.#listen(this.element, name, (event) => this.#closed(event))

    if (!this.panel) return

    this.#listen(this.panel, "mouseenter", () => this.#clearTimers())
    this.#listen(this.panel, "mouseleave", () => this.#leave())
    this.#listen(this.panel, "pointerdown", (event) => this.#pointerdown(event), true)
    this.#listen(this.panel, "keydown", (event) => this.#panelKeydown(event), true)
    this.#listen(this.panel, "click", (event) => this.#panelClick(event))
    this.#listen(this.panel, "poetry:menu:select", (event) => this.#select(event))
    this.#listen(this.panel, MOUNT, (event) => this.#mount(event))
    this.#listen(this.panel, UNMOUNT, (event) => this.#unmount(event))
  }

  disconnect() {
    this.#clearTimers()
    for (const [target, name, handler, capture] of this.listeners || []) target.removeEventListener(name, handler, capture)
    this.listeners = []
  }

  /**
   * Adds a listener this controller removes when it disconnects.
   *
   * @param {EventTarget} target
   * @param {string} name
   * @param {(event: Event) => void} handler
   * @param {boolean} [capture=false]
   */
  #listen(target, name, handler, capture = false) {
    target.addEventListener(name, handler, capture)
    this.listeners.push([target, name, handler, capture])
  }

  /** The pointer comes onto the trigger: opens the menu after the delay. */
  #enter() {
    if (!window.matchMedia("(hover: hover)").matches) return
    if (this.closedAt && Date.now() - this.closedAt < REOPEN_SUPPRESS) return
    if (this.#isOpen()) {
      this.#clearTimers()
      return
    }

    this.hoverMode = true
    this.#clearTimers()
    if (this.delayValue > 0) this.showTimer = window.setTimeout(() => this.#openByHover(), this.delayValue)
    else this.#openByHover()
  }

  /** The pointer leaves the trigger or the panel: a hover's menu closes after the delay. */
  #leave() {
    this.closedAt = 0
    if (!this.hoverMode) return

    this.#clearTimers()
    this.hideTimer = window.setTimeout(() => this.#closeByHover(), this.hideDelayValue)
  }

  /** Drops a pending hover opening or closing. */
  #clearTimers() {
    window.clearTimeout(this.showTimer)
    window.clearTimeout(this.hideTimer)
    this.showTimer = null
    this.hideTimer = null
  }

  /** Opens the menu with focus left where it is. */
  #openByHover() {
    this.showTimer = null
    if (this.#isOpen()) return

    this.#placeAnchor()
    this.hoverOpenedAt = Date.now()
    this.hoverOpening = true
    if (this.kind === MENU) this.#poetry()?.open("trigger-press", { focus: false })
    else this.#poetry()?.open()
  }

  /** Closes a hover's menu; focus goes back to the trigger only from a keyboard's row. */
  #closeByHover() {
    this.hideTimer = null
    if (!this.#isOpen()) return

    const active = document.activeElement
    this.keepFocus = !(this.panel?.contains(active) && active.matches(":focus-visible"))
    this.#close()
  }

  /** The menu's close, returning focus to the trigger unless keepFocus says not to. */
  #close() {
    const poetry = this.#poetry()
    if (!poetry) return

    if (this.kind === MENU) poetry.close("none", { restoreFocus: !this.keepFocus })
    else poetry.close("none")
  }

  /** Poetry's menu opened: open-change says so. */
  #opened() {
    this.dispatch("open-change", { detail: { open: true } })
  }

  /**
   * Poetry's menu closed, whatever closed it: the hover's state ends, the
   * reason is kept for the focus scope's release, and open-change says so.
   *
   * @param {CustomEvent} event
   */
  #closed(event) {
    this.closeReason = event.detail?.reason ?? null
    if (this.closeReason === "escape-key") {
      this.escaping = true
      window.setTimeout(() => { this.escaping = false })
    }
    this.#clearTimers()
    this.hoverMode = false
    this.hoverOpenedAt = 0
    this.hoverOpening = false
    this.closedAt = Date.now()
    this.dispatch("open-change", { detail: { open: false } })
  }

  /**
   * The dialog the menu sits in (a shell's drawer) is asked to close by
   * the same Escape that just closed the menu: it stays, so one Escape
   * closes one level. The listener runs before the dialog's own, which
   * closes it whatever the event says.
   *
   * @param {Event} event
   */
  #dialogCancel(event) {
    if (!this.escaping) return

    event.preventDefault()
    event.stopImmediatePropagation()
  }

  /**
   * A click on the trigger. Enter and Space arrive as a click with no
   * press (detail 0): on an open menu they move focus in. A mouse click on
   * a menu a hover opened confirms it within the guard.
   *
   * @param {MouseEvent} event
   */
  #triggerClick(event) {
    if (!this.trigger.contains(event.target)) return

    this.#placeAnchor()
    const open = this.#isOpen()
    const confirming = this.hoverOpenedAt > 0 && Date.now() - this.hoverOpenedAt < CLICK_GUARD
    const keyboard = event.detail === 0
    this.#clearTimers()
    this.hoverMode = false
    this.hoverOpenedAt = 0
    this.closedAt = 0
    if (!open || !(keyboard || confirming)) return

    event.preventDefault()
    event.stopPropagation()
    this.hoverOpening = false
    if (keyboard || this.kind === POPOVER) this.#focusFirst()
    else this.panel?.focus()
  }

  /**
   * Keys on the trigger: Enter, Space and (in a menu) ArrowDown on a menu
   * a hover opened move focus to its first row; on a shut menu Poetry
   * opens it.
   *
   * @param {KeyboardEvent} event
   */
  #triggerKeydown(event) {
    if (!this.trigger.contains(event.target)) return
    if (!["Enter", " ", "ArrowDown"].includes(event.key)) return
    if (event.key === "ArrowDown" && this.kind === POPOVER) return

    this.#clearTimers()
    this.hoverMode = false
    this.hoverOpenedAt = 0
    this.closedAt = 0
    if (!this.#isOpen()) return

    event.preventDefault()
    event.stopPropagation()
    this.hoverOpening = false
    this.#focusFirst()
  }

  /**
   * A press inside the panel: its pointer's type tells a finger's or a
   * pen's pick from a mouse's.
   *
   * @param {PointerEvent} event
   */
  #pointerdown(event) {
    this.lastInput = event.pointerType || "mouse"
  }

  /**
   * Keys inside the panel: a keyboard's pick is told from a pointer's, and
   * a mega menu's arrows, Home and End move between its links, wrapping.
   *
   * @param {KeyboardEvent} event
   */
  #panelKeydown(event) {
    this.lastInput = "keyboard"
    if (this.kind !== POPOVER) return

    const items = this.#items()
    if (!items.length) return

    const index = items.indexOf(document.activeElement)
    let next = null
    if (event.key === "ArrowDown") next = items[(index + 1) % items.length]
    else if (event.key === "ArrowUp") next = items[(index - 1 + items.length) % items.length]
    else if (event.key === "Home") next = items[0]
    else if (event.key === "End") next = items[items.length - 1]
    if (!next) return

    event.preventDefault()
    next.focus()
  }

  /**
   * A menu's row was picked: a keyboard, finger or pen pick closes it and
   * returns focus to the trigger.
   *
   * @param {CustomEvent} event
   */
  #select(event) {
    if (event.defaultPrevented || !this.#picksClose(event.target)) return

    this.keepFocus = false
    this.#close()
  }

  /**
   * A mega menu's link or button was followed: a keyboard, finger or pen
   * pick closes the panel and returns focus to the trigger.
   *
   * @param {MouseEvent} event
   */
  #panelClick(event) {
    if (this.kind !== POPOVER) return

    const pick = event.target instanceof Element ? event.target.closest("a[href], button") : null
    if (!pick || !this.panel.contains(pick)) return
    if (event.detail === 0) this.lastInput = "keyboard"
    if (!this.#picksClose(pick)) return

    this.keepFocus = false
    this.#close()
  }

  /**
   * Whether a pick on this element closes the menu: not on a row kept
   * open, and only from a keyboard, a finger or a pen.
   *
   * @param {EventTarget} target
   * @returns {boolean}
   */
  #picksClose(target) {
    const input = this.lastInput
    this.lastInput = null
    if (target instanceof Element && target.closest(KEEP_OPEN)) return false

    return input === "keyboard" || input === "touch" || input === "pen"
  }

  /**
   * The panel's focus scope mounts: a hover's opening leaves focus where
   * it is.
   *
   * @param {Event} event
   */
  #mount(event) {
    if (event.target === this.panel && this.hoverOpening) event.preventDefault()
  }

  /**
   * The panel's focus scope lets go. Poetry would hand focus back to what
   * had it when the panel opened, which after a hover's opening is not the
   * trigger: focus goes to the trigger here, as the original's close does,
   * only when it was in the panel, and never when it has moved elsewhere.
   * After a press outside, Poetry's own rule stands (focus follows it).
   *
   * @param {Event} event
   */
  #unmount(event) {
    if (event.target !== this.panel) return

    const reason = this.closeReason
    const keep = this.keepFocus
    this.closeReason = null
    this.keepFocus = false
    if (reason === "outside-press") return

    event.preventDefault()
    const active = document.activeElement
    const elsewhere = active && active !== document.body && !this.panel.contains(active)
    if (!keep && !elsewhere) this.trigger.focus()
  }

  /** Moves focus to the panel's first row or link. */
  #focusFirst() {
    this.#items()[0]?.focus()
  }

  /**
   * The panel's rows (a menu) or links (a mega menu) that take focus.
   *
   * @returns {HTMLElement[]}
   */
  #items() {
    if (!this.panel) return []

    const selector = this.kind === MENU ? MENU_ITEMS : PANEL_ITEMS
    return [...this.panel.querySelectorAll(selector)].filter((item) => item.getClientRects().length > 0)
  }

  /**
   * Where Poetry puts the open panel. Inside a dialog (a shell's drawer
   * moves the bar's menus into one) the panel opens in that dialog, since
   * a panel under body would sit behind a modal dialog; elsewhere the
   * host's own choice stands, body by default.
   */
  #placePanel() {
    if (!this.root) return
    if (this.hostContainer === undefined) this.hostContainer = this.root.getAttribute(PORTAL_CONTAINER)

    const dialog = this.element.closest("dialog")
    const container = dialog?.id || this.hostContainer
    if (container) this.root.setAttribute(PORTAL_CONTAINER, container)
    else this.root.removeAttribute(PORTAL_CONTAINER)
  }

  /**
   * What a mega menu's panel is placed against: the whole bar, as the
   * server names it, or its own trigger while it sits in a dialog, where
   * the bar is under the dialog's backdrop.
   */
  #placeAnchor() {
    if (this.kind !== POPOVER || !this.root) return

    const inDialog = Boolean(this.element.closest("dialog"))
    if (inDialog === Boolean(this.anchoredToTrigger)) return

    const popper = this.application.getControllerForElementAndIdentifier(this.root, POPPER)
    if (!popper) return

    this.anchoredToTrigger = inDialog
    popper.setAnchorElement(inDialog ? this.trigger : null)
  }

  /**
   * Whether the menu is open, as its trigger says.
   *
   * @returns {boolean}
   */
  #isOpen() {
    return this.trigger.getAttribute("aria-expanded") === "true"
  }

  /**
   * Poetry's controller for the menu: its dropdown menu or its popover.
   *
   * @returns {Object | null}
   */
  #poetry() {
    return this.root ? this.application.getControllerForElementAndIdentifier(this.root, this.kind) : null
  }
}
