// More menu: the three-dot button's tooltip holds back while the menu is
// open. The tooltip's own pointer and focus openers are answered here and
// passed on only when the menu is closed, and a focus opens it only for
// a keyboard's (focus-visible), so the focus a closed menu hands back to
// the button after a mouse choice shows nothing.
//
// Adapted from Astryx's MoreMenu (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/MoreMenu/
// MoreMenu.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const TOOLTIP = "poetry--core--tooltip"
const TOOLTIP_ROOT = '[data-slot="tooltip"]'
const MENU_TRIGGER = '[data-slot="dropdown-menu-trigger"]'

export default class extends Controller {
  /**
   * A pointer moving over the button: passes the move to the tooltip.
   *
   * @param {PointerEvent} event
   */
  pointerMove(event) {
    if (!this.#menuOpen()) this.#tooltip()?.pointerMove(event)
  }

  /**
   * Focus arriving in the button: opens the tooltip at once.
   *
   * @param {FocusEvent} event
   */
  focusIn(event) {
    if (this.#menuOpen() || !event.target.matches(MENU_TRIGGER)) return
    if (event.target.matches(":focus-visible")) this.#tooltip()?.focusOpen()
  }

  #menuOpen() {
    return this.element.querySelector(MENU_TRIGGER)?.getAttribute("aria-expanded") === "true"
  }

  #tooltip() {
    const root = this.element.closest(TOOLTIP_ROOT)

    return root ? this.application.getControllerForElementAndIdentifier(root, TOOLTIP) : null
  }
}
