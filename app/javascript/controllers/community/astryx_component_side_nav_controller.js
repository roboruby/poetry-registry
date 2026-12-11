// Side navigation: narrows the column to its rail and back, opens and
// shuts a row's nested rows, and shows a rail row's name. The state is
// data-collapsed on the root, which the stylesheet reads; every collapse
// button inside follows it (aria-expanded and its name), and so does one
// anywhere on the page whose command (--toggle) names the nav by its id
// (commandfor) and narrows or widens it. A disclosure
// flips aria-expanded on each control naming its group, and the group's
// data-state, aria-hidden and inert. A rail row is the trigger of Poetry's
// tooltip, whose pointer and focus openers this controller answers: it
// passes them on only while the column is the rail.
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
  // control) moves to the collapse button, as the original's does.
  #keepFocus() {
    const focused = document.activeElement
    if (!(focused instanceof HTMLElement) || !this.element.contains(focused)) return
    if (focused.getClientRects().length > 0) return

    this.element.querySelector(COLLAPSE_BUTTON)?.focus()
  }

  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }
}
