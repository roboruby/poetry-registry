// Pagination: the server renders the controls at the current page; this
// controller keeps what the original's Pagination keeps in the browser.
//
// - Without path: the controls are buttons. A press on previous, next,
//   first, last or a page number moves the page here, redraws the row
//   (the page numbers' window, the ellipses, the count or "Page 5 of 10"
//   text, the dots, the page box) and dispatches
//   community--astryx-component-pagination:change with { page }; the move
//   is announced politely ("Page 5 of 10"). A page size choice dispatches
//   :page-size-change with { pageSize }, then the change to page 1.
// - With path: the controls are links and the browser follows them; a
//   click dispatches the change event first. A dot, the page box and the
//   page size go to their page's address, from the address template and
//   the page size addresses the server wrote.
// - The dots are one radio group with one Tab stop: ArrowLeft and
//   ArrowRight (mirrored right to left), Home and End move the focus round
//   the dots, and the page follows the focus. A press does not focus a
//   dot before its release; the click does.
// - A control that cannot be used is aria-disabled and keeps its focus: its
//   press is refused and its tooltip stays shut.
//
// A host sets the page by writing the page value
// (data-community--astryx-component-pagination-page-value="3"), and the
// page size by the page size value; neither dispatches anything.
//
// Adapted from Astryx's Pagination (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/Pagination/Pagination.tsx at v0.7.22: pageRange is
// its generatePageRange, and the dots' keys are its list focus's.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { acquire, announce, release } from "@poetry/controllers/helpers/announce"
import { directionOf } from "@poetry/controllers/helpers/direction"

// The marker for an elided run of pages in pageRange.
const GAP = "gap"
// The page the server wrote into the address template.
const MARK = "987654321"
const NUMBER_INPUT = "community--astryx-component-number-input"
const TRIGGER = '[data-slot="tooltip-trigger"]'
const ROOT_SLOT = "astryx-component-pagination"

/**
 * The pages to show around `current`, with GAP where a run of pages is
 * elided: first and last always, `siblings` pages each side of the current
 * one, and 5 + 2 * siblings entries whenever the pages do not all fit.
 *
 * @param {number} current
 * @param {number} total
 * @param {number} siblings
 * @returns {Array<number | string>}
 */
export function pageRange(current, total, siblings) {
  const slots = 5 + 2 * siblings
  const run = (from, to) => Array.from({ length: Math.max(to - from + 1, 0) }, (_, index) => from + index)
  if (total <= slots) return run(1, total)

  const left = Math.max(current - siblings, 1)
  const right = Math.min(current + siblings, total)
  const leftGap = left > 2
  const rightGap = right < total - 1
  const edge = 3 + 2 * siblings

  if (!leftGap && rightGap) return [ ...run(1, edge), GAP, total ]
  if (leftGap && !rightGap) return [ 1, GAP, ...run(total - edge + 1, total) ]
  return [ 1, GAP, ...run(left, right), GAP, total ]
}

export default class extends Controller {
  static values = {
    page: { type: Number, default: 1 },
    totalPages: Number,
    totalItems: Number,
    pageSize: { type: Number, default: 10 },
    more: Boolean,
    siblingCount: { type: Number, default: 1 },
    step: { type: Number, default: 1 },
    variant: { type: String, default: "pages" },
    disabled: Boolean,
    links: Boolean,
    pageUrl: String,
    sizeUrls: Object,
    words: Object,
    locale: String
  }

  #booted = false
  #page = 1
  #pageSize = 10

