// The service-jobs page's browser work; every row, control and panel is
// drawn on the server.
//
// Filters. The search box, Upcoming, the Status, Customer and Technician
// many-of selectors, the Priority selector and the Quote range narrow the
// jobs together. A job the filters leave out waits in a holder outside the
// table, so the table's selection and select-all count only the rows it
// shows; a job coming back joins the table, which sorts again. The result
// count, Clear all, the empty state and "All N jobs loaded" follow, and the
// loading bar shows for 450ms after each change, as the original's refetch
// stand-in does. A many-of trigger reads "Scheduled, +3" and Priority's
// "Priority is Urgent", the original's formatted values.
//
// Grouping. The table sorts its rows (the sort is the table's own: a
// press, Shift for a tie-breaker); after each sort and each filter this
// puts every row under its section's heading row, the sections in their
// own order, each heading counting its rows. A press on a heading row (or
// its chevron) folds its section. View options change the density, the
// frozen columns and the grouping.
//
// The filter row folds the controls that do not fit behind "+N"; opening
// it moves the hidden controls into its panel, and closing it moves them
// back. A selection swaps the toolbar for the bulk bar. A press on a row,
// or Enter or Space on it, opens its details: in the end panel, or on a
// compact surface in a bottom sheet the details move into. Saved views
// restore their filters and their view. The demo buttons stamp their
// toasts, one of each at a time.
//
// Adapted from Astryx's template-table-filter (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it, with the Table's
// groupedRows and stickyColumns plugins from packages/core/src/Table/
// plugins at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-table-filter"
const ITEM = '[data-slot="astryx-component-overflow-list-item"]'
const OPTION = '[data-slot="astryx-component-multi-selector-option"]'
const OPTION_LABEL = '[data-slot="astryx-component-multi-selector-option-label"]'
const TOAST = "poetry--core--toast"
const DRAWER = "poetry--core--drawer"
const POPOVER = "poetry--core--popover"
const PRESSED = "poetry--core--pressed"
const SLIDER = "poetry--core--slider"
const SELECTOR = "community--astryx-component-selector"
const MULTI = "community--astryx-component-multi-selector"
const OVERFLOW = "community--astryx-component-overflow-list"
// The original's compact surface: a narrow window, or a touch tablet.
const COMPACT = "(max-width: 768px), (max-width: 1024px) and (pointer: coarse) and (hover: none)"
// How long the loading bar stands in for a refetch.
const LOADING_MS = 450
// Controls inside a row that keep their own press.
const OWN_PRESS = "input, button, a, select, textarea, label"
// What is heard from the popovers' panels, which Poetry moves to body. It
// is heard in the capture phase: Poetry carries its own events home from a
// moved panel as a copy whose target is the panel's home, not the control.
const PANEL_EVENTS = [
  "click",
  "community--astryx-component-radio-list:change",
  "community--astryx-component-multi-selector:change",
  "community--astryx-component-selector:change",
  "community--astryx-component-complex-selector:change",
  "poetry:slider:change",
  "poetry:slider:commit",
  "poetry:toggle:change"
]

export default class extends Controller {
  static values = {
    id: String,
    now: Number,
    words: Object,
    statuses: Object,
    priorities: Object,
    groupings: Object,
    views: Array,
    initial: Object,
    quoteMax: Number
  }

  /** Reads the rows and the filters at load, and lays the table out. */
  connect() {
    this.filters = this.#blankFilters()
    this.filters.status = [...(this.initialValue.statuses ?? [])]
    this.layout = { ...this.initialValue.view }
    this.folded = new Set()
    this.activeJob = null
    this.loading = null
    this.applying = false
    this.home = null
    this.moved = []
    this.jobs = new Map()
    this.byRow = new Map()
    for (const row of this.element.querySelectorAll(`tr[${DATA}-job]`)) {
      const job = JSON.parse(row.getAttribute(`${DATA}-job`))
      this.jobs.set(job.id, { row, job })
      this.byRow.set(row, job)
      // The load's sort led each priority with its section; the browser
      // sorts by the rank alone and keeps the sections itself.
      const cell = row.querySelector(':scope > td[data-column-key="priority"]')
      const rank = String(this.prioritiesValue[job.priority]?.rank ?? "")
      if (cell && cell.getAttribute("data-sort-value") !== rank) cell.setAttribute("data-sort-value", rank)
    }
    this.compact = window.matchMedia(COMPACT)
    this.onSurface = () => this.#surface()
    this.compact.addEventListener("change", this.onSurface)
    this.onPanel = (event) => this.#fromPanel(event)
    for (const type of PANEL_EVENTS) document.addEventListener(type, this.onPanel, true)
    this.frame = null
    if (typeof ResizeObserver !== "undefined") {
      this.resizes = new ResizeObserver(() => {
        if (this.frame != null) return
        this.frame = requestAnimationFrame(() => {
          this.frame = null
          this.#stick()
        })
      })
      const table = this.#table()
      if (table) this.resizes.observe(table)
    }
    this.#surface()
    this.#writeTriggers()
    this.#lay({ resort: false })
  }

  disconnect() {
    this.compact?.removeEventListener("change", this.onSurface)
    for (const type of PANEL_EVENTS) document.removeEventListener(type, this.onPanel, true)
    this.resizes?.disconnect()
    if (this.frame != null) cancelAnimationFrame(this.frame)
    if (this.loading) clearTimeout(this.loading)
    this.#bringDetailsHome()
    this.#bringFiltersHome()
  }

