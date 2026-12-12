// Transfer list: the server renders both panels with a row for every
// option on each side, the ones not on that side hidden. This controller
// moves options between them:
//
// - a row's plus adds its option to the end of Selected, its X removes it
//   back to its place in Available; Add all and Clear move every option
//   that can move. Each move is said politely, rewrites the posted name[]
//   fields (with a change event a form hears) and dispatches
//   community--astryx-component-transfer-list:change with { value };
// - when the focused button leaves its panel, focus goes to the button now
//   at its place in that panel (the last one when it was last), else to the
//   search field, else to the panel itself;
// - the search filters both panels by label, description and group, says
//   how many options match, and shows each panel's "No results" when
//   nothing does; the Available group headings follow what shows;
// - a host sets the value with a button's command "--value" (its value the
//   JSON array) or the value attribute, with no change event;
// - inside a complex selector's panel the value is a draft: a control
//   carrying the selector's apply attribute commits it through the
//   selector's choose event, and the panel closing any other way puts the
//   list back on the committed value. Any choose in the panel that carries
//   the list's value (joined by commas) makes it the committed value, so a
//   host's { value, label, close: false } commits a move and a close then
//   keeps it.
//
// Adapted from Astryx's TransferList (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: packages/core/src/
// TransferList/TransferList.tsx at v0.7.22, with utils/useFocusLeavingChange.ts
// and utils/groupItems.ts. The original's onChange is the change event.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const ROW = "data-astryx-component-transfer-list-row"
const SIDE = "data-astryx-component-transfer-list-side"
const ACTION = "data-astryx-component-transfer-list-action"
const BULK = "data-astryx-component-transfer-list-bulk"
const GROUP = "data-astryx-component-transfer-list-group"
const EMPTY = "data-astryx-component-transfer-list-empty"
const UNGROUPED = "g0"
const SEARCH = '[data-slot="astryx-component-text-input-input"]'
const SELECTOR = "community--astryx-component-complex-selector"
const APPLY = "data-astryx-component-complex-selector-apply"
const SELECTOR_TEXT = '[data-slot="astryx-component-complex-selector-text"]'

export default class extends Controller {
  static targets = ["controls", "panel", "rows", "empty", "values", "live"]
  static values = {
    value: Array,
    applied: Array,
    options: Array,
    words: Object,
    name: String,
    disabled: Boolean,
    triggerLabel: String
  }
  static events = ["change"]

  #value = []
  #query = ""
  #ready = false

  /** Shows the server's value and, inside a complex selector, binds its panel. */
  connect() {
    this.#value = unique(this.valueValue)
    this.#query = this.#searchInput()?.value ?? ""
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#render()))
    this.#ready = true
    this.#render()
    this.#bindSelector(scope)
  }

  /** Removes the listeners. */
  disconnect() {
    this.#ready = false
    teardown(this)
  }

