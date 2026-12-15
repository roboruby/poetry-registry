// The complex selector's browser half. ArrowDown on the closed trigger
// opens Poetry's popover. In the panel, a control carrying a choice's value
// chooses it on a click (or Enter): the trigger shows its label, the hidden
// field takes its value, the choices mark it, the panel closes and focus
// goes back to the trigger. A radio carrying a value is a draft: an Apply
// control chooses the checked one, and closing the panel any other way puts
// the radios back on the chosen value. A Close control only closes. A host's
// own script in the panel chooses by dispatching
// community--astryx-component-complex-selector:choose with { value, label }:
// it commits and closes, as a choice does. With close: false as well it
// commits (the hidden field, the trigger's label, the change event) and
// leaves the panel open, the original's commit without its close. A choice
// with value_content: (and a choose event's value_content) gives the trigger
// that text in place of its label; the change event keeps the label.
// A role="grid" in the panel takes the arrow keys across its cells, row by
// row, Home and End to a row's ends (with Ctrl, the grid's), one tab stop.
//
// The panel moves to the end of body while open, so its listeners are bound
// on the panel itself, found through the trigger's aria-controls id.
//
// Adapted from Astryx's ComplexSelector and useGridFocus (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx.
import { Controller } from "@hotwired/stimulus"

const POPOVER = "poetry--core--popover"
const CHOICE = "data-astryx-component-complex-selector-value"
const CHOICE_LABEL = "data-astryx-component-complex-selector-label"
const CHOICE_TEXT = "data-astryx-component-complex-selector-value-content"
const APPLY = "data-astryx-component-complex-selector-apply"
const CLOSE = "data-astryx-component-complex-selector-close"
const SELECTABLE_ROLES = ["gridcell", "option", "row", "tab", "treeitem"]
const NATIVE = "button, a[href], input, select, textarea, summary"

export default class extends Controller {
  static targets = ["trigger", "text", "input"]
  static values = { value: String, label: String }

  #value = ""
  #label = ""
  #text = ""
  #panel = null
  #onClick = (event) => this.#panelClick(event)
  #onKeydown = (event) => this.#panelKeydown(event)
  #onChoose = (event) => this.#panelChoose(event)
  #reapply = () => queueMicrotask(() => this.#render())

  connect() {
    this.#value = this.valueValue
    this.#label = this.labelValue
    this.#text = this.labelValue
    this.element.addEventListener("turbo:morph-element", this.#reapply)
    this.#bindPanel()
    this.#rove()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#reapply)
    this.#unbindPanel()
  }

  // The root's keydown: ArrowDown on the closed trigger opens the panel, as
  // Enter and Space do through the button's click.
  keydown(event) {
    if (event.key !== "ArrowDown" || event.defaultPrevented) return
    if (!this.hasTriggerTarget || event.target !== this.triggerTarget) return
    if (this.triggerTarget.getAttribute("aria-expanded") === "true") return
    event.preventDefault()
    this.#popover()?.open()
  }

  // poetry:popover:open: the panel may be a new node after a morph.
  opened() {
    this.#bindPanel()
  }

  // poetry:popover:closed: a draft left unapplied goes back to the value.
  closed() {
    this.#resetDrafts()
  }

  // --- the panel ---

  #panelClick(event) {
    const control = event.target.closest?.(`[${CHOICE}], [${APPLY}], [${CLOSE}]`)
    if (!control || !this.#panel?.contains(control) || this.#inert(control)) return
    if (control.hasAttribute(CLOSE)) {
      this.#close()
    } else if (control.hasAttribute(APPLY)) {
      const draft = this.#choices().find((choice) => this.#isDraft(choice) && this.#isChecked(choice))
      if (draft) this.#commit(draft.getAttribute(CHOICE), this.#labelOf(draft), this.#textOf(draft))
      this.#close()
    } else if (!this.#isDraft(control)) {
      this.#commit(control.getAttribute(CHOICE), this.#labelOf(control), this.#textOf(control))
      this.#close()
    }
  }

  #panelKeydown(event) {
    if (event.defaultPrevented) return
    const choice = event.target.closest?.(`[${CHOICE}]`)
    if ((event.key === "Enter" || event.key === " ") && choice && !choice.matches(NATIVE) && !this.#isDraft(choice)) {
      event.preventDefault()
      choice.click()
      return
    }
    this.#gridKeydown(event)
  }

