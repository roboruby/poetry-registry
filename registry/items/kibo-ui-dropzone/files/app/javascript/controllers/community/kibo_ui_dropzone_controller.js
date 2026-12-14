// Dropzone: one large outline button that takes files. A click on it, or
// Enter or Space while it has focus, opens the native picker; files
// dragged over the dropzone ring the button (data-dragging) and a drop
// takes them. Every choice is checked as the original's file picker
// library checks it: each file against the accepted types, then against
// the largest and smallest size, then the count against max files. When
// every file passes, the button swaps its empty state for their names
// (three at most, then "and N more"), or with preview for the first
// image covering it, the native input holds them for a form, and drop
// is dispatched with { files }. When any fails, nothing changes, the
// input goes back to the files shown, and error is dispatched with
// { message }, the first refusal in words. A disabled dropzone takes no
// click, key or drop. A file dropped beside the dropzone is held back so
// the browser does not open it.
//
// Adapted from Kibo UI's dropzone (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { acceptMatcher, carriesFiles } from "@poetry/controllers/behaviors/file_drop"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

export default class extends Controller {
  static targets = ["surface", "input", "empty", "content", "names", "preview", "template"]
  static events = ["drop", "error"]

  static values = {
    // The native accept list; empty takes any file.
    accept: String,
    // The most files one choice may hold; 0 takes any number.
    maxFiles: { type: Number, default: 1 },
    // The smallest and largest file, in bytes; 0 is no limit.
    minSize: Number,
    maxSize: Number,
    // The refusals in words, by why: type, large, small, count.
    messages: Object,
    // The names line past three files, with {names} and {count}.
    more: { type: String, default: "{names} and {count} more" },
    // Whether the first image chosen covers the button.
    preview: Boolean
  }

  #files = []
  #depth = 0
  #mirroring = false
  #url = null
  #shown = null
  #matches = () => true

