// The vertical wizard's browser work, nothing the server owns. The server
// renders every step's panel, every field once (each checked field with the
// field's status seam, live_status: true), both steppers (the rail and the
// header's, one shown by a container query), the tips and the review rows
// as they read at load; this controller keeps them in step with the fields:
//
// - one rule set, a pure function of the fields, is read by Continue, both
//   steppers' error status and Submit for review; errors show on a step
//   only once Continue (or a press on a later step) was pressed on it, and
//   then follow every edit until fixed;
// - Continue checks the shown step: with a problem it writes each field's
//   status and message values (the field draws its own status from them)
//   and focuses the first field in error that can take focus; on the last
//   step a broken earlier step is shown instead, and else the form posts
//   (with an address) or the demo toast shows; Back and a press on a step
//   move between the panels;
// - the tips follow the field that holds focus in the form column, and
//   fall back to the step's own when it has none or focus leaves;
// - the cover, the Stripe account, the series number, the territories, the
//   sales model's words and the review rows are derived on every change.
//
// A Turbo morph puts the server's markup back, so everything is written
// again after one.
//
// Adapted from Astryx's template-form-wizard-vertical (MIT, Copyright (c)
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
const TOAST = "poetry--core--toast"
const MARK = "data-astryx-template-form-wizard-vertical"

// The field's status seam: the values a host writes on its root.
const STATUS_VALUE = "data-community--astryx-component-field-status-value"
const MESSAGE_VALUE = "data-community--astryx-component-field-message-value"
const NUMBER_DISABLED = "data-community--astryx-component-number-input-disabled-value"

// The checked fields that take focus when Continue is refused, as the
// original's refs: the categories, the territories and the agreements have
// none, so a refusal falls through to the next problem.
const FOCUSABLE = new Set([ "author-name", "bio", "title", "cover", "blurb", "series-number", "release-date", "price", "stripe", "confirm" ])

// The two steppers: the rail, and the header's while the rail is folded.
const STEPPERS = [ "rail", "steps" ]

export default class extends Controller {
  static targets = [ "form" ]
  static values = {
    id: String,
    step: Number,
    checked: Array,
    steps: Array,
    help: Object,
    rules: Object,
    languages: Object,
    categories: Array,
    currencies: Object,
    agreements: Array,
    salesModels: Object,
    words: Object,
    posts: Boolean
  }

  #step = 0
  #attempted = new Set()
  #helpKey = null
  #blocked = new Map()
  #saved = new WeakMap()
  #posting = false

