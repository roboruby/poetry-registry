// The incident console's browser work. The server draws every incident's
// row in each status's group and every incident's inspector; the
// controller shows the ones that hold.
//
// - The status filter (the segmented control's choice) and the search's
//   filters (power search's change, matched as the original's config hook
//   matches them) choose the rows: each incident shows in the group its
//   status names, each group's count follows its shown rows, an empty
//   group hides, and with no row left the empty state shows. The search's
//   result count follows and is said politely.
// - A row chooses its incident: the row is marked and its inspector shows.
//   On a block 1024px wide or less (the inspector's panel is gone) the
//   inspector moves into the bottom sheet, named by the incident's title,
//   and no row is marked while the sheet is shut. Widening closes the
//   sheet, and the inspector moves back when it closes.
// - The next-step button moves its incident to the next status: its row
//   moves group, its tokens and the button's words follow, and so does the
//   number investigating. The inspector stays on it, filtered out or not.
// - Declare incident and Escalate stamp their demo toasts, one of each kind
//   at a time.
//
// Adapted from Astryx's template-incident-console (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it, its matching from
// packages/core/src/PowerSearch/usePowerSearchConfig.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { acquire, announce, release } from "@poetry/controllers/helpers/announce"

const DATA = "data-astryx-template-incident-console"
const ROW = `${DATA}-row`
const ROW_STATUS = `${DATA}-status`
const GROUP = `${DATA}-group`
const COUNT = `${DATA}-count`
const INSPECTOR = `${DATA}-inspector`
const WHEN_STATUS = `${DATA}-when-status`
const INCIDENT = `${DATA}-incident`
const HEADING = `${DATA}-heading`
const FILTER = `${DATA}-filter`
const TOAST_KEY = `${DATA}-toast-key`
const ACTION = '[data-slot="astryx-component-item-action"]'
const RESULT_COUNT = '[data-slot="astryx-component-power-search-count"]'
const DRAWER = "poetry--core--drawer"
const TOAST = "poetry--core--toast"

// The original's string operators, on lowercased text.
const STRING_OPERATORS = {
  contains: (text, word) => text.includes(word),
  not_contains: (text, word) => !text.includes(word),
  starts_with: (text, word) => text.startsWith(word),
  not_starts_with: (text, word) => !text.startsWith(word),
  ends_with: (text, word) => text.endsWith(word),
  not_ends_with: (text, word) => !text.endsWith(word),
  is: (text, word) => text === word,
  is_not: (text, word) => text !== word
}

export default class extends Controller {
  static targets = ["open", "panel", "home", "inspectors", "empty", "unselected", "sheet", "sheetBody", "sheetTitle"]
  static values = {
    id: String,
    incidents: Array,
    selected: String,
    status: { type: String, default: "all" },
    next: Object,
    words: Object
  }

  #statuses = new Map()
  #status = "all"
  #filters = []
  #selected = null
  #narrow = false
  #sheetOpen = false
  #observer = null
  #dialog = null
  #morphQueued = false
  #onClose = () => this.#sheetClosed()

