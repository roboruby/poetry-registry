// The login split block's browser work: Login's check, its busy wait, the
// failure, the signed-in state and the provider toasts.
//
// - Login with the email or the password empty fails at once: the
//   password field shows its error and the Forgot your password link shows
//   under it. Typing in the password clears both; typing in the email does
//   not.
// - Login with both filled clears a failure and turns busy (the button's
//   loading look, copied from a server-rendered model in a <template>).
//   While the block has no address (demo), it stays busy for two seconds
//   and then the form is replaced by the signed-in state and the sign-up
//   line goes, as the original's does; with an address, the form posts and
//   the button stays busy until Turbo's submission ends.
// - A provider button stamps its toast; a second press replaces the first,
//   as the original's uniqueID does.
//
// The password takes the field's status seam (live_status: true): a
// failure writes the field's status and message values on its root, and
// the field draws the error itself (its edge, glyph, message, aria-invalid
// and aria-describedby) or takes it away.
//
// Adapted from Astryx's template-login-split (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const FIELD = '[data-slot="field"]'
const STATUS_VALUE = "data-community--astryx-component-field-status-value"
const MESSAGE_VALUE = "data-community--astryx-component-field-message-value"
const TOAST = "poetry--core--toast"
const BUSY_PART = "data-astryx-template-login-split-busy"

export default class extends Controller {
  static targets = ["forgot", "login", "busy", "form", "success", "signup"]
  static values = {
    id: String,
    demo: Boolean,
    message: String,
    delay: { type: Number, default: 2000 }
  }

  #failed = false
  #busy = false
  #added = []
  #refocus = false
  #timer = null

  disconnect() {
    clearTimeout(this.#timer)
    this.#timer = null
    this.#setBusy(false)
  }

  /**
   * Login: fails at once with a field empty; otherwise turns busy, and in
   * the demo fails when the wait is over.
   *
   * @param {SubmitEvent} event
   */
  submit(event) {
    if (this.#busy) {
      event.preventDefault()
      return
    }
    if (!this.#input("email")?.value || !this.#input("password")?.value) {
      event.preventDefault()
      this.#fail(true)
      return
    }

    this.#fail(false)
    this.#setBusy(true)
    if (!this.demoValue) return

    event.preventDefault()
    this.#timer = setTimeout(() => {
      this.#timer = null
      this.#setBusy(false)
      this.#signIn()
    }, this.delayValue)
  }

  /**
   * Typing in the password clears a failure; typing in the email does not.
   *
   * @param {InputEvent} event
   */
  typed(event) {
    if (this.#failed && event.target === this.#input("password")) this.#fail(false)
  }

  /** A real post has ended: Login is ready again. */
  ended() {
    if (!this.demoValue) this.#setBusy(false)
  }

  /**
   * A provider button: its toast.
   *
   * @param {MouseEvent} event
   */
  toast(event) {
    const key = event.currentTarget.dataset.astryxTemplateLoginSplitToast
    if (!key) return

    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-login-split-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }

  // The signed-in state: the form and the sign-up line give way to it.
  #signIn() {
    if (this.hasFormTarget) this.formTarget.hidden = true
    if (this.hasSuccessTarget) this.successTarget.hidden = false
    if (this.hasSignupTarget) this.signupTarget.hidden = true
  }

  #input(key) {
    return document.getElementById(`${this.idValue}-${key}`)
  }

  // The failure: the password field's error and the Forgot password link,
  // shown or taken away together.
  #fail(on) {
    this.#failed = on
    const field = this.#input("password")?.closest(FIELD)
    if (field) {
      write(field, MESSAGE_VALUE, on ? this.messageValue : "")
      write(field, STATUS_VALUE, on ? "error" : "")
    }
    if (this.hasForgotTarget && this.forgotTarget.hidden === on) this.forgotTarget.hidden = !on
  }

  // The busy look: the model's spinner and hidden "Loading", and the
  // attributes it carries that Login lacks (disabled, aria-busy,
  // data-loading). Clearing takes back exactly what was added, and gives
  // focus back to Login when the busy look took it away.
  #setBusy(on) {
    if (on === this.#busy || !this.hasLoginTarget) return
    this.#busy = on
    const button = this.loginTarget

    if (on) {
      const model = this.hasBusyTarget ? this.busyTarget.content.querySelector('[data-slot="button"]') : null
      if (!model) return

      this.#refocus = document.activeElement === button
      this.#added = model.getAttributeNames().filter((name) => !button.hasAttribute(name))
      for (const name of this.#added) button.setAttribute(name, model.getAttribute(name))
      for (const part of model.querySelectorAll(':scope > [data-slot="spinner"], :scope > .sr-only')) {
        const copy = part.cloneNode(true)
        copy.setAttribute(BUSY_PART, "")
        if (copy.matches('[data-slot="spinner"]')) button.prepend(copy)
        else button.append(copy)
      }
      return
    }

    for (const name of this.#added) button.removeAttribute(name)
    this.#added = []
    button.querySelectorAll(`[${BUSY_PART}]`).forEach((part) => part.remove())
    if (this.#refocus && (!document.activeElement || document.activeElement === document.body)) button.focus({ preventScroll: true })
    this.#refocus = false
  }
}

function write(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}
