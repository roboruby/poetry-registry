// Tab list: what changes after load. The server renders the selection;
// a press on a tab (or a choice in a tab menu) moves it at once, shows the
// chosen tab's panel in the tabs pattern, and dispatches
// community--astryx-component-tab-list:change with { value }. Controlled
// (the server's controlled: true), a press only dispatches the change:
// the selection stays until the page sets the value, as the original's
// value and onChange do. Either way a host sets the value from outside
// with a button's command "--value" (commandfor the list, its value the
// tab's) or by writing the value attribute: the tabs, the menus and the
// panels follow, and nothing is dispatched. The attribute follows every
// selection the strip shows, so a host can always read it. The strip is
// one Tab stop: the arrow keys (both axes in the landmark, the horizontal
// ones in a tablist), Home and End move focus along the tabs and menu
// triggers, wrapping and passing disabled tabs over. A strip narrower than
// its tabs scrolls: the controller marks the edges that hide tabs (the
// stylesheet fades them and shows the arrow buttons), scrolls by most of a
// width on an arrow's press, and keeps the selected tab and the focused
// stop in view.
//
// Adapted from Astryx's TabList, Tab and TabMenu (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/TabList/ at v0.7.22, with the roving focus of
// hooks/useListFocus.ts, the edges of hooks/useScrollOverflow.ts and the
// reveal of utils/revealInScrollport.ts.
import { Controller } from "@hotwired/stimulus"

// The strip's own tabs, and every stop the arrow keys visit.
const TAB = '[data-slot="astryx-component-tab-list-tab"]'
const STOP = `${TAB}, [data-astryx-component-tab-list-menu]`
const ROOT = '[data-slot="astryx-component-tab-list"]'
// A menu's radio rows, wherever its panel is.
const ROW = '[data-slot="dropdown-menu-radio-item"]'
// The share of the visible strip an arrow's press scrolls.
const PAGE = 0.8

export default class extends Controller {
  static targets = ["strip", "startArrow", "endArrow"]
  static values = { tabs: Boolean, scrolls: Boolean, value: String, controlled: Boolean }

  #booted = false
  #resize = null
  #morphing = false
  #frame = 0