  // A host's choose commits, then closes unless it says close: false.
  #panelChoose(event) {
    const { value, label, close, value_content: content } = event.detail ?? {}
    if (value === undefined || value === null) return
    this.#commit(String(value), String(label ?? value), content === undefined || content === null ? undefined : String(content))
    if (close !== false) this.#close()
  }

  // --- the grid keys, after the original's useGridFocus ---

  #gridKeydown(event) {
    if (event.altKey || event.shiftKey) return
    const cell = event.target.closest?.('[role="gridcell"]')
    const grid = cell?.closest('[role="grid"]')
    if (!grid || !this.#panel?.contains(grid)) return
    const cells = this.#cells(grid)
    const index = cells.indexOf(cell)
    const row = cell.closest('[role="row"]')
    const columns = Math.max(row ? row.querySelectorAll('[role="gridcell"]').length : cells.length, 1)
    const rowStart = index - (index % columns)
    const rowEnd = Math.min(rowStart + columns - 1, cells.length - 1)
    const all = event.ctrlKey || event.metaKey
    let key = event.key
    if (getComputedStyle(grid).direction === "rtl" && (key === "ArrowLeft" || key === "ArrowRight")) {
      key = key === "ArrowLeft" ? "ArrowRight" : "ArrowLeft"
    }
    const step = { ArrowRight: [index + 1, 1], ArrowLeft: [index - 1, -1], ArrowDown: [index + columns, columns],
      ArrowUp: [index - columns, -columns], Home: all ? [0, 1] : [rowStart, 1],
      End: all ? [cells.length - 1, -1] : [rowEnd, -1] }[key]
    if (!step) return
    event.preventDefault()
    let [next] = step
    const [, by] = step
    while (next >= 0 && next < cells.length && this.#inert(cells[next])) next += by
    const target = cells[next]
    if (!target || target === cell) return
    this.#stop(cells, target)
    target.focus()
  }

  #cells(grid) {
    return Array.from(grid.querySelectorAll('[role="gridcell"]'))
  }

  // One tab stop per grid: the chosen cell, else the first.
  #rove() {
    this.#panel?.querySelectorAll('[role="grid"]').forEach((grid) => {
      const cells = this.#cells(grid)
      const chosen = cells.find((cell) => cell.hasAttribute("data-selected")) ?? cells.find((cell) => !this.#inert(cell))
      if (chosen) this.#stop(cells, chosen)
    })
  }

  #stop(cells, current) {
    cells.forEach((cell) => {
      const index = cell === current ? "0" : "-1"
      if (cell.getAttribute("tabindex") !== index) cell.setAttribute("tabindex", index)
    })
  }

  // --- choosing ---

  #commit(value, label, content) {
    const text = content ?? label
    const changed = value !== this.#value || text !== this.#text
    this.#value = value
    this.#label = label
    this.#text = text
    this.#render()
    if (!changed) return
    if (this.hasInputTarget) this.inputTarget.dispatchEvent(new Event("change", { bubbles: true }))
    this.dispatch("change", { detail: { value, label } })
  }

  #render() {
    if (this.hasTextTarget && this.#text && this.textTarget.textContent !== this.#text) {
      this.textTarget.textContent = this.#text
    }
    if (this.#text) this.element.removeAttribute("data-placeholder")
    if (this.hasInputTarget && this.inputTarget.value !== this.#value) this.inputTarget.value = this.#value
    this.#choices().forEach((choice) => {
      const on = choice.getAttribute(CHOICE) === this.#value
      if (choice.hasAttribute("data-selected") !== on) choice.toggleAttribute("data-selected", on)
      if (this.#isDraft(choice)) return
      // A gridcell, option, row, tab or treeitem is selected; anything else
      // is the current one of its set.
      const state = SELECTABLE_ROLES.includes(choice.getAttribute("role")) ? "aria-selected" : "aria-current"
      if (on && choice.getAttribute(state) !== "true") choice.setAttribute(state, "true")
      else if (!on && choice.hasAttribute(state)) choice.removeAttribute(state)
    })
    this.#rove()
  }

  #resetDrafts() {
    this.#choices().forEach((choice) => {
      if (!this.#isDraft(choice)) return
      const on = choice.getAttribute(CHOICE) === this.#value
      if (!on || this.#isChecked(choice)) return
      if (choice instanceof HTMLInputElement) choice.checked = true
      else choice.click()
    })
  }

  #close() {
    this.#popover()?.close("item-press")
    if (this.hasTriggerTarget) this.triggerTarget.focus()
  }

  // --- the parts, portal-safe ---

  #choices() {
    return Array.from(this.#panel?.querySelectorAll(`[${CHOICE}]`) ?? [])
  }

  #isDraft(choice) {
    return choice.getAttribute("role") === "radio" || (choice instanceof HTMLInputElement && choice.type === "radio")
  }

  #isChecked(choice) {
    return choice instanceof HTMLInputElement ? choice.checked : choice.getAttribute("aria-checked") === "true"
  }

  #inert(element) {
    return element.matches(":disabled, [aria-disabled='true'], [data-disabled]")
  }

  #labelOf(choice) {
    return choice.getAttribute(CHOICE_LABEL) ?? choice.textContent.trim()
  }

  // What the trigger shows for a choice: its value_content:, else its label.
  #textOf(choice) {
    return choice.getAttribute(CHOICE_TEXT) ?? this.#labelOf(choice)
  }

  #panelElement() {
    const id = this.hasTriggerTarget ? this.triggerTarget.getAttribute("aria-controls") : null
    return (id && document.getElementById(id)) || this.element.querySelector('[data-slot="popover-content"]')
  }

  #bindPanel() {
    const panel = this.#panelElement()
    if (panel === this.#panel) return
    this.#unbindPanel()
    this.#panel = panel
    panel?.addEventListener("click", this.#onClick)
    panel?.addEventListener("keydown", this.#onKeydown)
    panel?.addEventListener(`${this.identifier}:choose`, this.#onChoose)
  }

  #unbindPanel() {
    this.#panel?.removeEventListener("click", this.#onClick)
    this.#panel?.removeEventListener("keydown", this.#onKeydown)
    this.#panel?.removeEventListener(`${this.identifier}:choose`, this.#onChoose)
    this.#panel = null
  }

  #popover() {
    const root = this.element.querySelector(`[data-controller~="${POPOVER}"]`)
    return root && this.application.getControllerForElementAndIdentifier(root, POPOVER)
  }
}
