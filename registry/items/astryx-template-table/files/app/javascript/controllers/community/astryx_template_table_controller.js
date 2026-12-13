// The members page's browser work: sorting the table by a heading,
// selecting rows into the bulk-action toolbar, the row menus and the bulk
// menu, the remove confirmation and the demo toasts.
//
// Sorting is the original's sortable plugin: a press on a heading's label
// or its Sort button cycles that column ascending, descending and back to
// the members' own order, ties kept in that order. The table's state is
// data-astryx-template-table-sort-key and -sort-direction on the element
// naming the table; each heading's sort row carries data-direction, its
// cell aria-sort, and its hidden description what the next press does.
// Each row carries its values as JSON (data-astryx-template-table-row),
// which a role change or a suspension rewrites.
//
// Selection is the original's selection plugin and its toolbar: the
// row boxes are the state. A checked row carries data-selected and
// aria-selected; the heading's box is checked, mixed or clear; the
// toolbar shows while anything is selected, with its count announced
// politely, and the member count shows otherwise.
//
// Adapted from Astryx's template-table (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's page.tsx
// as @astryxdesign/cli 0.7.23 ships it, with
// packages/core/src/Table/plugins/sortable/useTableSortable.tsx,
// useTableSortableState.tsx, plugins/selection/useTableSelection.tsx,
// useTableSelectionState.tsx and TableSelectionToolbar.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { announce } from "@poetry/controllers/helpers/announce"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"

const DATA = "data-astryx-template-table"
const CHECKED = "poetry--core--checked"
const DIALOG = "poetry--core--dialog"
const TOAST = "poetry--core--toast"
// Each direction's next, the original's cycle with the unsorted state.
const SORT_NEXT = { none: "ascending", ascending: "descending", descending: "none" }
const SORT_WORD = { ascending: "sortAscending", descending: "sortDescending", none: "sortClear" }

export default class extends Controller {
  static values = { id: String, words: Object, roles: Object, statuses: Object }

  // True while the controller writes a box itself, so its own change
  // events are not read as a person's.
  #applying = false
  // The ids a confirmation would remove, and those a closing row menu
  // asks about once it has closed.
  #pending = null
  #asking = null
  #announced = 0
  #clipboard = null
  #collator = null

  /** Shows the load's sort on its heading, and the selection's state. */
  connect() {
    this.#clipboard = useClipboard(this)
    this.#collator = new Intl.Collator(document.documentElement.lang || undefined, { numeric: true })
    this.#refresh()
  }

  /**
   * A morph put the server's rows and attributes back: the sort's
   * aria-sort and the selection's state are written again.
   *
   * @param {Event} event - turbo:morph-element
   */
  morphed(event) {
    if (event.target === this.element) this.#refresh()
  }

