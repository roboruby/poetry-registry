// The checkout wizard's browser work, nothing the server owns. The server
// renders every step, both summaries and each field's status once more
// inside a <template>; this controller keeps them in step with the form:
//
// - the summary is derived from the form on every change (quantities,
//   Remove, the promo code, the delivery choice), never saved on a step:
//   line prices, the item count, subtotal, discount, delivery, tax, total,
//   the free-shipping note and the Pay label;
// - Continue checks the current step and, when it fails, lays each field's
//   error status over the field (its own markup, from its template),
//   blocks the step's indicator in the stepper with the error glyph and
//   focuses the first invalid control; a step once attempted keeps showing
//   its errors as they change, until fixed;
// - Back, and a press on a step (forward presses check every step between),
//   move the stepper and show its step; the last step's Pay completes the
//   order on the page, or lets the form post when it has an address;
// - the country relabels the postal code and shows the state only for the
//   US; the gift box rewords the delivery note; the billing box shows its
//   note.
//
// A Turbo morph puts the server's markup back, so everything is written
// again after one.
//
// Adapted from Astryx's template-checkout-wizard (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const FIELD = '[data-slot="field"]'
const STEP = '[data-slot="astryx-component-stepper-step"]'
const ENTRY = '[data-slot="astryx-component-stepper-summary-entry"]'
const TARGET = '[data-slot="astryx-component-stepper-target"]'
const STATUS_TEXT = '[data-slot="astryx-component-stepper-status-text"]'
const PAINTED = '[data-slot="astryx-component-stepper-indicator"], [data-slot="astryx-component-stepper-label"]'
const FOCUSABLE = 'input:not(:disabled), button:not(:disabled), select:not(:disabled), textarea:not(:disabled), [tabindex]:not([tabindex="-1"])'
const MARK = "data-astryx-template-checkout-wizard"

// The attributes a status changes on a field's own elements.
const STATUS_MARKS = [ "data-status", "data-invalid", "aria-invalid", "aria-describedby" ]

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/
const EXPIRY = /^\d{2}\s?\/\s?\d{2}$/
const CVC = /^\d{3,4}$/

// The fields each step checks, in the order they show.
const STEP_FIELDS = [
  [],
  [ "email", "first-name", "last-name", "address", "city", "state", "postal-code" ],
  [ "delivery" ],
  [ "card-number", "card-name", "expiry", "cvc" ]
]

export default class extends Controller {
  static targets = [ "form" ]
  static values = {
    id: String,
    items: Array,
    promos: Object,
    deliveries: Array,
    postal: Object,
    words: Object,
    taxRate: Number,
    threshold: Number,
    posts: Boolean
  }

  #step = 0
  #attempted = new Set()
  #complete = false
  #quantities = {}
  #promoChecked = false
  #promo = null
  #overlays = new Map()
  #blocked = new Map()
  #saved = new WeakMap()