  /** Reads the server's page, holds disabled tooltips shut, and joins the shared live region. */
  connect() {
    this.#page = this.pageValue
    this.#pageSize = this.pageSizeValue
    acquire()
    const scope = scopeOf(this)
    scope.defer(() => release())
    for (const type of [ "pointermove", "focus" ]) {
      scope.listen(this.element, type, (event) => this.#quiet(event), { capture: true })
    }
    this.#booted = true
  }

  /** Leaves the live region and drops the listeners. */
  disconnect() {
    this.#booted = false
    teardown(this)
  }

  /** A host wrote the page: the controls show it, and nothing is dispatched. */
  pageValueChanged(value) {
    if (!this.#booted || value === this.#page) return

    this.#page = value
    this.#render()
  }

  /** A host wrote the page size: the controls count with it. */
  pageSizeValueChanged(value) {
    if (!this.#booted || value === this.#pageSize) return

    this.#pageSize = value
    this.#render()
  }

  /**
   * A morph put the server's attributes back: the controls show the page
   * the values now hold.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target !== this.element) return

    this.#page = this.pageValue
    this.#pageSize = this.pageSizeValue
    this.#render()
  }

  /**
   * A click on a control: a dot takes the focus (the page follows it), a
   * disabled control refuses, a link is followed with the change
   * dispatched, and a button moves the page.
   *
   * @param {MouseEvent} event
   */
  press(event) {
    const control = this.#control(event.target)
    if (!control) return

    const kind = control.dataset.control
    if (kind === "dot") {
      control.focus({ focusVisible: false })
      return
    }
    if (this.#refused(control)) {
      event.preventDefault()
      return
    }
    const page = Number(control.dataset.page)
    if (!Number.isFinite(page)) return

    if (control.hasAttribute("href")) {
      if (this.#navigatesHere(event, control)) this.dispatch("change", { detail: { page } })
      return
    }
    this.#go(page, control)
  }

  /**
   * A press on a dot does not focus it before the release, so sliding off
   * chooses nothing.
   *
   * @param {MouseEvent} event
   */
  hold(event) {
    if (this.#control(event.target)?.dataset.control === "dot") event.preventDefault()
  }

  /**
   * The dots' keys: ArrowLeft and ArrowRight (mirrored right to left), Home
   * and End move the focus round the shown dots, skipping disabled ones.
   *
   * @param {KeyboardEvent} event
   */
  key(event) {
    const dot = this.#control(event.target)
    if (dot?.dataset.control !== "dot" || event.altKey || event.ctrlKey || event.metaKey) return

    const dots = this.#dots().filter((each) => !each.hidden && each.getAttribute("aria-disabled") !== "true")
    if (dots.length === 0) {
      if ([ "ArrowLeft", "ArrowRight", "Home", "End" ].includes(event.key)) event.preventDefault()
      return
    }
    const rtl = directionOf(this.element) === "rtl"
    const at = dots.indexOf(dot)
    let next = null
    if (event.key === "Home") next = dots[0]
    else if (event.key === "End") next = dots[dots.length - 1]
    else if (event.key === "ArrowRight" || event.key === "ArrowLeft") {
      const forward = (event.key === "ArrowRight") !== rtl
      const from = at === -1 ? (forward ? -1 : dots.length) : at
      next = dots[(from + (forward ? 1 : -1) + dots.length) % dots.length]
    }
    if (!next) return

    event.preventDefault()
    next.focus()
  }

  /**
   * Focus on a dot: it becomes the group's Tab stop, and the page follows
   * it unless the pagination is disabled.
   *
   * @param {FocusEvent} event
   */
  follow(event) {
    const dot = this.#control(event.target)
    if (dot?.dataset.control !== "dot") return

    for (const each of this.#dots()) each.tabIndex = each === dot ? 0 : -1
    if (this.disabledValue) return

    const page = Number(dot.dataset.page)
    if (!Number.isFinite(page) || page === this.#page) return

    if (this.linksValue && this.hasPageUrlValue) {
      this.dispatch("change", { detail: { page } })
      this.#visit(this.pageUrlValue.replace(MARK, String(page)))
      return
    }
    this.#go(page, dot)
  }

  /**
   * The page box committed a number, already held between 1 and the last
   * page.
   *
   * @param {CustomEvent} event
   */
  commit(event) {
    if (!this.#owns(event.target)) return

    const page = event.detail?.value
    if (this.disabledValue || typeof page !== "number" || page === this.#page) return

    if (this.linksValue && this.hasPageUrlValue) {
      this.dispatch("change", { detail: { page } })
      this.#visit(this.pageUrlValue.replace(MARK, String(page)))
      return
    }
    this.#go(page, null)
  }

  /**
   * A page size was chosen: :page-size-change, then page 1.
   *
   * @param {CustomEvent} event
   */
  resize(event) {
    if (!this.#owns(event.target) || this.disabledValue) return

    const size = Math.max(1, Math.floor(Number(event.detail?.value)))
    if (!Number.isFinite(size)) return

    this.dispatch("page-size-change", { detail: { pageSize: size } })
    const url = this.linksValue ? this.sizeUrlsValue[String(size)] : null
    if (url) {
      this.dispatch("change", { detail: { page: 1 } })
      this.#visit(url)
      return
    }
    this.#pageSize = size
    this.pageSizeValue = size
    this.#go(1, null)
  }

  // --- moving ---

  /**
   * Moves to `page`: the values, the controls, the change event and the
   * announcement. Focus that was on a page number stays on that number.
   *
   * @param {number} page
   * @param {HTMLElement | null} origin
   */
  #go(page, origin) {
    if (this.disabledValue) return

    const held = origin?.dataset.control === "page" ? Number(origin.dataset.page) : null
    this.#page = page
    this.pageValue = page
    this.#render()
    if (held !== null && document.activeElement === origin && origin.dataset.page !== String(held)) {
      this.#pageButtons().find((button) => !button.hidden && button.dataset.page === String(held))?.focus()
    }
    this.dispatch("change", { detail: { page } })
    const total = this.#total()
    const words = this.wordsValue
    announce(total === null
      ? this.#fill(words.page_announce, { current: this.#number(page) })
      : this.#fill(words.page_of_total, { current: this.#number(page), total: this.#number(total) }), "polite")
  }

  /**
   * Goes to an address: a Turbo visit when Turbo is loaded, else the
   * browser's own.
   *
   * @param {string} url
   */
  #visit(url) {
    if (window.Turbo?.visit) window.Turbo.visit(url)
    else window.location.assign(url)
  }

  // --- drawing ---

  /** Redraws every control for the current page and page size. */
  #render() {
    if (this.linksValue) return

    const total = this.#total()
    const page = this.#page
    const stride = this.stepValue >= 1 ? Math.floor(this.stepValue) : 1
    const clamp = (target) => (total === null ? Math.max(target, 1) : Math.min(Math.max(target, 1), Math.max(total, 1)))
    const previous = page > 1
    const next = total === null ? this.moreValue : page < total

    this.#edge("first", 1, previous)
    this.#edge("previous", clamp(page - stride), previous)
    this.#edge("next", clamp(page + stride), next)
    this.#edge("last", total ?? page, next)

    switch (this.variantValue) {
      case "pages": this.#renderPages(total); break
      case "count": this.#renderInfo(this.#countText()); break
      case "compact":
        if (total !== null) this.#renderInfo(this.#fill(this.wordsValue.page_of_total, { current: this.#number(page), total: this.#number(total) }))
        break
      case "dots": this.#renderDots(total); break
      case "input": this.#renderInput(total); break
    }
  }

  /**
   * An end control's page and state.
   *
   * @param {string} kind
   * @param {number} page
   * @param {boolean} available
   */
  #edge(kind, page, available) {
    const control = this.#find(`[data-control="${kind}"]`)
    if (!control) return

    control.dataset.page = String(page)
    this.#flag(control, "aria-disabled", !available || this.disabledValue)
  }

  /**
   * The page numbers' window: each entry shows its page or, where a run
   * is elided, the ellipsis beside it; entries past the row are hidden.
   *
   * @param {number | null} total
   */
  #renderPages(total) {
    if (total === null) return

    const range = pageRange(this.#page, total, Math.max(this.siblingCountValue, 0))
    for (const button of this.#pageButtons()) {
      const index = Number(button.dataset.index)
      const item = range[index]
      const page = typeof item === "number" ? item : null
      button.hidden = page === null
      this.#find(`[data-slot="${ROOT_SLOT}-ellipsis"][data-index="${index}"]`)?.toggleAttribute("hidden", item !== GAP)
      if (page === null) continue

      button.dataset.page = String(page)
      button.setAttribute("aria-label", this.#fill(this.wordsValue.go_to_page, { page: this.#number(page) }))
      const label = button.querySelector('[data-slot="label"]') ?? button
      label.textContent = String(page)
      if (page === this.#page) button.setAttribute("aria-current", "page")
      else button.removeAttribute("aria-current")
    }
  }

  /** The count variant's "21–40 of 200". */
  #countText() {
    if (!this.hasTotalItemsValue) return null

    const from = (this.#page - 1) * this.#pageSize + 1
    const to = Math.min(this.#page * this.#pageSize, this.totalItemsValue)
    return this.#fill(this.wordsValue.count, {
      from: this.#number(from), to: this.#number(to), total: this.#number(this.totalItemsValue)
    })
  }

  /**
   * The count or compact text.
   *
   * @param {string | null} text
   */
  #renderInfo(text) {
    const info = this.#find(`[data-slot="${ROOT_SLOT}-info"]`)
    if (!info || text === null) return

    const words = info.firstElementChild ?? info
    words.textContent = text
  }

  /**
   * The dots: one per page, the current one checked and the Tab stop.
   *
   * @param {number | null} total
   */
  #renderDots(total) {
    if (total === null) return

    const focused = this.#dots().find((dot) => dot === document.activeElement)
    for (const dot of this.#dots()) {
      const page = Number(dot.dataset.page)
      const current = page === this.#page
      dot.hidden = page > total
      dot.setAttribute("aria-checked", String(current))
      if (!focused) dot.tabIndex = current ? 0 : -1
    }
  }

  /**
   * The page box's number, its greatest page and the total after it.
   *
   * @param {number | null} total
   */
  #renderInput(total) {
    const box = this.#find(`[data-controller~="${NUMBER_INPUT}"]`)
    if (box) {
      box.setAttribute(`data-${NUMBER_INPUT}-number-value`, String(this.#page))
      if (total !== null) box.setAttribute(`data-${NUMBER_INPUT}-max-value`, String(total))
    }
    const shown = this.#find(`[data-slot="${ROOT_SLOT}-input-total"]`)
    if (shown && total !== null) shown.textContent = this.#fill(this.wordsValue.of_total_pages, { total: this.#number(total) })
  }

  // --- reading ---

  /** The page count: total pages, else reckoned from the items; null when unknown. */
  #total() {
    if (this.hasTotalPagesValue) return this.totalPagesValue
    if (this.hasTotalItemsValue) return Math.ceil(this.totalItemsValue / this.#pageSize)
    return null
  }

  /**
   * The control an event's target sits in, when it is this pagination's.
   *
   * @param {EventTarget | null} target
   * @returns {HTMLElement | null}
   */
  #control(target) {
    const control = target instanceof Element ? target.closest("[data-control]") : null
    return control && this.#owns(control) ? control : null
  }

  /**
   * Whether an element belongs to this pagination and not to one inside it.
   *
   * @param {EventTarget | null} element
   * @returns {boolean}
   */
  #owns(element) {
    return element instanceof Element && element.closest(`[data-slot="${ROOT_SLOT}"]`) === this.element
  }

  /**
   * Whether a control refuses its press: it is unavailable, or the whole
   * pagination is disabled.
   *
   * @param {HTMLElement} control
   * @returns {boolean}
   */
  #refused(control) {
    return this.disabledValue || control.getAttribute("aria-disabled") === "true" || control.hidden
  }

  /**
   * Whether a link's click opens its address in this page: the main button
   * with no modifier, and no other target.
   *
   * @param {MouseEvent} event
   * @param {HTMLElement} link
   * @returns {boolean}
   */
  #navigatesHere(event, link) {
    if (event.defaultPrevented || event.button !== 0) return false
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return false
    const target = link.getAttribute("target")
    return !target || target === "_self"
  }

  /**
   * Holds a disabled control's tooltip shut: its pointer moves and focus
   * never reach the tooltip.
   *
   * @param {Event} event
   */
  #quiet(event) {
    const trigger = event.target instanceof Element ? event.target.closest(TRIGGER) : null
    if (trigger && trigger.getAttribute("aria-disabled") === "true" && this.#owns(trigger)) event.stopPropagation()
  }

  /** @returns {HTMLElement[]} the page number buttons. */
  #pageButtons() {
    return this.#all('[data-control="page"]')
  }

  /** @returns {HTMLElement[]} the dots. */
  #dots() {
    return this.#all('[data-control="dot"]')
  }

  /**
   * This pagination's first element matching `selector`.
   *
   * @param {string} selector
   * @returns {HTMLElement | null}
   */
  #find(selector) {
    return this.#all(selector)[0] ?? null
  }

  /**
   * This pagination's elements matching `selector`, without those of one
   * inside it.
   *
   * @param {string} selector
   * @returns {HTMLElement[]}
   */
  #all(selector) {
    return Array.from(this.element.querySelectorAll(selector)).filter((element) => this.#owns(element))
  }

  /**
   * Sets an attribute to "true", or removes it.
   *
   * @param {Element} element
   * @param {string} name
   * @param {boolean} on
   */
  #flag(element, name, on) {
    if (on) element.setAttribute(name, "true")
    else element.removeAttribute(name)
  }

  /**
   * A number in the page's locale.
   *
   * @param {number} value
   * @returns {string}
   */
  #number(value) {
    try {
      return new Intl.NumberFormat(this.localeValue || undefined).format(value)
    } catch {
      return String(value)
    }
  }

  /**
   * Fills a phrase's %{name} places.
   *
   * @param {string} text
   * @param {Record<string, string>} values
   * @returns {string}
   */
  #fill(text, values) {
    return String(text ?? "").replace(/%\{(\w+)\}/g, (place, name) => (name in values ? values[name] : place))
  }
}
