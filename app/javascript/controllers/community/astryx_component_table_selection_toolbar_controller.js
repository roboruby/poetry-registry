// The bar over a table with selection: it shows while any row is
// selected, writes the count, and speaks the count politely when it
// changes. It listens to the named table's selection-change (the table's
// root dispatches it and it bubbles to the document, because the bar is
// outside the table) and matches the event by the table's id. The first
// paint is the server's; on connect the table's own data-selected-count,
// when it has one, is read. Unselect All is a button that commands the
// table (--clear-selection) and needs nothing here.
//
// The count is announced in a polite status line: never on load, only when
// the count changes to a selection, and only the latest, because each write
// replaces the last. Clearing speaks nothing.
//
// Adapted from Astryx's TableSelectionToolbar (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/Table/TableSelectionToolbar.tsx at v0.7.22, with its
// announcement from hooks/useAnnounceRenderedText.
import { Controller } from "@hotwired/stimulus"

const CHANGE = "community--astryx-component-table:selection-change"
const COUNT = "%{count}"

export default class extends Controller {
  static targets = ["bar", "count", "status"]
  static values = {
    table: String,
    countLabel: { type: String, default: "%{count} selected" },
    selected: { type: Number, default: 0 }
  }

  #listener = null
  #count = 0

  /** Reads the table's count when it has one, and listens for changes. */
  connect() {
    this.#count = this.selectedValue
    const read = document.getElementById(this.tableValue)?.getAttribute("data-selected-count")
    if (read != null && read !== "" && Number(read) !== this.#count) this.#count = Number(read)
    this.#show()
    this.#listener = (event) => {
      if (event.target?.id !== this.tableValue) return
      this.#change(Number(event.detail?.count) || 0)
    }
    document.addEventListener(CHANGE, this.#listener)
  }

  disconnect() {
    if (this.#listener) document.removeEventListener(CHANGE, this.#listener)
    this.#listener = null
  }

  /** A morph put the server's attributes back: show the count again. */
  morphed() {
    this.#show()
  }

  /**
   * The selection changed: show it, and speak a selection that differs
   * from the one before.
   *
   * @param {number} count - the number of rows now selected
   */
  #change(count) {
    const before = this.#count
    this.#count = count
    this.#show()
    if (!this.hasStatusTarget) return
    if (count === 0) {
      this.statusTarget.textContent = ""
    } else if (count !== before) {
      this.statusTarget.textContent = this.#words(count)
    }
  }

  /** The bar's visibility, the count's words and the root's count. */
  #show() {
    const count = this.#count
    if (this.hasBarTarget && this.barTarget.hidden !== (count === 0)) this.barTarget.hidden = count === 0
    if (this.hasCountTarget) {
      const words = this.#words(count)
      if (this.countTarget.textContent !== words) this.countTarget.textContent = words
    }
    if (this.element.getAttribute("data-selected-count") !== String(count)) {
      this.element.setAttribute("data-selected-count", String(count))
    }
  }

  /**
   * The count's template with the number grouped in the page's language.
   *
   * @param {number} count
   * @returns {string}
   */
  #words(count) {
    const language = document.documentElement.lang || undefined
    let number = String(count)
    try { number = new Intl.NumberFormat(language).format(count) } catch { /* an unknown language tag: the plain number */ }
    return this.countLabelValue.replace(COUNT, number)
  }
}
