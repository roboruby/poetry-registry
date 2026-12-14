// Gantt: the timeline board's browser work. The server draws every date:
// the header, the columns, each card's left edge and width (written from
// its data-kibo-ui-gantt-start and -end), the markers, the durations. This
// controller opens the board scrolled so today sits in the middle of the
// timeline, and writes those places again through the style API on
// connect and after a morph, so a host whose content security policy
// refuses inline styles still gets them.
//
// A card moves with a mouse or pen press (poetry-motion's useDrag behaviour:
// pointer capture, the x axis) once the pointer has travelled 5px: it
// snaps to the day under the pointer (a column when daily), and its left
// and right handles stretch either edge the same way. Letting go writes
// the card's dates, its edges' labels and its row's duration in the
// sidebar, and dispatches community--kibo-ui-gantt:move with
// { id, startAt, endAt } (ISO dates) when they changed. On a focused
// card, ArrowLeft and ArrowRight move it a day and Shift with an arrow
// moves its end; the move is dispatched when the key comes up. A click on
// a card, a sidebar item (which also scrolls the timeline to its start)
// or the menu's View dispatches :select with { id }; Copy link
// dispatches :copy-link; Remove from roadmap hides the card (its row and
// group when nothing is left) and dispatches :remove; a marker's Remove
// marker dispatches :remove-marker. Over the empty board an add button
// follows the pointer's column (:add with { date }); over the header the
// marker trigger follows its day (:create-marker with { date }), and on
// the focused trigger the arrow keys move that day.
//
// Adapted from Kibo UI's gantt (MIT, Copyright (c) 2023 Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useDrag } from "@poetry/motion/behaviors/drag"
import { prefersReducedMotion } from "@poetry/motion/policy"

const DAY = 86_400_000
// A press moves a card only once the pointer has travelled this far (px).
const THRESHOLD = 5
// A row's height (px); a card on a lane's second line sits one row lower.
const ROW = 36
// A click this soon after a drop (ms) belongs to the drag.
const CLICK_AFTER_DROP = 400
const FEATURE = '[data-slot="kibo-ui-gantt-feature"]'
const BUTTON = '[data-slot="kibo-ui-gantt-feature-button"]'
const HANDLE = '[data-slot="kibo-ui-gantt-feature-handle"]'
const EMPTY = '[data-slot="kibo-ui-gantt-columns"], [data-slot="kibo-ui-gantt-adder"]'
const STEPS = { ArrowLeft: -1, ArrowRight: 1 }

// Days since 1970-01-01 (UTC) from an ISO date, and back.
const dayOf = (iso) => {
  const [year, month, day] = String(iso).split("-").map(Number)
  return Date.UTC(year, month - 1, day) / DAY
}
const isoOf = (day) => new Date(day * DAY).toISOString().slice(0, 10)
const partsOf = (day) => {
  const date = new Date(day * DAY)
  return [date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()]
}
const daysIn = (year, month) => new Date(Date.UTC(year, month + 1, 0)).getUTCDate()

export default class extends Controller {
  static targets = ["timeline", "feature", "item", "adder", "creator", "marker"]
  static events = ["move", "select", "copy-link", "remove", "add", "create-marker", "remove-marker"]

  static values = {
    // The column unit: "daily", "monthly" or "quarterly".
    range: { type: String, default: "monthly" },
    // A column's width, in pixels.
    columnWidth: { type: Number, default: 150 },
    // The timeline's first day, an ISO date (1 January of its first year).
    start: String,
    // The day the today line marks, an ISO date.
    today: String,
    // Whether nothing on the board moves.
    readOnly: Boolean,
    // The month names, the dates and marker patterns, and the duration words.
    words: Object
  }

  #scrolled = false
  #drags = new Map()
  #pending = new Set()
  #dropped = 0
  #dragging = false
  #creatorDay = null

  connect() {
    this.#layout()
    this.#openOnToday()
  }

  disconnect() {
    this.#drags.clear()
    this.#pending.clear()
    this.#dragging = false
    teardown(this)
  }

