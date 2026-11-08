// The Manifest table's browser state: row selection (one or several, with
// select-all), the sort a header press (or the Sort popover) cycles through
// ascending, descending and none, and in fullscreen the Filter popover's
// conditions and the pages of rows. The server renders every row; this
// reorders and hides them. Copy, Download and Share dispatch
// community--manifest-table:<action> with { rows } (the selected rows'
// values by accessor); Refresh and Expand dispatch their own events.
//
// The popover panels portal to <body> while open, so their controls are
// wired with listeners on the panel nodes themselves, found through each
// trigger's aria-controls id.
//
// Adapted from manifest/table (MIT, Copyright (c) 2026 MNFST, Inc),
// https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"

const SELECT_VALUE = "data-poetry--core--select-value-value"
const POPOVER_OPEN = "data-poetry--core--popover-open-value"

export default class extends Controller {
  static targets = ["row", "head"]
  static values = { selectable: String, fullscreen: Boolean, maxRows: Number, pageSize: Number, records: Array }
  static events = ["copy", "download", "share", "refresh", "expand"]

  #order = { key: "", direction: "" }
  #picked = new Set()
  #page = 1
  #wired = new WeakSet()
  #syncing = false
  #visible = []
  #queued = false
  #morphed = () => {
    if (this.#queued) return
    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      this.#wirePanels()
      this.#apply()
    })
  }

  connect() {
    this.#picked = new Set(this.rowTargets.filter((row) => row.dataset.selected === "true").map((row) => Number(row.dataset.index)))
    this.#wirePanels()
    this.#apply()
    this.element.addEventListener("turbo:morph-element", this.#morphed)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#morphed)
  }

  // A row (or its card) press, or Enter / Space on a focused row.
  pick(event) {
    if (event.type === "keydown" && event.key !== "Enter" && event.key !== " ") return
    if (event.type === "keydown") event.preventDefault()
    if (this.selectableValue === "none") return
    const index = Number(event.currentTarget.dataset.index)
    if (this.selectableValue === "single") {
      const had = this.#picked.has(index)
      this.#picked.clear()
      if (!had) this.#picked.add(index)
    } else if (this.#picked.has(index)) {
      this.#picked.delete(index)
    } else {
      this.#picked.add(index)
    }
    this.#apply()
  }

  // The select-all box's change: every visible row, or none.
  selectAll(event) {
    if (this.#syncing || this.selectableValue !== "multi") return
    this.#picked = event.detail?.checked ? new Set(this.#visible) : new Set()
    this.#apply()
  }

  // A sortable header's press, or Enter / Space on it.
  sort(event) {
    if (event.type === "keydown" && event.key !== "Enter" && event.key !== " ") return
    event.preventDefault()
    this.#cycle(event.currentTarget.dataset.key)
  }

  // Copy, Download, Share, Refresh and Expand.
  act(event) {
    const button = event.currentTarget
    if (button.disabled) return
    const name = button.dataset.act
    if (name === "refresh" || name === "expand") {
      this.dispatch(name)
      return
    }
    const rows = this.#ordered().filter((index) => this.#picked.has(index)).map((index) => this.recordsValue[index])
    this.dispatch(name, { detail: { rows } })
  }

  // Previous and Next page.
  turn(event) {
    const pages = this.#pages(this.#ordered().length)
    this.#page = Math.min(pages, Math.max(1, this.#page + (event.currentTarget.dataset.page === "next" ? 1 : -1)))
    this.#apply()
  }

  #cycle(key) {
    const { key: current, direction } = this.#order
    if (current === key && direction === "asc") this.#order = { key, direction: "desc" }
    else if (current === key) this.#order = { key: "", direction: "" }
    else this.#order = { key, direction: "asc" }
    this.#apply()
  }

  // --- the popover panels (portal-safe: listeners ride the panel nodes) ---

  #panel(name) {
    const trigger = this.element.querySelector(`[data-trigger="${name}"]`)
    const content = trigger && document.getElementById(trigger.getAttribute("aria-controls"))
    return content?.querySelector(`[data-manifest-table-panel="${name}"]`) ?? null
  }

  #wirePanels() {
    const filter = this.#panel("filter")
    if (filter && !this.#wired.has(filter)) {
      this.#wired.add(filter)
      filter.addEventListener("click", (event) => this.#filterClick(event, filter))
      filter.addEventListener("input", () => this.#apply({ fromFilter: true }))
      filter.addEventListener("poetry:select:change", () => this.#apply({ fromFilter: true }))
    }
    const sorter = this.#panel("sort")
    if (sorter && !this.#wired.has(sorter)) {
      this.#wired.add(sorter)
      sorter.addEventListener("click", (event) => {
        const option = event.target.closest('[data-panel-act="sort"]')
        if (!option) return
        this.#cycle(option.dataset.key)
        this.#closePopover("sort")
      })
      sorter.addEventListener("input", (event) => {
        if (!event.target.matches("[data-sort-search]")) return
        const query = event.target.value.toLowerCase()
        sorter.querySelectorAll('[data-panel-act="sort"]').forEach((option) => { option.hidden = !option.dataset.header.includes(query) })
      })
    }
  }

  #filterClick(event, panel) {
    const button = event.target.closest("[data-panel-act]")
    if (!button) return
    if (button.dataset.panelAct === "add") {
      const next = panel.querySelector("[data-condition][hidden]")
      if (!next) return
      this.#reset(next)
      next.hidden = false
    } else if (button.dataset.panelAct === "remove") {
      button.closest("[data-condition]").hidden = true
    }
    this.#apply({ fromFilter: true })
  }

  #reset(condition) {
    const [field, operator] = condition.querySelectorAll('[data-slot="select"]')
    const first = this.#panel("filter")?.querySelector('[data-part="field"] [data-slot="select-item"]')?.dataset.value ?? ""
    if (field && field.getAttribute(SELECT_VALUE) !== first) field.setAttribute(SELECT_VALUE, first)
    if (operator && operator.getAttribute(SELECT_VALUE) !== "contains") operator.setAttribute(SELECT_VALUE, "contains")
    const input = condition.querySelector('[data-part="value"] input')
    if (input) input.value = ""
  }

  #closePopover(name) {
    const root = this.element.querySelector(`[data-trigger="${name}"]`)?.closest('[data-slot="popover"]')
    root?.setAttribute(POPOVER_OPEN, "false")
  }

  #conditions() {
    const panel = this.#panel("filter")
    if (!panel) return []
    return Array.from(panel.querySelectorAll("[data-condition]:not([hidden])")).map((condition) => ({
      condition,
      field: condition.querySelector('[data-part="field"] [data-slot="select-native"]')?.value ?? "",
      operator: condition.querySelector('[data-part="operator"] [data-slot="select-native"]')?.value || "contains",
      value: (condition.querySelector('[data-part="value"] input')?.value ?? "").toLowerCase()
    }))
  }

  #matches(record, { field, operator, value }) {
    const text = String(record[field] ?? "").toLowerCase()
    switch (operator) {
      case "equals": return text === value
      case "startsWith": return text.startsWith(value)
      case "endsWith": return text.endsWith(value)
      case "isEmpty": return text === ""
      case "isNotEmpty": return text !== ""
      default: return text.includes(value)
    }
  }

  // --- the one paint pass ---

  #ordered() {
    let order = this.recordsValue.map((_, index) => index)
    if (this.fullscreenValue) {
      const conditions = this.#conditions()
      order = order.filter((index) => conditions.every((condition) => this.#matches(this.recordsValue[index], condition)))
    }
    const { key, direction } = this.#order
    if (key) {
      const flip = direction === "asc" ? 1 : -1
      order.sort((a, b) => {
        const x = this.recordsValue[a][key]
        const y = this.recordsValue[b][key]
        if (x === y) return 0
        const comparison = typeof x === "number" && typeof y === "number" ? x - y : String(x).localeCompare(String(y))
        return comparison * flip
      })
    }
    return order
  }

  #pages(count) {
    return Math.max(1, Math.ceil(count / this.pageSizeValue))
  }

  #apply({ fromFilter = false } = {}) {
    const order = this.#ordered()
    if (fromFilter) this.#page = 1
    const pages = this.#pages(order.length)
    this.#page = Math.min(this.#page, pages)
    const start = (this.#page - 1) * this.pageSizeValue
    this.#visible = this.fullscreenValue ? order.slice(start, start + this.pageSizeValue) : order.slice(0, this.maxRowsValue)
    const rank = new Map(this.#visible.map((index, position) => [index, position]))

    const groups = new Map()
    this.rowTargets.forEach((row) => {
      if (!groups.has(row.parentElement)) groups.set(row.parentElement, [])
      groups.get(row.parentElement).push(row)
    })
    groups.forEach((rows) => {
      const parent = rows[0].parentElement
      rows.sort((a, b) => (rank.get(Number(a.dataset.index)) ?? Infinity) - (rank.get(Number(b.dataset.index)) ?? Infinity))
      rows.forEach((row) => {
        const index = Number(row.dataset.index)
        row.hidden = !rank.has(index)
        const on = String(this.#picked.has(index))
        row.dataset.selected = on
        if (row.hasAttribute("aria-selected")) row.setAttribute("aria-selected", on)
        if (row.hasAttribute("aria-pressed")) row.setAttribute("aria-pressed", on)
        parent.appendChild(row)
      })
    })

    const { key, direction } = this.#order
    this.headTargets.forEach((head) => {
      const sorted = key && head.dataset.key === key
      head.dataset.sort = sorted ? direction : ""
      if (sorted) head.setAttribute("aria-sort", direction === "asc" ? "ascending" : "descending")
      else head.removeAttribute("aria-sort")
    })

    const none = this.#picked.size === 0
    this.element.querySelectorAll("[data-act]").forEach((button) => {
      if (button.dataset.act === "copy" || button.dataset.act === "download" || button.dataset.act === "share") button.disabled = none
    })
    this.#syncAll()
    this.#paintPanels(order.length, pages)
  }

  #syncAll() {
    const box = this.element.querySelector('[data-manifest-table-all] [data-slot="checkbox"]')
    if (!box) return
    const want = this.#visible.length > 0 && this.#picked.size === this.#visible.length
    if ((box.getAttribute("aria-checked") === "true") === want) return
    const checked = this.application.getControllerForElementAndIdentifier(box, "poetry--core--checked")
    this.#syncing = true
    try { checked?.set(want) } finally { this.#syncing = false }
  }

  #paintPanels(count, pages) {
    if (!this.fullscreenValue) return
    const { key, direction } = this.#order
    const conditions = this.#conditions()

    const filter = this.#panel("filter")
    if (filter) {
      filter.querySelector("[data-filter-empty]").hidden = conditions.length > 0
      conditions.forEach(({ condition, operator }, position) => {
        condition.querySelector("[data-joiner]").textContent = position === 0 ? "Where" : "And"
        condition.querySelector('[data-part="value"]').hidden = operator === "isEmpty" || operator === "isNotEmpty"
      })
    }
    this.#badge("filter", conditions.length)
    this.#badge("sort", key ? 1 : 0)
    this.#panel("sort")?.querySelectorAll('[data-panel-act="sort"]').forEach((option) => {
      option.dataset.sorted = option.dataset.key === key ? direction : ""
    })

    const counter = this.element.querySelector("[data-count]")
    if (counter) counter.textContent = `${count} records found`
    const pagination = this.element.querySelector("[data-pagination]")
    if (pagination) {
      pagination.hidden = pages <= 1
      const start = (this.#page - 1) * this.pageSizeValue
      pagination.querySelector("[data-range]").textContent = `Showing ${start + 1}-${Math.min(start + this.pageSizeValue, count)} of ${count} rows`
      pagination.querySelector("[data-page-label]").textContent = `Page ${this.#page} of ${pages}`
      pagination.querySelector('[data-page="prev"]').disabled = this.#page === 1
      pagination.querySelector('[data-page="next"]').disabled = this.#page === pages
    }
  }

  #badge(name, count) {
    const trigger = this.element.querySelector(`[data-trigger="${name}"]`)
    if (!trigger) return
    trigger.dataset.active = String(count > 0)
    const badge = trigger.querySelector("[data-badge]")
    if (badge) {
      badge.hidden = count === 0
      badge.textContent = String(count)
    }
  }
}
