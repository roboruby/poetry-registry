// The members page's browser work: the row menus and the bulk menu, the
// remove confirmation and the demo toasts. The table sorts and selects on
// its own, and the selection toolbar follows it; this controller reads the
// selected rows from the table (data-selected), and after changing a sort
// value (a role, a status) asks the table to sort again (--resort). Each
// row carries the member's values as JSON (data-astryx-template-table-row),
// which a suspension rewrites.
//
// Adapted from Astryx's template-table (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's page.tsx
// as @astryxdesign/cli 0.7.23 ships it, over packages/core/src at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"

const DATA = "data-astryx-template-table"
const CHECKED = "poetry--core--checked"
const DIALOG = "poetry--core--dialog"
const TOAST = "poetry--core--toast"
// The table's boxes: a row's, and the heading's.
const ROW_BOX = "[data-astryx-component-table-select]"
const ALL_BOX = "[data-astryx-component-table-select-all]"

export default class extends Controller {
  static values = { id: String, table: String, words: Object, roles: Object, statuses: Object }

  // The ids a confirmation would remove, and those a closing row menu
  // asks about once it has closed.
  #pending = null
  #asking = null
  #clipboard = null

  connect() {
    this.#clipboard = useClipboard(this)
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
    const ids = this.#chosen().map((row) => row.getAttribute("data-key"))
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
   * dot, its label, the row's values, its sort value and the menu row's
   * words follow, and the table sorts again.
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
    this.#write(this.#cell(row, "status"), "data-sort-value", String(entry.rank))
    this.#command("--resort")
  }

  /**
   * Change role: every selected member takes the role, and the table
   * sorts again.
   *
   * @param {string} role
   */
  #changeRole(role) {
    const entry = this.rolesValue[role]
    if (!entry) return
    for (const row of this.#chosen()) {
      const cell = row.querySelector(`[${DATA}-role]`)
      if (cell) this.#text(cell, entry.label)
      this.#write(this.#cell(row, "role"), "data-sort-value", String(entry.rank))
    }
    this.#command("--resort")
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
    this.#recount()
    const count = this.element.querySelector(`[${DATA}-count]`)
    if (count) this.#text(count, this.#members(this.#rows().length))
  }

  /**
   * The table counts its selection again over the rows left: a remaining
   * box commits the state it already holds, which the table hears as a
   * press (select-all, data-selected-count and selection-change follow,
   * and with them the toolbar); with no row left, select-all is cleared.
   */
  #recount() {
    const table = this.#table()
    const box = table?.querySelector(`tbody ${ROW_BOX}`) ?? table?.querySelector(ALL_BOX)
    const controller = box && this.application.getControllerForElementAndIdentifier(box, CHECKED)
    if (controller) controller.set(box.matches(ROW_BOX) && box.getAttribute("aria-checked") === "true")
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

  /** @returns {Element | null} the table's root */
  #table() {
    return document.getElementById(this.tableValue)
  }

  /**
   * Sends the table a command.
   *
   * @param {string} command
   */
  #command(command) {
    this.#table()?.dispatchEvent(new CustomEvent("command", { detail: { command } }))
  }

  /** @returns {Element[]} the members' rows, in the order they stand */
  #rows() {
    return [...(this.#table()?.querySelectorAll(`tbody > tr[${DATA}-row]`) ?? [])]
  }

  /** @returns {Element[]} the rows the table has selected */
  #chosen() {
    return this.#rows().filter((row) => row.getAttribute("data-selected") === "true")
  }

  /**
   * @param {string} id - a member's id
   * @returns {Element | undefined} its row
   */
  #row(id) {
    return this.#rows().find((row) => row.getAttribute("data-key") === id)
  }

  /**
   * @param {Element} row
   * @param {string} column - a column's key
   * @returns {Element | undefined} the row's cell in that column
   */
  #cell(row, column) {
    return [...row.cells].find((cell) => cell.getAttribute("data-column-key") === column)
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
    const number = new Intl.NumberFormat(document.documentElement.lang || undefined).format(count)
    return this.#fill(count === 1 ? forms.one : forms.other, { count: number })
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
   * @param {Element | null | undefined} node
   * @param {string} name
   * @param {string} value
   */
  #write(node, name, value) {
    if (node && node.getAttribute(name) !== value) node.setAttribute(name, value)
  }
}
