// The form wizard's browser work, nothing the server owns. The server
// renders every step's panel, every field once (each checked field with the
// field's status seam, live_status: true), the review rows and the cost
// estimate as they read at load; this controller keeps them in step with the
// fields:
//
// - one rule set, a pure function of the fields, is read by Next, the
//   stepper's error status and the review step's list of broken steps;
//   errors show on a step only once Next (or a press on a later step) was
//   pressed on it, and then follow every edit until fixed;
// - Next checks the shown step: with a problem it writes each field's
//   status and message values (the field draws its own status from them)
//   and focuses the first field in error; on the last step a broken earlier
//   step is shown instead, and else the form posts (with an address) or the
//   demo toast shows; Back, Skip (which clears what the team step collects),
//   a press on a step and the review's Go to move between the panels;
// - the review rows, the cost estimate, the URL's description, the seat
//   limit and the counter are derived on every change, never copied on a
//   step.
//
// A Turbo morph puts the server's markup back, so everything is written
// again after one.
//
// Adapted from Astryx's template-form-wizard (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's page.tsx
// as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const FIELD = '[data-slot="field"]'
const STEP = '[data-slot="astryx-component-stepper-step"]'
const ENTRY = '[data-slot="astryx-component-stepper-summary-entry"]'
const TARGET = '[data-slot="astryx-component-stepper-target"]'
const INDICATOR = '[data-slot="astryx-component-stepper-indicator"]'
const STATUS_TEXT = '[data-slot="astryx-component-stepper-status-text"]'
const PAINTED = '[data-slot="astryx-component-stepper-indicator"], [data-slot="astryx-component-stepper-label"]'
const TOAST = "poetry--core--toast"
const MARK = "data-astryx-template-form-wizard"

// The field's status seam: the values a host writes on its root.
const STATUS_VALUE = "data-community--astryx-component-field-status-value"
const MESSAGE_VALUE = "data-community--astryx-component-field-message-value"
const MAX_VALUE = "data-community--astryx-component-number-input-max-value"

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/
const SLUG = /^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$/

// The fields each step checks, in the order they show: the first with a
// problem takes focus.
const STEP_FIELDS = [ [ "name", "slug" ], [ "invites" ], [ "seats" ], [ "terms" ] ]

export default class extends Controller {
  static targets = [ "form" ]
  static values = {
    id: String,
    steps: Array,
    regions: Object,
    visibilities: Object,
    roles: Object,
    plans: Array,
    addons: Array,
    taken: Array,
    words: Object,
    posts: Boolean
  }

  #step = 0
  #attempted = new Set()
  #blocked = new Map()
  #saved = new WeakMap()
  #posting = false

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