  connect() {
    this.#step = this.stepValue
    this.#attempted = new Set(this.checkedValue)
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

  /** Continue, or Submit for review on the last step. */
  next() {
    this.#attempted.add(this.#step)
    const errors = this.#errors()
    const problems = Object.keys(errors[this.#step])
    if (problems.length > 0) {
      this.#render()
      this.#focusInvalid(problems)
      return
    }

    if (this.#step === this.#lastStep()) {
      // An earlier step can still be broken after a jump through the
      // stepper: show the first one instead of finishing.
      const broken = errors.findIndex((each) => Object.keys(each).length > 0)
      if (broken !== -1) {
        this.#attempted.add(broken)
        this.#show(broken)
        return
      }
      if (this.postsValue) {
        this.#posting = true
        this.formTarget.requestSubmit()
        this.#posting = false
        return
      }
      this.#toast("submit")
      return
    }
    this.#show(this.#step + 1)
  }

  /** Back: no check, nothing marked; on the first step it keeps its stop and does nothing. */
  back(event) {
    if (held(event)) return

    this.#show(Math.max(0, this.#step - 1))
  }

  /** A press on a step, in either stepper: leaving forward asserts the step is done, leaving back does not. */
  stepClick(event) {
    event.preventDefault()
    const index = Number(event.detail?.index)
    if (!Number.isInteger(index)) return

    if (index > this.#step) this.#attempted.add(this.#step)
    this.#show(index)
  }

  /** Cancel: its demo toast. */
  cancel() {
    this.#toast("cancel")
  }

  /** Save & exit: its demo toast. */
  save() {
    this.#toast("save")
  }

  /** Crop image: its demo toast, refused while there is no cover. */
  crop(event) {
    if (!held(event)) this.#toast("crop")
  }

  /** Preview on device: its demo toast, refused while there is no cover. */
  preview(event) {
    if (!held(event)) this.#toast("preview")
  }

  /**
   * Remove cover: the kept art goes, and so does a replacement chosen.
   * The button hides itself, so focus moves first, to the dropzone that
   * asks for a cover.
   */
  removeCover(event) {
    if (event?.currentTarget === document.activeElement) this.#focusable("cover")?.focus()
    this.#write("keep-cover", "0")
    const clear = this.#byId("cover")?.closest('[data-slot="astryx-component-file-input"]')
      ?.querySelector('[data-slot="astryx-component-file-input-clear"] button')
    if (clear && this.#byId("cover")?.files?.length > 0) clear.click()
    this.#render()
  }

  /** A cover chosen in the file input keeps a cover again. */
  coverChosen(event) {
    const input = this.#byId("cover")
    if (!input || !(event.target instanceof Element) || !event.target.contains(input)) return

    if ((event.detail?.files?.length ?? 0) > 0) this.#write("keep-cover", "1")
    this.#render()
  }

  /** Connect Stripe or Manage: the account's link flips, and focus follows the button that takes its place. */
  toggleStripe(event) {
    const linked = this.#byId("stripe-linked")?.value === "1"
    const hadFocus = event?.currentTarget === document.activeElement
    this.#write("stripe-linked", linked ? "0" : "1")
    const next = this.#byId(linked ? "stripe" : "stripe-manage")
    if (next) next.hidden = false
    if (hadFocus) next?.focus()
    this.#render()
  }

  /** The sales model's segments: the hidden field posts the choice. */
  salesModel(event) {
    const field = this.#byId("sales-model-value")
    const value = event.detail?.value
    if (!field || !field.closest(FIELD)?.contains(event.target) || typeof value !== "string" || value === "") return

    this.#write("sales-model-value", value)
    this.#render()
  }

  /** Focus moved within the form column: the tips follow the field that has it. */
  focused(event) {
    const key = this.#helpKeyOf(event.target)
    this.#helpKey = key && this.helpValue[key] ? key : null
    this.#renderTips()
  }

  /** Focus left the form column entirely: the tips go back to the step's own. */
  blurred(event) {
    if (this.formTarget.contains(event.relatedTarget)) return

    this.#helpKey = null
    this.#renderTips()
  }

  /** Any edit: everything is derived again. */
  edited() {
    this.#render()
  }

  /** The form posts only when Submit for review sends it. */
  submit(event) {
    if (!this.#posting) event.preventDefault()
  }

  // --- the flow -------------------------------------------------------------

  #lastStep() {
    return this.stepsValue.length - 1
  }

  #show(index) {
    this.#step = index
    this.#render()
  }

  // The first problem on the shown step whose field can take focus, in
  // the order the rules list them. Read from the errors, not the page: a
  // field draws its status a moment after its values are written.
  #focusInvalid(problems) {
    const key = problems.find((each) => FOCUSABLE.has(each))
    if (key) this.#focusable(key)?.focus()
  }

  // The element a key's focus goes to: the cover's hidden button, the
  // Stripe button on show, else the control with that id.
  #focusable(key) {
    if (key === "cover") {
      return this.#byId("cover")?.closest('[data-slot="astryx-component-file-input"]')
        ?.querySelector('[data-slot="astryx-component-file-input-trigger"]')
    }
    if (key === "stripe") return [ this.#byId("stripe"), this.#byId("stripe-manage") ].find((button) => button && !button.hidden)
    return this.#byId(key)
  }

  // The tips' key for an element with focus: the Stripe buttons share
  // one, and the language selector's trigger names itself by its id.
  #helpKeyOf(element) {
    const prefix = `${this.idValue}-`
    const id = element?.id ?? ""
    if (!id.startsWith(prefix)) return null

    const key = id.slice(prefix.length)
    return key === "stripe-manage" ? "stripe" : key
  }

  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-form-wizard-vertical-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }

  // --- what the fields say --------------------------------------------------

  #form() {
    const text = (key) => this.#byId(key)?.value ?? ""
    // A box's hidden input turns before its button says so.
    const checked = (key) => {
      const input = this.#byId(`${key}-input`)
      return input ? input.checked : this.#byId(key)?.getAttribute("aria-checked") === "true"
    }
    const radio = (key) => this.#byId(key)?.querySelector('input[type="radio"]:checked')?.value ?? ""
    const kept = (key, name) => this.#byId(key)?.closest(`[data-slot="astryx-component-${name}"]`)
      ?.querySelector(`[data-slot="astryx-component-${name}-value"]`)?.value ?? ""
    const many = (key) => Array.from(this.#byId(key)?.closest('[data-slot="astryx-component-multi-selector"]')
      ?.querySelectorAll('[data-slot="astryx-component-multi-selector-values"] input') ?? [], (input) => input.value).filter(Boolean)
    const number = (key) => {
      const value = kept(key, "number-input")
      return value === "" ? Number.NaN : Number(value)
    }
    return {
      authorName: text("author-name"),
      penName: text("pen-name"),
      bio: text("bio"),
      title: text("title"),
      series: text("series"),
      seriesNumber: number("series-number"),
      hasCover: text("keep-cover") === "1",
      coverFile: (this.#byId("cover")?.files?.length ?? 0) > 0,
      blurb: text("blurb"),
      language: kept("language", "selector"),
      categories: many("categories"),
      scope: radio("scope"),
      territories: many("territories"),
      releaseDate: kept("release-date", "date-input"),
      price: number("price"),
      salesModel: text("sales-model-value"),
      explicit: checked("explicit"),
      lending: checked("lending"),
      stripe: text("stripe-linked") === "1",
      currency: kept("currency", "selector"),
      agreements: Array.from(this.#byId("agreements")?.querySelectorAll('input[type="checkbox"]:checked') ?? [], (input) => input.value),
      confirmed: checked("confirm")
    }
  }

  // One rule set, keyed by step, each step's problems in the original's
  // order, under the id of the field each belongs to.
  #errors(form = this.#form()) {
    const words = this.wordsValue
    const rules = this.rulesValue

    const profile = {}
    if (!form.authorName.trim()) profile["author-name"] = words.author_name
    if (form.bio.trim().length < rules.min_bio) profile.bio = words.bio

    const details = {}
    if (!form.title.trim()) details.title = words.title
    if (!form.hasCover && !form.coverFile) details.cover = words.cover
    const blurb = form.blurb.trim().length
    if (blurb < rules.min_description) {
      details.blurb = fill(words.blurb, { min: rules.min_description, left: rules.min_description - blurb })
    }
    if (form.categories.length === 0) details.categories = words.categories_none
    else if (form.categories.length > rules.max_categories) details.categories = fill(words.categories_many, { max: rules.max_categories })
    if (form.series.trim() && form.seriesNumber < 1) details["series-number"] = words.series_number

    const distribution = {}
    if (form.scope === "selected" && form.territories.length === 0) distribution.territories = words.territories
    if (!form.releaseDate) distribution["release-date"] = words.release_date
    if (form.price < rules.min_price || form.price > rules.max_price) distribution.price = words.price

    const payouts = {}
    if (!form.stripe) payouts.stripe = words.stripe
    const missing = this.agreementsValue.filter((each) => !form.agreements.includes(each.value))
    if (missing.length > 0) payouts.agreements = fill(words.agreements, { names: missing.map((each) => each.label).join(", ") })

    const finalize = {}
    if (!form.confirmed) finalize.confirm = words.confirm

    return [ profile, details, distribution, payouts, finalize ]
  }

  // --- writing it down ------------------------------------------------------

  #render() {
    const words = this.wordsValue
    const form = this.#form()
    const errors = this.#errors(form)
    const shown = errors.map((each, index) => (this.#attempted.has(index) ? each : {}))

    // The fields' own statuses: an error once its step is checked.
    for (const key of [ "author-name", "bio", "title", "blurb", "categories", "series-number", "territories", "release-date", "price", "agreements" ]) {
      this.#status(key, shown.find((each) => each[key])?.[key])
    }
    this.#status("cover-art", shown[1].cover)
    this.#marks("stripe-error").forEach((box) => hide(box, !shown[3].stripe))
    this.#confirmError(shown[4].confirm)
    shown.forEach((each, index) => this.#blockStep(index, Object.keys(each).length > 0))

    this.#renderCover(form)
    this.#renderSeriesNumber(!form.series.trim())
    this.#marks("territories").forEach((box) => hide(box, form.scope !== "selected"))
    setText(this.#byId("sales-model-desc"), this.salesModelsValue[form.salesModel] ?? "")
    this.#renderStripe(form.stripe)
    this.#renderReview(form)

    // The step on show, both steppers and the footer.
    this.stepsValue.forEach((_, index) => this.#marks("panel", index).forEach((panel) => hide(panel, index !== this.#step)))
    for (const name of STEPPERS) {
      setAttr(this.#byId(name), "data-community--astryx-component-stepper-active-step-value", String(this.#step))
    }
    this.#writeFigure("next", this.#step === this.#lastStep() ? words.submit : words.continue)
    this.#marks("back").forEach((button) => setAttr(button, "aria-disabled", this.#step === 0 ? "true" : null))
    this.#renderTips()
  }

  // The kept cover's card, its name, the dropzone's words, and the tools
  // that need a cover.
  #renderCover(form) {
    const words = this.wordsValue
    setAttr(this.element, `${MARK}-has-cover`, String(form.hasCover))
    this.#marks("cover-card").forEach((card) => hide(card, !form.hasCover))
    this.#marks("cover-image").forEach((image) => {
      setAttr(image, "alt", fill(words.cover_alt, { title: form.title.trim() || words.cover_alt_blank }))
    })
    const prompt = this.#byId("cover")?.closest('[data-slot="astryx-component-file-input"]')
      ?.querySelector('[data-slot="astryx-component-file-input-prompt"]')
    setText(prompt, form.hasCover ? words.drop_replace : words.drop_first)
    this.#marks("cover-tool").forEach((button) => setAttr(button, "aria-disabled", form.hasCover ? null : "true"))
    this.#marks("remove-cover").forEach((button) => hide(button, !form.hasCover))
  }

  // The series number takes no input while no series is named: the
  // number input's disabled state, written in the browser.
  #renderSeriesNumber(disabled) {
    const input = this.#byId("series-number")
    const root = input?.closest('[data-slot="astryx-component-number-input"]')
    if (!root) return

    setAttr(root, NUMBER_DISABLED, String(disabled))
    setAttr(root, "data-disabled", disabled ? "" : null)
    setAttr(input.closest(FIELD), "data-disabled", disabled ? "true" : null)
    setAttr(input, "aria-disabled", disabled ? "true" : null)
    setAttr(input, "readonly", disabled ? "" : null)
  }

  // The Stripe account: its dot, its words, and which button shows.
  #renderStripe(linked) {
    const words = this.wordsValue
    const dot = this.#byId("stripe-dot")
    setAttr(dot, "data-variant", linked ? "success" : "warning")
    setAttr(dot, "aria-label", linked ? words.linked : words.not_linked)
    this.#writeFigure("stripe-note", linked ? words.linked_note : words.not_linked_note)
    const connect = this.#byId("stripe")
    const manage = this.#byId("stripe-manage")
    if (connect) hide(connect, linked)
    if (manage) hide(manage, !linked)
  }

  // The review step's rows, each derived from the fields.
  #renderReview(form) {
    const words = this.wordsValue
    const series = form.series.trim()
    const currency = (this.currenciesValue[form.currency] ?? "").split(" — ")[0].toLowerCase()
    const chosen = this.categoriesValue.filter((each) => form.categories.includes(each.value)).map((each) => each.label)
    const availability = { worldwide: words.worldwide, exclusive: words.exclusive }[form.scope] ??
      fill(words.territory_count, { count: form.territories.length })
    this.#writeFigure("review-title", form.title.trim() || words.blank)
    this.#writeFigure("review-author", form.penName.trim() || form.authorName.trim() || words.blank)
    this.#writeFigure("review-series", series ? fill(words.series_book, { series, number: numberText(form.seriesNumber) }) : words.standalone)
    this.#writeFigure("review-language", this.languagesValue[form.language] ?? form.language)
    this.#writeFigure("review-categories", chosen.length === 0 ? words.blank : chosen.join(", "))
    this.#writeFigure("review-availability", availability)
    this.#writeFigure("review-release", form.releaseDate || words.blank)
    this.#writeFigure("review-price", fill(words.price_value, { price: usd(form.price), currency }))
    this.#writeFigure("review-advisory", form.explicit ? words.explicit : words.none)
    this.#writeFigure("review-lending", form.lending ? words.lending : words.no_lending)
  }

