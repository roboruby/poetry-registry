// The grouped issues table's browser work. The server draws every issue's
// row once, every grouping's group rows once and every issue's details
// once; the controller moves the rows into the chosen grouping's order
// and shows the ones that hold.
//
// - A group's row (a click anywhere on it, or its chevron) folds the
//   issues under it; choosing another grouping in View Options shows that
//   grouping's rows with every group open.
// - The filter bar holds filter tokens and nothing more, as the original's
//   does: its filters never reach the rows or the count.
// - A row (a click, Enter or Space) opens its issue's details in the panel
//   at the end; Close shuts it and hands focus back to the row.
// - A row's menu: its demo toasts, and Delete issue, asked once the menu
//   has closed so the dialog returns focus to the menu's trigger. The
//   confirmation stamps the delete toast.
//
// Adapted from Astryx's template-table-grouped (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it, with
// packages/core/src/Table/plugins/groupedRows/useTableGroupedRows.tsx and
// packages/core/src/PowerSearch/usePowerSearchConfig.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-table-grouped"
const GROUPING = `${DATA}-grouping`
const HEADING = `${DATA}-heading`
const ROW = `${DATA}-row`
const LAST = `${DATA}-last`
const PANE_FOR = `${DATA}-pane-for`
const OPEN = `${DATA}-open`
const DIALOG = "poetry--core--dialog"
const TOAST = "poetry--core--toast"
// What inside a row a click or key belongs to, not to the row.
const INTERACTIVE = 'a, button, input, select, textarea, [role="menu"], [role="menuitem"], [role="tooltip"]'

export default class extends Controller {
  static values = {
    id: String,
    issues: Array,
    orders: Object,
    grouping: { type: String, default: "status" },
    words: Object
  }

  #grouping = "status"
  #placed = "status"
  #selected = null
  #collapsed = new Set()
  #asking = null
  #pending = null

  /** Reads the grouping and shows what holds. */
  connect() {
    this.#grouping = this.groupingValue || "status"
    this.#placed = this.#grouping
    this.#render()
  }

  /** A Turbo morph put the server's rows back: show what holds again. */
  morphed() {
    this.#placed = this.groupingValue || "status"
    this.#render()
  }

  // -- the rows ------------------------------------------------------------------

