// The prompt library's browser work. Typing re-filters the rows by name
// (case-insensitive, as the server did) and keeps the empty message, the
// combobox's aria-expanded and aria-activedescendant, and the preview in
// step. With selectable, ArrowDown/ArrowUp (wrapping, from the edge the key
// implies when the selection is filtered out) and a click move the
// selection and dispatch community--assistant-ui-elements-prompt-library:select
// with {id}. With the insert form present, Enter inserts the selected
// prompt, a double-click inserts (selectable) and a single click inserts
// (not selectable): the hidden prompt_id is set and the form submits.
// The selection lives on the instance and is re-applied after a morph.
//
// Adapted from @assistant-ui/elements-prompt-library (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-elements-prompt-library"
const OPTION = `[data-slot="${SLOT}-option"]`

export default class extends Controller {
  static values = { selectedId: String, selectable: { type: Boolean, default: true } }
  static events = ["select"]

  #selected = ""
  #queued = false

  connect() {
    this.#selected = this.selectedIdValue
    this.#apply()
  }

  filter(event) {
    if (event.target !== this.#input()) return
    this.#apply()
  }

  keydown(event) {
    if (event.target !== this.#input()) return
    if (event.isComposing || event.keyCode === 229) return

    if (event.key === "ArrowDown") {
      event.preventDefault()
      this.#move(1)
    } else if (event.key === "ArrowUp") {
      event.preventDefault()
      this.#move(-1)
    } else if (event.key === "Enter") {
      const row = this.#matches().find((option) => option.dataset.promptId === this.#selected)
      if (!row || !this.#form()) return
      event.preventDefault()
      this.#insert(row.dataset.promptId)
    }
  }

  // Keep focus in the search field when a row is pressed.
  press(event) {
    if (this.selectableValue && this.#row(event)) event.preventDefault()
  }

  pick(event) {
    const row = this.#row(event)
    if (!row || row.tagName !== "BUTTON") return

    if (this.selectableValue) this.#select(row.dataset.promptId)
    else if (event.detail <= 1) this.#insert(row.dataset.promptId)
  }

  insertRow(event) {
    const row = this.#row(event)
    if (row && this.selectableValue) this.#insert(row.dataset.promptId)
  }

  reapply() {
    if (this.#queued) return
    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      this.#apply()
    })
  }

  #move(delta) {
    if (!this.selectableValue) return
    const matches = this.#matches()
    if (matches.length === 0) return

    const at = matches.findIndex((option) => option.dataset.promptId === this.#selected)
    const from = at === -1 ? (delta > 0 ? -1 : 0) : at
    const next = matches[(from + delta + matches.length) % matches.length]
    if (next) this.#select(next.dataset.promptId)
  }

  #select(id) {
    this.#selected = id
    this.#apply()
    this.dispatch("select", { detail: { id } })
  }

  #insert(id) {
    const form = this.#form()
    if (!form) return
    const field = form.querySelector('input[name="prompt_id"]')
    if (field) field.value = id
    form.requestSubmit()
  }

  #row(event) {
    const row = event.target.closest?.(OPTION)
    return row && this.element.contains(row) ? row : null
  }

  #input() {
    return this.element.querySelector(`[data-slot="${SLOT}-input"]`)
  }

  #form() {
    return this.element.querySelector(`[data-slot="${SLOT}-form"]`)
  }

  #query() {
    return this.#input()?.value ?? ""
  }

  #options() {
    return Array.from(this.element.querySelectorAll(OPTION))
  }

  #matches() {
    const needle = this.#query().toLowerCase()
    return this.#options().filter((option) => (option.dataset.promptName ?? "").toLowerCase().includes(needle))
  }

  // Writes only what changed.
  #apply() {
    const query = this.#query()
    const matches = new Set(this.#matches())
    let selectedRow = null

    for (const option of this.#options()) {
      const visible = matches.has(option)
      if (option.hidden === visible) option.hidden = !visible
      const on = String(option.dataset.promptId === this.#selected)
      if (option.getAttribute("aria-selected") !== on) option.setAttribute("aria-selected", on)
      if (visible && on === "true") selectedRow = option
    }

    const empty = this.element.querySelector(`[data-slot="${SLOT}-empty"]`)
    if (empty) {
      const hide = matches.size > 0
      if (empty.hidden !== hide) empty.hidden = hide
      const text = `Nothing matches “${query}”`
      if (empty.textContent !== text) empty.textContent = text
    }

    const input = this.#input()
    if (input) {
      const expanded = String(matches.size > 0)
      if (input.getAttribute("aria-expanded") !== expanded) input.setAttribute("aria-expanded", expanded)
      if (selectedRow) {
        if (input.getAttribute("aria-activedescendant") !== selectedRow.id) input.setAttribute("aria-activedescendant", selectedRow.id)
      } else if (input.hasAttribute("aria-activedescendant")) {
        input.removeAttribute("aria-activedescendant")
      }
    }

    const field = this.#form()?.querySelector('input[name="prompt_id"]')
    const value = selectedRow ? selectedRow.dataset.promptId : ""
    if (field && field.value !== value) field.value = value

    const preview = this.element.querySelector(`[data-slot="${SLOT}-preview"]`)
    if (preview) {
      if (preview.hidden !== !selectedRow) preview.hidden = !selectedRow
      for (const item of preview.querySelectorAll(`[data-slot="${SLOT}-preview-item"]`)) {
        const hide = !selectedRow || item.dataset.promptId !== this.#selected
        if (item.hidden !== hide) item.hidden = hide
      }
    }
  }
}