  /** Writes what the server cannot: the sort's aria-sort, and the selection's state. */
  #refresh() {
    const table = this.#table()
    if (table) this.#sortHeadings(table)
    this.#announced = this.#chosen().length
    this.#sync()
  }

  // -- sorting ------------------------------------------------------------------

  /**
   * A press on a sortable heading's sort row (its label or its Sort
   * button): the column's next direction, then the rows in that order.
   *
   * @param {Event} event
   */
  sort(event) {
    const control = event.target.closest(`[${DATA}-sort]`)
    const table = control?.closest(`[${DATA}-table]`)
    if (!table) return

    const key = control.getAttribute(`${DATA}-sort`)
    const current = table.getAttribute(`${DATA}-sort-key`) === key ? table.getAttribute(`${DATA}-sort-direction`) : null
    const next = SORT_NEXT[current ?? "none"]
    if (next === "none") {
      table.removeAttribute(`${DATA}-sort-key`)
      table.removeAttribute(`${DATA}-sort-direction`)
    } else {
      table.setAttribute(`${DATA}-sort-key`, key)
      table.setAttribute(`${DATA}-sort-direction`, next)
    }
    this.#sortRows(table)
    this.#sortHeadings(table)
  }

  /**
   * Puts a table's rows in its sort's order; with no sort, in the
   * members' own order. Moves nothing when the order holds.
   *
   * @param {Element} table - the element naming the table
   */
  #sortRows(table) {
    const body = table.querySelector("tbody")
    if (!body) return

    const key = table.getAttribute(`${DATA}-sort-key`)
    const sign = table.getAttribute(`${DATA}-sort-direction`) === "descending" ? -1 : 1
    const rows = [...body.querySelectorAll(`:scope > tr[${DATA}-row]`)]
    const entries = rows.map((row) => ({ row, values: this.#values(row) }))
    const ordered = [...entries].sort((a, b) => {
      const order = key ? this.#sortCompare(a.values, b.values, key) * sign : 0
      return order || a.values.index - b.values.index
    })
    if (ordered.every((entry, index) => entry.row === rows[index])) return

    for (const { row } of ordered) body.append(row)
  }

  /**
   * The original's comparators: a role by the access it grants, a status
   * by its rank, the last activity by its ISO date (never first), and
   * text by the locale's order with numbers read as numbers.
   *
   * @param {Object} a - one row's values
   * @param {Object} b - the other's
   * @param {string} key - the sort key
   * @returns {number}
   */
  #sortCompare(a, b, key) {
    if (key === "role") return (this.rolesValue[a.role]?.rank ?? 0) - (this.rolesValue[b.role]?.rank ?? 0)
    if (key === "status") return (this.statusesValue[a.status]?.rank ?? 0) - (this.statusesValue[b.status]?.rank ?? 0)
    if (key === "lastActive") return String(a.lastActive ?? "").localeCompare(String(b.lastActive ?? ""))
    return this.#collator.compare(String(a[key] ?? ""), String(b[key] ?? ""))
  }

  /**
   * Shows a table's sort on its headings: the direction on each sort row
   * (its glyph), aria-sort on the sorted cell, and on every button the
   * words of what its next press does.
   *
   * @param {Element} table - the element naming the table
   */
  #sortHeadings(table) {
    const key = table.getAttribute(`${DATA}-sort-key`)
    const direction = table.getAttribute(`${DATA}-sort-direction`)
    for (const control of table.querySelectorAll(`[${DATA}-sort]`)) {
      const own = key != null && control.getAttribute(`${DATA}-sort`) === key ? direction : null
      if (own) this.#write(control, "data-direction", own)
      else control.removeAttribute("data-direction")

      const cell = control.closest("th")
      if (own) this.#write(cell, "aria-sort", own)
      else cell?.removeAttribute("aria-sort")

      const next = control.querySelector("[id][hidden]")
      const words = this.wordsValue[SORT_WORD[SORT_NEXT[own ?? "none"]]]
      if (next && words && next.textContent !== words) next.textContent = words
    }
  }

  /** Sorts again when the rows' values under the current sort changed. */
  #resort(key) {
    const table = this.#table()
    if (table && table.getAttribute(`${DATA}-sort-key`) === key) this.#sortRows(table)
  }

  // -- selection -------------------------------------------------------------------

  /**
   * A box changed (Poetry's poetry:checkbox:change): the heading's box
   * selects every row or none, a row's box its row; then the page shows
   * the selection.
   *
   * @param {CustomEvent} event
   */
  checked(event) {
    if (this.#applying) return
    const box = event.target
    if (!(box instanceof Element) || !this.element.contains(box)) return

    if (box.hasAttribute(`${DATA}-select-all`)) {
      const on = event.detail?.checked === true
      for (const row of this.#rows()) this.#check(this.#box(row), on)
    } else if (!box.hasAttribute(`${DATA}-select`)) {
      return
    }
    this.#sync()
  }

  /** Unselect All: every row's box cleared. */
  unselectAll() {
    for (const row of this.#rows()) this.#check(this.#box(row), false)
    this.#sync()
  }

  /**
   * The page shows the selection: each row's wash and aria-selected, the
   * heading's box, the toolbar and its count, or the member count.
   */
  #sync() {
    const rows = this.#rows()
    const chosen = rows.filter((row) => this.#isChecked(this.#box(row)))
    for (const row of rows) {
      const on = chosen.includes(row)
      if (on) {
        this.#write(row, "data-selected", "true")
        this.#write(row, "aria-selected", "true")
      } else {
        row.removeAttribute("data-selected")
        row.removeAttribute("aria-selected")
      }
    }

    const all = this.element.querySelector(`[${DATA}-select-all]`)
    const state = chosen.length === 0 ? false : chosen.length === rows.length ? true : "indeterminate"
    this.#check(all, state)

    const count = this.element.querySelector(`[${DATA}-count]`)
    const toolbar = this.element.querySelector(`[${DATA}-toolbar]`)
    const selected = this.element.querySelector(`[${DATA}-selected]`)
    const selecting = chosen.length > 0
    if (count) {
      this.#text(count, this.#members(rows.length))
      if (count.hidden !== selecting) count.hidden = selecting
    }
    if (toolbar && toolbar.hidden !== !selecting) toolbar.hidden = !selecting
    if (selected) this.#text(selected, this.#fill(this.wordsValue.selected, { count: this.#number(chosen.length) }))

    if (selecting && chosen.length !== this.#announced) announce(selected?.textContent ?? "")
    this.#announced = chosen.length
  }

  /**
   * Writes a box through its own controller (the input, the change event,
   * aria-checked and the state attributes together), only when it differs.
   *
   * @param {Element | null} box - the role="checkbox" button
   * @param {boolean | "indeterminate"} state
   */
  #check(box, state) {
    if (!box) return
    const now = box.getAttribute("aria-checked")
    const wanted = state === "indeterminate" ? "mixed" : String(state === true)
    if (now === wanted) return

    const controller = this.application.getControllerForElementAndIdentifier(box, CHECKED)
    if (!controller) return
    this.#applying = true
    try {
      controller.set(state)
    } finally {
      this.#applying = false
    }
  }

  // -- the menus ---------------------------------------------------------------------

  /**
   * A row of a member's menu or the bulk menu was chosen (Poetry's
   * poetry:menu:select, bridged home from the open panel): its demo toast,
   * the copy, the suspension, a role for the selection, or the removal,
   * asked once the menu has closed.
   *
   * @param {CustomEvent} event
   */
  choose(event) {
    const item = event.detail?.item
    if (!(item instanceof Element)) return

    const role = item.getAttribute(`${DATA}-role`)
    if (role) {
      this.#changeRole(role)
      return
    }
    const act = item.getAttribute(`${DATA}-act`)
    if (act === "export") {
      this.#toast("export", { members: this.#members(this.#chosen().length) }, "export-members")
      return
    }

    const id = item.getAttribute(`${DATA}-member`)
    const row = id && this.#row(id)
    if (!row) return
    const member = this.#values(row)
    switch (act) {
      case "edit": this.#toast("edit", { name: member.name }, `edit-${id}`); break
      case "copy": this.#copy(member, id); break
      case "resend": this.#toast("resend", { email: member.email }, `resend-${id}`); break
      case "suspend": this.#suspend(row, member, item); break
      case "remove": this.#asking = [ id ]; break
    }
  }

  /**
   * A menu closed: a removal chosen from it is asked now, with focus back
   * on its trigger, so the dialog returns focus there.
   */
  closed() {
    const ids = this.#asking
    this.#asking = null
    if (ids) this.#ask(ids)
  }

  /** The toolbar's Remove: asks about every selected member. */
  removeSelected() {
    const ids = this.#chosen().map((row) => this.#values(row).id)
    if (ids.length) this.#ask(ids)
  }

  /**
   * Copies a member's email, then says whether it reached the clipboard.
   *
   * @param {Object} member - the row's values
   * @param {string} id
   */
  async #copy(member, id) {
    const copied = await this.#clipboard?.copy(member.email)
    this.#toast(copied ? "copied" : "copyFailed", { email: member.email }, `copy-${id}`)
  }

  /**
   * Suspends an active member or reactivates a suspended one: the status
   * dot, its label, the row's values and the menu row's words follow.
   *
   * @param {Element} row
   * @param {Object} member - the row's values
   * @param {Element} item - the menu row chosen
   */
  #suspend(row, member, item) {
    const status = member.status === "suspended" ? "active" : "suspended"
    const entry = this.statusesValue[status]
    if (!entry) return

    this.#values(row, { status })
    const cell = row.querySelector(`[${DATA}-status]`)
    const dot = cell?.querySelector('[data-slot="astryx-component-status-dot"], .astryx-component-status-dot')
    if (dot) {
      this.#write(dot, "data-variant", entry.variant)
      this.#write(dot, "aria-label", entry.label)
    }
    const label = cell?.querySelector(`[${DATA}-status-label]`)
    if (label) this.#text(label, entry.label)
    const words = item.querySelector(`[${DATA}-label]`)
    if (words) this.#text(words, this.wordsValue[status === "suspended" ? "reactivate" : "suspend"])
    this.#resort("status")
  }

  /**
   * Change role: every selected member takes the role.
   *
   * @param {string} role
   */
  #changeRole(role) {
    const entry = this.rolesValue[role]
    if (!entry) return
    for (const row of this.#chosen()) {
      this.#values(row, { role })
      const cell = row.querySelector(`[${DATA}-role]`)
      if (cell) this.#text(cell, entry.label)
    }
    this.#resort("role")
  }

  // -- removal --------------------------------------------------------------------

  /**
   * Opens the confirmation for these members: one by name, several by
   * their count.
   *
   * @param {string[]} ids
   */
  #ask(ids) {
    const dialog = this.element.querySelector(`[${DATA}-dialog]`)
    const controller = dialog && this.application.getControllerForElementAndIdentifier(dialog, DIALOG)
    if (!controller) return

    const one = ids.length === 1 ? this.#row(ids[0]) : null
    const title = one
      ? this.#fill(this.wordsValue.removeOne, { name: this.#values(one).name })
      : this.#fill(this.wordsValue.removeMany, { members: this.#members(ids.length) })
    const heading = dialog.querySelector('[data-slot="alert-dialog-title"]')
    if (heading) this.#text(heading, title)
    this.#pending = ids
    controller.open()
  }

  /**
   * The confirmation's Remove (the dialog closes itself): the members
   * leave the table and the selection, and the count follows.
   *
   * @param {Event} event
   */
  confirm(event) {
    if (!event.target.closest?.(`[${DATA}-confirm]`)) return
    const ids = this.#pending ?? []
    this.#pending = null
    for (const id of ids) this.#row(id)?.remove()
    this.#sync()
  }

  // -- toasts --------------------------------------------------------------------

  /** A demo button's toast (Invite member). */
  toast(event) {
    const kind = event.currentTarget.getAttribute(`${DATA}-toast`)
    if (kind === "invite") this.#toast("invite", {}, "invite-member")
  }

  /**
   * Stamps a toast with its words; one of each kind and member at a time,
   * a second replacing the first, as the original's uniqueID does.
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
    for (const text of template.content.querySelectorAll(`[${DATA}-toast-text]`)) text.textContent = this.#fill(words, fills)
    for (const toast of template.content.querySelectorAll(`[${DATA}-toast-key]`)) toast.setAttribute(`${DATA}-toast-key`, name)
    document.querySelectorAll(`[${DATA}-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }

  // -- helpers -------------------------------------------------------------------

  /** @returns {Element | null} the element naming the table */
  #table() {
    return this.element.querySelector(`[${DATA}-table]`)
  }

  /** @returns {Element[]} the members' rows, in the order they stand */
  #rows() {
    return [...this.element.querySelectorAll(`[${DATA}-table] tbody > tr[${DATA}-row]`)]
  }

  /** @returns {Element[]} the rows whose box is checked */
  #chosen() {
    return this.#rows().filter((row) => this.#isChecked(this.#box(row)))
  }

  /**
   * @param {string} id - a member's id
   * @returns {Element | undefined} its row
   */
  #row(id) {
    return this.#rows().find((row) => this.#values(row).id === id)
  }

  /**
   * @param {Element} row
   * @returns {Element | null} the row's box
   */
  #box(row) {
    return row.querySelector(`[${DATA}-select]`)
  }

  /**
   * @param {Element | null} box
   * @returns {boolean} whether it is checked
   */
  #isChecked(box) {
    return box?.getAttribute("aria-checked") === "true"
  }

  /**
   * A row's values, or, given changes, the values with them written back.
   *
   * @param {Element} row
   * @param {Object} [changes]
   * @returns {Object}
   */
  #values(row, changes) {
    let values = {}
    try {
      values = JSON.parse(row.getAttribute(`${DATA}-row`)) ?? {}
    } catch {
      values = {}
    }
    if (!changes) return values

    const next = { ...values, ...changes }
    row.setAttribute(`${DATA}-row`, JSON.stringify(next))
    return next
  }

  /**
   * "N member" or "N members", the number in the page's locale.
   *
   * @param {number} count
   * @returns {string}
   */
  #members(count) {
    const forms = this.wordsValue.members ?? {}
    return this.#fill(count === 1 ? forms.one : forms.other, { count: this.#number(count) })
  }

  /**
   * @param {number} count
   * @returns {string} the number in the page's locale
   */
  #number(count) {
    return new Intl.NumberFormat(document.documentElement.lang || undefined).format(count)
  }

  /**
   * Fills a phrase's %{names}.
   *
   * @param {string} words
   * @param {Object} fills
   * @returns {string}
   */
  #fill(words, fills) {
    return String(words ?? "").replace(/%\{(\w+)\}/g, (match, name) => (name in fills ? String(fills[name]) : match))
  }

  /**
   * Writes an element's text when it differs.
   *
   * @param {Element} node
   * @param {string} text
   */
  #text(node, text) {
    if (node.textContent !== text) node.textContent = text
  }

  /**
   * Writes an attribute when it differs.
   *
   * @param {Element | null} node
   * @param {string} name
   * @param {string} value
   */
  #write(node, name, value) {
    if (node && node.getAttribute(name) !== value) node.setAttribute(name, value)
  }
}