  // The tips: the focused field's, else the shown step's.
  #renderTips() {
    const tips = (this.#helpKey && this.helpValue[this.#helpKey]) || this.stepsValue[this.#step]?.help || []
    this.element.querySelectorAll(`[${MARK}-tip-row]`).forEach((row) => {
      const index = Number(row.getAttribute(`${MARK}-tip-row`))
      hide(row, index >= tips.length)
      if (index < tips.length) this.#writeFigure(`tip-${index}`, tips[index])
    })
  }

  // --- a field's status -----------------------------------------------------

  // Writes the field's status and message values (the field draws the
  // status from them); nothing is written that already holds.
  #status(key, message, type = "error") {
    const field = this.#byId(key)?.closest(FIELD)
    if (!field) return

    setAttr(field, MESSAGE_VALUE, message || "")
    setAttr(field, STATUS_VALUE, message ? type : "")
  }

  // The confirmation box has no status seam: its error box, drawn by the
  // server in a template, goes under the box's row, and the box is marked
  // invalid and described by it.
  #confirmError(message) {
    const box = this.#byId("confirm")
    const root = box?.closest('[data-slot="astryx-component-checkbox-input"]')
    if (!root) return

    const statusId = `${this.idValue}-confirm-status`
    const current = root.querySelector(`#${CSS.escape(statusId)}`)
    if (message && !current) {
      const model = this.#byId("confirm-error")?.content?.firstElementChild
      if (model) root.appendChild(model.cloneNode(true))
    } else if (!message && current) {
      current.remove()
    }
    const described = (box.getAttribute("aria-describedby") ?? "").split(" ").filter((each) => each && each !== statusId)
    if (message) described.push(statusId)
    setAttr(box, "aria-describedby", described.length > 0 ? described.join(" ") : null)
    setAttr(box, "aria-invalid", message ? "true" : null)
  }

  // --- a step broken in the steppers -----------------------------------------

  // A stepper paints a step's status from data-status on the step, its
  // indicator and its label; the warning glyph, the status word and the
  // button's name come from the stepper rendered with every step in error,
  // in its template. Both steppers, the rail's and the header's, follow.
  #blockStep(index, on) {
    if ((this.#blocked.get(index) ?? false) === on) return
    this.#blocked.set(index, on)

    const model = this.#byId("model-stepper")?.content?.querySelector(`${STEP}[data-index="${index}"]`)
    if (!model) return

    const word = model.querySelector(STATUS_TEXT)?.textContent ?? ""
    const name = model.querySelector(TARGET)?.getAttribute("data-name") ?? ""
    const glyphs = Array.from(model.querySelector(INDICATOR)?.children ?? [])

    for (const stepper of STEPPERS.map((each) => this.#byId(each)).filter(Boolean)) {
      const step = stepper.querySelector(`${STEP}[data-index="${index}"]`)
      if (!step) continue

      const entry = stepper.querySelector(`${ENTRY}[data-index="${index}"]`)
      for (const scope of [ step, entry ].filter(Boolean)) {
        for (const part of [ scope, ...scope.querySelectorAll(PAINTED) ]) setAttr(part, "data-status", on ? "error" : null)
        for (const indicator of scope.querySelectorAll(INDICATOR)) {
          if (!this.#saved.has(indicator)) {
            this.#saved.set(indicator, { children: Array.from(indicator.children), form: indicator.getAttribute("data-indicator") })
          }
          const saved = this.#saved.get(indicator)
          indicator.replaceChildren(...(on ? glyphs.map((glyph) => glyph.cloneNode(true)) : saved.children))
          setAttr(indicator, "data-indicator", on ? "custom" : saved.form)
        }
        for (const text of scope.querySelectorAll(STATUS_TEXT)) {
          if (!this.#saved.has(text)) this.#saved.set(text, { text: text.textContent, progress: text.getAttribute("data-progress") })
          const saved = this.#saved.get(text)
          setText(text, on ? word : saved.text)
          setAttr(text, "data-progress", on ? null : scope === step ? step.getAttribute("data-progress") : saved.progress)
        }
      }

      const target = step.querySelector(TARGET)
      if (!target?.hasAttribute("data-name")) continue
      if (!this.#saved.has(target)) {
        this.#saved.set(target, { name: target.getAttribute("data-name"), completed: target.getAttribute("data-completed-name") })
      }
      const saved = this.#saved.get(target)
      setAttr(target, "data-name", on ? name : saved.name)
      setAttr(target, "data-completed-name", on ? name : saved.completed)
      setAttr(target, "aria-label", target.getAttribute(step.getAttribute("data-progress") === "completed" ? "data-completed-name" : "data-name"))
    }
  }

  // --- small parts ------------------------------------------------------------

  #byId(key) {
    return document.getElementById(`${this.idValue}-${key}`)
  }

  #marks(name, value = "") {
    return this.element.querySelectorAll(`[${MARK}-${name}="${value}"]`)
  }

  #writeFigure(name, text) {
    this.#marks("figure", name).forEach((element) => setText(element, text))
  }

  // A hidden field's value, written only when it changes.
  #write(key, value) {
    const field = this.#byId(key)
    if (field && field.value !== value) field.value = value
  }
}

// Whether a press landed on a control that refuses it (aria-disabled).
function held(event) {
  return event?.currentTarget?.getAttribute?.("aria-disabled") === "true"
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
  return template.replace(/%\{(\w+)\}/g, (_, key) => String(values[key] ?? ""))
}

// A number as the original prints it, or nothing for no number.
function numberText(number) {
  return Number.isFinite(number) ? String(number) : ""
}

// The original's price: dollars with two decimals.
function usd(amount) {
  return Number.isFinite(amount) ? `$${amount.toFixed(2)}` : "—"
}
