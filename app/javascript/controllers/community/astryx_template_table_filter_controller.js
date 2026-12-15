// The service-jobs page's browser work; every row, control and panel is
// drawn on the server.
//
// Filters. One list of filters, in power search's shape ({ field,
// operator, value }), as the original keeps it: the chips write it (Upcoming
// a fixed "Scheduled is after now", Status, Customer and Technician an "is
// any of", Priority an "is", Quote a pair of bounds) and read it back, and
// the power search shows and edits the same list. The search box narrows
// the jobs too. The table hides the jobs left out (--filter); the result
// count, Clear all, the empty state and "All N jobs loaded" follow, and the
// loading bar shows for 450ms after each change, as the original's refetch
// stand-in does.
//
// The power search toggle swaps the filter row for the power search and
// back; while it is up its way back leads the view controls. The filter row
// folds the controls that do not fit behind "+N"; opening it moves the
// hidden controls into its panel, and closing it moves them back. A
// selection swaps the toolbar for the bulk bar. A press on a row, or Enter
// or Space on it, opens its details: in the end panel, or on a compact
// surface in a bottom sheet the details move into. View options change the
// density, the frozen edges and the grouping; saved views restore their
// filters and their view. The demo buttons stamp their toasts, one of each
// at a time.
//
// Adapted from Astryx's template-table-filter (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it, with the filter matching
// of packages/core/src/PowerSearch/usePowerSearchConfig.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const DATA = "data-astryx-template-table-filter"
const ITEM = '[data-slot="astryx-component-overflow-list-item"]'
const OPTION = '[data-slot="astryx-component-multi-selector-option"]'
const TOAST = "poetry--core--toast"
const DRAWER = "poetry--core--drawer"
const POPOVER = "poetry--core--popover"
const PRESSED = "poetry--core--pressed"
const SLIDER = "poetry--core--slider"
const SELECTOR = "community--astryx-component-selector"
const MULTI = "community--astryx-component-multi-selector"
const OVERFLOW = "community--astryx-component-overflow-list"
const POWER = "community--astryx-component-power-search"
// The original's compact surface: a narrow window, or a touch tablet.
const COMPACT = "(max-width: 768px), (max-width: 1024px) and (pointer: coarse) and (hover: none)"
// How long the loading bar stands in for a refetch.
const LOADING_MS = 450
// Controls inside a row that keep their own press.
const OWN_PRESS = "input, button, a, select, textarea, label"
// The many-of chips, each an "is any of" filter on its field.
const MANY = ["status", "customer", "technician"]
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
    views: Array,
    initial: Object,
    quoteMax: Number
  }

  /** Reads the rows, the filters and the view at load. */
  connect() {
    this.filters = this.#copy(this.initialValue.filters ?? [])
    this.query = ""
    this.layout = { ...this.initialValue.view }
    this.power = false
    this.views = false
    this.quoteShown = [0, this.quoteMaxValue]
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
    }
    this.compact = window.matchMedia(COMPACT)
    this.onSurface = () => this.#surface()
    this.compact.addEventListener("change", this.onSurface)
    this.onPanel = (event) => this.#fromPanel(event)
    for (const type of PANEL_EVENTS) document.addEventListener(type, this.onPanel, true)
    this.#surface()
    this.#writeMarks()
  }

  disconnect() {
    this.compact?.removeEventListener("change", this.onSurface)
    for (const type of PANEL_EVENTS) document.removeEventListener(type, this.onPanel, true)
    if (this.loading) clearTimeout(this.loading)
    this.#bringDetailsHome()
    this.#bringFiltersHome()
  }

  /** A Turbo morph put the server's markup back: the page is laid out again. */
  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => {
      if (!this.element.isConnected) return
      this.#writeMarks()
      this.#pins()
      this.#refresh({ search: true })
    })
  }

  // --- presses and keys ----------------------------------------------------------

  /**
   * A press in the block: a demo button's toast, Clear all, the empty
   * state's Power search, the details' close and history rows, a row.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const target = event.target
    if (!(target instanceof Element)) return

    const toast = target.closest(`[${DATA}-toast]`)
    if (toast) return this.#demo(toast)
    if (target.closest(`[${DATA}-clear-all]`)) return this.#clearAll()
    if (target.closest(`[${DATA}-power-open]`)) return this.#setPower(true)
    if (target.closest(`[${DATA}-close]`)) return this.#closeDetails({ refocus: true })
    const history = target.closest(`[${DATA}-open]`)
    if (history) return this.#open(history.getAttribute(`${DATA}-open`))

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
    this.query = String(event.detail?.value ?? "")
    this.#load()
    this.#refresh({ search: true })
  }

  /** A person changed the power search's filters: the chips follow. */
  queried(event) {
    if (!event.target.closest?.(`[${DATA}-power]`)) return
    const next = event.detail?.filters
    if (!Array.isArray(next)) return
    this.filters = this.#copy(next)
    this.#writeControls()
    this.#load()
    this.#refresh({ search: false })
  }

  /** A many-of selector, Priority or the quote range changed. */
  filtered(event) {
    this.#filterFrom(event)
  }

  /** A radio in the view options changed. */
  viewed(event) {
    this.#view(event)
  }

  /** A toggle in the block is about to flip: Upcoming, power search, a saved view, the saved views bar. */
  toggled(event) {
    this.#toggle(event)
  }

  /** The filter row's hidden set changed: the "+N" button's name follows, and an open "+N" panel shuts. */
  overflowed(event) {
    if (!(event.target instanceof Element) || event.target.id !== `${this.idValue}-filter-list`) return
    this.#closeMore()
    const trigger = this.#morePopover()?.querySelector('[data-slot="popover-trigger"]')
    if (trigger) this.#attribute(trigger, "aria-label", this.#plural(this.wordsValue.moreFilters, event.detail?.indexes?.length ?? 0))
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
    if (event.target.closest(`[${DATA}-quote-clear]`)) this.#chooseQuote([0, this.quoteMaxValue])
  }

  // --- reading the controls ----------------------------------------------------------

  /** A filter control's change: its field's filter, as the original's setFieldFilter writes it. */
  #filterFrom(event) {
    if (this.applying) return
    const field = event.target.closest?.(`[${DATA}-filter]`)?.getAttribute(`${DATA}-filter`)
    if (!field) return
    if (field === "priority") {
      const value = String(event.detail?.value ?? "")
      this.#setField("priority", value === "" ? [] : [{ field: "priority", operator: "is", value: { type: "enum", value } }])
    } else if (field === "quote") {
      const [low, high] = String(event.detail?.value ?? "").split("-").map(Number)
      const range = [Number.isFinite(low) ? low : 0, Number.isFinite(high) ? high : this.quoteMaxValue]
      this.quoteShown = range
      this.#setField("quoted", this.#bounds(range))
      this.#writeQuote()
    } else if (MANY.includes(field)) {
      const values = (event.detail?.value ?? []).map(String)
      this.#setField(field, values.length === 0 ? [] : [{ field, operator: "is_any_of", value: { type: "enum_list", value: values } }])
    } else {
      return
    }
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
    if (range.length === 2) this.#chooseQuote(range)
  }

  /**
   * A toggle about to flip (poetry:toggle:change fires first, with the
   * state it is entering): Upcoming, a power search toggle, the saved views
   * bar or a saved view.
   */
  #toggle(event) {
    const toggle = event.target
    if (this.applying || !(toggle instanceof Element)) return
    const pressed = event.detail?.pressed === true
    if (toggle.hasAttribute(`${DATA}-upcoming`)) {
      const preset = this.#upcoming()
      this.filters = this.filters.filter((filter) => filter.field !== preset.field)
      if (pressed) this.filters.push(preset)
      this.#changed()
    } else if (toggle.hasAttribute(`${DATA}-power-toggle`)) {
      // Each toggle keeps its look: the row's is off, the toolbar's on.
      event.preventDefault()
      this.#setPower(toggle.getAttribute(`${DATA}-power-toggle`) === "on", { focus: toggle.matches(":focus-visible") })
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
    const names = { density: "density", grouping: "grouping", sticky_start: "sticky_start", sticky_end: "sticky_end" }
    if (names[option]) this.#setLayout({ [names[option]]: value })
  }

  // --- the filters --------------------------------------------------------------------

  /** Upcoming's fixed filter: scheduled after the page's now. */
  #upcoming() {
    return { field: "scheduledOn", operator: "after", value: { type: "date_absolute", unixSeconds: this.nowValue } }
  }

  #upcomingOn() {
    const preset = this.#upcoming()
    return this.filters.some((filter) => filter.field === preset.field && filter.operator === preset.operator &&
      filter.value?.type === preset.value.type && Number(filter.value?.unixSeconds) === preset.value.unixSeconds)
  }

  /** A field's filters replaced (none to drop them), the rest kept in their order. */
  #setField(field, next) {
    this.filters = [...this.filters.filter((filter) => filter.field !== field), ...next]
  }

  /** The quote's bounds as the original writes them: a floor and a ceiling where the range is narrower. */
  #bounds([low, high]) {
    const bounds = []
    if (low > 0) bounds.push({ field: "quoted", operator: "greater_than_or_equal", value: { type: "integer", value: low } })
    if (high < this.quoteMaxValue) bounds.push({ field: "quoted", operator: "less_than_or_equal", value: { type: "integer", value: high } })
    return bounds
  }

  /** @returns {number[]} the quote range the filters hold */
  #quoteRange() {
    const bound = (operator, fallback) => {
      const found = this.filters.find((filter) => filter.field === "quoted" && filter.operator === operator)
      return found ? Number(found.value?.value) : fallback
    }
    return [bound("greater_than_or_equal", 0), bound("less_than_or_equal", this.quoteMaxValue)]
  }

  /** @returns {string[]} a many-of chip's values: its field's first filter, a single value read as a list */
  #manyValues(field) {
    const raw = this.filters.find((filter) => filter.field === field)?.value?.value
    return Array.isArray(raw) ? raw.map(String) : raw == null ? [] : [String(raw)]
  }

  /** A filter changed by hand: the active saved view lets go, the loading bar runs, the table follows. */
  #changed() {
    if (this.applying) return
    this.#markView(null)
    this.#writeMarks()
    this.#load()
    this.#refresh({ search: true })
  }

  #clearAll() {
    this.filters = []
    this.query = ""
    const search = this.element.querySelector(`[${DATA}-search] input`)
    if (search && search.value !== "") search.value = ""
    this.#markView(null)
    this.#writeControls()
    this.#load()
    this.#refresh({ search: true })
  }

  /** @returns {boolean} whether a job passes the search and every filter */
  #passes(job) {
    const query = this.query.trim().toLowerCase()
    if (query && ![job.summary, job.customer, job.id].some((text) => text.toLowerCase().includes(query))) return false
    return this.filters.every((filter) => this.#matches(job, filter))
  }

  /** One filter against a job, as the original's applyFilters reads it. */
  #matches(job, { field, operator, value }) {
    const own = job[field]
    switch (value?.type) {
      case "string": {
        if (typeof own !== "string") return false
        const text = own.toLowerCase()
        const target = String(value.value ?? "").toLowerCase()
        return {
          contains: () => text.includes(target), not_contains: () => !text.includes(target),
          starts_with: () => text.startsWith(target), not_starts_with: () => !text.startsWith(target),
          ends_with: () => text.endsWith(target), not_ends_with: () => !text.endsWith(target),
          is: () => text === target, is_not: () => text !== target
        }[operator]?.() ?? true
      }
      case "integer":
      case "float": {
        if (typeof own !== "number") return false
        const target = Number(value.value)
        return {
          equals: () => own === target, not_equals: () => own !== target,
          greater_than: () => own > target, less_than: () => own < target,
          greater_than_or_equal: () => own >= target, less_than_or_equal: () => own <= target
        }[operator]?.() ?? true
      }
      case "date_absolute":
        if (typeof own !== "number") return false
        if (operator === "before") return own < Number(value.unixSeconds)
        if (operator === "after") return own > Number(value.unixSeconds)
        return true
      case "date_range": {
        if (typeof own !== "number" || operator !== "between") return typeof own === "number"
        return own >= this.#rangePart(value.value?.start) && own <= this.#rangePart(value.value?.end)
      }
      case "enum":
        if (typeof own !== "string") return false
        if (operator === "is") return own === value.value
        if (operator === "is_not") return own !== value.value
        return true
      case "enum_list":
      case "string_list": {
        if (typeof own !== "string") return false
        const list = (value.value ?? []).map(String)
        if (operator === "is_any_of") return list.includes(own)
        if (operator === "is_none_of") return !list.includes(own)
        return true
      }
      default:
        return true
    }
  }

  /** A date range's end in seconds: now, an absolute moment, or a time back from now. */
  #rangePart(part) {
    const units = { second: 1, minute: 60, hour: 3600, day: 86400, week: 604800, month: 2592000, year: 31536000 }
    if (part?.type === "ABSOLUTE") return Number(part.unixSeconds)
    if (part?.type === "RELATIVE") return this.nowValue - Number(part.backValue) * (units[part.unit] ?? 0)
    return this.nowValue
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

  /**
   * The table shows the jobs that pass; the readout follows, and the power
   * search's tokens (unless the change came from it) and its count.
   *
   * @param {{ search: boolean }} options
   */
  #refresh({ search }) {
    const shown = []
    for (const { job } of this.jobs.values()) if (this.#passes(job)) shown.push(job.id)
    this.#table()?.dispatchEvent(new CustomEvent("command", { detail: { command: "--filter", value: shown } }))
    this.#readout(shown.length)
    this.#writeSearch(shown.length, search)
  }

  /** The count, Clear all, the empty state and the loaded line. */
  #readout(count) {
    const words = this.wordsValue
    const results = this.element.querySelector(`[${DATA}-results]`)
    if (results) this.#text(results, this.#plural(words.results, count))
    const clear = this.element.querySelector(`[${DATA}-clear]`)
    if (clear) clear.hidden = this.filters.length === 0 && this.query === ""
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

  /** The power search's filters and its result count, written through its seams. */
  #writeSearch(count, filters) {
    const search = this.#powerSearch()
    if (!search) return
    if (filters) this.#attribute(search, `data-${POWER}-value-value`, JSON.stringify(this.filters))
    this.#attribute(search, `data-${POWER}-result-count-value`, String(count))
  }

  // --- the chips read the filters -------------------------------------------------------

  /**
   * Sets every chip to the filters, as a person would, and marks the set
   * ones: a power search edit, a saved view or Clear all.
   */
  #writeControls() {
    this.applying = true
    try {
      const upcoming = this.#filterBox("upcoming")?.querySelector(`[${DATA}-upcoming]`)
      const on = this.#upcomingOn()
      if (upcoming && (upcoming.getAttribute("aria-pressed") === "true") !== on) {
        this.application.getControllerForElementAndIdentifier(upcoming, PRESSED)?.set(on)
      }
      for (const field of MANY) this.#setMany(field, this.#manyValues(field))
      const priority = this.#filterBox("priority")?.querySelector(`[data-controller~="${SELECTOR}"]`)
      const value = String(this.filters.find((filter) => filter.field === "priority")?.value?.value ?? "")
      if (priority) this.#attribute(priority, `data-${SELECTOR}-value-value`, value)
      const range = this.#quoteRange()
      if (range[0] !== this.quoteShown[0] || range[1] !== this.quoteShown[1]) this.#chooseQuote(range)
      this.quoteShown = range
      this.#writeQuote()
    } finally {
      this.applying = false
    }
    this.#writeMarks()
  }

  /** A many-of selector to a list: each row that differs is pressed, as a person would. */
  #setMany(field, values) {
    const selector = this.#filterBox(field)?.querySelector(`[data-controller~="${MULTI}"]`)
    const wanted = new Set(values)
    for (const row of selector?.querySelectorAll(OPTION) ?? []) {
      if ((row.getAttribute("aria-selected") === "true") !== wanted.has(row.dataset.value ?? "")) row.click()
    }
  }

  /** Each set filter's chip takes the filled look. */
  #writeMarks() {
    for (const field of MANY) this.#mark(field, this.#manyValues(field).length > 0)
    this.#mark("priority", this.filters.some((filter) => filter.field === "priority"))
    this.#mark("upcoming", this.#upcomingOn())
    const [low, high] = this.#quoteRange()
    this.#mark("quote", low > 0 || high < this.quoteMaxValue)
  }

  /** Marks a filter's box set or unset. */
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
  #chooseQuote([low, high]) {
    const panel = this.#quotePanel()
    if (!panel) return
    const text = this.#quoteLabel([low, high])
    panel.dispatchEvent(new CustomEvent("community--astryx-component-complex-selector:choose", {
      bubbles: true, detail: { value: `${low}-${high}`, label: "", value_content: text, close: false }
    }))
  }

  /**
   * The range where it shows: the slider, the panel's words, Clear, and
   * the trigger's placeholder for the whole range (a choice with no words
   * leaves the complex selector's last words up).
   */
  #writeQuote() {
    const range = this.quoteShown
    const set = range[0] > 0 || range[1] < this.quoteMaxValue
    const box = this.#filterBox("quote")
    const selector = box?.querySelector('[data-slot="astryx-component-complex-selector"]')
    if (selector && !set) {
      const text = selector.querySelector('[data-slot="astryx-component-complex-selector-text"]')
      if (text) this.#text(text, box.getAttribute(`${DATA}-placeholder`) ?? "")
      this.#attribute(selector, "data-placeholder", "")
    }
    const slider = this.#quotePanel()?.querySelector(`[data-controller~="${SLIDER}"]`)
    const value = JSON.stringify(range)
    if (slider && slider.getAttribute(`data-${SLIDER}-value-value`) !== value) slider.setAttribute(`data-${SLIDER}-value-value`, value)
    this.#writeQuoteText(range)
    const clear = this.#quotePanel()?.querySelector(`[${DATA}-quote-clear]`)
    if (clear && clear.disabled === set) clear.disabled = !set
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

  // --- power search and the saved views ---------------------------------------------------------

  /**
   * Power search up or down: the filter row and the power search swap, and
   * the toolbar's way back shows while it is up. Opening it hands it the
   * filters and the count; a saved views bar left open gives way to it.
   */
  #setPower(on, { focus = false } = {}) {
    if (on === this.power) return
    this.power = on
    if (on) this.#closeMore()
    this.#bars()
    if (on) this.#refresh({ search: true })
    if (!focus) return
    const other = this.element.querySelector(`[${DATA}-power-toggle="${on ? "off" : "on"}"]`)
    other?.focus()
  }

  /** The saved views bar opens in the filter row's place, and View options steps aside. */
  #showViews(open) {
    this.views = open
    if (open) {
      this.#closeMore()
      this.power = false
    }
    this.#bars()
  }

  /** Which bar shows: power search wins, then the saved views, then the filter row. */
  #bars() {
    const filters = this.element.querySelector(`[${DATA}-filters]`)
    const power = this.element.querySelector(`[${DATA}-power]`)
    const views = this.element.querySelector(`[${DATA}-views]`)
    const options = this.element.querySelector(`[${DATA}-view-options]`)
    const back = this.element.querySelector(`[${DATA}-power-end]`)
    if (filters) filters.hidden = this.power || this.views
    if (power) power.hidden = !this.power
    if (views) views.hidden = this.power || !this.views
    if (options) options.hidden = this.views
    if (back) back.hidden = !this.power
  }

  /**
   * A saved view: its filters and its view; null (All) clears the filters
   * and keeps the view as it is. Either way the filter chips show again.
   *
   * @param {string | null} id
   */
  #applyView(id) {
    const saved = id ? this.viewsValue.find((view) => view.id === id) : null
    this.filters = this.#copy(saved?.filters ?? [])
    this.power = false
    this.#bars()
    this.#writeControls()
    if (saved?.view) {
      this.#setLayout({ ...saved.view })
      // A saved view opens every section again.
      this.#command("--expand-groups")
    }
    this.#markView(saved?.id ?? null)
    this.#load()
    this.#refresh({ search: true })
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
    const table = this.#table()
    if (table) this.#attribute(table, "data-density", this.layout.density)
    this.#attribute(this.element, `${DATA}-density`, this.layout.density)
    this.#attribute(this.element, `${DATA}-grouping`, this.layout.grouping)
    this.#writeRadios()
    this.#pins()
    if (this.layout.grouping === before) return
    this.#command("--group-by", this.layout.grouping)
    this.#command("--expand-groups")
  }

  /** Sends the table a command. */
  #command(command, value = "") {
    this.#table()?.dispatchEvent(new CustomEvent("command", { detail: { command, value } }))
  }

  /** The view options' radios show the view. */
  #writeRadios() {
    for (const list of this.#options()) {
      const value = this.layout[list.getAttribute(`${DATA}-option`)]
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
   * The frozen edges in effect: none, one or two columns at either edge,
   * none on a compact surface, where the sticky radios say why. The table
   * pins every column a view can freeze; the stylesheet lets go of the
   * ones these leave free.
   */
  #pins() {
    const compact = this.compact?.matches ?? false
    const start = compact ? "none" : this.layout.sticky_start
    const end = compact ? "none" : this.layout.sticky_end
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
    this.#pins()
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
      .sort((a, b) => b.scheduledOn - a.scheduledOn)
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

  #powerSearch() {
    return this.element.querySelector(`[${DATA}-power] [data-controller~="${POWER}"]`)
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

  #copy(filters) {
    return JSON.parse(JSON.stringify(filters))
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

  #attribute(node, name, value) {
    if (value == null) {
      if (node.hasAttribute(name)) node.removeAttribute(name)
    } else if (node.getAttribute(name) !== value) {
      node.setAttribute(name, value)
    }
  }
}
