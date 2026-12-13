// The dialog wizard's browser work, nothing the server owns. The server
// renders the panel as it first shows: every step's fields once (each
// checked field with the field's status seam, live_status: true), hidden
// but the first, the cadence summary and the closing summary as they read
// at load, and the stepper again in a template with every step in error.
// This controller keeps them in step with the fields:
//
// - one rule set, a pure function of the fields, is read by Continue, the
//   stepper's error status and the footer's count; errors show on a step
//   only once Continue was pressed on it, and then follow every edit
//   until fixed;
// - Continue checks the shown step: with a problem it writes each field's
//   status and message values (the field draws its own status from them)
//   and counts the problems beside the button, and focus stays on the
//   button; on the last step it posts the form (with an address) or shows
//   the toast and starts the draft over; Back moves a step back;
// - the close button starts the draft over: every field back to the
//   starting values, nothing attempted, the first step shown;
// - the day of the week shows only for a weekly cadence, and the cadence
//   summary (the banner's title, the Runs row, the toast) and the closing
//   summary are derived on every change.
//
// A Turbo morph puts the server's markup back, so everything is written
// again after one.
//
// Adapted from Astryx's template-form-wizard-dialog (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const FIELD = '[data-slot="field"]'
const STEP = '[data-slot="astryx-component-stepper-step"]'
const ENTRY = '[data-slot="astryx-component-stepper-summary-entry"]'
const TARGET = '[data-slot="astryx-component-stepper-target"]'
const INDICATOR = '[data-slot="astryx-component-stepper-indicator"]'
const STATUS_TEXT = '[data-slot="astryx-component-stepper-status-text"]'
const PAINTED = '[data-slot="astryx-component-stepper-indicator"], [data-slot="astryx-component-stepper-label"]'
const OPTION = '[data-slot="astryx-component-multi-selector-option"]'
const TOAST = "poetry--core--toast"
const MARK = "data-astryx-template-form-wizard-dialog"

// The field's status seam: the values a host writes on its root.
const STATUS_VALUE = "data-community--astryx-component-field-status-value"
const MESSAGE_VALUE = "data-community--astryx-component-field-message-value"
// The values a host writes to set a control from outside.
const SELECTOR_VALUE = "data-community--astryx-component-selector-value-value"
const TIME_VALUE = "data-community--astryx-component-time-input-time-value"
const DATE_VALUE = "data-community--astryx-component-date-input-value-value"

// The fields each step checks, by the key of its error.
const STEP_FIELDS = [
  [ [ "name", "name" ], [ "sections", "sections" ] ],
  [ [ "time", "time" ], [ "startDate", "start-date" ] ],
  [ [ "recipients", "recipients" ] ]
]

export default class extends Controller {
  static targets = [ "form" ]
  static values = {
    id: String,
    steps: Array,
    weekdays: Object,
    zones: Object,
    draft: Object,
    words: Object,
    posts: Boolean
  }

  #step = 0
  #attempted = new Set()
  #blocked = new Map()
  #saved = new WeakMap()
  #posting = false
  #resetting = false

