// The invoice page's browser work: three ways to narrow one table at once
// (the scope toggle, the search box and the filter popovers in the
// headings), the summary and the banner that follow the rows that show,
// the empty state when none do, and the demo toasts. The table sorts its
// own rows; a hidden row keeps its place.
//
// A column filter is a draft while its popover is open: the panel opens on
// the applied value, Apply commits what the control holds and Reset clears
// the column, both closing the popover. Poetry moves an open panel to the
// end of the body, outside this element, so the panels' buttons (and the
// hover cards' Dispute this line) carry a plain data attribute naming the
// block, read by one click listener on the document.
//
// Adapted from Astryx's template-table-page (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's page.tsx
// as @astryxdesign/cli 0.7.23 ships it, with
// packages/core/src/Table/plugins/filtering/useTableFiltering.tsx (the
// popover variant's draft, Apply and Reset) and the matching of
// PowerSearch/usePowerSearchConfig.ts (text contains, a category is, a
// quantity equals) at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-table-page"
const POPOVER = "poetry--core--popover"
const TOGGLE_GROUP = "poetry--core--toggle-group"
const TOAST = "poetry--core--toast"
const SELECTOR = "community--astryx-component-selector"
const NUMBER = "community--astryx-component-number-input"

export default class extends Controller {
  static values = { id: String, words: Object, total: Number, taxRate: Number, locale: String, currency: String }

  #basis = "all"
  #query = ""
  #filters = {}
  #money = null
  #onClick = null

  connect() {
    this.#money = new Intl.NumberFormat(this.localeValue || "en-US", { style: "currency", currency: this.currencyValue || "USD" })
    this.#onClick = (event) => this.#act(event)
    document.addEventListener("click", this.#onClick)
    this.#read()
    this.#render()
  }

  disconnect() {
    if (this.#onClick) document.removeEventListener("click", this.#onClick)
    this.#onClick = null
  }

  /** A morph put the server's markup back: the state is drawn again over it. */
  morphed(event) {
    if (event.target !== this.element) return
    this.#read()
    this.#render()
  }

  /**
   * The scope toggle: All lines or Hourly.
   *
   * @param {CustomEvent} event - poetry:toggle-group:change
   */
  choose(event) {
    const value = event.detail?.value
    if (!value || value === this.#basis) return
    this.#basis = value
    this.#render()
  }

  /**
   * The search box, on every keystroke: a line shows while its description
   * holds the words.
   *
   * @param {CustomEvent} event - community--astryx-component-text-input:change
   */
  search(event) {
    if (event.target instanceof Element && !event.target.contains(this.#search())) return
    this.#query = String(event.detail?.value ?? "")
    this.#render()
  }

  /**
   * A column's popover opened: its control starts from the applied value,
   * so a draft left by closing without Apply is gone.
   *
   * @param {CustomEvent} event - poetry:popover:open
   */
  opened(event) {
    const trigger = event.target instanceof Element ? event.target.querySelector(`[${DATA}-filter-trigger]`) : null
    if (!trigger) return
    const column = trigger.getAttribute(`${DATA}-filter-trigger`)
    const panel = document.getElementById(trigger.getAttribute("aria-controls") ?? "")
    if (panel) this.#seed(panel, column, this.#filters[column] ?? null)
  }

  /** Clear filters and Clear all filters: the box, the toggle and every column at once. */
  clear() {
    this.#query = ""
    const input = this.#search()
    if (input && input.value !== "") input.value = ""
    this.#basis = "all"
    const group = this.element.querySelector(`[data-controller~="${TOGGLE_GROUP}"]`)
    this.application.getControllerForElementAndIdentifier(group, TOGGLE_GROUP)?.setValue("all")
    this.#filters = {}
    this.#render()
  }

  /** Download PDF's demo toast. */
  download() {
    this.#toast("download", {}, "download-pdf")
  }

  // -- the panels' buttons and the cards' Dispute ---------------------------------

  #act(event) {
    const button = event.target instanceof Element ? event.target.closest(`[${DATA}-act]`) : null
    if (!button || button.getAttribute(`${DATA}-for`) !== this.idValue) return

    const column = button.getAttribute(`${DATA}-column`)
    switch (button.getAttribute(`${DATA}-act`)) {
      case "apply": this.#commit(button, column, this.#draft(button.closest('[data-slot="popover-content"]'), column)); break
      case "reset": this.#commit(button, column, null); break
      case "dispute": {
        const line = button.getAttribute(`${DATA}-line`) ?? ""
        const row = this.element.querySelector(`tr[${DATA}-line="${CSS.escape(line)}"]`)
        this.#toast("dispute", { description: row?.getAttribute(`${DATA}-description`) ?? "" }, `dispute-${line}`)
        break
      }
    }
  }

  // A column's applied value (null clears it), then its popover closes and
  // focus goes back to its funnel.
  #commit(button, column, value) {
    if (!column) return
    if (value == null) delete this.#filters[column]
    else this.#filters[column] = value
    const panel = button.closest('[data-slot="popover-content"]')
    const trigger = panel?.id ? document.querySelector(`[aria-controls="${CSS.escape(panel.id)}"]`) : null
    const root = trigger?.closest('[data-slot="popover"]')
    if (root) this.application.getControllerForElementAndIdentifier(root, POPOVER)?.close()
    this.#render()
  }

  // What a panel's control holds: text, a category's value or a number.
  #draft(panel, column) {
    if (!panel) return null
    switch (column) {
      case "description": {
        const text = panel.querySelector('input:not([type="hidden"])')?.value ?? ""
        return text === "" ? null : text
      }
      case "category": {
        const value = panel.querySelector(`[data-controller~="${SELECTOR}"]`)?.getAttribute(`data-${SELECTOR}-value-value`) ?? ""
        return value === "" ? null : value
      }
      case "quantity": {
        const text = panel.querySelector('input[type="hidden"][name]')?.value ?? ""
        const number = text === "" ? Number.NaN : Number(text)
        return Number.isFinite(number) ? number : null
      }
      default: return null
    }
  }

  #seed(panel, column, value) {
    switch (column) {
      case "description": {
        const input = panel.querySelector('input:not([type="hidden"])')
        if (input && input.value !== (value ?? "")) input.value = value ?? ""
        break
      }
      case "category":
        panel.querySelector(`[data-controller~="${SELECTOR}"]`)?.setAttribute(`data-${SELECTOR}-value-value`, value ?? "")
        break
      case "quantity":
        panel.querySelector(`[data-controller~="${NUMBER}"]`)?.setAttribute(`data-${NUMBER}-number-value`, value == null ? "" : String(value))
        break
    }
  }

  // -- narrowing, in one pass ---------------------------------------------------

  // Every surface at once over the same rows: the body, the summary and
  // the banner read the one result.
  #render() {
    const term = this.#query.trim().toLowerCase()
    let shown = 0
    let subtotal = 0
    for (const row of this.element.querySelectorAll(`tr[${DATA}-line]`)) {
      const visible = this.#matches(row, term)
      this.#hide(row, !visible)
      if (!visible) continue
      shown += 1
      subtotal += Number(row.getAttribute(`${DATA}-amount`)) || 0
    }

    const empty = shown === 0
    this.#hide(this.#part("results"), empty)
    this.#hide(this.#part("empty"), !empty)

    const tax = Math.round(subtotal * this.taxRateValue)
    this.#figure("subtotal", subtotal)
    this.#figure("tax", tax)
    this.#figure("total", subtotal + tax)

    // Filter presence, not a row count: a filter that keeps every line still
    // makes the totals a view of the invoice.
    const active = (term === "" ? 0 : 1) + Object.keys(this.#filters).length + (this.#basis === "all" ? 0 : 1)
    const banner = this.#part("banner")
    this.#hide(banner, empty || active === 0)
    const words = banner?.querySelector('[data-slot="astryx-component-banner-description"]')
    if (words) this.#text(words, this.#fill(this.wordsValue.shown, { shown, total: this.totalValue }))

    for (const trigger of this.element.querySelectorAll(`[${DATA}-filter-trigger]`)) {
      const set = this.#filters[trigger.getAttribute(`${DATA}-filter-trigger`)] != null
      this.#write(trigger, `${DATA}-active`, set ? "" : null)
    }
  }

  #matches(row, term) {
    const read = (name) => row.getAttribute(`${DATA}-${name}`) ?? ""
    const description = read("description").toLowerCase()
    const { description: text, category, quantity } = this.#filters
    if (this.#basis !== "all" && read("basis") !== this.#basis) return false
    if (term !== "" && !description.includes(term)) return false
    if (text != null && !description.includes(String(text).toLowerCase())) return false
    if (category != null && read("category") !== category) return false
    if (quantity != null && Number(read("quantity")) !== quantity) return false
    return true
  }

  // The state the markup holds: the pressed scope and the box's text.
  #read() {
    const pressed = this.element.querySelector('[data-slot="toggle-group-item"][data-pressed]')
    this.#basis = pressed?.dataset.value || "all"
    this.#query = this.#search()?.value ?? ""
  }

