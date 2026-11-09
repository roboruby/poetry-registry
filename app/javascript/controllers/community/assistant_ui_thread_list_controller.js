// The thread list's browser work. Search hides the threads whose title
// does not match as the person types, hides the date groups it empties and
// shows "No threads found" when nothing matches. Rename (from a thread's
// More menu) swaps the title link for its rename field, focused with the
// title selected: Enter or blur submits the field's form (an empty or
// unchanged title just closes it), Escape restores the link, and Enter
// and Escape put focus back on the link. Both are re-applied after a Turbo
// morph puts the server's attributes back.
//
// Adapted from assistant-ui's thread-list (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const SLOT = "assistant-ui-thread-list"
const ROW = `[data-slot="${SLOT}-item"]`

export default class extends Controller {
  static targets = ["search"]

  connect() {
    this.query = this.hasSearchTarget ? this.searchTarget.value : ""
    this.renaming = null
    this.morphQueued = false
    this.onSelect = (event) => this.menuSelect(event)
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.reapply()
      })
    }
    // The open menu lives in body, outside this element: its select
    // event reaches us through the document.
    document.addEventListener("poetry:menu:select", this.onSelect)
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.applyFilter()
  }

  disconnect() {
    document.removeEventListener("poetry:menu:select", this.onSelect)
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  filter() {
    this.query = this.searchTarget.value
    this.applyFilter()
  }

  renameKeydown(event) {
    if (event.isComposing || event.keyCode === 229) return
    if (event.key === "Enter") {
      event.preventDefault()
      this.commit(true)
    } else if (event.key === "Escape") {
      event.preventDefault()
      event.stopPropagation()
      this.cancel()
    }
  }

  renameBlur() {
    this.commit(false)
  }

  // --- search ---

  applyFilter() {
    const query = this.query.trim().toLowerCase()
    let shown = 0
    for (const row of this.element.querySelectorAll(ROW)) {
      const match = !query || (row.dataset.threadTitle || "").toLowerCase().includes(query)
      row.hidden = !match
      if (match) shown++
    }
    for (const group of this.element.querySelectorAll(`[data-slot="${SLOT}-group"]`)) {
      group.hidden = !group.querySelector(`${ROW}:not([hidden])`)
    }
    const empty = this.element.querySelector(`[data-slot="${SLOT}-empty"]`)
    if (empty) empty.hidden = !(query && shown === 0)
  }

  // --- rename ---

  menuSelect(event) {
    const id = event.detail?.item?.dataset?.assistantUiThreadListRename
    if (id === undefined) return
    const row = this.row(id)
    if (!row) return
    // Close the menu without handing focus back to its button: focus goes
    // to the rename field instead.
    event.preventDefault()
    const menuRoot = row.querySelector('[data-slot="dropdown-menu"]')
    const menu = menuRoot && this.application.getControllerForElementAndIdentifier(menuRoot, "poetry--core--menu")
    menu?.close("item-press", { restoreFocus: false })
    this.startRename(row)
  }

  startRename(row) {
    const parts = this.parts(row)
    if (!parts.form) return
    this.renaming = { id: row.dataset.threadId, settled: false }
    parts.input.value = row.dataset.threadTitleRaw || ""
    this.showRename(row, true)
    requestAnimationFrame(() => {
      parts.input.focus()
      parts.input.select()
    })
  }

  commit(restoreFocus) {
    const state = this.renaming
    if (!state || state.settled) return
    state.settled = true
    const row = this.row(state.id)
    if (!row) return this.done()
    const { input, form, title } = this.parts(row)
    const next = input.value.trim()
    if (next && next !== (row.dataset.threadTitleRaw || "")) {
      // Show the new title at once; the host's re-render confirms it.
      title.textContent = next
      row.dataset.threadTitle = next
      row.dataset.threadTitleRaw = next
      form.requestSubmit()
    }
    this.finish(row, restoreFocus)
    this.applyFilter()
  }

  cancel() {
    const state = this.renaming
    if (!state || state.settled) return
    state.settled = true
    const row = this.row(state.id)
    if (row) this.finish(row, true)
    else this.done()
  }

  // Focus moves before the field hides, so its blur never reads as a
  // departure to body.
  finish(row, restoreFocus) {
    const { trigger } = this.parts(row)
    trigger.hidden = false
    if (restoreFocus) trigger.focus()
    this.showRename(row, false)
    this.done()
  }

  done() {
    this.renaming = null
  }

  showRename(row, on) {
    const { trigger, form } = this.parts(row)
    trigger.hidden = on
    form.hidden = !on
    if (on) row.dataset.renaming = ""
    else delete row.dataset.renaming
  }

  // --- helpers ---

  reapply() {
    if (this.hasSearchTarget && this.searchTarget.value !== this.query) this.searchTarget.value = this.query
    this.applyFilter()
    const state = this.renaming
    if (!state || state.settled) return
    const row = this.row(state.id)
    if (row && this.parts(row).form) this.showRename(row, true)
    else this.done()
  }

  row(id) {
    return Array.from(this.element.querySelectorAll(ROW)).find((row) => row.dataset.threadId === id)
  }

  parts(row) {
    const form = row.querySelector(`[data-slot="${SLOT}-item-rename"]`)
    return {
      form,
      input: form?.querySelector("input[name='title']"),
      trigger: row.querySelector(`[data-slot="${SLOT}-item-trigger"]`),
      title: row.querySelector(`[data-slot="${SLOT}-item-title"]`)
    }
  }
}
