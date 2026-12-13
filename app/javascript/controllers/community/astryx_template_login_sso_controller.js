// The SSO login block's browser work: the email check, the step it picks,
// the busy waits and the password step's failure.
//
// - Sign in and Continue with SSO are aria-disabled (dimmed, still Tab
//   stops) until the email is a valid address, checked on every keystroke.
//   Either one, or Enter in the email, continues: an address whose domain
//   has a provider step shows that step, any other the password step. The
//   email is written where those steps show it.
// - Each step is drawn once on the server, hidden but the first; showing
//   one hides the others, names the section by its h1 and, when focus was
//   in the block, moves it to that h1.
// - Continue with <provider> turns busy and stays busy (the button's
//   loading look, copied from a server-rendered model in a <template>).
// - The password step's Sign in with the password empty fails at once: the
//   field shows its error and the Forgot password link shows under it.
//   Filled, it clears a failure and turns busy; while the block has no
//   address (demo) it stays busy for two seconds and then fails, as the
//   original's does; with one, the form posts and the button stays busy
//   until Turbo's submission ends. Typing in the password clears a failure.
// - The two password fields hold one password, as the original's one state
//   does: typing in either writes the other.
// - Use a different email goes back to the email step, clearing a failure
//   and a busy button; the email keeps what was typed.
//
// The password step's field takes the field's status seam (live_status:
// true): a failure writes the field's status and message values on its
// root, and the field draws the error itself.
//
// Adapted from Astryx's template-login-sso (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const FIELD = '[data-slot="field"]'
const STATUS_VALUE = "data-community--astryx-component-field-status-value"
const MESSAGE_VALUE = "data-community--astryx-component-field-message-value"
const BUSY_PART = "data-astryx-template-login-sso-busy"
// The original's test for an address: something, an @, something, a dot,
// something, with no space and no second @.
const VALID_EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/

export default class extends Controller {
  static targets = ["panel", "continue", "address", "forgot", "signIn", "busy"]
  static values = {
    id: String,
    demo: Boolean,
    message: String,
    delay: { type: Number, default: 2000 }
  }

  #step = "email"
  #failed = false
  #busyButton = null
  #added = []
  #timer = null

  connect() {
    this.#check()
  }

  disconnect() {
    this.#clearTimer()
    this.#setBusy(null)
  }

  /**
   * The form's submit: on the email step it continues; on the password
   * step it signs in. Nothing else submits.
   *
   * @param {SubmitEvent} event
   */
  submit(event) {
    if (this.#step === "password") {
      this.#signIn(event)
      return
    }
    event.preventDefault()
    if (this.#step === "email") this.#advance()
  }

  /**
   * Every keystroke: the email re-checks the buttons, a password writes the
   * other password field, and the password step's field clears a failure.
   *
   * @param {InputEvent} event
   */
  typed(event) {
    const target = event.target
    if (target === this.#input("email")) {
      this.#check()
    } else if (target === this.#input("password")) {
      this.#mirror(this.#input("fallback-password"), target.value)
    } else if (target === this.#input("fallback-password")) {
      this.#mirror(this.#input("password"), target.value)
      if (this.#failed) this.#fail(false)
    }
  }

  /**
   * Continue with <provider>: busy, and it stays busy.
   *
   * @param {MouseEvent} event
   */
  redirect(event) {
    if (this.#busyButton) return
    this.#setBusy(event.currentTarget)
  }

  /** Use a different email: back to the email step, nothing failed or busy. */
  back() {
    this.#clearTimer()
    this.#fail(false)
    this.#setBusy(null)
    this.#show(this.#panel("email"))
  }

  /** A real post has ended: the password step's Sign in is ready again. */
  ended() {
    if (!this.demoValue && this.#step === "password") this.#setBusy(null)
  }

  // The email step's buttons follow the email: aria-disabled until it is a
  // valid address.
  #check() {
    const valid = VALID_EMAIL.test(this.#input("email")?.value ?? "")
    for (const button of this.continueTargets) {
      if (valid) button.removeAttribute("aria-disabled")
      else if (button.getAttribute("aria-disabled") !== "true") button.setAttribute("aria-disabled", "true")
    }
  }

  // Continue from the email step, to the provider's step for its domain or
  // to the password step.
  #advance() {
    const email = this.#input("email")?.value ?? ""
    if (!VALID_EMAIL.test(email)) return

    const domain = email.split("@")[1]?.toLowerCase()
    const provider = this.panelTargets.find((panel) => panel.dataset.astryxTemplateLoginSsoDomain === domain)
    for (const address of this.addressTargets) {
      if (address.textContent !== email) address.textContent = email
    }
    this.#show(provider ?? this.#panel("password"))
  }

  // The password step's Sign in: fails at once with the password empty;
  // otherwise turns busy, and in the demo fails when the wait is over.
  #signIn(event) {
    if (this.#busyButton) {
      event.preventDefault()
      return
    }
    if (!this.#input("fallback-password")?.value) {
      event.preventDefault()
      this.#fail(true)
      return
    }

    this.#fail(false)
    if (this.hasSignInTarget) this.#setBusy(this.signInTarget)
    if (!this.demoValue) return

    event.preventDefault()
    this.#timer = setTimeout(() => {
      this.#timer = null
      this.#setBusy(null)
      this.#fail(true)
    }, this.delayValue)
  }