  // -- the toasts -------------------------------------------------------------------

  // Stamps a toast with its words; one of each kind and line at a time, a
  // repeat replacing it, as the original's uniqueID does.
  #toast(kind, fills, unique) {
    const template = document.getElementById(`${this.idValue}-toast-${kind}`)
    const words = this.wordsValue[kind]
    if (!template || words == null) return
    const name = `${this.idValue}-${unique}`
    for (const text of template.content.querySelectorAll(`[${DATA}-toast-text]`)) text.textContent = this.#fill(words, fills)
    for (const toast of template.content.querySelectorAll(`[${DATA}-toast-key]`)) toast.setAttribute(`${DATA}-toast-key`, name)
    document.querySelectorAll(`[${DATA}-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }

  // -- helpers ------------------------------------------------------------------------

  #search() {
    return document.getElementById(`${this.idValue}-search`)
  }

  #part(name) {
    return this.element.querySelector(`[${DATA}-${name}]`)
  }

  #figure(part, cents) {
    const node = this.element.querySelector(`[${DATA}-total="${part}"]`)
    if (node) this.#text(node, this.#money.format(cents / 100))
  }

  #fill(words, fills) {
    return String(words ?? "").replace(/%\{(\w+)\}/g, (match, name) => (name in fills ? String(fills[name]) : match))
  }

  #hide(node, hidden) {
    if (!node || node.hidden === hidden) return
    if (hidden) node.setAttribute("hidden", "")
    else node.removeAttribute("hidden")
  }

  #text(node, text) {
    if (node.textContent !== text) node.textContent = text
  }

  #write(node, name, value) {
    if (value == null) {
      if (node.hasAttribute(name)) node.removeAttribute(name)
    } else if (node.getAttribute(name) !== value) {
      node.setAttribute(name, value)
    }
  }
}
