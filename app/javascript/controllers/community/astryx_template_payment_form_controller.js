// The payment form block's browser work, nothing the server owns:
//
// - Place Order marks the form submitted and checks it: every required
//   field left empty shows "Required" as its error. From then on every
//   change checks again, so an error clears as its field is filled and
//   returns if it is emptied. The billing fields count only while "Use
//   shipping address as billing address" is unchecked. A form with errors
//   does not post; one with none posts, or, while the block has no address
//   (demo), shows the demo toast, as the original does.
// - The delivery choice writes the summary's Shipping and Total from the
//   figures the server wrote for each choice.
// - The demo buttons stamp their toasts from the block's templates, one of
//   each kind at a time, so a second press replaces the first; a Remove
//   confirmation shows its toast when its action is chosen.
// - Enter in the promo code field does not place the order.
//
// Each required field takes the field's status seam (live_status: true):
// a check writes the field's status and message values on its root, and
// the field draws the error itself (its edge, glyph, message, aria-invalid
// and aria-describedby) or takes it away. The input, its text and the
// chosen row stay as they are, so typing never loses focus. What the
// billing and gift boxes show needs no script: the stylesheet reads them.
// A Turbo morph puts the server's markup back, so the figures and the
// errors are written again after one.
//
// Adapted from Astryx's template-payment-form (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOAST = "poetry--core--toast"
const FIELD = '[data-slot="field"]'
const STATUS_VALUE = "data-community--astryx-component-field-status-value"
const MESSAGE_VALUE = "data-community--astryx-component-field-message-value"
const CHOSEN = "data-community--astryx-component-selector-value-value"
const MARK = "data-astryx-template-payment-form"

export default class extends Controller {
  static targets = ["check", "billingSame", "delivery"]
  static values = {
    id: String,
    demo: Boolean,
    required: { type: String, default: "Required" },
    figures: Object
  }

  #submitted = false
  #queued = false

  /**
   * Place Order: checks the form, and holds the post back when it has
   * errors, or shows the demo toast when the block has no address.
   *
   * @param {SubmitEvent} event
   */
  submit(event) {
    this.#submitted = true
    if (!this.#check()) {
      event.preventDefault()
      return
    }
    if (!this.demoValue) return

    event.preventDefault()
    this.#toast("place-order")
  }

  /**
   * A change anywhere in the block: the delivery choice's figures, then a
   * check once the form has been submitted.
   */
  edited() {
    this.#figures()
    this.refresh()
  }

  /** After the first Place Order, any change checks the form again, once the event is done. */
  refresh() {
    if (!this.#submitted || this.#queued) return

    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      this.#check()
    })
  }

  /** A Turbo morph put the server's markup back: the figures and errors are written again. */
  morphed() {
    this.#figures()
    this.refresh()
  }

  /**
   * A demo button: its toast.
   *
   * @param {MouseEvent} event
   */
  toast(event) {
    const key = event.currentTarget.dataset.astryxTemplatePaymentFormToast
    if (key) this.#toast(key)
  }

  /**
   * A Remove confirmation's action, chosen: its toast, as the dialog closes.
   *
   * @param {MouseEvent} event
   */
  confirmed(event) {
    const action = event.target.closest?.("[data-slot='alert-dialog-action']")
    if (!action || !event.currentTarget.contains(action)) return

    const key = action.dataset.astryxTemplatePaymentFormToast
    if (key) this.#toast(key)
  }

  /**
   * Enter in a field that sits beside its own button: no implicit submit.
   *
   * @param {KeyboardEvent} event
   */
  holdEnter(event) {
    if (event.target.matches?.("input")) event.preventDefault()
  }

  // Every required field: marks each, and answers whether all are filled.
  // A billing field is required only while the billing box is unchecked.
  #check() {
    const billing = !this.#billingSame()
    let valid = true
    for (const check of this.checkTargets) {
      const counts = billing || !check.hasAttribute(`${MARK}-billing`)
      const empty = counts && !this.#filled(check)
      this.#mark(check, empty)
      if (empty) valid = false
    }
    return valid
  }

  // What the field holds: a selector's chosen value, or the text typed.
  #filled(check) {
    const selector = check.querySelector(`[${CHOSEN}]`)
    const words = selector ? selector.getAttribute(CHOSEN) : check.querySelector("input:not([type='hidden']), textarea")?.value
    return (words ?? "").trim() !== ""
  }

  #billingSame() {
    if (!this.hasBillingSameTarget) return true

    const input = this.billingSameTarget.querySelector("input[type='checkbox']")
    if (input) return input.checked
    return this.billingSameTarget.querySelector("[role='checkbox']")?.getAttribute("aria-checked") === "true"
  }

  // The field's status and message values: its error while empty, none
  // once filled. Nothing is written that already holds.
  #mark(check, invalid) {
    const field = check.querySelector(FIELD)
    if (!field) return

    write(field, MESSAGE_VALUE, invalid ? this.requiredValue : "")
    write(field, STATUS_VALUE, invalid ? "error" : "")
  }

  // Shipping and Total for the chosen delivery, as the server wrote them.
  #figures() {
    if (!this.hasDeliveryTarget) return

    const chosen = this.deliveryTarget.querySelector("input[type='radio']:checked")?.value
    const figures = chosen && this.figuresValue[chosen]
    if (!figures) return

    for (const [name, words] of Object.entries(figures)) {
      this.element.querySelectorAll(`[${MARK}-figure="${name}"]`).forEach((figure) => {
        if (figure.textContent !== words) figure.textContent = words
      })
    }
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does. Every Remove toast is one kind.
  #toast(key) {
    const template = document.getElementById(`${this.idValue}-toast-${key}`)
    if (!template) return

    const kind = template.content.firstElementChild?.dataset.astryxTemplatePaymentFormToastKey
    if (kind) {
      document.querySelectorAll(`[data-astryx-template-payment-form-toast-key="${CSS.escape(kind)}"]`).forEach((toast) => {
        this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
      })
    }
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }
}

function write(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}
