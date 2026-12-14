// The command palette's seam for a host: a button (or any element that
// sends a command) whose commandfor is the palette's root id answers
//
//   --open    opens the dialog, focus in the search
//   --close   closes it
//   --toggle  opens it when shut and closes it when open
//
// as <button command="--open" commandfor="<id>-palette">. The root's id is
// the component's id: with "-palette" after it. The controller drives the
// palette's own dialog, so a host never reaches for the dialog's
// controller. The dialog is modal, so focus returns to the element that
// held it before it opened (the button that sent the command), and the
// controller puts it back on that button when the browser leaves it on the
// page. An inline palette has no dialog and ignores the commands.
//
// Adapted from Astryx's CommandPalette (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/CommandPalette/CommandPalette.tsx at v0.7.22: its
// isOpen and onOpenChange are these commands and the dialog's own state.
import { Controller } from "@hotwired/stimulus"

const DIALOG = "poetry--core--dialog"
const ROOT = '[data-controller~="poetry--core--dialog"]'

export default class extends Controller {
  /**
   * @param {CommandEvent} event
   */
  command(event) {
    const dialog = this.#dialog()
    if (!dialog) return

    switch (event.command) {
      case "--open":
        this.#open(dialog, event.source)
        break
      case "--close":
        dialog.close()
        break
      case "--toggle":
        if (dialog.dialogTarget.open) dialog.close()
        else this.#open(dialog, event.source)
        break
    }
  }

  #open(dialog, source) {
    dialog.open()
    if (source instanceof HTMLElement) this.#opener = source
    this.#watchClose(dialog)
  }

  // After the dialog closes, focus is on the sender unless the browser left it elsewhere.
  #watchClose(dialog) {
    const panel = dialog.dialogTarget
    const opener = this.#opener
    panel.addEventListener("close", () => {
      if (opener?.isConnected && (document.activeElement === document.body || !document.activeElement)) opener.focus({ preventScroll: true })
    }, { once: true })
  }

  #dialog() {
    const root = this.element.querySelector(ROOT)
    return root && this.application.getControllerForElementAndIdentifier(root, DIALOG)
  }

  #opener = null
}
