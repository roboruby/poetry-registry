// The technical documentation block's browser work, nothing the server
// owns. On connect it marks the block ready, which shows Copy prompt: it
// needs script, so a page without it shows no button that does nothing. Copy prompt puts the prompt on the
// clipboard. The rows of the prompt's menu stamp their demo toasts from
// the block's templates, one of each kind at a time, so a second press
// replaces the first. A Turbo morph puts the server's markup back, so the
// mark is written again after one. The outline and the code blocks (Copy
// included, through the code block restyle's own controller) are their own
// components' work.
//
// Adapted from Astryx's template-documentation-technical (MIT, Copyright
// (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"
import { useClipboard } from "@poetry/controllers/behaviors/clipboard"
import { teardown } from "@poetry/controllers/helpers/scope"

const READY = "data-astryx-template-documentation-technical-ready"
const TOAST = "poetry--core--toast"

export default class extends Controller {
  static values = { id: String, prompt: String }

  connect() {
    this.clipboard = useClipboard(this)
    this.#markReady()
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#markReady()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    teardown(this)
  }

  /** Copy prompt: the whole prompt, which says more than the card shows. */
  async copyPrompt() {
    await this.clipboard.copy(this.promptValue)
  }

  /** A row of the prompt's menu (Poetry's select, bridged home from the open panel): its toast. */
  choose(event) {
    const key = event.detail?.item?.dataset?.astryxTemplateDocumentationTechnicalToast
    if (key) this.#toast(key)
  }

  #markReady() {
    if (!this.element.hasAttribute(READY)) this.element.setAttribute(READY, "")
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-documentation-technical-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