  connect() {
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#blocked.clear()
        this.#saved = new WeakMap()
        this.#render()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.#render()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  // --- the controls ---------------------------------------------------------

  /** Continue, or Schedule report on the last step. */
  next() {
    this.#attempted.add(this.#step)
    const form = this.#form()
    if (Object.keys(this.#errors(form)[this.#step]).length > 0) {
      this.#render()
      return
    }
    if (this.#step < this.#lastStep()) {
      this.#step += 1
      this.#render()
      return
    }

    if (this.postsValue) {
      this.#posting = true
      this.formTarget.requestSubmit()
      this.#posting = false
      return
    }
    // A modal would close here; with nothing to close, the toast carries
    // the news, and the draft starts over so the next run starts clean.
    this.#toast(fill(this.wordsValue.toast, { name: form.name.trim(), summary: this.#summary(form) }))
    this.reset()
  }

  /** Back: no check; on the first step it keeps its stop and does nothing. */
  back(event) {
    if (event?.currentTarget?.getAttribute("aria-disabled") === "true") return

    this.#step = Math.max(0, this.#step - 1)
    this.#render()
  }

  /** A press anywhere in the block: the close button's starts the draft over. */
  press(event) {
    if (event.target instanceof Element && event.target.closest(`[${MARK}-close]`)) this.reset()
  }

  /** The cadence's segments: the hidden field posts the choice. */
  cadence(event) {
    const field = this.#byId("cadence-value")
    const value = event.detail?.value
    if (!field || !field.closest(FIELD)?.contains(event.target) || typeof value !== "string" || value === "") return

    if (field.value !== value) field.value = value
    this.#render()
  }

  /** Any edit: everything is derived again. */
  edited() {
    if (!this.#resetting) this.#render()
  }

  /** The form posts only when Schedule report sends it. */
  submit(event) {
    if (!this.#posting) event.preventDefault()
  }

  /**
   * The original's close request: every field back to the draft's starting
   * value, nothing attempted, the first step. Closing and scheduling both
   * come here.
   */
  reset() {
    const draft = this.draftValue
    this.#step = 0
    this.#attempted.clear()
    this.#resetting = true
    try {
      this.#setText("name", draft.name)
      this.#setSelector("dataset", draft.dataset)
      this.#setBoxes("sections", draft.sections)
      this.#setSegment(draft.cadence)
      this.#setSelector("weekday", draft.weekday)
      this.#setTime(draft.time)
      this.#setSelector("timezone", draft.timezone)
      this.#setDate(draft.start_date)
      this.#setMany("recipients", draft.recipients)
      this.#setRadio("format", draft.format)
      this.#setSwitch("skip-empty", draft.skip_empty)
      this.#setText("note", draft.note)
    } finally {
      this.#resetting = false
    }
    this.#render()
    // A value written on a control reaches its hidden field a moment later.
    requestAnimationFrame(() => this.#render())
  }

  // --- the flow -------------------------------------------------------------

  #lastStep() {
    return this.stepsValue.length - 1
  }

  #toast(words) {
    const template = this.#byId("toast")
    const text = template?.content?.querySelector(`[${MARK}-figure="toast"]`)
    if (!template || !text) return

    text.textContent = words
    const name = `${this.idValue}-scheduled`
    document.querySelectorAll(`[data-astryx-template-form-wizard-dialog-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }

  // --- what the fields say --------------------------------------------------

  #form() {
    const kept = (key, name) => this.#byId(key)?.closest(`[data-slot="astryx-component-${name}"]`)
      ?.querySelector(`[data-slot="astryx-component-${name}-value"]`)?.value ?? ""
    return {
      name: this.#byId("name")?.value ?? "",
      sections: Array.from(this.#byId("sections")?.querySelectorAll('input[type="checkbox"]:checked') ?? [], (input) => input.value),
      cadence: this.#byId("cadence-value")?.value ?? "",
      weekday: kept("weekday", "selector"),
      time: kept("time", "time-input"),
      timezone: kept("timezone", "selector"),
      startDate: kept("start-date", "date-input"),
      recipients: Array.from(this.#multiRoot("recipients")?.querySelectorAll('[data-slot="astryx-component-multi-selector-values"] input') ?? [],
        (input) => input.value).filter(Boolean)
    }
  }

  // One rule set, keyed by step, each step's problems in the order its
  // fields show.
  #errors(form) {
    const words = this.wordsValue
    const report = {}
    if (!form.name.trim()) report.name = words.name
    if (form.sections.length === 0) report.sections = words.sections

    const schedule = {}
    if (!form.time) schedule.time = words.time
    if (!form.startDate) schedule.startDate = words.start_date

    const delivery = {}
    if (form.recipients.length === 0) delivery.recipients = words.recipients

    return [ report, schedule, delivery ]
  }

  // The cadence in words: "Mondays at 08:00".
  #summary(form) {
    const words = this.wordsValue
    const template = words[`cadence_${form.cadence}`] ?? words.cadence_monthly
    return fill(template, { time: form.time || words.no_time, weekday: this.weekdaysValue[form.weekday] ?? form.weekday })
  }

  // --- writing it down ------------------------------------------------------

  #render() {
    const words = this.wordsValue
    const form = this.#form()
    const errors = this.#errors(form)
    const shown = errors.map((each, index) => (this.#attempted.has(index) ? each : {}))
    const current = shown[this.#step] ?? {}
    const summary = this.#summary(form)

    // The fields' own statuses, and each step's status in the stepper.
    STEP_FIELDS.forEach((fields, index) => {
      for (const [ key, id ] of fields) this.#status(id, shown[index][key])
    })
    shown.forEach((each, index) => this.#blockStep(index, Object.keys(each).length > 0))

    // The step on show.
    this.stepsValue.forEach((_, index) => this.#marks("panel", index).forEach((panel) => hide(panel, index !== this.#step)))
    setAttr(this.#byId("stepper"), "data-community--astryx-component-stepper-active-step-value", String(this.#step))

    // What follows the fields.
    this.#marks("weekday").forEach((box) => hide(box, form.cadence !== "weekly"))
    setText(this.element.querySelector('[data-slot="astryx-component-banner-title"]'), summary)
    this.#write("report", form.name.trim() || words.untitled)
    this.#write("runs", fill(words.runs, { summary, zone: this.zonesValue[form.timezone] ?? "" }))
    this.#write("sent-to", form.recipients.length === 0
      ? words.nobody
      : fill(form.recipients.length === 1 ? words.recipient_one : words.recipient_other, { count: form.recipients.length }))

    // The footer: Back held on the first step, the count of the shown
    // step's problems, and the button's words.
    this.#marks("back").forEach((button) => setAttr(button, "aria-disabled", this.#step === 0 ? "true" : null))
    const count = Object.keys(current).length
    this.#marks("count").forEach((box) => {
      hide(box, count === 0)
      if (count > 0) {
        setText(box.querySelector('[data-slot="astryx-component-field-status-content"] > span:last-child'),
          count === 1 ? words.problem_one : fill(words.problem_other, { count }))
      }
    })
    this.#write("next", this.#step === this.#lastStep() ? words.schedule : words.continue)
  }

  // Writes a field's status and message values (the field draws the
  // status from them); nothing is written that already holds.
  #status(key, message) {
    const field = this.#byId(key)?.closest(FIELD)
    if (!field) return

    setAttr(field, MESSAGE_VALUE, message || "")
    setAttr(field, STATUS_VALUE, message ? "error" : "")
  }

  // --- a step broken in the stepper ------------------------------------------

  // The stepper paints a step's status from data-status on the step, its
  // indicator and its label, and draws the error glyph in the indicator;
  // the glyph, the status word and the step's name come from the stepper
  // rendered with every step in error, in its template.
  #blockStep(index, on) {
    if ((this.#blocked.get(index) ?? false) === on) return
    this.#blocked.set(index, on)

    const stepper = this.#byId("stepper")
    const model = this.#byId("model-stepper")?.content?.querySelector(`${STEP}[data-index="${index}"]`)
    const step = stepper?.querySelector(`${STEP}[data-index="${index}"]`)
    if (!step || !model) return

    const word = model.querySelector(STATUS_TEXT)?.textContent ?? ""
    const name = model.querySelector(TARGET)?.getAttribute("data-name") ?? ""
    const glyphs = Array.from(model.querySelector(INDICATOR)?.children ?? [])
    const entry = stepper.querySelector(`${ENTRY}[data-index="${index}"]`)

    for (const scope of [ step, entry ].filter(Boolean)) {
      for (const part of [ scope, ...scope.querySelectorAll(PAINTED) ]) setAttr(part, "data-status", on ? "error" : null)
      for (const indicator of scope.querySelectorAll(INDICATOR)) {
        if (!this.#saved.has(indicator)) this.#saved.set(indicator, Array.from(indicator.children))
        indicator.replaceChildren(...(on ? glyphs.map((glyph) => glyph.cloneNode(true)) : this.#saved.get(indicator)))
      }
      for (const text of scope.querySelectorAll(STATUS_TEXT)) {
        if (!this.#saved.has(text)) this.#saved.set(text, { text: text.textContent, progress: text.getAttribute("data-progress") })
        const saved = this.#saved.get(text)
        setText(text, on ? word : saved.text)
        setAttr(text, "data-progress", on ? null : scope === step ? step.getAttribute("data-progress") : saved.progress)
      }
    }

    const target = step.querySelector(TARGET)
    if (!target?.hasAttribute("data-name")) return
    if (!this.#saved.has(target)) {
      this.#saved.set(target, { name: target.getAttribute("data-name"), completed: target.getAttribute("data-completed-name") })
    }
    const saved = this.#saved.get(target)
    setAttr(target, "data-name", on ? name : saved.name)
    setAttr(target, "data-completed-name", on ? name : saved.completed)
    setAttr(target, "aria-label", target.getAttribute(step.getAttribute("data-progress") === "completed" ? "data-completed-name" : "data-name"))
  }

  // --- setting a field back ----------------------------------------------------

  // Each control is set through what it offers a host: a text field's value
  // and an input event, a selector's, the time's and the date's value
  // attributes, and a press on a list's box, a radio, a segment, the switch
  // or a recipient's row, as a person would press it.

  #setText(key, value) {
    const field = this.#byId(key)
    if (!field || field.value === value) return

    field.value = value
    field.dispatchEvent(new Event("input", { bubbles: true }))
  }

  #setSelector(key, value) {
    setAttr(this.#byId(key)?.closest(`[${SELECTOR_VALUE}]`), SELECTOR_VALUE, value)
  }

  #setTime(value) {
    setAttr(this.#byId("time")?.closest(`[${TIME_VALUE}]`), TIME_VALUE, value)
  }

  #setDate(value) {
    const input = this.#byId("start-date")
    const root = input?.closest(`[${DATE_VALUE}]`)
    if (!root) return

    // Text typed and kept unread goes too.
    if (input.value !== "" && root.getAttribute(DATE_VALUE) === value) {
      input.value = ""
      input.dispatchEvent(new Event("input", { bubbles: true }))
    }
    setAttr(root, DATE_VALUE, value)
  }

  // The box a person presses, which turns its hidden form input with it.
  #setBoxes(key, values) {
    this.#byId(key)?.querySelectorAll('input[type="checkbox"]').forEach((input) => {
      if (input.checked === values.includes(input.value)) return

      const box = input.closest('[data-slot="astryx-component-checkbox-input-box"]')?.querySelector('[role="checkbox"]')
      ;(box ?? input).click()
    })
  }

  #setRadio(key, value) {
    const radio = Array.from(this.#byId(key)?.querySelectorAll('input[type="radio"]') ?? []).find((each) => each.value === value)
    if (radio && !radio.checked) radio.click()
  }

  #setSwitch(key, on) {
    const input = this.#byId(`${key}-input`)
    if (input && input.checked !== on) this.#byId(key)?.click()
  }

  #setSegment(value) {
    const group = this.#byId("cadence-value")?.closest(FIELD)?.querySelector('[role="radiogroup"]')
    const segment = Array.from(group?.querySelectorAll('[role="radio"]') ?? []).find((each) => each.getAttribute("data-value") === value)
    if (segment && segment.getAttribute("aria-checked") !== "true") segment.click()
  }

  #setMany(key, values) {
    this.#multiRoot(key)?.querySelectorAll(`${OPTION}[data-value]`).forEach((row) => {
      if ((row.getAttribute("aria-selected") === "true") !== values.includes(row.getAttribute("data-value"))) row.click()
    })
  }

  // --- small parts ------------------------------------------------------------

  #multiRoot(key) {
    return this.#byId(key)?.closest('[data-slot="astryx-component-multi-selector"]')
  }

  #byId(key) {
    return document.getElementById(`${this.idValue}-${key}`)
  }

  #marks(name, value = "") {
    return this.element.querySelectorAll(`[${MARK}-${name}="${value}"]`)
  }

  #write(name, text) {
    this.#marks("figure", name).forEach((element) => setText(element, text))
  }
}

function hide(element, hidden) {
  if (element && element.hidden !== hidden) element.hidden = hidden
}

function setAttr(element, name, value) {
  if (!element) return
  if (value === null || value === undefined) {
    if (element.hasAttribute(name)) element.removeAttribute(name)
  } else if (element.getAttribute(name) !== value) {
    element.setAttribute(name, value)
  }
}

function setText(element, text) {
  if (element && element.textContent !== text) element.textContent = text
}

function fill(template, values) {
  return String(template ?? "").replace(/%\{(\w+)\}/g, (_, key) => String(values[key] ?? ""))
}