  /** Next, or Create workspace on the last step. */
  next() {
    this.#attempted.add(this.#step)
    const errors = this.#errors()
    if (Object.keys(errors[this.#step]).length > 0) {
      this.#render()
      this.#focusInvalid(errors)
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
      this.#toast("create")
      return
    }
    this.#show(this.#step + 1)
  }

  /** Back: no check, nothing marked; on the first step it keeps its stop and does nothing. */
  back(event) {
    if (event?.currentTarget?.getAttribute("aria-disabled") === "true") return

    this.#show(Math.max(0, this.#step - 1))
  }

  /** Skip declines the step: what it collects is cleared, nothing is checked. */
  skip() {
    for (const key of [ "invites", "note" ]) {
      const area = this.#byId(key)
      if (area && area.value !== "") {
        area.value = ""
        area.dispatchEvent(new Event("input", { bubbles: true }))
      }
    }
    this.#show(Math.min(this.#lastStep(), this.#step + 1))
  }

  /** A press on a step: leaving forward asserts the step is done, leaving back does not. */
  stepClick(event) {
    event.preventDefault()
    const index = Number(event.detail?.index)
    if (!Number.isInteger(index)) return

    if (index > this.#step) this.#attempted.add(this.#step)
    this.#show(index)
  }

  /** The review banner's Go to: the first broken step. */
  goTo(event) {
    const index = Number(event.currentTarget.getAttribute(`${MARK}-go-to`))
    if (Number.isInteger(index)) this.#show(index)
  }

  /** Cancel: its demo toast. */
  cancel() {
    this.#toast("cancel")
  }

  /** Any edit: everything is derived again. */
  edited() {
    this.#render()
  }

  /** The form posts only when Create workspace sends it. */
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

  // The first field in error on the shown step, in the order the fields
  // show. Read from the errors, not the page: a field draws its status a
  // moment after its values are written.
  #focusInvalid(errors) {
    const key = STEP_FIELDS[this.#step].find((each) => errors[this.#step][each])
    if (key) this.#byId(key)?.focus()
  }

  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-form-wizard-toast-key="${name}"]`).forEach((toast) => {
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
    const seats = this.#byId("seats")?.closest('[data-slot="astryx-component-number-input"]')?.querySelector('input[type="hidden"]')?.value ?? ""
    return {
      name: text("name"),
      slug: text("slug"),
      region: this.#byId("region")?.closest('[data-slot="astryx-component-selector"]')?.querySelector('input[type="hidden"]')?.value ?? "",
      visibility: radio("visibility"),
      invites: text("invites"),
      role: radio("role"),
      sendNow: checked("send-now"),
      plan: radio("plan"),
      seats: seats === "" ? 0 : Number(seats),
      addons: Array.from(this.#byId("addons")?.querySelectorAll('input[type="checkbox"]:checked') ?? [], (input) => input.value),
      terms: checked("terms")
    }
  }

  #derive(form = this.#form()) {
    const emails = form.invites.split(/[\n,]/).map((line) => line.trim()).filter(Boolean)
    const plan = this.plansValue.find((each) => each.id === form.plan) ?? this.plansValue[0]
    const addons = this.addonsValue.filter((each) => form.addons.includes(each.id))
    const addonPrice = addons.reduce((sum, each) => sum + each.price, 0)
    return { emails, plan, addons, addonPrice, perSeat: plan.price + addonPrice }
  }

  // One rule set, keyed by step, each step's problems in the order its
  // fields show.
  #errors(form = this.#form(), derived = this.#derive(form)) {
    const words = this.wordsValue
    const { emails, plan } = derived

    const workspace = {}
    if (!form.name.trim()) workspace.name = words.name
    if (!form.slug.trim()) workspace.slug = words.slug_empty
    else if (!SLUG.test(form.slug)) workspace.slug = words.slug_pattern
    else if (this.takenValue.includes(form.slug)) workspace.slug = fill(words.slug_taken, { slug: form.slug })

    const team = {}
    const invalid = emails.filter((email) => !EMAIL.test(email))
    if (invalid.length > 0) team.invites = fill(words.invites_invalid, { emails: invalid.join(", ") })

    const planStep = {}
    if (form.seats < 1) planStep.seats = words.seats_none
    else if (form.seats > plan.seat_limit) planStep.seats = fill(words.seats_limit, { plan: plan.label, limit: plan.seat_limit })
    else if (form.seats < emails.length + 1) planStep.seats = fill(count(words, "seats_invites", emails.length), { seats: emails.length + 1 })

    const review = {}
    if (!form.terms) review.terms = words.terms

    return [ workspace, team, planStep, review ]
  }

  // --- writing it down ------------------------------------------------------

  #render() {
    const words = this.wordsValue
    const form = this.#form()
    const derived = this.#derive(form)
    const errors = this.#errors(form, derived)
    const shown = errors.map((each, index) => (this.#attempted.has(index) ? each : {}))
    const { emails, plan, addons, addonPrice, perSeat } = derived

    // The fields' own statuses: an error once its step is attempted; the
    // addresses say how many are ready otherwise.
    this.#status("name", shown[0].name)
    this.#status("slug", shown[0].slug)
    if (shown[1].invites) this.#status("invites", shown[1].invites)
    else if (emails.length > 0) this.#status("invites", count(words, "invites_ready", emails.length), "success")
    else this.#status("invites", "")
    this.#status("seats", shown[2].seats)
    this.#termsError(shown[3].terms)
    shown.forEach((each, index) => this.#blockStep(index, Object.keys(each).length > 0))

    // What the fields describe as they change.
    setText(this.#byId("slug-desc"), fill(words.url, { slug: form.slug.trim() || words.url_placeholder }))
    setText(this.#byId("seats-desc"), fill(words.seats_hint, { plan: plan.label, limit: plan.seat_limit }))
    const seatsRoot = this.#byId("seats")?.closest('[data-slot="astryx-component-number-input"]')
    if (seatsRoot) setAttr(seatsRoot, MAX_VALUE, String(plan.seat_limit))
    setAttr(this.#byId("seats"), "aria-valuemax", String(plan.seat_limit))
    const note = this.#byId("note")?.closest(FIELD)
    if (note) hide(note, !form.sendNow)

    // The cost estimate and the review rows.
    const seats = count(words, "seat", form.seats)
    let detail = fill(words.cost_detail, { seats, per_seat: money(perSeat) })
    if (addonPrice > 0) detail += fill(words.cost_addons, { plan: money(plan.price), addons: money(addonPrice) })
    this.#write("cost-detail", detail)
    this.#write("cost-total", money(perSeat * form.seats))
    this.#write("review-name", form.name.trim() || words.blank)
    this.#write("review-url", fill(words.url, { slug: form.slug.trim() || words.blank }))
    this.#write("review-region", this.regionsValue[form.region] ?? form.region)
    this.#write("review-visibility", this.visibilitiesValue[form.visibility] ?? "")
    this.#write("review-invitations", emails.length === 0
      ? words.none
      : count(words, "invitations", emails.length, { role: this.rolesValue[form.role] ?? "" }) + (form.sendNow ? "" : words.sent_later))
    this.#write("review-plan", fill(plan.price === 0 ? words.plan_free : words.plan_paid, { plan: plan.label, price: money(plan.price) }))
    this.#write("review-addons", addons.length === 0 ? words.none : addons.map((each) => each.label).join(", "))
    this.#write("review-cost", fill(words.cost, { total: money(perSeat * form.seats), seats }))

    // The steps left broken, on the review step.
    const outstanding = this.stepsValue
      .map((step, index) => ({ label: step.label, index, issues: Object.values(shown[index]) }))
      .filter((each) => each.index !== this.#step && each.issues.length > 0)
    this.#marks("outstanding").forEach((banner) => {
      hide(banner, outstanding.length === 0)
      if (outstanding.length === 0) return
      setText(banner.querySelector('[data-slot="astryx-component-banner-title"]'), count(words, "attention", outstanding.length))
    })
    this.stepsValue.forEach((_, index) => {
      const entry = outstanding.find((each) => each.index === index)
      this.#marks("issue", index).forEach((row) => hide(row, !entry))
      if (entry) this.#write(`issues-${index}`, entry.issues.join(" "))
    })
    if (outstanding.length > 0) {
      this.#write("go-to", fill(words.go_to, { step: outstanding[0].label }))
      this.element.querySelectorAll(`[${MARK}-go-to]`).forEach((button) => setAttr(button, `${MARK}-go-to`, String(outstanding[0].index)))
    }

    // The step on show, the stepper and the footer.
    this.stepsValue.forEach((_, index) => this.#marks("panel", index).forEach((panel) => hide(panel, index !== this.#step)))
    const stepper = this.#byId("stepper")
    if (stepper) setAttr(stepper, "data-community--astryx-component-stepper-active-step-value", String(this.#step))
    this.#write("counter", fill(words.counter, { step: this.#step + 1, count: this.stepsValue.length }))
    this.#write("next", this.#step === this.#lastStep() ? words.create : words.next)
    this.#marks("skip").forEach((button) => hide(button, !this.stepsValue[this.#step]?.optional))
    this.#marks("back").forEach((button) => setAttr(button, "aria-disabled", this.#step === 0 ? "true" : null))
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

  // The terms box has no status seam: its error box, drawn by the server
  // in a template, goes under the box's row, and the box is marked invalid
  // and described by it.
  #termsError(message) {
    const box = this.#byId("terms")
    const root = box?.closest('[data-slot="astryx-component-checkbox-input"]')
    if (!root) return

    const statusId = `${this.idValue}-terms-status`
    const current = root.querySelector(`#${CSS.escape(statusId)}`)
    if (message && !current) {
      const model = this.#byId("terms-error")?.content?.firstElementChild
      if (model) root.appendChild(model.cloneNode(true))
    } else if (!message && current) {
      current.remove()
    }
    const described = (box.getAttribute("aria-describedby") ?? "").split(" ").filter((each) => each && each !== statusId)
    if (message) described.push(statusId)
    setAttr(box, "aria-describedby", described.length > 0 ? described.join(" ") : null)
    setAttr(box, "aria-invalid", message ? "true" : null)
  }

  // --- a step broken in the stepper ------------------------------------------

  // The stepper paints a step's status from data-status on the step, its
  // indicator and its label, and draws the error glyph in the indicator;
  // the glyph, the status word and the button's name come from the stepper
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

  // --- small parts ------------------------------------------------------------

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
  if (element.hidden !== hidden) element.hidden = hidden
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

// The one or other form of a counted sentence, its count filled in.
function count(words, key, number, values = {}) {
  return fill(words[`${key}_${number === 1 ? "one" : "other"}`], { count: number, ...values })
}

// The original's money: "$0", else whole dollars grouped in English.
function money(amount) {
  return amount === 0 ? "$0" : `$${amount.toLocaleString("en-US")}`
}