  connect() {
    this.#matches = acceptMatcher(this.acceptValue)
    const scope = scopeOf(this)
    // A file let go beside the dropzone would open in the tab.
    scope.listen(document, "dragover", (event) => this.#holdBack(event))
    scope.listen(document, "drop", (event) => this.#holdBack(event))
    scope.listen(this.element, "turbo:morph-element", (event) => {
      if (event.target === this.element) this.#reflect()
    })
    // A page restored from the cache may keep the input's files.
    this.#files = Array.from(this.inputTarget.files ?? [])
    this.#reflect()
  }

  disconnect() {
    this.#depth = 0
    this.#release()
    teardown(this)
  }

  // A press on the button opens the picker.
  open() {
    if (!this.#isDisabled()) this.inputTarget.click()
  }

  // The picker closed with files in the input.
  pick() {
    if (this.#mirroring) return
    const chosen = Array.from(this.inputTarget.files ?? [])
    if (chosen.length === 0) {
      this.#mirror(this.#files, false)
      return
    }
    this.#take(chosen, false)
  }

  enter(event) {
    if (!carriesFiles(event.dataTransfer)) return
    event.preventDefault()
    if (this.#isDisabled()) return
    this.#depth += 1
    if (this.#depth === 1) this.#drag(true)
  }

  over(event) {
    if (!carriesFiles(event.dataTransfer)) return
    event.preventDefault()
    event.dataTransfer.dropEffect = this.#isDisabled() ? "none" : "copy"
  }

  leave() {
    if (this.#depth === 0) return
    this.#depth -= 1
    if (this.#depth === 0) this.#drag(false)
  }

  drop(event) {
    if (!carriesFiles(event.dataTransfer)) return
    event.preventDefault()
    this.#depth = 0
    this.#drag(false)
    if (this.#isDisabled()) return
    const files = Array.from(event.dataTransfer.files ?? [])
    if (files.length > 0) this.#take(files, true)
  }

  // Files that all pass are shown and said; else the first refusal is.
  #take(files, dropped) {
    const { accepted, message } = this.#check(files)
    if (message) {
      if (!dropped) this.#mirror(this.#files, false)
      this.dispatch("error", { detail: { message } })
      return
    }
    this.#files = accepted
    if (dropped) this.#mirror(accepted, true)
    this.#reflect()
    this.dispatch("drop", { detail: { files: accepted.slice() } })
  }

  // Each file's first fault (type, then too large, then too small), then
  // the count; answers the files that passed and the first refusal.
  #check(files) {
    const messages = this.messagesValue
    const refusals = []
    const accepted = []
    for (const file of files) {
      let refusal = null
      if (!this.#matches(file.type, file.name)) refusal = messages.type
      else if (this.maxSizeValue > 0 && file.size > this.maxSizeValue) refusal = messages.large
      else if (this.minSizeValue > 0 && file.size < this.minSizeValue) refusal = messages.small
      if (refusal) refusals.push(refusal)
      else accepted.push(file)
    }
    const max = this.maxFilesValue
    if ((max === 1 && accepted.length > 1) || (max > 1 && accepted.length > max)) refusals.push(messages.count)
    return { accepted, message: refusals[0] ?? null }
  }

  // The input holds `files`; a drop says so with a change event, as the
  // picker would, and a restore after a refusal says nothing.
  #mirror(files, announce) {
    try {
      const transfer = new DataTransfer()
      for (const file of files) transfer.items.add(file)
      this.inputTarget.files = transfer.files
    } catch {
      return
    }
    if (!announce) return
    this.#mirroring = true
    try {
      this.inputTarget.dispatchEvent(new Event("change", { bubbles: true }))
    } finally {
      this.#mirroring = false
    }
  }

  // The empty state, or the names, or the image, from the files held.
  #reflect() {
    const filled = this.#files.length > 0
    const image = this.previewValue && this.hasPreviewTarget && filled && this.#files[0].type.startsWith("image/")
    this.#hide(this.emptyTarget, filled)
    this.#hide(this.contentTarget, !filled || image)
    if (this.hasPreviewTarget) this.#hide(this.previewTarget, !image)
    this.#show(image ? this.#files[0] : null)
    const label = filled ? this.#label() : ""
    if (this.namesTarget.textContent !== label) this.namesTarget.textContent = label
  }

  // "a.png, b.png, and c.png", then "and 2 more" past three.
  #label() {
    const names = this.#files.map((file) => file.name)
    let list
    try {
      list = new Intl.ListFormat(document.documentElement.lang || "en", { type: "conjunction" })
    } catch {
      list = new Intl.ListFormat("en", { type: "conjunction" })
    }
    if (names.length <= 3) return list.format(names)
    const tokens = { names: list.format(names.slice(0, 3)), count: String(names.length - 3) }
    return this.moreValue.replace(/\{(names|count)\}/g, (match, token) => tokens[token])
  }

  // Covers the button with `file`, or takes the image away.
  #show(file) {
    if (!this.hasPreviewTarget) return
    const current = this.previewTarget.querySelector("img")
    if (!file) {
      current?.remove()
      this.#release()
      return
    }
    if (current && this.#shown === file) return
    this.#release()
    this.#url = URL.createObjectURL(file)
    const img = current ?? this.templateTarget.content.firstElementChild.cloneNode(true)
    this.#shown = file
    img.alt = file.name
    img.src = this.#url
    if (!current) this.previewTarget.append(img)
  }

  #release() {
    if (this.#url) URL.revokeObjectURL(this.#url)
    this.#url = null
    this.#shown = null
  }

  #drag(on) {
    if (this.surfaceTarget.hasAttribute("data-dragging") !== on) this.surfaceTarget.toggleAttribute("data-dragging", on)
  }

  #hide(element, hidden) {
    if (element.hidden !== hidden) element.hidden = hidden
  }

  #holdBack(event) {
    if (!this.element.contains(event.target) && carriesFiles(event.dataTransfer)) event.preventDefault()
  }

  #isDisabled() {
    return this.inputTarget.disabled
  }
}
