// Halo dropzone: a label over a visually hidden file input. Files dragged
// over the zone mark the root as dragging (enter and leave are counted, so
// crossing a child never clears it). A drop puts the files into the input,
// so the form sends them; a pick arrives through the input's change.
// Either dispatches files and shows the success state: the zone's name
// lists the files and, with thumbnails, a tile per file shows an image's
// preview (an object URL, released at rest) or its kind's glyph, cloned
// from the templates the server rendered. After the reset time the zone
// returns to rest; the files stay in the input. Enter and Space on the
// focused zone open the picker. A disabled zone ignores all of it. An
// upload row's remove button dispatches remove on the row and takes it
// away unless the event is cancelled.
//
// Adapted from cult-ui's halo-dropzone (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "zone", "thumbnails", "thumbnail", "glyph"]
  static events = ["files", "remove"]

  static values = {
    // How long the success state shows (ms); 0 keeps it.
    reset: { type: Number, default: 2400 },
    multiple: Boolean,
    disabled: Boolean,
    emptyLabel: String,
    successLabel: String
  }

  #depth = 0
  #files = []
  #state = null
  #timer = null
  #urls = []
  #clones = 0

  // A page restored from Turbo's cache may hold a success state its
  // controller is gone for: start at rest.
  connect() {
    this.#settle()
  }

  // Targets may be gone here: release what the controller holds and leave
  // the page alone (the next connect settles it).
  disconnect() {
    clearTimeout(this.#timer)
    this.#timer = null
    for (const url of this.#urls) URL.revokeObjectURL(url)
    this.#urls = []
    this.#depth = 0
    this.#files = []
    this.#state = null
  }

  pick() {
    this.#show(Array.from(this.inputTarget.files))
  }

  enter(event) {
    this.#hold(event)
    if (this.disabledValue) return
    this.#depth += 1
    this.#paint()
  }

  leave(event) {
    this.#hold(event)
    this.#depth = Math.max(0, this.#depth - 1)
    this.#paint()
  }

  over(event) {
    this.#hold(event)
    if (!this.disabledValue && event.dataTransfer) event.dataTransfer.dropEffect = "copy"
  }

  drop(event) {
    this.#hold(event)
    this.#depth = 0
    this.#paint()
    if (this.disabledValue) return

    const files = Array.from(event.dataTransfer?.files ?? []).slice(0, this.multipleValue ? undefined : 1)
    if (files.length === 0) return

    const transfer = new DataTransfer()
    for (const file of files) transfer.items.add(file)
    this.inputTarget.files = transfer.files
    this.#show(files)
  }

  key(event) {
    if (this.disabledValue || (event.key !== "Enter" && event.key !== " ")) return
    event.preventDefault()
    this.inputTarget.click()
  }

  remove(event) {
    const row = event.currentTarget.closest('[data-slot="cult-ui-halo-dropzone-upload"]')
    if (!row) return

    const name = row.querySelector('[data-slot="cult-ui-halo-dropzone-upload-name"]')?.textContent ?? ""
    const removal = this.dispatch("remove", { target: row, detail: { name } })
    if (!removal.defaultPrevented) row.remove()
  }

  // The thumbnails are the client's: a morph leaves the list as it is.
  keep(event) {
    if (event.target === event.currentTarget) event.preventDefault()
  }

  // A morph puts the server's attributes back on the root and the zone.
  morphed(event) {
    if (event.target === this.element) this.#paint()
  }

  #hold(event) {
    event.preventDefault()
    event.stopPropagation()
  }

  #show(files) {
    if (this.disabledValue || files.length === 0) return

    this.dispatch("files", { detail: { files } })
    this.#stop()
    this.#files = files
    this.#state = "success"
    if (this.hasThumbnailsTarget) this.thumbnailsTarget.replaceChildren(...files.map((file, index) => this.#thumbnail(file, index)))
    this.#paint()
    if (this.resetValue > 0) this.#timer = setTimeout(() => this.#rest(), this.resetValue)
  }

  #rest() {
    this.#stop()
    this.#files = []
    this.#state = "idle"
    this.#paint()
  }

  #settle() {
    this.#stop()
    this.#depth = 0
    this.#files = []
    this.#state = null
    this.#paint()
  }

  // Stops the reset, releases the previews and empties the thumbnails.
  #stop() {
    clearTimeout(this.#timer)
    this.#timer = null
    for (const url of this.#urls) URL.revokeObjectURL(url)
    this.#urls = []
    if (this.hasThumbnailsTarget) this.thumbnailsTarget.replaceChildren()
  }

  // Writes the state to the root and the zone's name, each only when it changes.
  #paint() {
    const root = this.element
    root.toggleAttribute("data-dragging", this.#depth > 0)
    if (!this.#state) root.removeAttribute("data-state")
    else if (root.dataset.state !== this.#state) root.dataset.state = this.#state

    const label = this.#files.length ? `${this.successLabelValue}: ${this.#summary()}` : this.emptyLabelValue
    if (this.zoneTarget.getAttribute("aria-label") !== label) this.zoneTarget.setAttribute("aria-label", label)
  }

  #summary() {
    const names = this.#files.map((file) => file.name)
    return names.length === 1 ? names[0] : `${names.length} files: ${names.join(", ")}`
  }

  #thumbnail(file, index) {
    const item = this.thumbnailTarget.content.firstElementChild.cloneNode(true)
    item.style.animationDelay = `${40 + index * 55}ms`
    item.querySelector('[data-slot="cult-ui-halo-dropzone-thumbnail-caption"]').textContent = file.name
    item.querySelector('[data-slot="cult-ui-halo-dropzone-thumbnail-tile"]').append(this.#preview(file))
    return item
  }

  // An image's own preview, or its kind's glyph with its gradient ids made
  // unique to this copy.
  #preview(file) {
    if (file.type.startsWith("image/")) {
      const image = this.#clone("image").firstElementChild
      image.src = URL.createObjectURL(file)
      this.#urls.push(image.src)
      return image
    }

    const glyph = this.#clone(kindOf(file))
    const suffix = `-${++this.#clones}`
    for (const node of glyph.querySelectorAll("[id]")) node.id += suffix
    for (const node of glyph.querySelectorAll('[fill^="url(#"]')) {
      node.setAttribute("fill", node.getAttribute("fill").replace(/\)$/, `${suffix})`))
    }
    return glyph.firstElementChild
  }

  #clone(kind) {
    const template = this.glyphTargets.find((each) => each.dataset.kind === kind)
    return template.content.cloneNode(true)
  }
}

// The kind of glyph a file takes, from its name and type, as the original
// sorts them; the server sorts upload rows the same way.
function kindOf(file) {
  const extension = file.name.split(".").pop().toLowerCase()
  const type = file.type
  if (extension === "htm" || extension === "html") return "html"
  if (extension === "css") return "css"
  if (type === "application/pdf" || extension === "pdf") return "pdf"
  if (type.includes("wordprocessingml") || type === "application/msword" || ["doc", "docx"].includes(extension)) return "doc"
  if (type.includes("spreadsheet") || type.includes("excel") || type === "text/csv" || ["xls", "xlsx", "csv", "ods"].includes(extension)) return "sheet"
  if (type === "text/plain" || extension === "txt") return "txt"
  if (type.includes("json") || extension === "json") return "json"
  if (["md", "mdx"].includes(extension) || type.includes("markdown")) return "md"
  if (type.includes("presentation") || type.includes("powerpoint") || ["ppt", "pptx"].includes(extension)) return "ppt"
  return "file"
}
