// Token: the remove button dispatches a cancelable remove event with the
// token's label; unless a listener cancels it, the token leaves the page.
// When focus was inside the token and the listener has not moved it,
// focus goes to the next token's remove button in the same group, else
// the previous one's, so a person can remove tokens one after another. A
// disabled token's remove button stays a tab stop and does nothing. A
// disabled link or button inside a token cancels a click before the
// host's own actions run, and cancels Enter and Space so they make none.
//
// Adapted from Astryx's Token (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/Token/Token.tsx
// and utils/disabledInteraction.ts at v0.7.22. The original's onRemove
// callback is the remove event.
import { Controller } from "@hotwired/stimulus"

const TOKEN = '[data-slot="astryx-component-token"]'
const REMOVE = '[data-slot="astryx-component-token-remove"]'
const CONTROL = '[data-slot="astryx-component-token-control"]'

export default class extends Controller {
  static values = { label: String }
  static events = ["remove"]

  /** Dispatches remove and, unless it is cancelled, takes the token away. */
  remove(event) {
    // The press belongs to the remove button, not to anything around it.
    event.stopPropagation()
    if (event.currentTarget.getAttribute("aria-disabled") === "true") {
      event.preventDefault()
      return
    }

    const removal = this.dispatch("remove", { cancelable: true, detail: { label: this.labelValue } })
    if (removal.defaultPrevented) return

    const next = this.element.contains(document.activeElement) ? this.#neighbour() : null
    next?.focus()
    this.element.remove()
  }

  /** Cancels a disabled control's click and stops it here. */
  cancelClick(event) {
    event.preventDefault()
    event.stopImmediatePropagation()
  }

  /** Cancels Enter and Space on a disabled control, so it makes no click. */
  cancelKey(event) {
    if (event.key === "Enter" || event.key === " ") event.preventDefault()
  }

  /**
   * The control focus moves to: the next token's remove button in the
   * same group, else the previous one's; a token with no enabled remove
   * button offers its link or button.
   */
  #neighbour() {
    const group = this.element.parentElement?.closest("ul, ol") ?? this.element.parentElement
    if (!group) return null

    const tokens = [...group.querySelectorAll(TOKEN)]
    const index = tokens.indexOf(this.element)
    const ordered = [...tokens.slice(index + 1), ...tokens.slice(0, index).reverse()]
    for (const token of ordered) {
      const target = token.querySelector(`${REMOVE}:not([aria-disabled="true"])`) ??
        token.querySelector(`${CONTROL}:not([aria-disabled="true"])`) ??
        (token.matches("a[href]") ? token : null)
      if (target) return target
    }
    return null
  }
}