  /** A host's new value attribute shows at once, with no change event. */
  valueValueChanged() {
    if (!this.#ready) return

    const next = unique(this.valueValue)
    if (!same(next, this.#value)) this.#commit(next)
  }

  /**
   * A button's command (commandfor this list): "--value" sets the value
   * to its value, a JSON array.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command !== "--value") return

    let next
    try {
      next = JSON.parse(event.source?.value ?? "")
    } catch {
      return
    }
    if (Array.isArray(next)) this.#commit(unique(next))
  }

  /**
   * A click in the list: a row's Add or Remove, or Add all or Clear.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const target = event.target instanceof Element ? event.target : null
    const bulk = target?.closest(`[${BULK}]`)
    if (bulk && this.element.contains(bulk)) {
      if (this.#inert(bulk)) return
      if (bulk.getAttribute(BULK) === "clear") this.#clear()
      else this.#addAll()
      return
    }
    const action = target?.closest(`[${ACTION}]`)
    if (!action || !this.element.contains(action)) return

    this.#focusPressed(action)
    if (this.#inert(action)) return
    const option = this.#byValue().get(action.closest(`[${ROW}]`)?.getAttribute(ROW))
    if (!option || option.fixed) return

    if (action.getAttribute(ACTION) === "available") {
      if (this.#value.includes(option.value)) return
      this.#commit([...this.#value, option.value], {
        message: (count) => this.#say("added", { label: option.label, count }), dispatch: true
      })
    } else {
      this.#commit(this.#value.filter((item) => item !== option.value), {
        message: (count) => this.#say("removed", { label: option.label, count }), dispatch: true
      })
    }
  }

  /**
   * The search field's change: both panels filter, and the count is said.
   *
   * @param {CustomEvent} event
   */
  search(event) {
    if (!this.hasControlsTarget || !this.controlsTarget.contains(event.target)) return

    this.#query = String(event.detail?.value ?? "")
    this.#render()
    const query = this.#normalized()
    if (query === "") {
      this.#announce("")
      return
    }
    const count = this.optionsValue.filter((option) => matches(option, query)).length
    if (count > 0) this.#announce(this.#say("found", { count }))
    else this.#announce(this.#emptyText("selected"))
  }

  // --- moves ---

  #addAll() {
    const additions = this.optionsValue.filter((option) => !option.fixed && !this.#value.includes(option.value))
      .map((option) => option.value)
    if (additions.length === 0) return

    this.#commit([...this.#value, ...additions], {
      message: () => this.#say("bulk_added", { count: additions.length }), dispatch: true
    })
  }

  #clear() {
    const options = this.#byValue()
    const removals = this.#value.filter((item) => options.has(item) && !options.get(item).fixed)
    if (removals.length === 0) return

    this.#commit(this.#value.filter((item) => !removals.includes(item)), {
      message: () => this.#say("bulk_removed", { count: removals.length }), dispatch: true
    })
  }

  // The new value: shown, the focused button's leaving noted before and
  // answered after, then said and dispatched when a person made it.
  #commit(next, { message = null, dispatch = false } = {}) {
    const noted = this.#focusedAction()
    this.#value = next
    if (!same(this.valueValue, next)) this.valueValue = next
    this.#render()
    this.#refocus(noted)
    if (message) this.#announce(message(next.length))
    if (!dispatch) return

    if (this.hasValuesTarget) this.valuesTarget.querySelector("input")?.dispatchEvent(new Event("change", { bubbles: true }))
    this.dispatch("change", { detail: { value: [...next] } })
  }

  // --- the DOM, written only where it differs ---

  #render() {
    const options = this.#byValue()
    const chosen = new Set(this.#value)
    const query = this.#normalized()
    const shown = { selected: 0, available: 0 }
    const active = document.activeElement

    this.element.querySelectorAll(`[${ROW}]`).forEach((row) => {
      const option = options.get(row.getAttribute(ROW))
      const side = row.getAttribute(SIDE)
      const on = Boolean(option) && (side === "selected") === chosen.has(option.value) && matches(option, query)
      setHidden(row, !on)
      if (on) shown[side] += 1
    })
    this.#order()
    this.#groups(chosen, query)
    // A row moved with focus inside keeps it.
    if (active instanceof HTMLElement && active !== document.activeElement && !active.closest("[hidden]")) {
      active.focus({ preventScroll: true })
    }

    this.rowsTargets.forEach((rows) => setHidden(rows, shown[rows.getAttribute("data-side")] === 0))
    this.emptyTargets.forEach((empty) => {
      setHidden(empty, shown[empty.getAttribute("data-side")] > 0)
      empty.querySelectorAll(`[${EMPTY}]`).forEach((text) => {
        setHidden(text, (text.getAttribute(EMPTY) === "search") !== (query !== ""))
      })
    })

    const canClear = this.#value.some((item) => options.has(item) && !options.get(item).fixed)
    const canAddAll = this.optionsValue.some((option) => !option.fixed && !chosen.has(option.value))
    this.element.querySelectorAll(`[${BULK}]`).forEach((bulk) => {
      const able = bulk.getAttribute(BULK) === "clear" ? canClear : canAddAll
      setAttribute(bulk, "aria-disabled", able ? null : "true")
    })
    this.#post()
  }

  // The selected rows in the value's order.
  #order() {
    const list = this.#list("selected")
    if (!list) return

    const rows = this.#value.map((item) => list.querySelector(`:scope > [${ROW}="${CSS.escape(item)}"]`)).filter(Boolean)
    const current = Array.from(list.children).filter((child) => rows.includes(child))
    if (current.every((row, index) => row === rows[index])) return

    rows.forEach((row) => list.append(row))
  }

  // The Available headings, after the original's groupItems: ungrouped
  // first, then each group where its first shown option sits in the
  // catalog; the ungrouped heading only beside another group.
  #groups(chosen, query) {
    const list = this.#list("available")
    const headings = list ? Array.from(list.querySelectorAll(`:scope > [${GROUP}]`)) : []
    if (headings.length === 0) return

    const order = []
    this.optionsValue.forEach((option) => {
      if (!chosen.has(option.value) && matches(option, query) && !order.includes(option.group)) order.push(option.group)
    })
    const visible = order.includes(UNGROUPED) ? [UNGROUPED, ...order.filter((key) => key !== UNGROUPED)] : order
    headings.forEach((heading) => {
      const key = heading.getAttribute(GROUP)
      setHidden(heading, !visible.includes(key) || (key === UNGROUPED && visible.length < 2))
    })

    const current = headings.map((heading) => heading.getAttribute(GROUP))
    const wanted = [...visible, ...current.filter((key) => !visible.includes(key))]
    if (wanted.every((key, index) => key === current[index])) return

    const options = this.#byValue()
    const rows = Array.from(list.querySelectorAll(`:scope > [${ROW}]`))
    wanted.forEach((key) => {
      list.append(headings.find((heading) => heading.getAttribute(GROUP) === key))
      rows.filter((row) => options.get(row.getAttribute(ROW))?.group === key).forEach((row) => list.append(row))
    })
  }

  // The posted fields: a blank name[], then one per value in order.
  #post() {
    if (!this.hasValuesTarget || !this.nameValue) return

    const wanted = ["", ...this.#value]
    const inputs = Array.from(this.valuesTarget.querySelectorAll("input"))
    if (inputs.length === wanted.length && inputs.every((input, index) => input.value === wanted[index])) return

    this.valuesTarget.replaceChildren(...wanted.map((item) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = `${this.nameValue}[]`
      input.value = item
      input.autocomplete = "off"
      return input
    }))
  }

  // --- focus, after the original's useFocusLeavingChange ---

  // The focused Add or Remove: its panel and its place among the panel's
  // buttons that can act.
  #focusedAction() {
    const active = document.activeElement
    if (!(active instanceof HTMLElement) || !this.element.contains(active)) return null

    const side = active.getAttribute(ACTION)
    const index = side ? this.#actions(side).indexOf(active) : -1
    return index >= 0 ? { element: active, side, index } : null
  }

  // When the focused button left its panel: the button now at its place,
  // the last one, the search field, or the panel.
  #refocus(noted) {
    if (!noted || (noted.element.isConnected && !noted.element.closest("[hidden]"))) return

    const actions = this.#actions(noted.side)
    const target = actions[Math.min(noted.index, actions.length - 1)] ?? this.#searchInput() ??
      this.panelTargets.find((panel) => panel.getAttribute("data-side") === noted.side)
    target?.focus()
  }

  #actions(side) {
    return Array.from(this.element.querySelectorAll(`[${ACTION}="${side}"]`))
      .filter((action) => !this.#inert(action) && !action.closest("[hidden]"))
  }

  // A press that leaves focus on nothing, or elsewhere in the list, focuses
  // the pressed button first, as a native press does in Chromium.
  #focusPressed(action) {
    const active = document.activeElement
    if (active === action) return
    if (!active || active === document.body || this.element.contains(active)) action.focus({ preventScroll: true })
  }

  // --- inside a complex selector ---

  // The panel this list sits in, when a complex selector owns it: Apply
  // there commits the value, a choose carrying the value commits it, and
  // the panel closing puts the draft back. The choose is heard in the
  // capture phase, before the selector's own listener can close the panel.
  #bindSelector(scope) {
    const panel = this.element.closest('[data-slot="popover-content"]')
    const trigger = panel?.id ? document.querySelector(`[aria-controls="${CSS.escape(panel.id)}"]`) : null
    const selector = trigger?.closest(`[data-controller~="${SELECTOR}"]`)
    if (!selector) return

    if (!this.hasAppliedValue) this.appliedValue = [...this.#value]
    scope.listen(panel, "click", (event) => this.#applyPress(event, panel, trigger, selector), { capture: true })
    scope.listen(panel, `${SELECTOR}:choose`, (event) => this.#chosen(event), { capture: true })
    scope.listen(document, "poetry:popover:closed", (event) => {
      if (event.target instanceof Element && event.target.contains(trigger)) this.#reset()
    })
    if (panel.hidden) this.#reset()
  }

  // A choose that carries this list's value: the value is committed.
  #chosen(event) {
    const value = event.detail?.value
    if (value === undefined || value === null || String(value) !== this.#value.join(",")) return
    if (!same(unique(this.appliedValue), this.#value)) this.appliedValue = [...this.#value]
  }

  // Apply: the list's value goes to the selector through its choose.
  #applyPress(event, panel, trigger, selector) {
    const apply = event.target instanceof Element ? event.target.closest(`[${APPLY}]`) : null
    if (!apply || !panel.contains(apply) || this.#inert(apply)) return

    const label = this.hasTriggerLabelValue
      ? this.triggerLabelValue.replaceAll("%{count}", this.#number(this.#value.length))
      : selector.hasAttribute("data-placeholder") ? "" : trigger.querySelector(SELECTOR_TEXT)?.textContent.trim() ?? ""
    this.element.dispatchEvent(new CustomEvent(`${SELECTOR}:choose`, {
      bubbles: true, detail: { value: this.#value.join(","), label }
    }))
  }

  // The panel closed: the committed value and an empty search, as the
  // original's content mounts afresh on each opening.
  #reset() {
    const input = this.#searchInput()
    if (input && input.value !== "") {
      input.value = ""
      input.dispatchEvent(new Event("input", { bubbles: true }))
    }
    if (!this.hasAppliedValue) return

    const applied = unique(this.appliedValue)
    if (!same(applied, this.#value)) this.#commit(applied)
  }

  // --- the parts ---

  #list(side) {
    return this.rowsTargets.find((rows) => rows.getAttribute("data-side") === side)?.querySelector('[role="list"]') ?? null
  }

  #searchInput() {
    return this.hasControlsTarget ? this.controlsTarget.querySelector(SEARCH) : null
  }

  #emptyText(side) {
    const empty = this.emptyTargets.find((element) => element.getAttribute("data-side") === side)
    return empty?.querySelector(`[${EMPTY}]:not([hidden])`)?.textContent.trim() ?? ""
  }

  #byValue() {
    return new Map(this.optionsValue.map((option) => [option.value, option]))
  }

  #normalized() {
    return this.#query.trim().toLowerCase()
  }

  #inert(element) {
    return this.disabledValue && element.hasAttribute(ACTION) ? true : element.matches(":disabled, [aria-disabled='true']")
  }

  // --- words ---

  // A phrase by count (_one for 1, _other else), its %{} slots filled.
  #say(key, { count, ...slots }) {
    const words = this.wordsValue[`${key}_${count === 1 ? "one" : "other"}`] ?? ""
    const filled = Object.entries(slots).reduce((text, [slot, value]) => text.replaceAll(`%{${slot}}`, String(value)), words)
    return filled.replaceAll("%{count}", this.#number(count))
  }

  #number(count) {
    return new Intl.NumberFormat(document.documentElement.lang || undefined).format(count)
  }

  // Polite text, cleared at once and written on the next frame, so a
  // repeat is heard again.
  #announce(text) {
    if (!this.hasLiveTarget) return

    this.liveTarget.textContent = ""
    if (text) requestAnimationFrame(() => { this.liveTarget.textContent = text })
  }
}

function matches(option, query) {
  return query === "" || option.text.toLowerCase().includes(query)
}

function unique(values) {
  return [...new Set((values ?? []).map(String))]
}

function same(first, second) {
  return first.length === second.length && first.every((item, index) => item === second[index])
}

function setHidden(element, hidden) {
  if (element.hidden !== hidden) element.hidden = hidden
}

// Writes an attribute only when it changes; null removes it.
function setAttribute(element, name, value) {
  if (value === null) {
    if (element.hasAttribute(name)) element.removeAttribute(name)
  } else if (element.getAttribute(name) !== value) {
    element.setAttribute(name, value)
  }
}
