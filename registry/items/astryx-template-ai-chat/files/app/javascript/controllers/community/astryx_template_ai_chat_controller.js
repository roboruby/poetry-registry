// The AI chat block's browser work, nothing the server owns. The panel's
// close button hides the panel and its handle, and the card in the
// transcript shows them again; when the block itself is 767px wide or
// less (the width the stylesheet's container query hides the panel at),
// the card opens the document full screen in the dialog instead and
// focuses its title. The Ask and Edit rows switch the composer's hint and
// the menu's word. Copy copies the document's markdown and says so in a
// toast. The demo controls stamp their toasts, one of each at a time, and
// while the block has no send address a send shows the demo toast in
// place of posting. A Turbo morph puts the server's markup back, so the
// panel and the mode are written again after one.
//
// Adapted from Astryx's template-ai-chat (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import { teardown } from "@poetry/controllers/helpers/scope"

// The container query's breakpoint, measured on the block, not the window.
const NARROW = 767
const DIALOG = "poetry--core--dialog"
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static targets = ["panel", "card", "dialog", "modeLabel"]
  static values = {
    id: String,
    document: String,
    modes: Object,
    demoSend: Boolean
  }

  connect() {
    this.artifact = this.element.dataset.artifact || "open"
    this.mode = this.element.dataset.mode || "ask"
    this.clipboard = useClipboard(this)
    this.#placeDialogPoppers()
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#showArtifact(this.artifact === "open")
        this.#applyMode()
        this.#placeDialogPoppers()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    teardown(this)
  }

  // --- the document -------------------------------------------------------

  /** The card: the panel beside the chat, or the dialog when the block is narrow. */
  openArtifact() {
    if (this.element.offsetWidth <= NARROW) {
      this.#openDialog()
    } else {
      this.#showArtifact(true)
    }
  }

  /** The panel's close button: the panel and its handle go, and focus moves to the card. */
  closeArtifact() {
    if (this.hasCardTarget) this.cardTarget.focus({ preventScroll: true })
    this.#showArtifact(false)
  }

  /** Copy, from the panel or the dialog's menu: the markdown, then a toast either way. */
  async copy() {
    const copied = await this.clipboard.copy(this.documentValue)
    this.#toast(copied ? "copied" : "copy_failed")
  }

  // --- the controls -------------------------------------------------------

  /** A demo button: its toast. */
  toast(event) {
    const key = event.currentTarget.dataset.astryxTemplateAiChatToast
    if (key) this.#toast(key)
  }

  /** A menu row of this block (Poetry's select, bridged home from the open panel). */
  choose(event) {
    const row = event.detail?.item?.dataset ?? {}
    if (row.astryxTemplateAiChatMode) {
      this.mode = row.astryxTemplateAiChatMode
      this.#applyMode()
    } else if (row.astryxTemplateAiChatCopy !== undefined) {
      this.copy()
    } else if (row.astryxTemplateAiChatToast) {
      this.#toast(row.astryxTemplateAiChatToast)
    }
  }

  /** The composer's send, while the block has no address to post to. */
  send(event) {
    if (!this.demoSendValue || event.defaultPrevented) return
    if (!event.target.closest?.("[data-slot='astryx-component-chat-composer']")) return

    event.preventDefault()
    this.#toast("send")
  }

  // --- internals ----------------------------------------------------------

  #showArtifact(open) {
    this.artifact = open ? "open" : "closed"
    if (this.element.dataset.artifact !== this.artifact) this.element.dataset.artifact = this.artifact
  }

  #openDialog() {
    const root = this.hasDialogTarget ? this.dialogTarget : null
    const dialog = root && this.application.getControllerForElementAndIdentifier(root, DIALOG)
    if (!dialog) return

    dialog.open()
    // The original focuses the dialog's title as it opens.
    const title = root.querySelector("[data-slot='dialog-title']")
    if (title) {
      title.setAttribute("tabindex", "-1")
      title.focus()
    }
  }

  // Poetry opens a menu's or a tooltip's panel at the end of body, which a
  // modal dialog covers and makes inert: the dialog's menu and its tooltip
  // open inside the dialog instead, through Poetry's portal-container
  // attribute.
  #placeDialogPoppers() {
    const panel = this.hasDialogTarget ? this.dialogTarget.querySelector("dialog") : null
    if (!panel?.id) return

    this.dialogTarget.querySelectorAll('[data-controller~="poetry--core--popper"]').forEach((popper) => {
      if (popper.getAttribute("data-poetry-portal-container") !== panel.id) popper.setAttribute("data-poetry-portal-container", panel.id)
    })
  }

  #applyMode() {
    const mode = this.modesValue[this.mode]
    if (!mode) return

    if (this.element.dataset.mode !== this.mode) this.element.dataset.mode = this.mode
    const field = document.getElementById(`${this.idValue}-composer-input`)
    if (field && field.placeholder !== mode.placeholder) field.placeholder = mode.placeholder
    if (this.hasModeLabelTarget && this.modeLabelTarget.textContent !== mode.label) this.modeLabelTarget.textContent = mode.label
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-ai-chat-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
