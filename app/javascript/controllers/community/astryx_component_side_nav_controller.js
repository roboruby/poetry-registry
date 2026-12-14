// Side navigation: narrows the column to its rail and back, opens and
// shuts a row's nested rows, and shows a rail row's name. The state is
// data-collapsed on the root, which the stylesheet reads; every collapse
// button inside follows it (aria-expanded and its name), and so does one
// anywhere on the page whose command (--toggle) names the nav by its id
// (commandfor) and narrows or widens it. A disclosure
// flips aria-expanded on each control naming its group, and the group's
// data-state, aria-hidden and inert. A rail row is the trigger of Poetry's
// tooltip, whose pointer and focus openers this controller answers: it
// passes them on only while the column is the rail. A resizable nav holds
// its resize handle, which owns the width; in a collapsible one, Enter or
// a double-click on the handle, or a drag released (or thrown) under
// 160px, narrows the column to the rail, which opens again at the width
// the drag started from.
//
// Adapted from Astryx's SideNav (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/SideNav/
// SideNav.tsx, SideNavItem.tsx and SideNavCollapseButton.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const TOOLTIP = "poetry--core--tooltip"
const TOOLTIP_ROOT = '[data-slot="tooltip"]'
const COLLAPSE_BUTTON = "[data-astryx-component-side-nav-collapse-button]"
const SHELL = ".astryx-component-app-shell[data-breakpoint]"
const BREAKPOINTS = { sm: 640, md: 768, lg: 1024, xl: 1280, "2xl": 1536 }
const HANDLE = ':scope > [data-slot="astryx-component-resize-handle"]'
const HANDLE_CONTROLLER = "community--astryx-component-resize-handle"
const HANDLE_GRIPS = '[data-slot="astryx-component-resize-handle-zone"], [data-slot="astryx-component-resize-handle-pill"]'
// The rows the rail keeps, for focus when no collapse button is shown.
const ROWS = "a.astryx-component-side-nav-row, button.astryx-component-side-nav-row, .astryx-component-side-nav-primary"
// A drag of the handle released under this width narrows the nav to its
// rail (the original's COLLAPSE_THRESHOLD); where a throw comes to rest
// is read as the handle reads it.
const COLLAPSE_THRESHOLD = 160
const DECELERATION = 0.998
const STILLNESS_MS = 40
const VELOCITY_WINDOW_MS = 100

export default class extends Controller {
  static values = { collapsed: Boolean }

  /**
   * A collapse button outside the nav is hidden while the nav is not
   * collapsible, and while the app shell holding the nav shows its phone
   * form (a shell's own buttons are hidden by its stylesheet; this covers
   * a button the shell does not contain).
   */
  connect() {
    this.phone = false
    this.resizeDrag = null
    if (this.element.hasAttribute("data-resizable")) {
      // The handle stops its press from bubbling, so the drag's start is
      // read on the way down.
      this.onHandlePress = (event) => this.#pressHandle(event)
      this.element.addEventListener("pointerdown", this.onHandlePress, true)
    }
    this.#showOutsideButtons()

    const shell = this.element.closest(SHELL)
    const width = shell && BREAKPOINTS[shell.dataset.breakpoint]
    if (!width || !this.element.hasAttribute("data-collapsible") || typeof window.matchMedia !== "function") return

    this.query = window.matchMedia(`(width < ${width}px)`)
    this.queryListener = () => {
      this.phone = this.query.matches
      this.#showOutsideButtons()
    }
    this.query.addEventListener("change", this.queryListener)
    this.queryListener()
  }

  disconnect() {
    this.query?.removeEventListener("change", this.queryListener)
    this.query = null
    if (this.onHandlePress) this.element.removeEventListener("pointerdown", this.onHandlePress, true)
    this.onHandlePress = null
    this.resizeDrag = null
  }