  /**
   * A group's row, or its chevron, folds the group.
   *
   * @param {MouseEvent} event
   */
  toggle(event) {
    const row = event.currentTarget
    const group = row.getAttribute(HEADING)
    if (group == null) return

    if (this.#collapsed.has(group)) this.#collapsed.delete(group)
    else this.#collapsed.add(group)
    this.#render()
  }

  /**
   * View Options chose a grouping (the radio list's change, reported from
   * the popover's panel, which Poetry moves to body): its rows show, every
   * group open.
   *
   * @param {CustomEvent} event
   */
  group(event) {
    const name = `${this.idValue}-group-by`
    if (!event.target.querySelector?.(`input[name="${CSS.escape(name)}"]`)) return

    const value = event.detail?.value
    if (!value || value === this.#grouping) return

    this.#grouping = value
    this.#collapsed = new Set()
    this.#render()
  }

    /**
   * A row chooses its issue: its details open in the panel.
   *
   * @param {MouseEvent} event
   */
  open(event) {
    if (event.target.closest?.(INTERACTIVE)) return

    this.#choose(event.currentTarget.getAttribute(ROW))
  }

  /**
   * Enter or Space on the row itself opens it, as a click does.
   *
   * @param {KeyboardEvent} event
   */
  press(event) {
    if (event.target !== event.currentTarget || (event.key !== "Enter" && event.key !== " ")) return

    event.preventDefault()
    this.#choose(event.currentTarget.getAttribute(ROW))
  }

  /** The panel's Close: the details shut and focus goes back to the issue's row. */
  close() {
    const id = this.#selected
    this.#selected = null
    this.#render()
    this.#rows().find((row) => row.getAttribute(ROW) === id && !row.hidden)?.focus()
  }

  // -- a row's menu and the confirmation -----------------------------------------

  /**
   * A menu row chosen (poetry:menu:select, bridged home from the open
   * panel): its demo toast, or Delete issue, asked once the menu has
   * closed.
   *
   * @param {CustomEvent} event
   */
  choose(event) {
    const item = event.detail?.item
    if (!(item instanceof Element)) return

    const issue = this.#issue(item.getAttribute(`${DATA}-issue`))
    const act = item.getAttribute(`${DATA}-act`)
    if (!issue || !act) return

    switch (act) {
      case "edit": this.#toast("edit", { task: issue.taskId }, `edit-${issue.taskId}`); break
      case "duplicate": this.#toast("duplicate", { task: issue.taskId }, `duplicate-${issue.taskId}`); break
      case "demo": {
        const action = item.getAttribute(`${DATA}-action`)
        this.#toast("demo", { task: issue.taskId, action }, `${action}-${issue.taskId}`)
        break
      }
      case "delete": this.#asking = issue.id; break
    }
  }

  /**
   * A menu closed: a deletion chosen from it is asked now, with focus back
   * on the menu's trigger, so the dialog returns focus there.
   */
  closed() {
    const id = this.#asking
    this.#asking = null
    if (id) setTimeout(() => this.#ask(id), 0)
  }

  /**
   * The confirmation's Delete issue (the dialog closes itself): the demo's
   * toast says what would happen.
   *
   * @param {Event} event
   */
  confirm(event) {
    if (!event.target.closest?.(`[${DATA}-confirm]`)) return

    const issue = this.#issue(this.#pending)
    this.#pending = null
    if (issue) this.#toast("delete", { task: issue.taskId }, `delete-${issue.taskId}`)
  }

  // -- what shows ------------------------------------------------------------------

  /** Shows the rows, counts, details and the panel the state holds. */
  #render() {
    const matched = new Set(this.issuesValue.map((issue) => issue.id))
    const rows = new Map(this.#rows().map((row) => [row.getAttribute(ROW), row]))
    const headings = this.#allRows().filter((row) => row.hasAttribute(HEADING))
    const order = this.ordersValue[this.#grouping] ?? []
    const placed = []
    const used = new Set()
    let last = null

    for (const { group, ids } of order) {
      const count = ids.filter((id) => matched.has(id)).length
      const folded = this.#grouping !== "none" && this.#collapsed.has(group)
      const heading = this.#grouping === "none" ? null : headings.find((row) => row.getAttribute(GROUPING) === this.#grouping && row.getAttribute(HEADING) === group)
      if (heading) {
        placed.push(heading)
        used.add(heading)
        this.#hide(heading, count === 0)
        const badge = heading.querySelector(`[${DATA}-count]`)
        if (badge) this.#write(badge, String(count))
        const chevron = heading.querySelector(`[${DATA}-chevron]`)
        if (chevron) {
          this.#set(chevron, "aria-expanded", String(!folded))
          this.#set(chevron, "aria-label", this.#say(folded ? "expandGroup" : "collapseGroup", { group }))
        }
        if (count > 0) last = heading
      }
      for (const id of ids) {
        const row = rows.get(id)
        if (!row) continue

        const visible = matched.has(id) && !folded
        placed.push(row)
        used.add(row)
        this.#hide(row, !visible)
        if (visible) last = row
      }
    }
    for (const heading of headings) {
      if (!used.has(heading)) this.#hide(heading, true)
    }

    // The rows move only when the grouping does.
    if (this.#placed !== this.#grouping) {
      const body = this.#allRows()[0]?.parentElement
      body?.append(...placed, ...headings.filter((row) => !used.has(row)))
      this.#placed = this.#grouping
    }

    for (const row of this.#allRows()) this.#set(row, LAST, row === last ? "" : null)
    for (const row of rows.values()) this.#set(row, "aria-current", row.getAttribute(ROW) === this.#selected ? "true" : null)

    this.#inspect()
  }

  /** The panel shows the chosen issue's details, or goes. */
  #inspect() {
    for (const pane of this.element.querySelectorAll(`[${PANE_FOR}]`)) this.#hide(pane, pane.getAttribute(PANE_FOR) !== this.#selected)
    this.#set(this.element, OPEN, this.#selected ? "" : null)
  }

  #choose(id) {
    if (!id || !this.#issue(id) || id === this.#selected) return

    this.#selected = id
    this.#render()
  }

  // -- the confirmation and the toasts ----------------------------------------------

  /**
   * Opens the one confirmation for an issue, its title naming it.
   *
   * @param {string} id
   */
  #ask(id) {
    const issue = this.#issue(id)
    const dialog = this.element.querySelector(`[${DATA}-dialog]`)
    const controller = dialog && this.application.getControllerForElementAndIdentifier(dialog, DIALOG)
    if (!issue || !controller) return

    const heading = dialog.querySelector('[data-slot="alert-dialog-title"]')
    if (heading) this.#write(heading, this.#say("deleteTitle", { task: issue.taskId }))
    this.#pending = id
    this.#trigger(id)?.focus({ preventScroll: true })
    controller.open()
  }

  /**
   * Stamps a toast with its words; one of each kind and issue at a time, a
   * second replacing the first, as the original's uniqueID does.
   *
   * @param {string} kind - the toast's template and words
   * @param {Object} fills - the words' %{names}
   * @param {string} unique - the original's uniqueID
   */
  #toast(kind, fills, unique) {
    const template = document.getElementById(`${this.idValue}-toast-${kind}`)
    const words = this.wordsValue.toasts?.[kind]
    if (!template || words == null) return

    const name = `${this.idValue}-${unique}`
    for (const text of template.content.querySelectorAll(`[${DATA}-toast-text]`)) text.textContent = fill(words, fills)
    for (const toast of template.content.querySelectorAll(`[${DATA}-toast-key]`)) toast.setAttribute(`${DATA}-toast-key`, name)
    document.querySelectorAll(`[${DATA}-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }

  // -- helpers ---------------------------------------------------------------------

  /** Every row of the table, issues and group rows. */
  #allRows() {
    return Array.from(this.element.querySelectorAll(`tbody > tr:is([${ROW}], [${HEADING}])`))
  }

  /** The issue rows, of every grouping. */
  #rows() {
    return this.#allRows().filter((row) => row.hasAttribute(ROW))
  }

  /** The menu button of an issue's row on screen, which the confirmation returns focus to. */
  #trigger(id) {
    const row = this.#rows().find((each) => each.getAttribute(ROW) === id && !each.hidden)
    return row?.querySelector('button[aria-haspopup="menu"]')
  }

  #issue(id) {
    return this.issuesValue.find((issue) => issue.id === id)
  }

  /** A phrase from the server's words ("issues.one" reaches into the count words). */
  #say(path, fills) {
    const words = path.split(".").reduce((node, part) => node?.[part], this.wordsValue)
    return fill(words, fills)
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

/** Fills a phrase's %{names}. */
function fill(words, fills) {
  return String(words ?? "").replace(/%\{(\w+)\}/g, (match, name) => (name in fills ? String(fills[name]) : match))
}

