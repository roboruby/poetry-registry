// The image gallery's lightbox: a thumbnail press shows its slide before
// Poetry's dialog opens (the thumbnail carries both actions) and dispatches
// `open` with the image's id; previous / next and ArrowLeft / ArrowRight
// (a capture listener while the dialog is open) step through every image,
// the open panel itself takes focus, as the original's does,
// disabling the buttons at the ends and keeping focus on a live one; on
// close, focus goes back to the thumbnail that opened it. A failed image,
// in the grid or the lightbox, shows the image-off icon. A Turbo morph puts
// the server's first slide back, so the current one is re-applied.
//
// Adapted from @assistant-ui/elements-image-gallery (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["thumb", "slide", "info", "counter", "title", "previous", "next"]

  #index = 0
  #failedIndexes = new Set()
  #opener = null
  #dialogEl = null
  #queued = false
  #onKeyDown = (event) => this.#keydown(event)
  #onClose = () => this.#closed()

  connect() {
    this.#dialogEl = this.element.querySelector('[data-slot="dialog-content"]')
    this.#dialogEl?.addEventListener("close", this.#onClose)
    this.#scanFailed()
    this.#apply()
  }

  disconnect() {
    this.#dialogEl?.removeEventListener("close", this.#onClose)
    document.removeEventListener("keydown", this.#onKeyDown, true)
  }

  pick(event) {
    const thumb = event.currentTarget
    const index = Number(thumb.dataset.index)
    if (!Number.isInteger(index) || index >= this.#count()) return
    this.#opener = thumb
    this.#index = index
    this.#apply()
    document.addEventListener("keydown", this.#onKeyDown, true)
    // Poetry's dialog opens in the thumbnail's next action, and showModal
    // focuses its first control: once it has opened, focus the panel itself.
    queueMicrotask(() => this.#focusPanel())
    this.dispatch("open", { detail: { id: thumb.dataset.id } })
  }

  previous() {
    this.#show(this.#index - 1)
  }

  next() {
    this.#show(this.#index + 1)
  }

  failed(event) {
    const index = Number(event.currentTarget.dataset.index)
    if (!Number.isInteger(index) || this.#failedIndexes.has(index)) return
    this.#failedIndexes.add(index)
    this.#apply()
  }

  morphed() {
    if (this.#queued) return
    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      this.#scanFailed()
      this.#apply()
    })
  }

  #count() {
    return this.slideTargets.length
  }

  #show(index) {
    const last = this.#count() - 1
    if (index < 0 || index > last) return
    // Move focus off a button that is about to be disabled first.
    const focused = document.activeElement
    if (index === 0 && focused === this.previousTarget) this.nextTarget.focus()
    else if (index === last && focused === this.nextTarget) this.previousTarget.focus()
    this.#index = index
    this.#apply()
  }

  #keydown(event) {
    if (!this.#dialogEl?.open) return
    if (event.key === "ArrowLeft" && this.#index > 0) {
      event.preventDefault()
      this.#show(this.#index - 1)
    } else if (event.key === "ArrowRight" && this.#index < this.#count() - 1) {
      event.preventDefault()
      this.#show(this.#index + 1)
    }
  }

  // The panel takes focus as the original's does, so Tab starts at its
  // first control and a screen reader begins at the dialog.
  #focusPanel() {
    const dialog = this.#dialogEl
    if (!dialog?.open) return
    if (!dialog.hasAttribute("tabindex")) dialog.tabIndex = -1
    dialog.focus()
  }

  #closed() {
    document.removeEventListener("keydown", this.#onKeyDown, true)
    const opener = this.#opener
    this.#opener = null
    if (opener?.isConnected) opener.focus()
  }

  #scanFailed() {
    this.element.querySelectorAll("img[data-index]").forEach((img) => {
      if (img.complete && img.naturalWidth === 0 && img.getAttribute("src")) {
        this.#failedIndexes.add(Number(img.dataset.index))
      }
    })
  }

  #apply() {
    const count = this.#count()
    if (count === 0) return
    if (this.#index > count - 1) this.#index = count - 1
    const index = this.#index
    const toggle = (el) => {
      const hidden = Number(el.dataset.index) !== index
      if (el.hidden !== hidden) el.hidden = hidden
    }
    this.slideTargets.forEach(toggle)
    this.infoTargets.forEach(toggle)
    ;[...this.thumbTargets, ...this.slideTargets].forEach((el) => {
      const failed = this.#failedIndexes.has(Number(el.dataset.index))
      if (failed !== ("failed" in el.dataset)) el.toggleAttribute("data-failed", failed)
    })
    const counter = `${index + 1} / ${count}`
    if (this.hasCounterTarget && this.counterTarget.textContent !== counter) this.counterTarget.textContent = counter
    const title = `Image ${index + 1} of ${count}`
    if (this.hasTitleTarget && this.titleTarget.textContent !== title) this.titleTarget.textContent = title
    if (this.hasPreviousTarget) this.previousTarget.disabled = index === 0
    if (this.hasNextTarget) this.nextTarget.disabled = index === count - 1
  }
}