  /**
   * Writes the state on the root and every collapse button; a rail that
   * widens closes its rows' tooltips, and a rail that narrows keeps focus
   * on a control it still shows.
   *
   * @param {boolean} collapsed
   * @param {boolean} [previous]
   */
  collapsedValueChanged(collapsed, previous) {
    if (this.element.hasAttribute("data-collapsed") !== collapsed) {
      this.element.toggleAttribute("data-collapsed", collapsed)
    }

    for (const button of this.#collapseButtons()) {
      this.#write(button, "aria-expanded", String(!collapsed))
      const name = collapsed ? button.dataset.expandLabel : button.dataset.collapseLabel
      if (name) this.#write(button, "aria-label", name)
    }

    if (previous === undefined || previous === collapsed) return
    if (collapsed) this.#keepFocus()
    else this.#closeTooltips()
  }

  /** The collapse button: narrows or widens the column, and says so. */
  toggle() {
    this.collapsedValue = !this.collapsedValue
    this.dispatch("toggle", { detail: { collapsed: this.collapsedValue } })
  }

  /**
   * A button's command from anywhere on the page (commandfor this nav's
   * id): --toggle narrows or widens a collapsible nav, as its own collapse
   * button does.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command === "--toggle" && this.element.hasAttribute("data-collapsible")) this.toggle()
  }

  /**
   * A disclosure: opens or shuts the group it controls.
   *
   * @param {MouseEvent} event
   */
  toggleGroup(event) {
    const control = event.currentTarget
    const group = document.getElementById(control.getAttribute("aria-controls"))
    if (!group) return

    event.preventDefault()
    const open = control.getAttribute("aria-expanded") !== "true"

    for (const each of this.element.querySelectorAll(`[aria-controls="${CSS.escape(group.id)}"]`)) {
      each.setAttribute("aria-expanded", String(open))
      const name = open ? each.dataset.collapseLabel : each.dataset.expandLabel
      if (name) each.setAttribute("aria-label", name)
    }
    group.dataset.state = open ? "open" : "closed"
    group.inert = !open
    if (open) group.removeAttribute("aria-hidden")
    else group.setAttribute("aria-hidden", "true")
  }

  /**
   * A pointer moving over a rail row: passes the move to its tooltip,
   * which opens after its delay.
   *
   * @param {PointerEvent} event
   */
  railPointerMove(event) {
    if (this.collapsedValue) this.#tooltip(event.currentTarget)?.pointerMove(event)
  }

  /**
   * Focus on a rail row: opens its tooltip at once.
   *
   * @param {FocusEvent} event
   */
  railFocus(event) {
    if (this.collapsedValue) this.#tooltip(event.currentTarget)?.focusOpen()
  }