  /**
   * Shows a value attribute written before the controller connected (it
   * differs from what the strip shows), with no change event; repairs the
   * Tab stop, then measures the edges and shows the selected tab once laid
   * out.
   */
  connect() {
    if (this.hasValueValue && this.valueValue !== this.#current()) this.#show(this.valueValue)
    this.#repair()
    this.#booted = true
    if (!this.scrollsValue) return

    this.#resize = new ResizeObserver(() => {
      this.#revealSelected()
      this.edges()
    })
    this.#watch()
  }

  /** Stops measuring. */
  disconnect() {
    this.#booted = false
    this.#resize?.disconnect()
    this.#resize = null
    cancelAnimationFrame(this.#frame)
  }

  /**
   * A host's new value attribute shows at once, with no change event.
   *
   * @param {string} value
   */
  valueValueChanged(value) {
    if (this.#booted && value !== this.#current()) this.#show(value)
  }

  /**
   * command, from a button whose commandfor is the list: "--value" sets
   * the value to the button's value, with no change event.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command !== "--value") return

    const value = event.source?.value ?? ""
    this.#show(value)
    this.#keep(value)
  }

  /**
   * click: a press on an enabled tab selects it; a disabled one does
   * nothing (its link has no address, and the press goes no further).
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const tab = event.target instanceof Element ? event.target.closest(TAB) : null
    if (!tab || !this.#owns(tab)) return
    if (tab.getAttribute("aria-disabled") === "true") {
      event.preventDefault()
      return
    }
    if (event.defaultPrevented) return

    this.#select(tab.dataset.value)
  }

  /**
   * poetry:menu:change, bridged home from a tab menu's panel: the chosen
   * row's value becomes the selection.
   *
   * @param {CustomEvent} event
   */
  chosen(event) {
    const value = event.detail?.value
    if (value == null || event.detail?.kind !== "radio") return
    if (!(event.target instanceof Element) || event.target.closest(ROOT) !== this.element) return

    this.#select(String(value))
  }

  /**
   * keydown: the arrows step along the stops and wrap, Home and End go to
   * the first and last; disabled tabs are passed over. A key a stop has
   * already answered (a menu trigger opening on ArrowDown) is left alone.
   *
   * @param {KeyboardEvent} event
   */
  key(event) {
    if (event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey) return
    if (!(event.target instanceof Element) || event.target.closest(ROOT) !== this.element) return

    const step = this.#step(event.key)
    if (step === null) return

    const stops = this.#stops()
    if (stops.length === 0) return

    const here = stops.findIndex((stop) => stop === event.target || stop.contains(event.target))
    const target = this.#target(stops, here, step)
    event.preventDefault()
    if (target) this.#focus(target, stops)
  }

  /**
   * focusin: the strip keeps one enabled Tab stop, and a stop that takes
   * focus half cut off by the edge is scrolled clear of the fade.
   *
   * @param {FocusEvent} event
   */
  focused(event) {
    const stop = event.target instanceof Element ? event.target.closest(STOP) : null
    if (!stop || !this.#owns(stop)) return

    this.#repair()
    if (this.scrollsValue) this.#reveal(stop)
  }

  /** scroll, and each resize: marks the edges that hide tabs and shows their arrows. */
  edges() {
    if (!this.scrollsValue || !this.hasStripTarget) return

    const strip = this.stripTarget
    const offset = Math.abs(strip.scrollLeft)
    const travel = strip.scrollWidth - strip.clientWidth
    const start = offset > 1
    const end = offset < travel - 1
    this.#flag(strip, "data-overflow-start", start)
    this.#flag(strip, "data-overflow-end", end)
    if (this.hasStartArrowTarget && this.startArrowTarget.hidden === start) this.startArrowTarget.hidden = !start
    if (this.hasEndArrowTarget && this.endArrowTarget.hidden === end) this.endArrowTarget.hidden = !end
  }

  /**
   * mousedown on an arrow: keeps focus where it is, since the arrow is
   * hidden from assistive technology and must never hold it.
   *
   * @param {MouseEvent} event
   */
  hold(event) {
    event.preventDefault()
  }

  /** click on the start arrow: scrolls back by most of the strip's width. */
  back() {
    this.#page(-1)
  }

  /** click on the end arrow: scrolls on by most of the strip's width. */
  ahead() {
    this.#page(1)
  }

  /** turbo:morph-element: the server's markup is back, so the edges and the stop are measured again once the morph is done. */
  morphed() {
    if (this.#morphing) return

    this.#morphing = true
    queueMicrotask(() => {
      this.#morphing = false
      if (!this.element.isConnected) return

      this.#repair()
      if (this.scrollsValue) this.#watch()
    })
  }

  /** Observes the root, the strip and each of its children for size, which measures once at once. */
  #watch() {
    if (!this.#resize || !this.hasStripTarget) return

    this.#resize.disconnect()
    this.#resize.observe(this.element)
    this.#resize.observe(this.stripTarget)
    for (const child of this.stripTarget.children) this.#resize.observe(child)
  }

  /**
   * A person chose value. Uncontrolled, the selection moves there and the
   * value attribute follows. Controlled, nothing moves, and a menu's rows,
   * which the menu checked as it was chosen, go back to the value. Either
   * way the change is said.
   *
   * @param {string} value
   */
  #select(value) {
    if (this.controlledValue) {
      for (const trigger of this.#triggers()) this.#rows(trigger, this.valueValue)
    } else {
      this.#show(value)
      this.#keep(value)
    }
    this.dispatch("change", { detail: { value } })
  }

  /**
   * Keeps the value attribute true to the selection shown.
   *
   * @param {string} value
   */
  #keep(value) {
    if (this.valueValue !== value) this.valueValue = value
  }

  /**
   * Moves the selection to value: the tabs, each menu's trigger and rows,
   * and in a tablist the panels; then shows the selected tab. Dispatches
   * nothing.
   *
   * @param {string} value
   */
  #show(value) {
    for (const tab of this.#tabs()) {
      const selected = tab.dataset.value === value
      this.#flag(tab, "data-selected", selected)
      this.#write(tab, "tabindex", selected ? "0" : "-1")
      if (this.tabsValue) {
        this.#write(tab, "aria-selected", String(selected))
        const panel = tab.getAttribute("aria-controls")
        const pane = panel ? document.getElementById(panel) : null
        if (pane && pane.hidden === selected) pane.hidden = !selected
      } else if (selected) {
        this.#write(tab, "aria-current", "true")
      } else if (tab.hasAttribute("aria-current")) {
        tab.removeAttribute("aria-current")
      }
    }
    for (const trigger of this.#triggers()) this.#menu(trigger, value)
    cancelAnimationFrame(this.#frame)
    this.#frame = requestAnimationFrame(() => this.#revealSelected())
  }

  /**
   * The value the strip shows selected: a tab's, or the checked row's of
   * the menu whose trigger holds the selection; "" for none.
   *
   * @returns {string}
   */
  #current() {
    const tab = this.#tabs().find((each) => each.hasAttribute("data-selected"))
    if (tab) return tab.dataset.value ?? ""

    for (const trigger of this.#triggers()) {
      if (!trigger.hasAttribute("data-selected")) continue
      const panel = document.getElementById(trigger.getAttribute("aria-controls") ?? "")
      const row = panel?.querySelector(`${ROW}[aria-checked="true"]`)
      if (row) return row.dataset.value ?? ""
    }
    return ""
  }

  /**
   * A menu's trigger and rows for the selection: the chosen option's label
   * and the selected look while one of its rows holds value, its own label
   * otherwise.
   *
   * @param {HTMLElement} trigger
   * @param {string} value
   */
  #menu(trigger, value) {
    const chosen = this.#rows(trigger, value)
    this.#flag(trigger, "data-selected", Boolean(chosen))
    this.#write(trigger, "tabindex", chosen ? "0" : "-1")
    const words = chosen ? chosen.dataset.textValue ?? chosen.textContent.trim() : trigger.dataset.astryxComponentTabListMenu
    for (const slot of ["text", "sizer"]) {
      const span = trigger.querySelector(`[data-slot="astryx-component-tab-list-tab-label-${slot}"]`)
      if (span && words != null && span.textContent !== words) span.textContent = words
    }
  }

  /**
   * A menu's rows for value: the row that holds it checked, the others not.
   *
   * @param {HTMLElement} trigger
   * @param {string} value
   * @returns {HTMLElement | undefined} the checked row
   */
  #rows(trigger, value) {
    const panel = document.getElementById(trigger.getAttribute("aria-controls") ?? "")
    const rows = panel ? Array.from(panel.querySelectorAll(ROW)) : []
    const chosen = rows.find((row) => row.dataset.value === value)
    for (const row of rows) {
      const checked = row === chosen
      this.#write(row, "aria-checked", String(checked))
      this.#flag(row, "data-checked", checked)
      this.#flag(row, "data-unchecked", !checked)
    }
    const group = rows[0]?.closest('[data-slot="dropdown-menu-radio-group"]')
    if (group) this.#write(group, "data-value", chosen ? value : "")
    return chosen
  }

  /**
   * Which way a key moves: 1 on, -1 back, "first" or "last", or null when
   * the key is not the strip's. ArrowUp and ArrowDown belong to the
   * landmark only; a tablist leaves them to the page. Right to left flips
   * the horizontal arrows.
   *
   * @param {string} key
   * @returns {1 | -1 | "first" | "last" | null}
   */
  #step(key) {
    if (key === "Home") return "first"
    if (key === "End") return "last"
    if (key === "ArrowLeft" || key === "ArrowRight") {
      const forward = key === "ArrowRight"
      return forward !== (getComputedStyle(this.element).direction === "rtl") ? 1 : -1
    }
    if (this.tabsValue) return null
    if (key === "ArrowDown") return 1
    if (key === "ArrowUp") return -1
    return null
  }

  /**
   * The stop a step lands on, passing disabled tabs over and wrapping for
   * the arrows; Home and End do not wrap.
   *
   * @param {HTMLElement[]} stops
   * @param {number} here - the focused stop's index, or -1
   * @param {1 | -1 | "first" | "last"} step
   * @returns {HTMLElement | undefined}
   */
  #target(stops, here, step) {
    const enabled = (stop) => stop.getAttribute("aria-disabled") !== "true"
    if (step === "first") return stops.find(enabled)
    if (step === "last") return stops.findLast(enabled)

    const count = stops.length
    let index = here === -1 ? (step === 1 ? 0 : count - 1) : here + step
    for (let tries = 0; tries < count; tries += 1) {
      index = (index + count) % count
      if (enabled(stops[index])) return stops[index]
      index += step
    }
    return undefined
  }

  /**
   * Focuses a stop and makes it the strip's one Tab stop.
   *
   * @param {HTMLElement} target
   * @param {HTMLElement[]} stops
   */
  #focus(target, stops) {
    for (const stop of stops) this.#write(stop, "tabindex", stop === target ? "0" : "-1")
    target.focus()
  }

  /** Keeps exactly one enabled Tab stop: the one that has it, else the first enabled stop. */
  #repair() {
    const stops = this.#stops()
    const enabled = stops.filter((stop) => stop.getAttribute("aria-disabled") !== "true")
    if (enabled.length === 0) return

    const keep = enabled.find((stop) => stop.getAttribute("tabindex") === "0") ?? enabled[0]
    for (const stop of stops) this.#write(stop, "tabindex", stop === keep ? "0" : "-1")
  }

  /** Scrolls the selected tab, or the menu trigger holding the selection, into view. */
  #revealSelected() {
    if (!this.scrollsValue) return

    const selected = this.#stops().find((stop) => stop.hasAttribute("data-selected"))
    if (selected) this.#reveal(selected)
  }

  /**
   * Scrolls the strip alone, at once, so the stop shows inside its scroll
   * padding (clear of the edge fade); a stop wider than that space shows
   * its reading start.
   *
   * @param {HTMLElement} stop
   */
  #reveal(stop) {
    if (!this.hasStripTarget) return

    const strip = this.stripTarget
    const area = strip.getBoundingClientRect()
    const box = stop.getBoundingClientRect()
    const inset = parseFloat(getComputedStyle(strip).scrollPaddingLeft) || 0
    const pastEnd = box.right - (area.right - inset)
    const pastStart = box.left - (area.left + inset)
    const rtl = getComputedStyle(strip).direction === "rtl"
    let delta = 0
    if (box.width > area.width - 2 * inset) delta = rtl ? pastEnd : pastStart
    else if (pastEnd > 0) delta = pastEnd
    else if (pastStart < 0) delta = pastStart
    if (delta !== 0) strip.scrollBy({ left: delta, behavior: "instant" })
  }

  /**
   * Scrolls by most of the visible width, smoothly unless motion is
   * reduced (the stylesheet's scroll-behavior decides).
   *
   * @param {1 | -1} direction
   */
  #page(direction) {
    if (!this.hasStripTarget) return

    const strip = this.stripTarget
    const sign = getComputedStyle(strip).direction === "rtl" ? -1 : 1
    strip.scrollBy({ left: sign * direction * strip.clientWidth * PAGE })
  }

  /** @returns {HTMLElement[]} this strip's tabs */
  #tabs() {
    return Array.from(this.element.querySelectorAll(TAB)).filter((tab) => this.#owns(tab))
  }

  /** @returns {HTMLElement[]} this strip's menu triggers */
  #triggers() {
    return Array.from(this.element.querySelectorAll("[data-astryx-component-tab-list-menu]")).filter((trigger) => this.#owns(trigger))
  }

  /** @returns {HTMLElement[]} this strip's stops, in order */
  #stops() {
    return Array.from(this.element.querySelectorAll(STOP)).filter((stop) => this.#owns(stop))
  }

  /**
   * Whether an element belongs to this strip and not to one inside it.
   *
   * @param {Element} element
   * @returns {boolean}
   */
  #owns(element) {
    return element.closest(ROOT) === this.element
  }

  /**
   * Sets or removes a presence attribute, only when it changes.
   *
   * @param {Element} element
   * @param {string} name
   * @param {boolean} on
   */
  #flag(element, name, on) {
    if (element.hasAttribute(name) === on) return
    if (on) element.setAttribute(name, name === "data-selected" ? "true" : "")
    else element.removeAttribute(name)
  }

  /**
   * Writes an attribute only when its value changes.
   *
   * @param {Element} element
   * @param {string} name
   * @param {string} value
   */
  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }
}
