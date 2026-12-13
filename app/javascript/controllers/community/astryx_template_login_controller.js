// The login block's browser work: Sign in's check and its busy wait.
//
// - Sign in first clears the banner. With the email or the password empty
//   it shows the error banner above the fields and stops.
// - With both filled it turns busy (the button's loading look, copied from
//   a server-rendered model in a <template>). While the block has no
//   address (demo), it is ready again after two seconds with no banner, as
//   the original's is; with one, the form posts and the button stays busy
//   until Turbo's submission ends.
//
// Adapted from Astryx's template-login (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's page.tsx
// as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const BUSY_PART = "data-astryx-template-login-busy"

export default class extends Controller {
  static targets = ["banner", "submit", "busy"]
  static values = {
    id: String,
    demo: Boolean,
    delay: { type: Number, default: 2000 }
  }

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
   * Sign in: clears the banner, shows it again with a field empty,
   * otherwise turns busy (and in the demo, ready again when the wait is
   * over).
   *
   * @param {SubmitEvent} event
   */
  submit(event) {
    if (this.#busy) {
      event.preventDefault()
      return
    }

    this.#showBanner(false)
    if (!this.#input("email")?.value || !this.#input("password")?.value) {
      event.preventDefault()
      this.#showBanner(true)
      return
    }

    this.#setBusy(true)
    if (!this.demoValue) return

    event.preventDefault()
    this.#timer = setTimeout(() => {
      this.#timer = null
      this.#setBusy(false)
    }, this.delayValue)
  }

  /** A real post has ended: Sign in is ready again. */
  ended() {
    if (!this.demoValue) this.#setBusy(false)
  }

  #input(key) {
    return document.getElementById(`${this.idValue}-${key}`)
  }

  #showBanner(on) {
    if (this.hasBannerTarget && this.bannerTarget.hidden === on) this.bannerTarget.hidden = !on
  }

  // The busy look: the model's spinner and hidden "Loading", and the
  // attributes it carries that Sign in lacks (disabled, aria-busy,
  // data-loading). Clearing takes back exactly what was added, and gives
  // focus back to Sign in when the busy look took it away.
  #setBusy(on) {
    if (on === this.#busy || !this.hasSubmitTarget) return
    this.#busy = on
    const button = this.submitTarget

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