  /** A Turbo morph put the server's markup back: the page is laid out again. */
  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => {
      if (!this.element.isConnected) return
      this.#writeTriggers()
      this.#lay({ resort: true })
      this.#stick()
    })
  }

  // --- presses and keys ----------------------------------------------------------

  /**
   * A press in the block: a demo button's toast, Clear all, the details'
   * close and history rows, a section's heading, a row.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const target = event.target
    if (!(target instanceof Element)) return

    const toast = target.closest(`[${DATA}-toast]`)
    if (toast) return this.#demo(toast)
    if (target.closest(`[${DATA}-clear-all]`)) return this.#setFilters(this.#blankFilters())
    if (target.closest(`[${DATA}-close]`)) return this.#closeDetails({ refocus: true })
    const history = target.closest(`[${DATA}-open]`)
    if (history) return this.#open(history.getAttribute(`${DATA}-open`))

    const heading = target.closest(`tr[${DATA}-group]`)
    if (heading && this.element.contains(heading)) return this.#fold(heading)

    const row = target.closest(`tr[${DATA}-job]`)
    if (!row || !this.byRow.has(row)) return
    const control = target.closest(OWN_PRESS)
    if (control && row.contains(control)) return
    this.#open(this.byRow.get(row).id)
  }

  /**
   * Enter or Space on a focused row opens its details.
   *
   * @param {KeyboardEvent} event
   */
  key(event) {
    if (event.key !== "Enter" && event.key !== " ") return
    const row = event.target
    if (!(row instanceof Element) || !this.byRow.has(row)) return
    event.preventDefault()
    this.#open(this.byRow.get(row).id)
  }

  // --- the controls in the block ---------------------------------------------------

  /** The search box's text changed. */
  searched(event) {
    if (!event.target.closest?.(`[${DATA}-search]`)) return
    this.filters.query = String(event.detail?.value ?? "")
    this.#changed()
  }

  /** A many-of selector, Priority or the quote range changed. */
  filtered(event) {
    this.#filterFrom(event)
  }

  /** A radio in the view options changed. */
  viewed(event) {
    this.#view(event)
  }

  /** A toggle in the block is about to flip: Upcoming, a saved view, the saved views bar. */
  toggled(event) {
    this.#toggle(event)
  }

  /** The filter row's hidden set changed: the "+N" follows, and an open "+N" panel shuts. */
  overflowed(event) {
    if (!(event.target instanceof Element) || event.target.id !== `${this.idValue}-filter-list`) return
    this.#closeMore()
    this.#count(event.detail?.indexes?.length ?? 0)
  }

  /** The table's sort changed: the rows go back under their headings. */
  sorted(event) {
    if (event.target !== this.#table()) return
    this.#group()
  }

  /** The table's selection changed: the bulk bar replaces the toolbar while any row is chosen. */
  selected(event) {
    if (event.target !== this.#table()) return
    this.#bulk(event.detail?.count ?? 0)
  }

  /** The "+N" panel opened: the hidden controls move in. */
  opened(event) {
    // A nested panel's open, carried home by Poetry, names its origin in portalTarget.
    if (event.target !== this.#morePopover() || event.portalTarget) return
    const body = this.#moreBody()
    if (!body) return
    this.moved = []
    for (const item of this.element.querySelectorAll(`[id="${this.idValue}-filter-list"] > ${ITEM}`)) {
      const control = item.firstElementChild
      if (!item.hidden || !control) continue
      this.moved.push({ control, item })
      this.#move(body, control)
    }
  }

  /** The "+N" panel shut: the controls go back to their places in the row. */
  closed(event) {
    if (event.target !== this.#morePopover() || event.portalTarget) return
    this.#bringFiltersHome()
  }

  // --- the panels Poetry moved to body ----------------------------------------------

  /** An event from one of this block's panels, away from the block while open. */
  #fromPanel(event) {
    const target = event.target
    if (!(target instanceof Element) || this.element.contains(target)) return
    if (!target.closest(`[${DATA}-owner="${CSS.escape(this.idValue)}"]`)) return

    switch (event.type) {
      case "click": return this.#panelClick(event)
      case "community--astryx-component-radio-list:change": return this.#view(event)
      case "poetry:slider:change": return this.#slid(event)
      case "poetry:slider:commit": return this.#slideEnd(event)
      case "poetry:toggle:change": return this.#toggle(event)
      default: return this.#filterFrom(event)
    }
  }

  /** A press in a panel: a view section's rail button, or the quote's Clear. */
  #panelClick(event) {
    const section = event.target.closest(`[${DATA}-section-button]`)
    if (section) return this.#showSection(section)
    if (event.target.closest(`[${DATA}-quote-clear]`)) this.#commitQuote([0, this.quoteMaxValue])
  }

  // --- reading the controls ----------------------------------------------------------

  /** A filter control's change: its field's filter. */
  #filterFrom(event) {
    const field = event.target.closest?.(`[${DATA}-filter]`)?.getAttribute(`${DATA}-filter`)
    if (!field) return
    if (field === "priority") {
      this.filters.priority = String(event.detail?.value ?? "")
    } else if (field === "quote") {
      const [low, high] = String(event.detail?.value ?? "").split("-").map(Number)
      this.filters.quote = [Number.isFinite(low) ? low : 0, Number.isFinite(high) ? high : this.quoteMaxValue]
      this.#writeQuote()
    } else if (field in this.filters) {
      this.filters[field] = (event.detail?.value ?? []).map(String)
    }
    this.#writeTriggers()
    this.#changed()
  }

  /** A thumb moved: the panel's words follow the draft. */
  #slid(event) {
    if (!event.target.closest(`[${DATA}-quote-slider]`)) return
    const range = (event.detail?.value ?? []).map(Number)
    if (range.length === 2) this.#writeQuoteText(range)
  }

  /** A thumb was let go: the range commits, and the panel stays open. */
  #slideEnd(event) {
    if (!event.target.closest(`[${DATA}-quote-slider]`)) return
    const range = (event.detail?.value ?? []).map(Number)
    if (range.length === 2) this.#commitQuote(range)
  }

  /**
   * A toggle about to flip (poetry:toggle:change fires first, with the
   * state it is entering): Upcoming, the saved views bar or a saved view.
   */
  #toggle(event) {
    const toggle = event.target
    if (this.applying || !(toggle instanceof Element)) return
    const pressed = event.detail?.pressed === true
    if (toggle.hasAttribute(`${DATA}-upcoming`)) {
      this.filters.upcoming = pressed
      this.#mark("upcoming", pressed)
      this.#changed()
    } else if (toggle.hasAttribute(`${DATA}-views-toggle`)) {
      this.#showViews(pressed)
    } else if (toggle.hasAttribute(`${DATA}-view`)) {
      // Exactly one chip is pressed: this writes them all.
      event.preventDefault()
      this.#applyView(pressed ? toggle.getAttribute(`${DATA}-view`) || null : null)
    }
  }

  /** A view option's radio: density, frozen columns or grouping. */
  #view(event) {
    const option = event.target.closest?.(`[${DATA}-option]`)?.getAttribute(`${DATA}-option`)
    if (!option) return
    const value = String(event.detail?.value ?? "")
    const names = { density: "density", grouping: "grouping", sticky_start: "stickyStart", sticky_end: "stickyEnd" }
    if (names[option]) this.#setLayout({ [names[option]]: value })
  }

  // --- the filter state ------------------------------------------------------------------

  #blankFilters() {
    return { query: "", upcoming: false, status: [], customer: [], technician: [], priority: "", quote: [0, this.quoteMaxValue] }
  }

  /** A filter changed by hand: the active saved view lets go, the loading bar runs, the table follows. */
  #changed() {
    if (this.applying) return
    this.#markView(null)
    this.#load()
    this.#lay({ resort: true })
  }

  /** @returns {boolean} whether any filter or the search narrows the jobs */
  #narrowed() {
    const f = this.filters
    return f.query.trim() !== "" || f.upcoming || f.status.length > 0 || f.customer.length > 0 || f.technician.length > 0 ||
      f.priority !== "" || this.#quoteSet()
  }

  #quoteSet() {
    return this.filters.quote[0] > 0 || this.filters.quote[1] < this.quoteMaxValue
  }

  /** @returns {boolean} whether a job passes every filter */
  #passes(job) {
    const f = this.filters
    const query = f.query.trim().toLowerCase()
    if (query && ![job.summary, job.customer, job.id].some((text) => text.toLowerCase().includes(query))) return false
    if (f.upcoming && !(job.at > this.nowValue)) return false
    if (f.status.length > 0 && !f.status.includes(job.status)) return false
    if (f.customer.length > 0 && !f.customer.includes(job.customer)) return false
    if (f.technician.length > 0 && !f.technician.includes(job.technician)) return false
    if (f.priority !== "" && job.priority !== f.priority) return false
    if (f.quote[0] > 0 && job.quoted < f.quote[0]) return false
    if (f.quote[1] < this.quoteMaxValue && job.quoted > f.quote[1]) return false
    return true
  }

  /** The loading bar, for as long as the original's refetch stand-in. */
  #load() {
    const bar = this.element.querySelector(`[${DATA}-progress]`)
    if (!bar) return
    bar.hidden = false
    if (this.loading) clearTimeout(this.loading)
    this.loading = setTimeout(() => {
      this.loading = null
      bar.hidden = true
    }, LOADING_MS)
  }

  // --- laying the table out ---------------------------------------------------------------

  /**
   * Puts the jobs that pass the filters in the table and the rest in the
   * holder, has the table sort what joined, then groups.
   *
   * @param {{ resort: boolean }} options
   */
  #lay({ resort }) {
    const body = this.#body()
    const holder = this.#holder()
    if (!body || !holder) return

    let joined = false
    let count = 0
    for (const { row, job } of this.jobs.values()) {
      const pass = this.#passes(job)
      if (row.hidden) row.hidden = false
      if (pass) count += 1
      if (pass && row.parentElement !== body) {
        this.#move(body, row)
        joined = true
      } else if (!pass && row.parentElement !== holder) {
        this.#move(holder, row)
      }
    }
    if (joined && resort) this.#resort()
    this.#group()
    this.#readout(count)
  }

  /**
   * The rows in the table's order, each under its section's heading and
   * the sections in their own order; a folded section's rows hide. The
   * headings of other groupings and of empty sections wait in the holder.
   */
  #group() {
    const body = this.#body()
    const holder = this.#holder()
    if (!body || !holder) return

    const field = this.layout.grouping
    const sections = this.groupingsValue[field]
    const rows = [...body.rows].filter((row) => this.byRow.has(row))
    const headings = [...this.element.querySelectorAll(`tr[${DATA}-group]`)]
    const order = []
    const shown = new Set()
    if (!sections) {
      for (const row of rows) {
        if (row.hidden) row.hidden = false
        order.push(row)
      }
    } else {
      const buckets = new Map()
      for (const row of rows) {
        const section = this.byRow.get(row).groups?.[field] ?? ""
        if (!buckets.has(section)) buckets.set(section, [])
        buckets.get(section).push(row)
      }
      for (const section of [...sections, ...[...buckets.keys()].filter((key) => !sections.includes(key))]) {
        const members = buckets.get(section)
        if (!members) continue
        const heading = headings.find((each) => each.getAttribute(`${DATA}-group`) === field && each.getAttribute(`${DATA}-section`) === section)
        const folded = this.folded.has(`${field}:${section}`)
        if (heading) {
          shown.add(heading)
          this.#heading(heading, section, members.length, folded)
          order.push(heading)
        }
        for (const row of members) {
          if (row.hidden !== folded) row.hidden = folded
          order.push(row)
        }
      }
    }
    for (const heading of headings) if (!shown.has(heading) && heading.parentElement !== holder) this.#move(holder, heading)
    const current = [...body.rows]
    if (order.length === current.length && order.every((row, index) => row === current[index])) return
    for (const row of order) this.#move(body, row)
  }

  /** A section's heading: shown, its count, and its chevron's state and name. */
  #heading(heading, section, count, folded) {
    if (heading.hidden) heading.hidden = false
    this.#attribute(heading, `${DATA}-folded`, folded ? "" : null)
    const counter = heading.querySelector(`[${DATA}-count]`)
    if (counter) this.#text(counter, `(${count})`)
    const toggle = heading.querySelector(`[${DATA}-fold]`)
    if (!toggle) return
    this.#attribute(toggle, "aria-expanded", String(!folded))
    this.#attribute(toggle, "aria-label", this.#words(this.wordsValue[folded ? "expandGroup" : "collapseGroup"], { group: section }))
  }

  /** A press on a heading row folds or opens its section. */
  #fold(heading) {
    const key = `${heading.getAttribute(`${DATA}-group`)}:${heading.getAttribute(`${DATA}-section`)}`
    if (!this.folded.delete(key)) this.folded.add(key)
    this.#group()
  }

  /** The count, Clear all, the empty state and the loaded line. */
  #readout(count) {
    const words = this.wordsValue
    const results = this.element.querySelector(`[${DATA}-results]`)
    if (results) this.#text(results, this.#plural(words.results, count))
    const clear = this.element.querySelector(`[${DATA}-clear]`)
    if (clear) clear.hidden = !this.#narrowed()
    const region = this.element.querySelector(`[${DATA}-table]`)
    if (region) region.hidden = count === 0
    const empty = this.element.querySelector(`[${DATA}-empty]`)
    if (empty) empty.hidden = count !== 0
    const loaded = this.element.querySelector(`[${DATA}-loaded]`)
    if (loaded) {
      this.#text(loaded, this.#words(words.loaded, { count }))
      loaded.hidden = count === 0
    }
  }

  // --- the triggers' words ------------------------------------------------------------------

  /**
   * The original's formatted values: a many-of trigger reads its first
   * label and a count, Priority's the whole clause; each set filter takes
   * the filled look.
   */
  #writeTriggers() {
    for (const field of ["status", "customer", "technician"]) {
      const selector = this.#filterBox(field)?.querySelector(`[data-controller~="${MULTI}"]`)
      const text = selector?.querySelector(`[data-${MULTI}-target~="valueText"]`)
      const values = this.filters[field]
      if (text && values.length > 0) {
        const labels = values.map((value) => this.#labelOf(selector, value))
        this.#text(text, labels.length > 1 ? `${labels[0]}, +${labels.length - 1}` : labels[0])
      }
      this.#mark(field, values.length > 0)
    }
    const value = this.filters.priority
    const priority = this.#filterBox("priority")?.querySelector(`[id="${this.idValue}-priority-value"]`)
    if (priority && value) this.#text(priority, `Priority is ${this.prioritiesValue[value]?.label ?? value}`)
    this.#mark("priority", value !== "")
    this.#mark("upcoming", this.filters.upcoming)
    this.#mark("quote", this.#quoteSet())
  }

  #labelOf(selector, value) {
    const row = [...selector.querySelectorAll(OPTION)].find((each) => each.dataset.value === value)
    return row?.querySelector(OPTION_LABEL)?.textContent.trim() || value
  }

  /** Marks a filter's box set or unset, for the filled look. */
  #mark(field, set) {
    const box = this.#filterBox(field)
    if (box) this.#attribute(box, `${DATA}-set`, set ? "" : null)
  }

  // --- the quote range ----------------------------------------------------------------------

  /**
   * Commits a range through the complex selector as the original's
   * onChange does (its trigger's words, its hidden field, its change
   * event), leaving the panel open.
   */
  #commitQuote([low, high]) {
    const panel = this.#quotePanel()
    if (!panel) return
    panel.dispatchEvent(new CustomEvent("community--astryx-component-complex-selector:choose", {
      bubbles: true, detail: { value: `${low}-${high}`, label: this.#quoteLabel([low, high]) ?? "", close: false }
    }))
  }

  /**
   * The range where it shows: the slider, the panel's words, Clear, and
   * the trigger's placeholder for the whole range (the complex selector
   * keeps its last label when a choice has none).
   */
  #writeQuote() {
    const range = this.filters.quote
    const box = this.#filterBox("quote")
    const selector = box?.querySelector('[data-slot="astryx-component-complex-selector"]')
    if (selector && !this.#quoteSet()) {
      const text = selector.querySelector('[data-slot="astryx-component-complex-selector-text"]')
      if (text) this.#text(text, box.getAttribute(`${DATA}-placeholder`) ?? "")
      this.#attribute(selector, "data-placeholder", "")
    }
    const slider = this.#quotePanel()?.querySelector(`[data-controller~="${SLIDER}"]`)
    const value = JSON.stringify(range)
    if (slider && slider.getAttribute(`data-${SLIDER}-value-value`) !== value) slider.setAttribute(`data-${SLIDER}-value-value`, value)
    this.#writeQuoteText(range)
    const clear = this.#quotePanel()?.querySelector(`[${DATA}-quote-clear]`)
    if (clear && clear.disabled === this.#quoteSet()) clear.disabled = !this.#quoteSet()
  }

  #writeQuoteText([low, high]) {
    const text = this.#quotePanel()?.querySelector(`[${DATA}-quote-text]`)
    if (text) this.#text(text, `${this.#money(low)} – ${this.#money(high)}`)
  }

  /** The trigger's words for a range, or null for the whole range (the placeholder). */
  #quoteLabel([low, high]) {
    const words = this.wordsValue
    const max = this.quoteMaxValue
    if (low > 0 && high < max) return this.#words(words.quoteBetween, { low: this.#money(low), high: this.#money(high) })
    if (low > 0) return this.#words(words.quoteOver, { low: this.#money(low) })
    if (high < max) return this.#words(words.quoteUnder, { high: this.#money(high) })
    return null
  }

  /** @returns {Element | null} the quote's panel content, at home or moved to body */
  #quotePanel() {
    return document.querySelector(`[${DATA}-quote="${CSS.escape(this.idValue)}"]`)
  }

  // --- Clear all and the saved views ---------------------------------------------------------

  /**
   * Sets every filter control to a set of filters, as a person would, and
   * lays the table out once.
   *
   * @param {Object} next - the filters
   */
  #setFilters(next) {
    this.applying = true
    try {
      const search = this.element.querySelector(`[${DATA}-search] input`)
      if (search && search.value !== next.query) search.value = next.query
      this.filters.query = next.query

      const upcoming = this.#filterBox("upcoming")?.querySelector(`[${DATA}-upcoming]`)
      if (upcoming && (upcoming.getAttribute("aria-pressed") === "true") !== next.upcoming) {
        this.application.getControllerForElementAndIdentifier(upcoming, PRESSED)?.set(next.upcoming)
      }
      this.filters.upcoming = next.upcoming

      for (const field of ["status", "customer", "technician"]) this.#setMany(field, next[field])

      const priority = this.#filterBox("priority")?.querySelector(`[data-controller~="${SELECTOR}"]`)
      if (priority) priority.setAttribute(`data-${SELECTOR}-value-value`, next.priority)
      this.filters.priority = next.priority

      const [low, high] = next.quote
      if (low !== this.filters.quote[0] || high !== this.filters.quote[1]) this.#commitQuote([low, high])
      this.filters.quote = [low, high]
      this.#writeQuote()
    } finally {
      this.applying = false
    }
    this.#writeTriggers()
    this.#load()
    this.#lay({ resort: true })
  }

  /** A many-of selector to a list: each row that differs is pressed, as a person would. */
  #setMany(field, values) {
    const selector = this.#filterBox(field)?.querySelector(`[data-controller~="${MULTI}"]`)
    const wanted = new Set(values.map(String))
    for (const row of selector?.querySelectorAll(OPTION) ?? []) {
      if ((row.getAttribute("aria-selected") === "true") !== wanted.has(row.dataset.value ?? "")) row.click()
    }
    this.filters[field] = [...wanted]
  }

  /** The saved views bar opens in the filter row's place, and View options steps aside. */
  #showViews(open) {
    if (open) this.#closeMore()
    const filters = this.element.querySelector(`[${DATA}-filters]`)
    const views = this.element.querySelector(`[${DATA}-views]`)
    const options = this.element.querySelector(`[${DATA}-view-options]`)
    if (filters) filters.hidden = open
    if (views) views.hidden = !open
    if (options) options.hidden = open
  }

  /**
   * A saved view: its filters and its view; null (All) clears the filters
   * and keeps the view as it is.
   *
   * @param {string | null} id
   */
  #applyView(id) {
    const saved = id ? this.viewsValue.find((view) => view.id === id) : null
    const filters = this.#blankFilters()
    for (const [field, value] of Object.entries(saved?.filters ?? {})) {
      if (field === "quote") filters.quote = [value[0] ?? 0, value[1] ?? this.quoteMaxValue]
      else filters[field] = value
    }
    this.#setFilters(filters)
    if (saved?.view) {
      const view = saved.view
      this.#setLayout({ density: view.density, stickyStart: view.sticky_start, stickyEnd: view.sticky_end, grouping: view.grouping })
      this.folded.clear()
      this.#group()
    }
    this.#markView(saved?.id ?? null)
  }

  /** Presses the active saved view's chip (All for none) and lets the others go. */
  #markView(id) {
    this.applying = true
    try {
      for (const chip of this.element.querySelectorAll(`[${DATA}-view]`)) {
        const on = (chip.getAttribute(`${DATA}-view`) || null) === id
        if ((chip.getAttribute("aria-pressed") === "true") !== on) this.application.getControllerForElementAndIdentifier(chip, PRESSED)?.set(on)
      }
    } finally {
      this.applying = false
    }
  }

  // --- the view --------------------------------------------------------------------------

  /**
   * Density, frozen columns and grouping. A change lets the active saved
   * view go (a saved view presses its chip after); a new grouping opens
   * every section again.
   *
   * @param {Object} patch
   */
  #setLayout(patch) {
    const before = this.layout.grouping
    Object.assign(this.layout, patch)
    this.#markView(null)
    if (this.layout.grouping !== before) this.folded.clear()
    const table = this.#table()
    if (table) this.#attribute(table, "data-density", this.layout.density)
    this.#attribute(this.element, `${DATA}-density`, this.layout.density)
    this.#attribute(this.element, `${DATA}-grouping`, this.layout.grouping)
    this.#writeRadios()
    this.#stick()
    // The rows stand in the last grouping's order: the table sorts them
    // whole again before they go under the new headings.
    if (this.layout.grouping !== before) this.#resort()
    this.#group()
  }

  /** The table puts its rows in its sort's order again (its own order with none). */
  #resort() {
    this.#table()?.dispatchEvent(new CustomEvent("command", { detail: { command: "--resort" } }))
  }

  /** The view options' radios show the view. */
  #writeRadios() {
    const values = { density: this.layout.density, sticky_start: this.layout.stickyStart, sticky_end: this.layout.stickyEnd, grouping: this.layout.grouping }
    for (const list of this.#options()) {
      const value = values[list.getAttribute(`${DATA}-option`)]
      for (const radio of list.querySelectorAll('input[type="radio"]')) {
        if (radio.checked !== (radio.value === value)) radio.checked = radio.value === value
      }
    }
  }

  /** @returns {Element[]} the view options' radio lists, at home or moved to body */
  #options() {
    const view = document.querySelector(`[${DATA}-view-body="${CSS.escape(this.idValue)}"]`)
    return [...(view?.querySelectorAll(`[${DATA}-option]`) ?? [])]
  }

  /** A view options rail button: its section shows under its title. */
  #showSection(button) {
    const section = button.getAttribute(`${DATA}-section-button`)
    const view = button.closest(`[${DATA}-view-body]`)
    if (!view) return
    for (const each of view.querySelectorAll(`[${DATA}-section-button]`)) this.#attribute(each, "aria-current", each === button ? "true" : null)
    for (const pane of view.querySelectorAll(`[${DATA}-pane]`)) pane.hidden = pane.getAttribute(`${DATA}-pane`) !== section
    const title = view.querySelector(`[${DATA}-section-heading]`)
    if (title) this.#text(title, button.getAttribute(`${DATA}-section-title`) ?? "")
  }

  /**
   * The frozen edges: the first column (with the boxes) or the first two,
   * the last or the last two, stick while the table scrolls sideways, each
   * at the width of those before it. A compact surface freezes nothing,
   * and the sticky radios say why.
   */
  #stick() {
    const compact = this.compact?.matches ?? false
    const start = compact ? "none" : this.layout.stickyStart
    const end = compact ? "none" : this.layout.stickyEnd
    this.#attribute(this.element, `${DATA}-sticky-start`, start)
    this.#attribute(this.element, `${DATA}-sticky-end`, end)
    for (const list of this.#options()) {
      const option = list.getAttribute(`${DATA}-option`)
      if (!option.startsWith("sticky")) continue
      for (const radio of list.querySelectorAll('input[type="radio"]')) {
        if (radio.disabled !== compact) radio.disabled = compact
        const value = option === "sticky_start" ? start : end
        if (radio.checked !== (radio.value === value)) radio.checked = radio.value === value
      }
    }
    const note = document.querySelector(`[${DATA}-sticky-note="${CSS.escape(this.idValue)}"]`)
    if (note) note.hidden = !compact

    const table = this.#table()
    const heads = [...(table?.querySelectorAll(":scope > [data-slot='table-container'] > table > thead > tr > th") ?? [])]
    if (!table || heads.length === 0) return
    const starts = { one: 2, two: 3 }[start] ?? 0
    const ends = { one: 1, two: 2 }[end] ?? 0
    let offset = 0
    for (let index = 0; index < starts; index += 1) {
      this.#property(table, `--astryx-template-table-filter-start-${index}`, `${Math.round(offset)}px`)
      offset += heads[index]?.getBoundingClientRect().width ?? 0
    }
    offset = 0
    for (let index = 0; index < ends; index += 1) {
      this.#property(table, `--astryx-template-table-filter-end-${index}`, `${Math.round(offset)}px`)
      offset += heads[heads.length - 1 - index]?.getBoundingClientRect().width ?? 0
    }
  }

  // --- the compact surface ------------------------------------------------------------------

  /**
   * The original's compact surface: the filter row folds every control
   * behind "+N", nothing freezes, and open details move to the sheet.
   */
  #surface() {
    const compact = this.compact.matches
    const list = this.element.querySelector(`[id="${this.idValue}-filter-list"]`)
    if (list) this.#attribute(list, `data-${OVERFLOW}-min-visible-value`, compact ? "0" : "1")
    this.#stick()
    if (this.activeJob) this.#open(this.activeJob)
  }

  // --- the "+N" panel --------------------------------------------------------------------

  #bringFiltersHome() {
    for (const { control, item } of this.moved ?? []) if (control.parentElement !== item) this.#move(item, control)
    this.moved = []
  }

  #closeMore() {
    const popover = this.#morePopover()
    if (popover) this.application.getControllerForElementAndIdentifier(popover, POPOVER)?.close()
  }

  /** The "+N": drawn from an attribute, so the row's words are the same at every width; the button's name says it. */
  #count(hidden) {
    const popover = this.#morePopover()
    const count = popover?.querySelector(`[${DATA}-more-count]`)
    if (count) this.#attribute(count, `${DATA}-more-count`, `+${hidden}`)
    const trigger = popover?.querySelector('[data-slot="popover-trigger"]')
    if (trigger) this.#attribute(trigger, "aria-label", this.#plural(this.wordsValue.moreFilters, hidden))
  }

  // --- the selection ----------------------------------------------------------------------

  /** The bulk bar shows while any row is chosen, in the toolbar's place. */
  #bulk(count) {
    if (count > 0) this.#closeMore()
    const toolbar = this.element.querySelector(`[${DATA}-toolbar]`)
    const bulk = this.element.querySelector(`[${DATA}-bulk]`)
    if (toolbar) toolbar.hidden = count > 0
    if (bulk) bulk.hidden = count === 0
    const text = this.element.querySelector(`[${DATA}-selected]`)
    if (text) this.#text(text, this.#plural(this.wordsValue.selected, count))
  }

  /** @returns {string[]} the chosen jobs' ids, in the table's order */
  #chosen() {
    return [...(this.#body()?.rows ?? [])].filter((row) => row.getAttribute("aria-selected") === "true").map((row) => this.byRow.get(row)?.id).filter(Boolean)
  }

  // --- the details --------------------------------------------------------------------------

  /**
   * Opens a job's details: its row is current, the panel is written and
   * shown, or on a compact surface the details move into the sheet.
   *
   * @param {string} id
   */
  #open(id) {
    const entry = this.jobs.get(id)
    if (!entry) return
    this.activeJob = id
    for (const { row } of this.jobs.values()) this.#attribute(row, "aria-current", row === entry.row ? "true" : null)
    this.#writeDetails(entry.job)

    const panel = this.element.querySelector(`[${DATA}-panel]`)
    const handle = this.element.querySelector(`[${DATA}-handle]`)
    const compact = this.compact.matches
    if (panel) panel.hidden = compact
    if (handle) handle.hidden = compact
    if (compact) this.#openSheet()
    else {
      if (this.#sheetOpen()) this.#sheet()?.close()
      this.#bringDetailsHome()
    }
  }

  /** Writes a job into the details: its status, priority, words, fields and the site's other visits. */
  #writeDetails(job) {
    const detail = this.#detail()
    if (!detail) return
    for (const badge of detail.querySelectorAll(`[${DATA}-detail-status]`)) badge.hidden = badge.getAttribute(`${DATA}-detail-status`) !== job.status
    for (const dot of detail.querySelectorAll(`[${DATA}-detail-priority]`)) dot.hidden = dot.getAttribute(`${DATA}-detail-priority`) !== job.priority
    const priority = this.prioritiesValue[job.priority]?.label ?? job.priority
    const line = detail.querySelector(`[${DATA}-detail-line]`)
    if (line) this.#text(line, `${priority} · ${job.id}`)
    const summary = detail.querySelector(`[${DATA}-detail-summary]`)
    if (summary) this.#text(summary, job.summary)
    const next = detail.querySelector(`[${DATA}-detail-next]`)
    if (next) this.#text(next, this.statusesValue[job.status]?.next ?? "")
    for (const field of detail.querySelectorAll(`[${DATA}-detail-field]`)) this.#text(field, String(job[field.getAttribute(`${DATA}-detail-field`)] ?? ""))
    this.#writeHistory(detail, job)
  }

  /**
   * The site's other visits, newest first: each a copy of its status's
   * server-drawn row, its words, its description's id and the job it opens
   * written in.
   */
  #writeHistory(detail, job) {
    const list = detail.querySelector(`[${DATA}-history]`)
    if (!list) return
    const visits = [...this.jobs.values()].map((entry) => entry.job)
      .filter((other) => other.customer === job.customer && other.id !== job.id)
      .sort((a, b) => b.at - a.at)
    const rows = []
    for (const visit of visits) {
      const template = detail.querySelector(`template[${DATA}-visit="${CSS.escape(visit.status)}"]`)
      const row = template?.content.firstElementChild?.cloneNode(true)
      if (!row) continue
      const label = row.querySelector('[data-slot="astryx-component-item-label"]')
      if (label) label.textContent = visit.summary
      const description = row.querySelector('[data-slot="astryx-component-item-description"]')
      const id = `${this.idValue}-visit-${visit.id}`
      if (description) {
        description.textContent = `${visit.day} · ${visit.technician}`
        description.id = id
      }
      const button = row.querySelector('[data-slot="astryx-component-item-action"]')
      if (button) {
        button.setAttribute(`${DATA}-open`, visit.id)
        if (description) button.setAttribute("aria-describedby", id)
      }
      rows.push(row)
    }
    list.replaceChildren(...rows)
    const empty = detail.querySelector(`[${DATA}-history-empty]`)
    if (empty) empty.hidden = rows.length > 0
  }

  /** Shuts the details: no row is current, and focus can go back to the row. */
  #closeDetails({ refocus = false } = {}) {
    const id = this.activeJob
    this.activeJob = null
    for (const { row } of this.jobs.values()) this.#attribute(row, "aria-current", null)
    const panel = this.element.querySelector(`[${DATA}-panel]`)
    const handle = this.element.querySelector(`[${DATA}-handle]`)
    if (panel) panel.hidden = true
    if (handle) handle.hidden = true
    if (this.#sheetOpen()) this.#sheet()?.close()
    this.#bringDetailsHome()
    if (refocus && id) this.jobs.get(id)?.row.focus()
  }

  #openSheet() {
    const home = this.element.querySelector(`[${DATA}-sheet-home]`)
    const detail = this.#detail()
    if (home && detail && detail.parentElement !== home) {
      this.home ??= detail.parentElement
      this.#move(home, detail)
    }
    const dialog = this.element.querySelector(`[id="${this.idValue}-sheet"] dialog`)
    if (dialog && !this.sheetHeard) {
      // The sheet shut (a swipe, the scrim, Escape): the details go home.
      dialog.addEventListener("close", () => {
        if (this.compact.matches && this.activeJob) this.#closeDetails()
        else this.#bringDetailsHome()
      })
      this.sheetHeard = true
    }
    if (!this.#sheetOpen()) this.#sheet()?.open()
  }

  #bringDetailsHome() {
    const detail = this.#detail()
    if (this.home && detail && detail.parentElement !== this.home) this.#move(this.home, detail)
  }

  #sheet() {
    const root = this.element.querySelector(`[id="${this.idValue}-sheet"]`)
    return root ? this.application.getControllerForElementAndIdentifier(root, DRAWER) : null
  }

  #sheetOpen() {
    return Boolean(this.element.querySelector(`[id="${this.idValue}-sheet"] dialog`)?.open)
  }

  // --- toasts ----------------------------------------------------------------------------

  /** A demo button: its toast, naming the open job or the chosen jobs. */
  #demo(button) {
    const kind = button.getAttribute(`${DATA}-toast`)
    const job = this.activeJob ? this.jobs.get(this.activeJob)?.job : null
    switch (kind) {
      case "newJob": return this.#toast("newJob", {}, "new-job")
      case "assign":
      case "reschedule":
      case "cancel": return this.#toast(kind, { ids: this.#chosen().join(", ") }, `bulk-${kind}`)
      case "next": return job && this.#toast("next", { action: this.statusesValue[job.status]?.next ?? "", id: job.id }, `next-${job.id}`)
      case "edit": return job && this.#toast("edit", { id: job.id }, `edit-${job.id}`)
    }
  }

  /**
   * Stamps a toast with its words; one of each kind at a time, a second
   * replacing the first, as the original's uniqueID does.
   */
  #toast(kind, fills, unique) {
    const template = document.getElementById(`${this.idValue}-toast-${kind}`)
    const words = this.wordsValue.toasts?.[kind]
    if (!template || words == null) return

    const name = `${this.idValue}-${unique}`
    for (const text of template.content.querySelectorAll(`[${DATA}-toast-text]`)) text.textContent = this.#words(words, fills)
    for (const toast of template.content.querySelectorAll(`[${DATA}-toast-key]`)) toast.setAttribute(`${DATA}-toast-key`, name)
    document.querySelectorAll(`[${DATA}-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }

  // --- helpers ----------------------------------------------------------------------------

  #table() {
    return this.element.querySelector(`[id="${this.idValue}-table"]`)
  }

  #body() {
    return this.#table()?.querySelector(":scope > [data-slot='table-container'] > table")?.tBodies[0] ?? null
  }

  #holder() {
    return this.element.querySelector(`[${DATA}-holder]`)
  }

  #detail() {
    return document.querySelector(`[${DATA}-detail="${CSS.escape(this.idValue)}"]`)
  }

  #morePopover() {
    return this.element.querySelector(`[${DATA}-more]`)
  }

  #moreBody() {
    return document.querySelector(`[${DATA}-more-body="${CSS.escape(this.idValue)}"]`)
  }

  /** A filter's box, in the row or moved into the "+N" panel. */
  #filterBox(field) {
    const selector = `[${DATA}-filter="${field}"]`
    return this.element.querySelector(`[id="${this.idValue}-filter-list"] ${selector}`) ?? this.#moreBody()?.querySelector(selector) ?? null
  }

  /** Moves a node to the end of a parent, keeping its state where the browser can. */
  #move(parent, node) {
    if (typeof parent.moveBefore === "function" && node.isConnected && parent.isConnected) parent.moveBefore(node, null)
    else parent.append(node)
  }

  #money(amount) {
    return `$${Number(amount).toLocaleString("en-US")}`
  }

  #plural(set, count) {
    return this.#words(set?.[count === 1 ? "one" : "other"], { count })
  }

  #words(words, fills) {
    return String(words ?? "").replace(/%\{(\w+)\}/g, (match, name) => (name in fills ? String(fills[name]) : match))
  }

  #text(node, text) {
    if (node.textContent !== text) node.textContent = text
  }

  #property(node, name, value) {
    if (node.style.getPropertyValue(name) !== value) node.style.setProperty(name, value)
  }

  #attribute(node, name, value) {
    if (value == null) {
      if (node.hasAttribute(name)) node.removeAttribute(name)
    } else if (node.getAttribute(name) !== value) {
      node.setAttribute(name, value)
    }
  }
}
