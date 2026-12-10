// The AI image generator block's browser work. The server renders every
// state; this answers only what a person does before the form is sent.
// The prompt opens once an API key is typed and Generate once there is a
// prompt too (a send without both is refused, as the original's Generate
// does nothing then), and while the form is sent Generate reads
// "Generating Image..." with a spinner and both submit buttons are off
// until Turbo reports the send over. An image chosen from disk is read
// into the editor's preview in place of the empty well, and Download then
// takes it. Each slider moves its % label and the preview's CSS filter
// (brightness, contrast, saturate); Reset puts all three back at 100%. A
// Turbo morph puts the server's markup back, so all of it is applied
// again after one.
//
// Adapted from Creative Tim's ai-image-generator-01 (MIT, Copyright (c)
// 2025 Creative Tim), https://github.com/creativetimofficial/ui.
import { Controller } from "@hotwired/stimulus"

const FILTERS = { brightness: "brightness", contrast: "contrast", saturation: "saturate" }
const RESTING = 100
const SLIDER_VALUE = "data-poetry--core--slider-value-value"

export default class extends Controller {
  static targets = [
    "form", "key", "prompt", "generate", "regenerate", "idle", "busy", "notice",
    "file", "editor", "empty", "well", "preview", "template", "download", "slider", "level"
  ]

  connect() {
    this.pending = false
    this.chosen = null
    this.morphQueued = false
    this.levels = this.#readLevels()
    this.#apply()
  }

  // The key and the prompt decide what is open: the prompt once there is
  // a key, Generate once there is a prompt as well, and neither submit
  // button while a send is under way. The notice shows until a key is in.
  sync() {
    const keyed = this.hasKeyTarget && this.keyTarget.value !== ""
    if (this.hasPromptTarget) this.#setDisabled(this.promptTarget, !keyed)
    if (this.hasGenerateTarget) this.#setDisabled(this.generateTarget, !this.#ready() || this.pending)
    this.regenerateTargets.forEach((button) => this.#setDisabled(button, this.pending))
    if (this.hasNoticeTarget && this.noticeTarget.hidden !== keyed) this.noticeTarget.hidden = keyed
  }

  submit(event) {
    if (this.pending || !this.#ready()) {
      event.preventDefault()
      return
    }

    this.pending = true
    this.formTarget.setAttribute("aria-busy", "true")
    this.#showBusy(true)
    this.sync()
  }

  settle() {
    this.pending = false
    this.formTarget.removeAttribute("aria-busy")
    this.#showBusy(false)
    this.sync()
  }

  browse() {
    this.fileTarget.click()
  }

  upload(event) {
    if (!this.hasFileTarget || event.target !== this.fileTarget) return

    const file = this.fileTarget.files[0]
    if (!file) return

    const reader = new FileReader()
    reader.addEventListener("load", () => {
      this.chosen = { url: reader.result, name: file.name }
      this.#showChosen()
    })
    reader.readAsDataURL(file)
  }

  level(event) {
    const name = event.currentTarget.dataset.level
    const value = Number(event.detail?.value?.[0])
    if (!(name in FILTERS) || Number.isNaN(value)) return

    this.levels[name] = value
    this.#applyLevels()
  }

  reset() {
    Object.keys(FILTERS).forEach((name) => { this.levels[name] = RESTING })
    const resting = JSON.stringify([RESTING])
    this.sliderTargets.forEach((wrapper) => {
      const slider = wrapper.querySelector("[data-controller~='poetry--core--slider']")
      if (slider && slider.getAttribute(SLIDER_VALUE) !== resting) slider.setAttribute(SLIDER_VALUE, resting)
    })
    this.#applyLevels()
  }

  // A morph sends a burst of these: apply once, after the last.
  restore() {
    if (this.morphQueued) return

    this.morphQueued = true
    queueMicrotask(() => {
      this.morphQueued = false
      this.levels = this.#readLevels()
      this.#apply()
    })
  }

  #apply() {
    this.sync()
    this.#showBusy(this.pending)
    this.#showChosen()
    this.#applyLevels()
  }

  #ready() {
    return this.hasKeyTarget && this.keyTarget.value !== "" &&
      this.hasPromptTarget && this.promptTarget.value.trim() !== ""
  }

  #showBusy(busy) {
    if (this.hasIdleTarget && this.idleTarget.hidden !== busy) this.idleTarget.hidden = busy
    if (this.hasBusyTarget && this.busyTarget.hidden !== !busy) this.busyTarget.hidden = !busy
  }

  // The chosen image in the preview (made from the template when the
  // server rendered none), the editor shown and the empty well hidden.
  #showChosen() {
    if (!this.chosen) return

    const image = this.#previewImage()
    if (!image) return

    if (image.getAttribute("src") !== this.chosen.url) image.setAttribute("src", this.chosen.url)
    if (this.hasEditorTarget && this.editorTarget.hidden) this.editorTarget.hidden = false
    if (this.hasEmptyTarget && !this.emptyTarget.hidden) this.emptyTarget.hidden = true
    if (this.hasDownloadTarget) {
      if (this.downloadTarget.getAttribute("href") !== this.chosen.url) this.downloadTarget.setAttribute("href", this.chosen.url)
      if (this.downloadTarget.getAttribute("download") !== this.chosen.name) this.downloadTarget.setAttribute("download", this.chosen.name)
    }
    this.#applyLevels()
  }

  #previewImage() {
    if (this.hasPreviewTarget) return this.previewTarget
    if (this.cloned?.isConnected) return this.cloned
    if (!this.hasTemplateTarget || !this.hasWellTarget) return null

    this.cloned = this.templateTarget.content.firstElementChild.cloneNode(true)
    this.wellTarget.append(this.cloned)
    return this.cloned
  }

  // The % beside each slider and the preview's filter, from the levels.
  #applyLevels() {
    this.levelTargets.forEach((label) => {
      const text = `${this.levels[label.dataset.level] ?? RESTING}%`
      if (label.textContent !== text) label.textContent = text
    })

    const image = this.hasPreviewTarget ? this.previewTarget : (this.cloned?.isConnected ? this.cloned : null)
    if (!image) return

    const resting = Object.keys(FILTERS).every((name) => this.levels[name] === RESTING)
    const filter = resting ? "" : Object.entries(FILTERS).map(([name, fn]) => `${fn}(${this.levels[name]}%)`).join(" ")
    if (image.style.filter !== filter) image.style.filter = filter
  }

  // Each slider's value as its thumb says it.
  #readLevels() {
    const levels = {}
    Object.keys(FILTERS).forEach((name) => { levels[name] = RESTING })
    this.sliderTargets.forEach((wrapper) => {
      const value = Number(wrapper.querySelector("[role='slider']")?.getAttribute("aria-valuenow"))
      if (wrapper.dataset.level in FILTERS && !Number.isNaN(value)) levels[wrapper.dataset.level] = value
    })
    return levels
  }

  #setDisabled(element, disabled) {
    if (element.disabled !== disabled) element.disabled = disabled
  }
}