  /** A card arrived: its button and its handles take the pointer. */
  featureTargetConnected(bar) {
    if (this.readOnlyValue || this.#drags.has(bar)) return
    const stops = []
    const button = bar.querySelector(BUTTON)
    if (button) stops.push(this.#draggable(bar, button, "move"))
    for (const handle of bar.querySelectorAll(HANDLE)) stops.push(this.#draggable(bar, handle, handle.dataset.edge))
    this.#drags.set(bar, stops)
  }

  /** A card left: its drags stop. */
  featureTargetDisconnected(bar) {
    for (const stop of this.#drags.get(bar) ?? []) stop()
    this.#drags.delete(bar)
  }

  /** A key on a focused card: an arrow moves it a day, Shift with it its end. */
  key(event) {
    const step = STEPS[event.key]
    if (this.readOnlyValue || !step || event.altKey || event.ctrlKey || event.metaKey) return
    const bar = event.currentTarget.closest(FEATURE)
    if (!bar) return
    event.preventDefault()
    let [start, end] = this.#dates(bar)
    if (event.shiftKey) {
      end = Math.max(end + step, start)
    } else {
      start += step
      end += step
    }
    this.#commit(bar, start, end)
    this.#pending.add(bar)
    bar.scrollIntoView({ block: "nearest", inline: "nearest" })
  }

  /** An arrow key came up: the keyboard's move is dispatched. */
  release(event) {
    if (STEPS[event.key]) this.#flush(event.currentTarget.closest(FEATURE))
  }

  /** Focus left a card: a keyboard move still waiting is dispatched. */
  flush(event) {
    this.#flush(event.currentTarget.closest(FEATURE))
  }

  /** A click on a card that was not the end of a drag: it is selected. */
  open(event) {
    if (performance.now() - this.#dropped < CLICK_AFTER_DROP) return
    const bar = event.currentTarget.closest(FEATURE)
    if (bar) this.dispatch("select", { detail: { id: bar.dataset.kiboUiGanttId } })
  }

  /** A sidebar item: the timeline scrolls to its row's start, and it is selected. */
  pick(event) {
    const item = event.currentTarget
    const bars = this.#bars(item.dataset.kiboUiGanttRow)
    if (bars.length) {
      const start = Math.min(...bars.map((bar) => this.#dates(bar)[0]))
      this.element.scrollTo({
        left: Math.max(0, Math.round(this.#x(start))),
        behavior: prefersReducedMotion() ? "auto" : "smooth"
      })
    }
    this.dispatch("select", { detail: { id: item.dataset.kiboUiGanttId } })
  }

  /** A row of a card's or a marker's menu (Poetry's select, bridged home from the open panel). */
  choose(event) {
    const data = event.detail?.item?.dataset
    const action = data?.kiboUiGanttAction
    if (!action) return
    const id = data.kiboUiGanttId ?? ""
    if (action === "view") {
      this.dispatch("select", { detail: { id } })
    } else if (action === "remove") {
      this.#remove(id)
      this.dispatch("remove", { detail: { id } })
    } else {
      this.dispatch(action, { detail: { id } })
    }
  }

  /** The pointer over the timeline: the marker trigger follows its day, the add button its column. */
  hover(event) {
    if (event.pointerType === "touch") return
    const x = event.clientX - this.timelineTarget.getBoundingClientRect().left
    if (!this.#dragging) this.#aim(this.#dayAt(x), x)
    if (!this.hasAdderTarget) return
    if (this.#dragging || !event.target.closest?.(EMPTY)) {
      this.#hideAdder()
      return
    }
    const adder = this.adderTarget
    const box = adder.parentElement.getBoundingClientRect()
    const width = this.columnWidthValue
    this.#style(adder, "left", `${Math.floor(x / width) * width}px`)
    this.#style(adder, "top", `${Math.round(event.clientY - box.top - ROW / 2)}px`)
    adder.dataset.kiboUiGanttDate = isoOf(this.#dayAt(x))
    if (adder.hidden) adder.hidden = false
  }

  /** The pointer left the timeline: the add button goes. */
  leave() {
    this.#hideAdder()
  }

  /** The add button: the day under the pointer. */
  add() {
    const date = this.hasAdderTarget ? this.adderTarget.dataset.kiboUiGanttDate : null
    if (date) this.dispatch("add", { detail: { date } })
  }

  /** The marker trigger's button: a marker on its day. */
  create() {
    if (this.#creatorDay !== null) this.dispatch("create-marker", { detail: { date: isoOf(this.#creatorDay) } })
  }

  /** An arrow key on the marker trigger: its day moves. */
  nudge(event) {
    const step = STEPS[event.key]
    if (!step || this.#creatorDay === null) return
    event.preventDefault()
    this.#aim(this.#creatorDay + step)
  }

  /** A morph put the server's board back: its places are written again. */
  morphed(event) {
    if (event.target !== this.element) return
    this.#pending.clear()
    this.#creatorDay = null
    this.#layout()
  }

  // --- the drag -------------------------------------------------------------

  // A card's button (mode "move") or one of its handles ("start", "end"):
  // a mouse or pen press records the card's dates and where it began.
  #draggable(bar, element, mode) {
    const scope = scopeOf(this)
    let press = null
    const stopPress = scope.listen(element, "pointerdown", (event) => {
      press = event.button === 0 && event.pointerType !== "touch" ? this.#press(bar, mode, event) : null
    })
    const stopDrag = useDrag(this, element, {
      axis: "x",
      onMove: ({ x }) => {
        // The card's place is its left edge and width, not the drag's translate.
        element.style.setProperty("--motion-drag-x", "0px")
        if (press) this.#drag(bar, press, x)
      },
      onEnd: ({ x }) => {
        for (const name of ["--motion-drag-x", "--motion-drag-y", "translate"]) element.style.removeProperty(name)
        if (press) this.#drop(bar, press, x)
        press = null
        return true
      }
    })
    return () => {
      stopPress()
      stopDrag()
    }
  }

  #press(bar, mode, event) {
    const [start, end] = this.#dates(bar)
    const at = event.clientX - this.timelineTarget.getBoundingClientRect().left
    return { mode, start, end, at, moved: false, shown: [start, end] }
  }

  // Past the threshold the card follows: its new dates, placed and labelled.
  #drag(bar, press, travel) {
    if (!press.moved) {
      if (Math.abs(travel) < THRESHOLD) return
      press.moved = true
      this.#dragging = true
      this.#write(bar, "data-dragging", "")
      this.#hideAdder()
    }
    const [start, end] = this.#span(press, travel)
    if (start === press.shown[0] && end === press.shown[1]) return
    press.shown = [start, end]
    this.#place(bar, start, end)
    this.#edges(bar, start, end)
  }

  // A drop after a drag: the dates are the card's, and a change is said.
  #drop(bar, press, travel) {
    if (!press.moved) return
    this.#dragging = false
    bar.removeAttribute("data-dragging")
    this.#dropped = performance.now()
    const [start, end] = this.#span(press, travel)
    this.#commit(bar, start, end)
    if (start !== press.start || end !== press.end) this.#moved(bar)
  }

  // The dates a drag gives: the whole card by the days between the day it
  // was grabbed on and the day under the pointer, or one edge to the day
  // boundary nearest where it was dragged, never past the other edge.
  #span(press, travel) {
    if (press.mode === "move") {
      const shift = this.#dayAt(press.at + travel) - this.#dayAt(press.at)
      return [press.start + shift, press.end + shift]
    }
    if (press.mode === "start") return [Math.min(this.#dayAt(this.#x(press.start) + travel, Math.round), press.end), press.end]
    return [press.start, Math.max(this.#dayAt(this.#x(press.end) + travel, Math.round), press.start)]
  }

  // --- the board ------------------------------------------------------------

  #commit(bar, start, end) {
    this.#write(bar, "data-kibo-ui-gantt-start", isoOf(start))
    this.#write(bar, "data-kibo-ui-gantt-end", isoOf(end))
    this.#place(bar, start, end)
    this.#edges(bar, start, end)
    const dates = bar.querySelector("[data-kibo-ui-gantt-dates]")
    if (dates) this.#text(dates, `, ${this.#pattern("dates", { start: this.#format(start), end: this.#format(end) })}`)
    this.#duration(bar.dataset.kiboUiGanttRow)
  }

  #moved(bar) {
    const [start, end] = this.#dates(bar)
    this.dispatch("move", { detail: { id: bar.dataset.kiboUiGanttId, startAt: isoOf(start), endAt: isoOf(end) } })
  }

  #flush(bar) {
    if (bar && this.#pending.delete(bar)) this.#moved(bar)
  }

  // A card's left edge at its start, its width to its end, at least a day.
  #place(bar, start, end) {
    const width = this.columnWidthValue
    const left = this.#x(start)
    const [year, month] = partsOf(start)
    const least = this.#daily() ? width : width / daysIn(year, month)
    this.#style(bar, "left", `${Math.round(left)}px`)
    this.#style(bar, "width", `${Math.round(Math.max(this.#x(end) - left, least))}px`)
    const line = Number(bar.dataset.kiboUiGanttLine || 0)
    if (line) this.#style(bar, "top", `${line * ROW + 2}px`)
  }

  #edges(bar, start, end) {
    for (const handle of bar.querySelectorAll(HANDLE)) {
      const date = handle.querySelector('[data-slot="kibo-ui-gantt-feature-handle-date"]')
      if (date) this.#text(date, this.#format(handle.dataset.edge === "start" ? start : end))
    }
  }

  // A row's duration in the sidebar: from its earliest start to its latest end.
  #duration(row) {
    const bars = this.#bars(row)
    const item = this.itemTargets.find((each) => each.dataset.kiboUiGanttRow === row)
    const text = item?.querySelector('[data-slot="kibo-ui-gantt-sidebar-item-duration"]')
    if (!bars.length || !text) return
    const start = Math.min(...bars.map((bar) => this.#dates(bar)[0]))
    const end = Math.max(...bars.map((bar) => this.#dates(bar)[1]))
    this.#text(text, this.#distance(start, end))
  }

  // Hides a removed card, and its row, sidebar item and groups once they hold nothing.
  #remove(id) {
    const bar = this.featureTargets.find((each) => each.dataset.kiboUiGanttId === id)
    if (!bar || bar.hidden) return
    bar.hidden = true
    const row = bar.dataset.kiboUiGanttRow
    if (this.#bars(row).length) {
      this.#duration(row)
    } else {
      const line = bar.closest('[data-slot="kibo-ui-gantt-row"]')
      const item = this.itemTargets.find((each) => each.dataset.kiboUiGanttRow === row)
      if (line) line.hidden = true
      if (item) item.hidden = true
      this.#empty(line?.closest('[data-slot="kibo-ui-gantt-group"]'), '[data-slot="kibo-ui-gantt-row"]')
      this.#empty(item?.closest('[data-slot="kibo-ui-gantt-sidebar-group"]'), '[data-slot="kibo-ui-gantt-sidebar-item"]')
    }
    // The menu returns focus to a card that is gone: the board takes it.
    requestAnimationFrame(() => {
      const active = document.activeElement
      if (!active || active === document.body || active.closest("[hidden]")) this.element.focus({ preventScroll: true })
    })
  }

  #empty(group, selector) {
    if (group && ![...group.querySelectorAll(selector)].some((each) => !each.hidden)) group.hidden = true
  }

  #hideAdder() {
    if (this.hasAdderTarget && !this.adderTarget.hidden) this.adderTarget.hidden = true
  }

  // The marker trigger: at x (the day's marker place when not given), showing the day.
  #aim(day, x = this.#markerX(day)) {
    if (!this.hasCreatorTarget) return
    const hold = this.creatorTarget
    this.#style(hold, "translate", `${Math.round(x * 100) / 100}px 0`)
    if (day === this.#creatorDay) return
    this.#creatorDay = day
    hold.dataset.kiboUiGanttDate = isoOf(day)
    const date = hold.querySelector('[data-slot="kibo-ui-gantt-creator-date"]')
    if (date) this.#text(date, this.#format(day))
    const button = hold.querySelector("button")
    if (button) this.#write(button, "aria-label", this.#pattern("create", { date: this.#format(day) }))
  }

  // Every place the server wrote as an inline style, written again.
  #layout() {
    this.#style(this.element, "--kibo-ui-gantt-column-width", `${this.columnWidthValue}px`)
    for (const bar of this.featureTargets) this.#place(bar, ...this.#dates(bar))
    for (const marker of this.markerTargets) this.#style(marker, "left", `${marker.dataset.kiboUiGanttX}px`)
    for (const element of this.element.querySelectorAll("[data-kibo-ui-gantt-lines]")) {
      this.#style(element, "height", `${Number(element.dataset.kiboUiGanttLines) * ROW}px`)
    }
    for (const dot of this.element.querySelectorAll("[data-kibo-ui-gantt-color]")) {
      this.#style(dot, "background-color", dot.dataset.kiboUiGanttColor)
    }
    if (this.hasCreatorTarget) this.#aim(dayOf(this.creatorTarget.dataset.kiboUiGanttDate || this.todayValue))
  }

  // Once, as the board first shows: today in the middle of the timeline's view.
  #openOnToday() {
    if (this.#scrolled || document.documentElement.hasAttribute("data-turbo-preview")) return
    this.#scrolled = true
    const sidebar = this.element.querySelector('[data-slot="kibo-ui-gantt-sidebar"]')
    const view = this.element.clientWidth - (sidebar?.offsetWidth ?? 0)
    this.element.scrollLeft = Math.max(0, Math.round(this.#markerX(dayOf(this.todayValue)) - view / 2))
  }

  // --- dates ----------------------------------------------------------------

  #daily() {
    return this.rangeValue === "daily"
  }

  #first() {
    return dayOf(this.startValue)
  }

  #dates(bar) {
    return [dayOf(bar.dataset.kiboUiGanttStart), dayOf(bar.dataset.kiboUiGanttEnd)]
  }

  #bars(row) {
    return this.featureTargets.filter((bar) => bar.dataset.kiboUiGanttRow === row && !bar.hidden)
  }

  // A day's place on the timeline: its column (daily), or its month's
  // column plus the day's share of the month.
  #x(day) {
    const width = this.columnWidthValue
    if (this.#daily()) return (day - this.#first()) * width
    const [year, month, date] = partsOf(day)
    return ((year - partsOf(this.#first())[0]) * 12 + month) * width + (date * width) / daysIn(year, month)
  }

  // A marker's place, as the server works it out.
  #markerX(day) {
    const width = this.columnWidthValue
    if (this.#daily()) return (day - this.#first()) * width + width / 2
    const [year, month, date] = partsOf(day)
    return ((year - partsOf(this.#first())[0]) * 12 + month) * width + (date * width) / (daysIn(year, month) - 1)
  }

  // The day at x: the last day placed at or before it, or with
  // Math.round the nearest day boundary.
  #dayAt(x, step = Math.floor) {
    const width = this.columnWidthValue
    if (this.#daily()) return this.#first() + step(x / width)
    const column = Math.floor(x / width)
    const year = partsOf(this.#first())[0] + Math.floor(column / 12)
    const month = column - Math.floor(column / 12) * 12
    const day = step((x - column * width) / (width / daysIn(year, month)))
    return Date.UTC(year, month, day) / DAY
  }

  // How long from one day to another, in the server's words, by the
  // original's rules: a single day reads as one day.
  #distance(from, to) {
    if (to === from) to = from + 1
    const days = Math.abs(to - from)
    if (days < 30) return this.#say("x_days", days)
    if (days < 60) return this.#say("about_x_months", Math.round(days / 30))
    const months = this.#months(Math.min(from, to), Math.max(from, to))
    if (months < 12) return this.#say("x_months", Math.round(days / 30))
    const years = Math.trunc(months / 12)
    const rest = months % 12
    if (rest < 3) return this.#say("about_x_years", years)
    if (rest < 9) return this.#say("over_x_years", years)
    return this.#say("almost_x_years", years + 1)
  }

  // Whole months from one day to a later one.
  #months(from, to) {
    const [fromYear, fromMonth, fromDate] = partsOf(from)
    const [toYear, toMonth] = partsOf(to)
    const months = (toYear - fromYear) * 12 + toMonth - fromMonth
    const shifted = Date.UTC(fromYear, fromMonth + months, Math.min(fromDate, daysIn(fromYear, fromMonth + months))) / DAY
    return shifted > to ? months - 1 : months
  }

  #say(key, count) {
    const forms = this.wordsValue.distance?.[key] ?? {}
    return String((count === 1 ? forms.one : forms.other) ?? forms.other ?? count).replace("%{count}", String(count))
  }

  #pattern(key, values) {
    let text = String(this.wordsValue[key] ?? "")
    for (const [name, value] of Object.entries(values)) text = text.replace(`%{${name}}`, value)
    return text
  }

  // "Dec 13, 2026", the month's name from the server.
  #format(day) {
    const [year, month, date] = partsOf(day)
    return `${this.wordsValue.months?.[month] ?? month + 1} ${String(date).padStart(2, "0")}, ${year}`
  }

  #style(element, name, value) {
    if (element.style.getPropertyValue(name) !== value) element.style.setProperty(name, value)
  }

  #write(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }

  #text(element, text) {
    if (element.textContent !== text) element.textContent = text
  }
}
