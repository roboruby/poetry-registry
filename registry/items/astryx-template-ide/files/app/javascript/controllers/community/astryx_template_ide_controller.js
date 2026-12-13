// The IDE block's browser work, nothing the server owns. A file row of
// the tree makes that file the active one: the inspector's heading and
// the path under it name it, and so does the clamped text's tooltip. The
// three file actions stamp their demo toasts, one of each at a time, the
// format toast naming the active file. A Turbo morph puts the server's
// markup back, so the active file is written again after one.
//
// Adapted from Astryx's template-ide (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

const TOAST = "poetry--core--toast"

export default class extends Controller {
  static targets = ["fileName", "filePath"]
  static values = {
    id: String,
    file: String,
    path: String
  }

  connect() {
    this.file = this.fileValue
    this.morphQueued = false
    this.onMorph = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.#showFile()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  /** A file row of the tree: the inspector names that file. */
  open(event) {
    const file = event.detail?.id
    if (!file || file === this.file) return

    this.file = file
    this.#showFile()
  }

  /** A file action: its demo toast. */
  toast(event) {
    const key = event.currentTarget.dataset.astryxTemplateIdeToast
    if (key) this.#toast(key)
  }

  // --- internals ----------------------------------------------------------

  #showFile() {
    if (this.element.dataset.activeFile !== this.file) this.element.dataset.activeFile = this.file
    const path = this.pathValue.replace("%{file}", this.file)
    this.fileNameTargets.forEach((element) => this.#write(element, this.file))
    this.filePathTargets.forEach((element) => this.#write(element, path))
  }

  // A clamped text is its tooltip's trigger, and the tooltip holds the
  // whole text: the two are paired by id ("-trigger", "-content").
  #write(element, text) {
    if (element.textContent !== text) element.textContent = text

    const tip = element.id.endsWith("-trigger") ? document.getElementById(element.id.replace(/-trigger$/, "-content")) : null
    const words = tip ? Array.from(tip.childNodes).find((node) => node.nodeType === Node.TEXT_NODE && node.nodeValue.trim()) : null
    if (words && words.nodeValue.trim() !== text) words.nodeValue = text
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    const template = document.getElementById(`${this.idValue}-toast-${key}`)
    if (!template) return

    template.content.querySelectorAll("[data-astryx-template-ide-toast-file]").forEach((span) => {
      if (span.textContent !== this.file) span.textContent = this.file
    })
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[data-astryx-template-ide-toast-key="${name}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: template.id, toaster: null } }))
  }
}