  // One step showing, the others hidden: the new one is shown and given
  // focus (when focus was in the block) before the old one hides, so focus
  // never drops to the page on the way.
  #show(panel) {
    if (!panel) return
    const hadFocus = this.element.contains(document.activeElement)
    this.#step = panel.dataset.astryxTemplateLoginSsoStep
    if (panel.hidden) panel.hidden = false

    const heading = panel.querySelector("h1")
    if (heading?.id && this.element.getAttribute("aria-labelledby") !== heading.id) this.element.setAttribute("aria-labelledby", heading.id)
    if (hadFocus) heading?.focus({ preventScroll: true })

    for (const other of this.panelTargets) {
      if (other !== panel && !other.hidden) other.hidden = true
    }
  }

  // The failure: the password step's error and the Forgot password link,
  // shown or taken away together.
  #fail(on) {
    this.#failed = on
    const field = this.#input("fallback-password")?.closest(FIELD)
    if (field) {
      write(field, MESSAGE_VALUE, on ? this.messageValue : "")
      write(field, STATUS_VALUE, on ? "error" : "")
    }
    if (this.hasForgotTarget && this.forgotTarget.hidden === on) this.forgotTarget.hidden = !on
  }

  // The busy look on one button, or on none: the model's spinner and hidden
  // "Loading", and the attributes it carries that the button lacks
  // (aria-busy, data-loading). The model is natively disabled; the busy
  // button is aria-disabled instead, as the original's is, so it keeps
  // focus and its Tab stop. Clearing takes back exactly what was added.
  #setBusy(button) {
    if (button === this.#busyButton) return

    const previous = this.#busyButton
    if (previous) {
      for (const name of this.#added) previous.removeAttribute(name)
      previous.querySelectorAll(`[${BUSY_PART}]`).forEach((part) => part.remove())
    }
    this.#added = []
    this.#busyButton = null
    if (!button) return

    const model = this.hasBusyTarget ? this.busyTarget.content.querySelector('[data-slot="button"]') : null
    if (!model) return

    this.#busyButton = button
    const names = model.getAttributeNames().filter((name) => name !== "disabled")
    if (!names.includes("aria-disabled")) names.push("aria-disabled")
    this.#added = names.filter((name) => !button.hasAttribute(name))
    for (const name of this.#added) button.setAttribute(name, model.getAttribute(name) ?? "true")
    for (const part of model.querySelectorAll(':scope > [data-slot="spinner"], :scope > .sr-only')) {
      const copy = part.cloneNode(true)
      copy.setAttribute(BUSY_PART, "")
      if (copy.matches('[data-slot="spinner"]')) button.prepend(copy)
      else button.append(copy)
    }
  }

  #clearTimer() {
    clearTimeout(this.#timer)
    this.#timer = null
  }

  #mirror(input, value) {
    if (input && input.value !== value) input.value = value
  }

  #panel(step) {
    return this.panelTargets.find((panel) => panel.dataset.astryxTemplateLoginSsoStep === step)
  }

  #input(key) {
    return document.getElementById(`${this.idValue}-${key}`)
  }
}

function write(element, name, value) {
  if (element.getAttribute(name) !== value) element.setAttribute(name, value)
}