  /** Reads the incidents and the filters, watches the block's width and the sheet's closing. */
  connect() {
    acquire()
    this.#statuses = new Map(this.incidentsValue.map((incident) => [incident.id, incident.status]))
    this.#status = this.statusValue || "all"
    this.#selected = this.selectedValue || null
    this.#dialog = this.hasSheetTarget ? this.sheetTarget.querySelector("dialog") : null
    this.#dialog?.addEventListener("close", this.#onClose)
    if (!this.#dialog?.open) this.#putHome()
    this.#narrow = this.#isNarrow()
    this.#observer = new ResizeObserver(() => this.#resized())
    this.#observer.observe(this.element)
    this.#render()
  }

  disconnect() {
    this.#observer?.disconnect()
    this.#dialog?.removeEventListener("close", this.#onClose)
    release()
  }

  /**
   * The status filter chose a value: the segmented control's
   * poetry:toggle-group:change, its value in the detail.
   *
   * @param {CustomEvent} event
   */
  choose(event) {
    if (event.target.closest(`[${FILTER}]`)?.getAttribute(FILTER) !== "status") return

    const value = event.detail?.value
    if (value == null || value === this.#status) return

    this.#status = value
    this.#render()
  }

  /**
   * The search's filters changed: power search's change, the filters in
   * its detail.
   *
   * @param {CustomEvent} event
   */
  search(event) {
    this.#filters = Array.isArray(event.detail?.filters) ? event.detail.filters : []
    this.#render()
  }

  /**
   * A row chooses its incident; on a narrow block its details open in the
   * bottom sheet.
   *
   * @param {Event} event
   */
  select(event) {
    const id = event.currentTarget.getAttribute(INCIDENT)
    if (!this.#statuses.has(id)) return

    this.#selected = id
    if (this.#narrow) this.#openSheet()
    else this.#render()
  }

  /**
   * The next-step button moves its incident to the next status.
   *
   * @param {Event} event
   */
  advance(event) {
    const id = event.currentTarget.getAttribute(INCIDENT)
    const next = this.nextValue[this.#statuses.get(id)]
    if (!next) return

    this.#statuses.set(id, next)
    this.#render()
  }

  /**
   * A demo button's toast. A second press of the same kind replaces the
   * first, as the original's uniqueID does.
   *
   * @param {Event} event
   */
  toast(event) {
    const key = event.currentTarget.getAttribute(`${DATA}-toast`)
    const template = key ? document.getElementById(`${this.idValue}-toast-${key}`) : null
    if (!template) return

    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[${TOAST_KEY}="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }

  /** A Turbo morph puts the server's rows and marks back: show the block's state again. */
  morphed() {
    if (this.#morphQueued) return

    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      if (!this.element.isConnected) return

      if (!this.#dialog?.open) this.#putHome()
      this.#render()
    })
  }

  // --- internals ------------------------------------------------------------

  /** Shows what the statuses, the filters and the choice hold. */
  #render() {
    const matching = this.incidentsValue.filter((incident) => this.#matches(incident)).map((incident) => incident.id)
    const shown = new Set(matching)
    const counts = {}
    for (const row of this.element.querySelectorAll(`[${ROW}]`)) {
      const id = row.getAttribute(ROW)
      const group = row.getAttribute(ROW_STATUS)
      const on = shown.has(id) && this.#statuses.get(id) === group
      this.#hide(row, !on)
      if (on) counts[group] = (counts[group] ?? 0) + 1
    }
    for (const group of this.element.querySelectorAll(`[${GROUP}]`)) {
      const count = counts[group.getAttribute(GROUP)] ?? 0
      this.#hide(group, count === 0)
      const label = group.querySelector(`[${COUNT}]`)
      if (label) this.#write(label, String(count))
    }
    if (this.hasEmptyTarget) this.#hide(this.emptyTarget, matching.length > 0)
    this.#resultCount(matching.length)

    const open = [...this.#statuses.values()].filter((status) => status === "investigating").length
    if (this.hasOpenTarget) this.#write(this.openTarget, this.#say("open", open))

    this.#mark()
    this.#inspect()
  }

  /**
   * Whether an incident passes the status filter and every search filter.
   *
   * @param {Object} incident
   * @returns {boolean}
   */
  #matches(incident) {
    const status = this.#statuses.get(incident.id)
    if (this.#status !== "all" && status !== this.#status) return false

    const row = { ...incident, status }
    return this.#filters.every((filter) => matchesFilter(row, filter))
  }

  /** Marks the chosen incident's rows, unless the sheet that would show it is shut on a narrow block. */
  #mark() {
    const marked = this.#narrow && !this.#sheetOpen ? null : this.#selected
    for (const row of this.element.querySelectorAll(`[${ROW}]`)) {
      const on = row.getAttribute(ROW) === marked
      this.#set(row, "data-selected", on ? "true" : null)
      const action = row.querySelector(ACTION)
      if (action) this.#set(action, "aria-current", on ? "true" : null)
    }
  }

  /** Shows the chosen incident's inspector, each with the pieces of its incident's status. */
  #inspect() {
    for (const inspector of this.element.querySelectorAll(`[${INSPECTOR}]`)) {
      const id = inspector.getAttribute(INSPECTOR)
      this.#hide(inspector, id !== this.#selected)
      const status = this.#statuses.get(id)
      for (const piece of inspector.querySelectorAll(`[${WHEN_STATUS}]`)) this.#hide(piece, piece.getAttribute(WHEN_STATUS) !== status)
    }
    if (this.hasUnselectedTarget) this.#hide(this.unselectedTarget, this.#selected != null)
  }

  /**
   * The search's count, in its own words, said when it changes. Power
   * search reads its count from the server only, so the block writes it.
   *
   * @param {number} count
   */
  #resultCount(count) {
    const part = this.element.querySelector(RESULT_COUNT)
    if (!part) return

    const words = this.#say(count === 1 ? "result" : "results", count)
    if (part.textContent === words) return

    part.textContent = words
    announce(words)
  }

  /** A phrase from the server's words with its count. */
  #say(key, count) {
    return String(this.wordsValue[key] ?? "%{count}").replace("%{count}", count.toLocaleString("en-US"))
  }

  /** The inspector's panel is gone on a narrow block (the stylesheet's container query). */
  #isNarrow() {
    return this.hasPanelTarget && getComputedStyle(this.panelTarget).display === "none"
  }

  /** The block's width crossed 1024px: widening closes the sheet. */
  #resized() {
    const narrow = this.#isNarrow()
    if (narrow === this.#narrow) return

    this.#narrow = narrow
    if (!narrow && this.#sheetOpen) this.#drawer()?.close()
    this.#render()
  }

  /** Moves the inspector into the sheet, names it, opens it and focuses the incident's title. */
  #openSheet() {
    const drawer = this.#drawer()
    if (!drawer || !this.#dialog || !this.hasSheetBodyTarget || !this.hasInspectorsTarget) {
      this.#render()
      return
    }

    const incident = this.incidentsValue.find((each) => each.id === this.#selected)
    if (incident && this.hasSheetTitleTarget) this.#write(this.sheetTitleTarget, incident.title)
    if (this.inspectorsTarget.parentElement !== this.sheetBodyTarget) this.sheetBodyTarget.append(this.inspectorsTarget)
    this.#sheetOpen = true
    this.#render()
    if (!this.#dialog.open) drawer.open()
    this.inspectorsTarget.querySelector(`[${INSPECTOR}="${CSS.escape(this.#selected)}"] [${HEADING}]`)?.focus({ preventScroll: true })
  }

  /**
   * The sheet closed: the inspector goes back to its panel. Focus went back
   * to the row that opened it; when that row has moved group since, the
   * incident's shown row takes it.
   */
  #sheetClosed() {
    this.#sheetOpen = false
    this.#putHome()
    this.#render()

    const active = document.activeElement
    if (active && active !== document.body && active.checkVisibility()) return

    const row = Array.from(this.element.querySelectorAll(`[${ROW}="${CSS.escape(this.#selected ?? "")}"]`)).find((each) => !each.hidden)
    row?.querySelector(ACTION)?.focus()
  }

  /** The inspector back in its panel, where the server drew it. */
  #putHome() {
    if (this.hasHomeTarget && this.hasInspectorsTarget && this.inspectorsTarget.parentElement !== this.homeTarget) {
      this.homeTarget.append(this.inspectorsTarget)
    }
  }

  #drawer() {
    return this.hasSheetTarget ? this.application.getControllerForElementAndIdentifier(this.sheetTarget, DRAWER) : null
  }

  /** Sets or drops the hidden attribute, only when it changes. */
  #hide(element, hidden) {
    if (element.hasAttribute("hidden") !== hidden) element.toggleAttribute("hidden", hidden)
  }

  /** Sets an attribute, or drops it for null, only when it changes. */
  #set(element, name, value) {
    if (value == null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  #write(element, text) {
    if (element.textContent !== text) element.textContent = text
  }
}

/**
 * Whether a row passes one search filter, as the original's config hook
 * matches the value types this block's fields take: text, one enum value
 * and a list of them. A type it cannot test passes, as there.
 *
 * @param {Object} row - the incident's fields
 * @param {Object} filter - { field, operator, value: { type, value } }
 * @returns {boolean}
 */
function matchesFilter(row, filter) {
  const field = row[filter.field]
  const { operator, value } = filter
  switch (value?.type) {
    case "string": {
      if (typeof field !== "string") return false
      const match = STRING_OPERATORS[operator]
      return match ? match(field.toLowerCase(), String(value.value ?? "").toLowerCase()) : true
    }
    case "enum":
      if (typeof field !== "string") return false
      if (operator === "is") return field === value.value
      if (operator === "is_not") return field !== value.value
      return true
    case "enum_list":
    case "string_list": {
      const values = typeof field === "string" ? [field] : field
      if (!Array.isArray(values) || !values.every((each) => typeof each === "string")) return false
      const chosen = Array.isArray(value.value) ? value.value : []
      if (operator === "is_any_of") return values.some((each) => chosen.includes(each))
      if (operator === "is_none_of") return values.every((each) => !chosen.includes(each))
      return true
    }
    default:
      return true
  }
}