  /**
   * Enter on the resize handle of a collapsible nav narrows it to the rail.
   *
   * @param {KeyboardEvent} event
   */
  resizeKey(event) {
    if (event.key !== "Enter" || event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return
    if (event.target !== this.#handle() || !this.#canRail()) return
    event.preventDefault()
    this.toggle()
  }

  /**
   * A double-click on the resize handle of a collapsible nav narrows it to
   * the rail.
   *
   * @param {MouseEvent} event
   */
  resizeDoubleClick(event) {
    if (!this.#handle()?.contains(event.target) || !this.#canRail()) return
    this.toggle()
  }

  /**
   * A drag of the handle: its path, for the speed at the lift.
   *
   * @param {PointerEvent} event
   */
  resizePointerMove(event) {
    const drag = this.resizeDrag
    if (!drag || drag.pointerId !== event.pointerId) return
    drag.samples.push({ at: event.timeStamp, position: event.clientX })
    if (drag.samples.length > 20) drag.samples.shift()
  }

  /**
   * The lift: under the threshold, or thrown to rest under it, a
   * collapsible nav becomes the rail and keeps the width the drag started
   * from for when it opens.
   *
   * @param {PointerEvent} event
   */
  resizePointerUp(event) {
    const drag = this.resizeDrag
    if (!drag || drag.pointerId !== event.pointerId) return
    this.resizeDrag = null
    if (!this.#canRail()) return

    const raw = drag.size + (event.clientX - drag.start) * drag.rtl
    const velocity = this.#velocity(drag.samples, event.timeStamp) * drag.rtl
    const resting = raw + ((velocity / 1000) * DECELERATION) / (1 - DECELERATION)
    if (Math.min(raw, resting) >= COLLAPSE_THRESHOLD) return

    this.#handleController()?.command({ command: "--resize", source: { value: String(drag.size) } })
    this.toggle()
  }

  /**
   * A cancelled pointer ends the drag with no rail.
   *
   * @param {PointerEvent} event
   */
  resizePointerCancel(event) {
    if (this.resizeDrag?.pointerId === event.pointerId) this.resizeDrag = null
  }

  /**
   * The collapse buttons inside the nav, and those outside it that command
   * it by its id.
   *
   * @returns {HTMLElement[]}
   */
  #collapseButtons() {
    const buttons = [...this.element.querySelectorAll(COLLAPSE_BUTTON)]
    if (!this.element.id) return buttons

    const outside = document.querySelectorAll(`${COLLAPSE_BUTTON}[commandfor="${CSS.escape(this.element.id)}"]`)
    return buttons.concat([...outside].filter((button) => !this.element.contains(button)))
  }

  #showOutsideButtons() {
    const hidden = !this.element.hasAttribute("data-collapsible") || this.phone
    for (const button of this.#collapseButtons()) {
      if (!this.element.contains(button) && button.hidden !== hidden) button.hidden = hidden
    }
  }

  #tooltip(trigger) {
    const root = trigger.closest(TOOLTIP_ROOT)

    return root ? this.application.getControllerForElementAndIdentifier(root, TOOLTIP) : null
  }

  #closeTooltips() {
    for (const root of this.element.querySelectorAll(TOOLTIP_ROOT)) {
      this.application.getControllerForElementAndIdentifier(root, TOOLTIP)?.blurClose()
    }
  }

  // Focus on something the rail no longer shows (a nested row, an end
  // control, the resize handle) moves to the collapse button, or with none
  // shown to the first row the rail keeps, as the original's does.
  #keepFocus() {
    const focused = document.activeElement
    if (!(focused instanceof HTMLElement) || !this.element.contains(focused)) return
    if (focused.getClientRects().length > 0) return

    const shown = (element) => element.getClientRects().length > 0
    const button = [...this.element.querySelectorAll(COLLAPSE_BUTTON)].find(shown)
    const target = button ?? [...this.element.querySelectorAll(ROWS)].find(shown)
    target?.focus()
  }

  #handle() {
    return this.element.querySelector(HANDLE)
  }

  #handleController() {
    const handle = this.#handle()
    return handle ? this.application.getControllerForElementAndIdentifier(handle, HANDLE_CONTROLLER) : null
  }

  #canRail() {
    return this.element.hasAttribute("data-collapsible") && !this.collapsedValue
  }

  // A press on the handle's grab zone or grip records where the drag
  // starts and the width it starts from.
  #pressHandle(event) {
    const handle = this.#handle()
    if (!handle || this.resizeDrag || !event.target.closest?.(HANDLE_GRIPS) || !handle.contains(event.target)) return
    if (handle.getAttribute("aria-disabled") === "true" || !this.#canRail()) return

    this.resizeDrag = {
      pointerId: event.pointerId,
      start: event.clientX,
      size: Number(handle.getAttribute("aria-valuenow")) || this.element.getBoundingClientRect().width,
      rtl: getComputedStyle(this.element).direction === "rtl" ? -1 : 1,
      samples: [{ at: event.timeStamp, position: event.clientX }]
    }
  }

  // The pointer's speed at its lift in px per second, 0 after it stood
  // still, as the handle reads it.
  #velocity(samples, now) {
    const last = samples[samples.length - 1]
    if (!last || now - last.at > STILLNESS_MS) return 0
    const recent = samples.filter((sample) => last.at - sample.at <= VELOCITY_WINDOW_MS)
    const elapsed = last.at - recent[0].at
    return elapsed > 0 ? ((last.position - recent[0].position) / elapsed) * 1000 : 0
  }

  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }
}
