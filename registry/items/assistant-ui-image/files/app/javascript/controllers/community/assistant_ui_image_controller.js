// The image part's browser work: the preview's data-state follows the
// image's load and error (including an image already complete when the
// controller connects), a failed site icon swaps for its letter, the zoom
// opens as a modal dialog that takes focus and locks the page's scroll,
// any press inside it closes it and focus returns to the image, and Copy
// writes the image to the clipboard, failing silently. Re-applies after a
// Turbo morph puts the server's data-state back.
//
// Adapted from assistant-ui's image (MIT, Copyright (c) 2026 AgentbaseAI
// Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["trigger", "preview", "image", "zoom", "close", "source", "icon"]
  static values = { src: String }

  connect() {
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.sync()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.sync()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    if (this.hasZoomTarget && this.zoomTarget.open) this.zoomTarget.close()
    this.unlock()
  }

  sync() {
    if (this.hasImageTarget) {
      const image = this.imageTarget
      if (image.complete) this.mark(image.naturalWidth > 0 ? "loaded" : "error")
    }
    this.iconTargets.forEach((icon) => {
      if (icon.complete && icon.naturalWidth === 0) this.iconFailed({ target: icon })
    })
  }

  loaded() {
    this.mark("loaded")
  }

  failed() {
    this.mark("error")
  }

  mark(state) {
    if (this.hasPreviewTarget) this.previewTarget.dataset.state = state
  }

  iconFailed(event) {
    const source = event.target.closest("[data-slot='assistant-ui-image-source']")
    if (source) source.dataset.iconFailed = "true"
  }

  key(event) {
    if (event.key === "Enter") {
      event.preventDefault()
      this.open()
    } else if (event.key === " ") {
      event.preventDefault()
    }
  }

  keyUp(event) {
    if (event.key === " ") this.open()
  }

  open() {
    if (!this.hasZoomTarget || this.zoomTarget.open) return
    this.overflow = document.body.style.overflow
    this.locked = true
    document.body.style.overflow = "hidden"
    this.zoomTarget.showModal()
    if (this.hasCloseTarget) this.closeTarget.focus()
  }

  close(event) {
    event?.stopPropagation()
    if (this.hasZoomTarget && this.zoomTarget.open) this.zoomTarget.close()
  }

  closed() {
    this.unlock()
    if (this.hasTriggerTarget) this.triggerTarget.focus()
  }

  unlock() {
    if (!this.locked) return
    this.locked = false
    document.body.style.overflow = this.overflow ?? ""
  }

  async copy() {
    try {
      if (!navigator.clipboard || typeof ClipboardItem === "undefined" || !this.srcValue) return
      const src = this.srcValue
      const blob = await fetch(src).then((response) => response.blob())
      const type = src.match(/^data:([^;,]+)/i)?.[1]?.toLowerCase() || blob.type || "image/png"
      await navigator.clipboard.write([new ClipboardItem({ [type]: blob })])
    } catch {
      // The original swallows a failed copy too.
    }
  }
}
