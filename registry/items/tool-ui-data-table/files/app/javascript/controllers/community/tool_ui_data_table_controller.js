// The data table's sorting: a header press cycles its column through
// ascending, descending and unsorted, reorders the rows of the table and
// of the card list in place, and updates aria-sort, the arrow and the
// polite announcement. Each change is dispatched as
// community--tool-ui-data-table:sort with { by, direction }.
//
// Adapted from tool-ui's data-table (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const DATA_TABLE_MULTIPLIERS = {
  K: 1e3, KB: 1024, M: 1e6, MB: 1024 ** 2, G: 1e9, GB: 1024 ** 3,
  T: 1e12, TB: 1024 ** 4, P: 1e15, PB: 1024 ** 5
}

export default class extends Controller {
  static targets = ["row", "head", "announcement"]
  static values = { sortBy: String, direction: String, keys: Object, labels: Object, locale: String }

  connect() {
    this.sortState = { by: this.sortByValue, direction: this.directionValue }
    this.morphed = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.apply(false)
      })
    }
    this.element.addEventListener("turbo:morph-element", this.morphed)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.morphed)
  }

  sort(event) {
    const button = event.target.closest("[data-sort-key]")
    if (!button || button.disabled || !this.element.contains(button)) return

    const key = button.dataset.sortKey
    const { by, direction } = this.sortState
    let next = "asc"
    if (by === key) next = direction === "asc" ? "desc" : direction === "desc" ? "" : "asc"

    this.sortState = { by: next ? key : "", direction: next }
    this.apply(true)
    this.dispatch("sort", { detail: { by: this.sortState.by || undefined, direction: next || undefined } })
  }

  apply(announce) {
    const { by, direction } = this.sortState
    const values = by && direction ? this.keysValue[by] : null
    const count = this.rowTargets.length ? Math.max(...this.rowTargets.map((row) => Number(row.dataset.index))) + 1 : 0
    let order = Array.from({ length: count }, (_, index) => index)
    if (values) {
      const collator = new Intl.Collator(this.localeValue || undefined, { numeric: true, sensitivity: "base" })
      order = order.sort((a, b) => this.compare(values[a], values[b], direction, collator))
    }
    const rank = new Map(order.map((index, position) => [index, position]))

    const groups = new Map()
    this.rowTargets.forEach((row) => {
      if (!groups.has(row.parentElement)) groups.set(row.parentElement, [])
      groups.get(row.parentElement).push(row)
    })
    groups.forEach((rows, parent) => {
      rows.sort((a, b) => rank.get(Number(a.dataset.index)) - rank.get(Number(b.dataset.index)))
      rows.forEach((row) => parent.appendChild(row))
    })

    this.headTargets.forEach((head) => this.paintHead(head, by, direction))

    if (announce && this.hasAnnouncementTarget) {
      const label = this.labelsValue[by] ?? by
      const text = by && direction ? `Sorted by ${label}, ${direction === "asc" ? "ascending" : "descending"}` : ""
      requestAnimationFrame(() => { this.announcementTarget.textContent = text })
    }
  }

  paintHead(head, by, direction) {
    const key = head.dataset.key
    const sorted = by === key && direction
    const button = head.querySelector("[data-sort-key]")
    const icon = head.querySelector("[data-sort-icon]")
    if (sorted) head.setAttribute("aria-sort", direction === "asc" ? "ascending" : "descending")
    else head.removeAttribute("aria-sort")
    if (button) {
      const label = this.labelsValue[key] ?? key
      button.setAttribute("aria-label", `Sort by ${label}` + (sorted ? ` (${direction === "asc" ? "ascending" : "descending"})` : ""))
    }
    if (icon) {
      icon.textContent = sorted ? (direction === "asc" ? "↑" : "↓") : "⇅"
      icon.classList.toggle("opacity-20", !sorted)
    }
  }

  compare(a, b, direction, collator) {
    if (a == null && b == null) return 0
    if (a == null) return 1
    if (b == null) return -1
    const flip = direction === "asc" ? 1 : -1

    if (typeof a === "number" && typeof b === "number") return (a - b) * flip
    if (typeof a === "boolean" && typeof b === "boolean") return (a === b ? 0 : a ? 1 : -1) * flip
    if (Array.isArray(a) && Array.isArray(b)) return (a.length - b.length) * flip
    if (typeof a === "string" && typeof b === "string") {
      const numA = this.parseNumericLike(a)
      const numB = this.parseNumericLike(b)
      if (numA != null && numB != null) return (numA - numB) * flip
      if (/^\d{4}-\d{2}-\d{2}/.test(a) && /^\d{4}-\d{2}-\d{2}/.test(b)) return (new Date(a) - new Date(b)) * flip
    }
    return collator.compare(String(a), String(b)) * flip
  }

  // "$1,234.56", "2.8T", "50%", "(1234)" and "1.5KB" read as numbers.
  parseNumericLike(input) {
    let s = input.replace(/[  \s]/g, "")
    if (!s) return null
    s = s.replace(/^\((.*)\)$/, "-$1").replace(/[%$€£¥₩₹₽₺₪₫฿₦₴₡₲₵₸]/g, "")

    const grouped = (value, sep) => {
      const parts = value.replace(/^[+-]/, "").split(sep)
      return parts.length > 1 && /^[1-9]\d{0,2}$/.test(parts[0]) && parts.slice(1).every((part) => /^\d{3}$/.test(part))
    }
    const lastComma = s.lastIndexOf(",")
    const lastDot = s.lastIndexOf(".")
    if (lastComma !== -1 && lastDot !== -1) {
      const decimal = lastComma > lastDot ? "," : "."
      s = s.split(decimal === "," ? "." : ",").join("").replace(decimal, ".")
    } else if (lastComma !== -1) {
      const fraction = s.length - lastComma - 1
      s = !grouped(s, ",") && fraction >= 1 && fraction <= 3 ? s.replace(/,/g, ".") : s.replace(/,/g, "")
    } else if (lastDot !== -1 && (grouped(s, ".") || (s.match(/\./g) || []).length > 1)) {
      s = s.replace(/\./g, "")
    }

    const compact = s.match(/^([+-]?\d+\.?\d*|\d*\.\d+)([KMBTPG]B?|B)$/i)
    if (compact) {
      const base = Number(compact[1])
      if (Number.isNaN(base)) return null
      const suffix = compact[2].toUpperCase()
      if (suffix === "B") return Number.isInteger(base) && base < 1024 ? base : base * 1e9
      return base * (DATA_TABLE_MULTIPLIERS[suffix] ?? 1)
    }
    return /^[+-]?(?:\d+\.?\d*|\d*\.\d+)$/.test(s) ? Number(s) : null
  }
}