  connect() {
    this.#quantities = Object.fromEntries(this.itemsValue.map((item) => [ item.id, item.qty ]))
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#overlays.clear()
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

  /** Continue, Pay, or Enter in a field: the step is checked before anything moves. */
  submit(event) {
    if (event.target !== this.formTarget) return
    if (this.#next() !== "post") event.preventDefault()
  }

  /** Back, or Continue shopping on the first step, which goes nowhere. */
  back() {
    this.#step = Math.max(0, this.#step - 1)
    this.#render()
  }

  /** A press on a step: back freely, forward only past steps that pass. */
  stepClick(event) {
    event.preventDefault()
    const index = Number(event.detail?.index)
    if (Number.isInteger(index)) this.#goTo(index)
  }

  /** A quantity committed in its field. */
  quantity(event) {
    const item = this.#itemOf(event.target)
    if (!item) return

    const value = Number(event.detail?.value)
    this.#quantities[item] = Number.isFinite(value) ? value : 0
    this.#render()
  }

  /** Remove: the quantity goes to zero, and the row with it. */
  remove(event) {
    const item = event.currentTarget.getAttribute(`${MARK}-remove`)
    if (!item) return

    this.#quantities[item] = 0
    const root = this.#byId(`quantity-${item}`)?.closest('[data-slot="astryx-component-number-input"]')
    root?.setAttribute("data-community--astryx-component-number-input-number-value", "0")
    this.#render()
  }

  /** Apply: the code as typed, upper-cased. */
  applyPromo() {
    const code = (this.#byId("promo")?.value ?? "").trim().toUpperCase()
    this.#promoChecked = code.length > 0
    this.#promo = this.promosValue[code] ? code : null
    this.#render()
  }

  /** Enter in the promo field applies it rather than continuing. */
  keydown(event) {
    if (event.key !== "Enter" || event.isComposing || event.target !== this.#byId("promo")) return

    event.preventDefault()
    this.applyPromo()
  }

  /** Any edit: typing in the promo field forgets the last check; everything is derived again. */
  edited(event) {
    if (event.type === "input" && event.target === this.#byId("promo")) {
      this.#promoChecked = false
      this.#promo = null
    }
    this.#render()
  }

  // --- the flow -------------------------------------------------------------

  #next() {
    this.#attempted.add(this.#step)
    const errors = this.#errors()
    if (Object.keys(errors[this.#step]).length > 0) {
      this.#render()
      this.#focusInvalid()
      return "blocked"
    }
    if (this.#step === STEP_FIELDS.length - 1) {
      if (this.postsValue) return "post"
      this.#complete = true
      this.#render()
      this.#markOf("thanks")?.focus()
      return "complete"
    }
    this.#step += 1
    this.#render()
    return "moved"
  }

  #goTo(index) {
    if (index <= this.#step) {
      this.#step = index
      this.#render()
      return
    }

    const errors = this.#errors()
    for (let candidate = this.#step; candidate < index; candidate += 1) {
      this.#attempted.add(candidate)
      if (Object.keys(errors[candidate]).length > 0) {
        this.#step = candidate
        this.#render()
        this.#focusInvalid()
        return
      }
    }
    this.#step = index
    this.#render()
  }

  // The first invalid control of the shown step, or the step itself when
  // the cart is what failed.
  #focusInvalid() {
    const panel = this.#markOf("panel", this.#step)
    if (!panel) return

    const invalid = panel.querySelector('[aria-invalid="true"]')
    const target = invalid?.matches("input, button, select, textarea, [tabindex]") ? invalid : invalid?.querySelector(FOCUSABLE)
    ;(target ?? panel).focus()
  }

  // --- what the form says ---------------------------------------------------

  #form() {
    const text = (key) => this.#byId(key)?.value ?? ""
    const chosen = (key) => this.#byId(key)?.closest('[data-slot="astryx-component-selector"]')?.querySelector('input[type="hidden"]')?.value ?? ""
    return {
      email: text("email"),
      firstName: text("first-name"),
      lastName: text("last-name"),
      address: text("address"),
      city: text("city"),
      postalCode: text("postal-code"),
      country: chosen("country") || "us",
      state: chosen("state"),
      delivery: this.#byId("delivery")?.querySelector('input[type="radio"]:checked')?.value ?? this.deliveriesValue[0]?.value,
      gift: Boolean(this.#byId("gift-input")?.checked),
      billing: Boolean(this.#byId("billing-input")?.checked),
      cardNumber: text("card-number"),
      cardName: text("card-name"),
      expiry: text("expiry"),
      cvc: text("cvc")
    }
  }

  #totals(form = this.#form()) {
    const items = this.itemsValue.map((item) => ({ ...item, qty: this.#quantities[item.id] ?? item.qty })).filter((item) => item.qty > 0)
    const subtotal = items.reduce((sum, item) => sum + item.price * item.qty, 0)
    const promo = this.#promo ? this.promosValue[this.#promo] : null
    const discount = promo ? subtotal * promo.rate : 0
    const option = this.deliveriesValue.find((each) => each.value === form.delivery) ?? this.deliveriesValue[0]
    const shipping = subtotal - discount >= this.thresholdValue && option.value === "standard" ? 0 : option.price
    const tax = (subtotal - discount) * this.taxRateValue
    const total = subtotal - discount + shipping + tax
    const count = items.reduce((sum, item) => sum + item.qty, 0)
    return { items, subtotal, promo, discount, option, shipping, tax, total, count }
  }

  #rule(country) {
    return this.postalValue[country] ?? this.postalValue.us
  }

  #errors(form = this.#form()) {
    const words = this.wordsValue
    const cart = {}
    if (this.#totals(form).items.length === 0) cart.items = words.cart_empty

    const shipping = {}
    if (!EMAIL.test(form.email)) shipping.email = words.email
    if (!form.firstName.trim()) shipping["first-name"] = words.required
    if (!form.lastName.trim()) shipping["last-name"] = words.required
    if (!form.address.trim()) shipping.address = words.required
    if (!form.city.trim()) shipping.city = words.required
    if (form.country === "us" && !form.state) shipping.state = words.required
    const rule = this.#rule(form.country)
    if (!new RegExp(rule.pattern, rule.flags).test(form.postalCode.trim())) shipping["postal-code"] = rule.error

    const delivery = {}
    if (form.delivery === "overnight" && form.country !== "us") delivery.delivery = words.overnight

    const payment = {}
    if (form.cardNumber.replace(/\s/g, "").length < 15) payment["card-number"] = words.card_number
    if (!form.cardName.trim()) payment["card-name"] = words.card_name
    if (!EXPIRY.test(form.expiry.trim())) payment.expiry = words.expiry
    if (!CVC.test(form.cvc.trim())) payment.cvc = words.cvc

    return [ cart, shipping, delivery, payment ]
  }

  // --- writing it down ------------------------------------------------------

  #render() {
    const words = this.wordsValue
    const form = this.#form()
    const totals = this.#totals(form)
    const errors = this.#errors(form)
    const money = (amount) => `$${amount.toFixed(2)}`
    const away = this.thresholdValue - (totals.subtotal - totals.discount)

    // The summary, in both its places.
    for (const item of this.itemsValue) {
      const qty = this.#quantities[item.id] ?? item.qty
      this.#marks("item", item.id).forEach((row) => this.#hide(row, qty <= 0))
      this.#write(`line-${item.id}`, money(item.price * qty))
      this.#write(`quantity-${item.id}`, fill(words.quantity, { variant: item.variant, qty }))
    }
    this.#write("count", fill(totals.count === 1 ? words.item_one : words.item_other, { count: totals.count }))
    this.#write("subtotal", money(totals.subtotal))
    this.#marks("row", "promo").forEach((row) => this.#hide(row, !totals.promo))
    this.#write("promo-label", totals.promo?.label ?? "")
    this.#write("discount", totals.promo ? fill(words.discount, { amount: money(totals.discount) }) : "")
    this.#write("delivery-label", fill(words.delivery, { label: totals.option.label }))
    this.#write("delivery", totals.shipping === 0 ? words.free : money(totals.shipping))
    this.#write("tax", money(totals.tax))
    this.#write("total", money(totals.total))
    this.#write("price-standard", away <= 0 ? words.free : money(this.deliveriesValue.find((each) => each.value === "standard")?.price ?? 0))
    this.#marks("row", "free-shipping").forEach((row) => {
      this.#hide(row, away <= 0)
      setText(row.querySelector('[data-slot="astryx-component-banner-title"]'), fill(words.away, { amount: money(Math.max(away, 0)) }))
    })

    // The address follows the country; the note follows the gift box.
    const rule = this.#rule(form.country)
    this.#relabel("postal-code", rule.label, rule.placeholder)
    const state = this.#byId("state")?.closest(FIELD)
    if (state) this.#hide(state, form.country !== "us")
    const note = form.gift ? words.gift : words.note
    this.#relabel("note", note.label, note.placeholder)
    setText(this.#byId("note-desc"), note.description)
    this.#marks("billing").forEach((banner) => this.#hide(banner, form.billing))

    // The promo field's own status.
    const promoText = (this.#byId("promo")?.value ?? "").trim()
    this.#overlay("promo", this.#promo ? `promo-${this.#promo}` : promoText && this.#promoChecked ? "promo-invalid" : promoText ? "promo-unchecked" : null)

    // Errors of the steps attempted, on their fields and in the stepper.
    STEP_FIELDS.forEach((keys, index) => {
      const shown = this.#attempted.has(index) ? errors[index] : {}
      for (const key of keys) {
        const model = key === "postal-code" ? `postal-code-${form.country in this.postalValue ? form.country : "us"}` : key
        this.#overlay(key, shown[key] ? model : null)
      }
      this.#blockStep(index, Object.keys(shown).length > 0)
    })
    this.#marks("cart-empty").forEach((status) => this.#hide(status, !(this.#attempted.has(0) && errors[0].items)))
    const current = this.#attempted.has(this.#step) ? Object.keys(errors[this.#step]).length : 0
    this.#marks("blocked").forEach((blocked) => {
      this.#hide(blocked, current === 0)
      const text = current === 1 ? words.blocked_one : fill(words.blocked_other, { count: current })
      if (current > 0) setText(blocked.querySelector('[data-slot="astryx-component-field-status-content"] > span:last-child'), text)
    })

    // The step on show, or the finished order.
    const last = this.#step === STEP_FIELDS.length - 1
    STEP_FIELDS.forEach((_, index) => this.#marks("panel", index).forEach((panel) => this.#hide(panel, this.#complete || index !== this.#step)))
    const stepper = this.#byId("stepper")
    if (stepper) {
      this.#hide(stepper, this.#complete)
      const value = String(this.#step)
      if (stepper.getAttribute("data-community--astryx-component-stepper-active-step-value") !== value) {
        stepper.setAttribute("data-community--astryx-component-stepper-active-step-value", value)
      }
    }
    this.#marks("actions").forEach((actions) => this.#hide(actions, this.#complete))
    this.#write("back", this.#step === 0 ? words.first_back : words.back)
    this.#write("next", last ? fill(words.pay, { total: money(totals.total) }) : words.next)
    this.#marks("done").forEach((done) => {
      this.#hide(done, !this.#complete)
      if (this.#complete) setText(done.querySelector('[data-slot="astryx-component-banner-description"]'), fill(words.confirmed, { total: money(totals.total) }))
    })
  }

  // --- a field's status, laid over it -------------------------------------

  // Shows the field's status from its template (`model` names it), or takes
  // the one shown off. Nothing is written while the right one is on.
  #overlay(key, model) {
    const current = this.#overlays.get(key)
    if ((current?.model ?? null) === model) return

    current?.undo.reverse().forEach((step) => step())
    this.#overlays.delete(key)
    if (!model) return

    const live = this.#byId(key)?.closest(FIELD)
    const source = this.#byId(`model-${model}`)?.content?.querySelector(FIELD)
    if (!live || !source) return

    const undo = []
    this.#lay(live, source, undo)
    this.#overlays.set(key, { model, undo })
  }

  // Walks the live field beside the same field rendered with its status:
  // a part both have takes the status's attributes, a part only the status
  // has (the message, the glyph) is copied in, and a part it replaces (the
  // selector's chevron) is hidden. Every change is recorded to undo.
  #lay(live, model, undo) {
    for (const name of STATUS_MARKS) {
      const want = model.getAttribute(name)
      const had = live.getAttribute(name)
      if (had === want) continue
      setAttr(live, name, want)
      undo.push(() => setAttr(live, name, had))
    }

    const kids = Array.from(live.children)
    const skipped = []
    let at = 0
    let added = false
    for (const part of Array.from(model.children)) {
      const found = kids.findIndex((kid, index) => index >= at && samePart(kid, part))
      if (found === -1) {
        const copy = part.cloneNode(true)
        live.insertBefore(copy, kids[at] ?? null)
        undo.push(() => copy.remove())
        added = true
        continue
      }
      skipped.push(...kids.slice(at, found))
      this.#lay(kids[found], part, undo)
      at = found + 1
    }
    skipped.push(...kids.slice(at))
    if (!added) return

    for (const kid of skipped) {
      if (!kid.hasAttribute("data-slot") || kid.hidden) continue
      kid.hidden = true
      undo.push(() => { kid.hidden = false })
    }
  }

  // --- a step blocked in the stepper ---------------------------------------

  // The stepper paints a step's status from data-status on the step, its
  // indicator and its label, and says it in the status words and the
  // button's name: those words come from the stepper rendered with every
  // step in error, in its template.
  #blockStep(index, on) {
    if ((this.#blocked.get(index) ?? false) === on) return
    this.#blocked.set(index, on)

    const stepper = this.#byId("stepper")
    const model = this.#byId("model-stepper")?.content?.querySelector(`${STEP}[data-index="${index}"]`)
    const step = stepper?.querySelector(`${STEP}[data-index="${index}"]`)
    if (!step || !model) return

    const word = model.querySelector(STATUS_TEXT)?.textContent ?? ""
    const name = model.querySelector(TARGET)?.getAttribute("data-name") ?? ""
    const entry = stepper.querySelector(`${ENTRY}[data-index="${index}"]`)

    for (const scope of [ step, entry ].filter(Boolean)) {
      for (const part of [ scope, ...scope.querySelectorAll(PAINTED) ]) setAttr(part, "data-status", on ? "error" : null)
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

  #markOf(name, value = "") {
    return this.element.querySelector(`[${MARK}-${name}="${value}"]`)
  }

  #write(name, text) {
    this.#marks("figure", name).forEach((element) => setText(element, text))
  }

  #hide(element, hidden) {
    if (element.hidden !== hidden) element.hidden = hidden
  }

  #itemOf(element) {
    const input = element.querySelector?.('input[data-slot="astryx-component-number-input-input"]') ?? element
    const prefix = `${this.idValue}-quantity-`
    return input?.id?.startsWith(prefix) ? input.id.slice(prefix.length) : null
  }

  // The field's label text (its first text node) and placeholder.
  #relabel(key, label, placeholder) {
    const control = this.#byId(key)
    if (!control) return

    const text = Array.from(this.element.querySelector(`label[for="${control.id}"]`)?.childNodes ?? [])
      .find((node) => node.nodeType === Node.TEXT_NODE && node.nodeValue.trim())
    if (text && text.nodeValue !== label) text.nodeValue = label
    if (control.placeholder !== placeholder) control.placeholder = placeholder
  }
}

function samePart(live, model) {
  return live.tagName === model.tagName && live.getAttribute("data-slot") === model.getAttribute("data-slot")
}

function setAttr(element, name, value) {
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
