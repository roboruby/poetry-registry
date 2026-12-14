// Image crop: a selection box over an image. When the image has loaded,
// the first box is placed in its centre: 90% of the image, or with an
// aspect the largest box of that ratio that fits 90% of the width. A drag
// inside the box moves it, a drag on a handle or an edge resizes it (the
// aspect, the minimum and the maximum held), and a drag outside it draws
// a new box unless keepSelection. The focused box moves by the arrow keys
// (Shift by 10px, Ctrl or Cmd by 100px), a focused handle resizes by
// them. Each move dispatches change, and the end of a drag or a key
// dispatches complete, both with { crop, percentCrop } (pixels of the
// image as shown, and percents of it).
//
// Apply draws the box to a canvas at the size it is shown, as a PNG data
// URL, drawn smaller by a tenth at a time until it fits maxImageSize; it
// dispatches crop with { dataUrl } and writes the hidden input target.
// Reset puts the first box back. With picker, a file chosen in the field
// loads, Apply shows the result in place of the surface, and clear goes
// back to the field. A file field anywhere on the page that names the
// cropper (data-kibo-ui-image-crop-for: its id) loads its file too, and
// buttons command it by its id: --apply, --reset, --clear.
//
// Adapted from Kibo UI's image-crop (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo; the crop
// geometry from react-image-crop (ISC, Copyright (c) 2015, Dominic
// Tobias), https://github.com/dominictobias/react-image-crop.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const FOR = "data-kibo-ui-image-crop-for"
const IMAGE_TARGET = "data-community--kibo-ui-image-crop-target"
const NUDGE = 1
const NUDGE_MEDIUM = 10
const NUDGE_LARGE = 100
const CORNERS = ["nw", "ne", "se", "sw"]
const X_EDGES = ["e", "w"]
const Y_EDGES = ["n", "s"]

const clamp = (number, min, max) => Math.min(Math.max(number, min), max)

/**
 * Whether two boxes are the same.
 *
 * @returns {boolean}
 */
const same = (a, b) =>
  Boolean(a && b) && a.unit === b.unit && a.x === b.x && a.y === b.y && a.width === b.width && a.height === b.height

/**
 * A box in percents of a frame width by height.
 *
 * @returns {{unit: string, x: number, y: number, width: number, height: number}}
 */
const toPercent = (crop, width, height) => {
  if (crop.unit === "%") return { ...crop }
  return {
    unit: "%",
    x: crop.x ? (crop.x / width) * 100 : 0,
    y: crop.y ? (crop.y / height) * 100 : 0,
    width: crop.width ? (crop.width / width) * 100 : 0,
    height: crop.height ? (crop.height / height) * 100 : 0
  }
}

/**
 * A box in pixels of a frame width by height.
 *
 * @returns {{unit: string, x: number, y: number, width: number, height: number}}
 */
const toPixels = (crop, width, height) => {
  if (crop.unit !== "%") return { x: 0, y: 0, width: 0, height: 0, ...crop, unit: "px" }
  return {
    unit: "px",
    x: crop.x ? (crop.x * width) / 100 : 0,
    y: crop.y ? (crop.y * height) / 100 : 0,
    width: crop.width ? (crop.width * width) / 100 : 0,
    height: crop.height ? (crop.height * height) / 100 : 0
  }
}

/**
 * The first box: 90% of the frame, or with an aspect the box of that
 * ratio 90% wide, shrunk to fit, in the centre.
 *
 * @returns {{unit: string, x: number, y: number, width: number, height: number}}
 */
const firstCrop = (width, height, aspect) => {
  const box = toPixels({ unit: "%", x: 0, y: 0, width: 90, height: aspect ? 0 : 90 }, width, height)
  if (aspect) {
    box.height = box.width / aspect
    if (box.y + box.height > height) {
      box.height = height - box.y
      box.width = box.height * aspect
    }
    if (box.x + box.width > width) {
      box.width = width - box.x
      box.height = box.width / aspect
    }
  }
  box.x = (width - box.width) / 2
  box.y = (height - box.height) / 2
  return toPercent(box, width, height)
}

/**
 * Keeps a box inside the frame and within the minimum, the maximum and
 * the aspect, resized from the handle ord: the crop engine's own rules.
 *
 * @returns {{unit: string, x: number, y: number, width: number, height: number}}
 */
const contain = (crop, aspect, ord, frameWidth, frameHeight, minWidth = 0, minHeight = 0, maxWidth = frameWidth, maxHeight = frameHeight) => {
  const box = { ...crop }
  let lowWidth = Math.min(minWidth, frameWidth)
  let lowHeight = Math.min(minHeight, frameHeight)
  let highWidth = Math.min(maxWidth, frameWidth)
  let highHeight = Math.min(maxHeight, frameHeight)

  if (aspect) {
    if (aspect > 1) {
      lowWidth = minHeight ? minHeight * aspect : lowWidth
      lowHeight = lowWidth / aspect
      highWidth = maxWidth * aspect
    } else {
      lowHeight = minWidth ? minWidth / aspect : lowHeight
      lowWidth = lowHeight * aspect
      highHeight = maxHeight / aspect
    }
  }

  if (box.y < 0) {
    box.height = Math.max(box.height + box.y, lowHeight)
    box.y = 0
  }
  if (box.x < 0) {
    box.width = Math.max(box.width + box.x, lowWidth)
    box.x = 0
  }
  const xOverflow = frameWidth - (box.x + box.width)
  if (xOverflow < 0) {
    box.x = Math.min(box.x, frameWidth - lowWidth)
    box.width += xOverflow
  }
  const yOverflow = frameHeight - (box.y + box.height)
  if (yOverflow < 0) {
    box.y = Math.min(box.y, frameHeight - lowHeight)
    box.height += yOverflow
  }

  if (box.width < lowWidth) {
    if (ord === "sw" || ord === "nw") box.x -= lowWidth - box.width
    box.width = lowWidth
  }
  if (box.height < lowHeight) {
    if (ord === "nw" || ord === "ne") box.y -= lowHeight - box.height
    box.height = lowHeight
  }
  if (box.width > highWidth) {
    if (ord === "sw" || ord === "nw") box.x -= highWidth - box.width
    box.width = highWidth
  }
  if (box.height > highHeight) {
    if (ord === "nw" || ord === "ne") box.y -= highHeight - box.height
    box.height = highHeight
  }

  if (aspect) {
    const current = box.width / box.height
    if (current < aspect) {
      const height = Math.max(box.width / aspect, lowHeight)
      if (ord === "nw" || ord === "ne") box.y -= height - box.height
      box.height = height
    } else if (current > aspect) {
      const width = Math.max(box.height * aspect, lowWidth)
      if (ord === "sw" || ord === "nw") box.x -= width - box.width
      box.width = width
    }
  }
  return box
}

/**
 * A box an arrow key moved from the handle ord by offset pixels.
 *
 * @returns {{unit: string, x: number, y: number, width: number, height: number}}
 */
const nudgeFrom = (crop, key, offset, ord) => {
  const box = { ...crop }
  const grow = (x, y, width, height) => {
    box.x += x * offset
    box.y += y * offset
    box.width += width * offset
    box.height += height * offset
  }
  const moves = {
    ArrowLeft: { nw: [-1, -1, 1, 1], w: [-1, 0, 1, 0], sw: [-1, 0, 1, 1], ne: [0, 1, -1, -1], e: [0, 0, -1, 0], se: [0, 0, -1, -1] },
    ArrowRight: { nw: [1, 1, -1, -1], w: [1, 0, -1, 0], sw: [1, 0, -1, -1], ne: [0, -1, 1, 1], e: [0, 0, 1, 0], se: [0, 0, 1, 1] },
    ArrowUp: { nw: [-1, -1, 1, 1], n: [0, -1, 0, 1], ne: [0, -1, 1, 1], sw: [1, 0, -1, -1], s: [0, 0, 0, -1], se: [0, 0, -1, -1] },
    ArrowDown: { nw: [1, 1, -1, -1], n: [0, 1, 0, -1], ne: [0, 1, -1, -1], sw: [-1, 0, 1, 1], s: [0, 0, 0, 1], se: [0, 0, 1, 1] }
  }
  const step = moves[key]?.[ord]
  if (step) grow(...step)
  return box
}

/**
 * The byte size of a base64 data URL's payload.
 *
 * @param {string} url
 * @returns {number}
 */
const bytesOf = (url) => {
  const data = url.slice(url.indexOf(",") + 1)
  const padding = data.endsWith("==") ? 2 : data.endsWith("=") ? 1 : 0
  return Math.floor((data.length * 3) / 4) - padding
}

export default class extends Controller {
  static targets = ["content", "media", "image", "selection", "picker", "result", "input"]
  static events = ["change", "complete", "crop", "error"]

  static values = {
    // The box's width over its height; 0 for a free box.
    aspect: Number,
    // The box and the dimmed outside drawn round.
    circular: Boolean,
    // The box's bounds in pixels of the image as shown; 0 for none.
    minWidth: Number,
    minHeight: Number,
    maxWidth: Number,
    maxHeight: Number,
    // A press outside the box draws no new one.
    keepSelection: Boolean,
    // The PNG's largest size in bytes.
    maxImageSize: { type: Number, default: 5 * 1024 * 1024 },
    // A file field, the result after Apply, and a way back to the field.
    picker: Boolean,
    // The alternative text of an image loaded from a file.
    alt: String,
    // The alternative text of the result.
    resultAlt: String
  }

  #crop = null
  #first = null
  #press = null
  #moving = false
  #moves = null
  #objectUrl = null
  #observer = null
  #focusBox = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(document, "change", (event) => this.#follow(event))
    scope.listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    scope.listen(this.element, "turbo:before-morph-element", (event) => this.#keep(event))
    if (this.hasMediaTarget && "ResizeObserver" in window) {
      this.#observer = new ResizeObserver(() => {
        if (!this.#crop) this.#place()
      })
      this.#observer.observe(this.mediaTarget)
    }
    this.#paint()
  }

  disconnect() {
    this.#endPress()
    this.#observer?.disconnect()
    this.#observer = null
    this.#revoke()
    teardown(this)
  }

  /**
   * An image arrived: place the first box once it has loaded.
   *
   * @param {HTMLImageElement} image
   */
  imageTargetConnected(image) {
    if (image.complete && image.naturalWidth) this.#place()
    else image.addEventListener("load", () => this.#place(), { once: true })
  }

  /**
   * A press on the box, a handle or an edge: the drag moves the box, or
   * resizes it from the opposite corner.
   *
   * @param {PointerEvent} event
   */
  press(event) {
    if (event.button !== 0 || !this.#crop) return
    const box = this.#frame()
    const pixels = toPixels(this.#crop, box.width, box.height)
    // No focus moves on a press, as in the original: a drag leaves no
    // focus ring on the box.
    if (event.cancelable) event.preventDefault()

    const ord = event.target.closest?.("[data-ord]")?.dataset.ord
    let startClientX = event.clientX
    let startClientY = event.clientY
    let startCropX = pixels.x
    let startCropY = pixels.y
    if (ord) {
      const relativeX = event.clientX - box.x
      const relativeY = event.clientY - box.y
      let fromCornerX = 0
      let fromCornerY = 0
      if (ord === "ne" || ord === "e") {
        fromCornerX = relativeX - (pixels.x + pixels.width)
        fromCornerY = relativeY - pixels.y
        startCropY = pixels.y + pixels.height
      } else if (ord === "se" || ord === "s") {
        fromCornerX = relativeX - (pixels.x + pixels.width)
        fromCornerY = relativeY - (pixels.y + pixels.height)
      } else if (ord === "sw" || ord === "w") {
        fromCornerX = relativeX - pixels.x
        fromCornerY = relativeY - (pixels.y + pixels.height)
        startCropX = pixels.x + pixels.width
      } else {
        fromCornerX = relativeX - pixels.x
        fromCornerY = relativeY - pixels.y
        startCropX = pixels.x + pixels.width
        startCropY = pixels.y + pixels.height
      }
      startClientX = startCropX + box.x + fromCornerX
      startClientY = startCropY + box.y + fromCornerY
    }
    this.#startPress({ startClientX, startClientY, startCropX, startCropY, clientX: event.clientX, clientY: event.clientY, resize: Boolean(ord), ord })
  }

  /**
   * A press on the image outside the box: a new box drawn from there.
   *
   * @param {PointerEvent} event
   */
  draw(event) {
    if (event.button !== 0 || !this.hasImageTarget) return
    if (this.keepSelectionValue && this.#crop) return
    const box = this.#frame()
    if (!box.width || !box.height) return
    if (event.cancelable) event.preventDefault()
    const x = event.clientX - box.x
    const y = event.clientY - box.y
    this.#startPress({ startClientX: event.clientX, startClientY: event.clientY, startCropX: x, startCropY: y,
                       clientX: event.clientX, clientY: event.clientY, resize: true, ord: undefined, drawing: true })
    this.#change({ unit: "px", x, y, width: 0, height: 0 }, box)
  }

  /**
   * The arrow keys on the box move it by 1px, Shift by 10px and Ctrl or
   * Cmd by 100px, inside the image.
   *
   * @param {KeyboardEvent} event
   */
  nudge(event) {
    if (!this.#crop || event.target !== this.selectionTarget) return
    const step = this.#step(event)
    const box = this.#frame()
    const next = toPixels(this.#crop, box.width, box.height)
    switch (event.key) {
      case "ArrowLeft": next.x -= step; break
      case "ArrowRight": next.x += step; break
      case "ArrowUp": next.y -= step; break
      case "ArrowDown": next.y += step; break
      default: return
    }
    if (event.cancelable) event.preventDefault()
    next.x = clamp(next.x, 0, box.width - next.width)
    next.y = clamp(next.y, 0, box.height - next.height)
    this.#change(next, box)
    this.#complete(box)
  }

  /**
   * The arrow keys on a handle resize the box from it.
   *
   * @param {KeyboardEvent} event
   */
  nudgeHandle(event) {
    if (!["ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight"].includes(event.key) || !this.#crop) return
    event.stopPropagation()
    event.preventDefault()
    const ord = event.currentTarget.dataset.ord
    const box = this.#frame()
    const pixels = toPixels(this.#crop, box.width, box.height)
    const next = contain(nudgeFrom(pixels, event.key, this.#step(event), ord), this.aspectValue, ord, box.width, box.height,
                         this.minWidthValue, this.minHeightValue, this.maxWidthValue || undefined, this.maxHeightValue || undefined)
    if (this.#change(next, box)) this.#complete(box)
  }

  /**
   * Apply: the box drawn to a PNG, dispatched, and kept for a form.
   */
  apply() {
    if (this.element.dataset.state !== "cropping" || !this.#crop || !this.hasImageTarget) return
    const box = this.#frame()
    const pixels = toPixels(this.#crop, box.width, box.height)
    if (pixels.width < 1 || pixels.height < 1) return
    let dataUrl
    try {
      dataUrl = this.#drawPng(this.imageTarget, pixels)
    } catch (error) {
      this.dispatch("error", { detail: { error } })
      return
    }
    if (!dataUrl) return
    if (this.hasInputTarget) this.inputTarget.value = dataUrl
    if (this.pickerValue && this.hasResultTarget) {
      const image = document.createElement("img")
      image.setAttribute("data-slot", "kibo-ui-image-crop-result-image")
      image.alt = this.resultAltValue
      image.src = dataUrl
      this.resultTarget.replaceChildren(image)
      const hadFocus = this.element.contains(document.activeElement)
      this.#setState("cropped")
      if (hadFocus) this.element.querySelector('[data-slot="kibo-ui-image-crop-clear"], [command="--clear"]')?.focus()
    }
    this.dispatch("crop", { detail: { dataUrl } })
  }

  /** Reset: the first box again. */
  reset() {
    if (this.element.dataset.state !== "cropping" || !this.#first) return
    this.#crop = { ...this.#first }
    this.#paint()
  }

  /** Clear: the image and the result go, and the file field comes back. */
  clear() {
    const hadFocus = this.element.contains(document.activeElement)
    this.#endPress()
    this.#revoke()
    if (this.hasImageTarget) this.imageTarget.remove()
    if (this.hasResultTarget) this.resultTarget.replaceChildren()
    if (this.hasInputTarget) this.inputTarget.value = ""
    if (this.hasPickerTarget) this.pickerTarget.value = ""
    this.#crop = null
    this.#first = null
    this.#setState("empty")
    if (hadFocus && this.hasPickerTarget) this.pickerTarget.focus()
  }

  /**
   * A button's command (commandfor this element): --apply, --reset or
   * --clear.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command === "--apply") this.apply()
    else if (event.command === "--reset") this.reset()
    else if (event.command === "--clear") this.clear()
  }

  /**
   * The file field: its image loads.
   *
   * @param {Event} event
   */
  choose(event) {
    this.#load(event.target.files?.[0])
  }

  // --- the box ---

  /** The image's frame on the screen. */
  #frame() {
    if (!this.hasMediaTarget) return { x: 0, y: 0, width: 0, height: 0 }
    const { x, y, width, height } = this.mediaTarget.getBoundingClientRect()
    return { x, y, width, height }
  }

  /** The first box, once the image has loaded and has a size. */
  #place() {
    if (!this.hasImageTarget || !this.imageTarget.complete || !this.imageTarget.naturalWidth) return
    const box = this.#frame()
    if (!box.width || !box.height) return
    const hadNone = !this.#crop
    this.#first = firstCrop(box.width, box.height, this.aspectValue)
    this.#crop = { ...this.#first }
    this.#paint()
    if (hadNone) this.#complete(box)
    if (this.#focusBox) this.selectionTarget.focus({ preventScroll: true })
    this.#focusBox = false
  }

  /** The step an arrow key takes: 1, 10 with Shift, 100 with Ctrl or Cmd. */
  #step(event) {
    const command = /Mac|iPhone|iPad/.test(navigator.platform) ? event.metaKey : event.ctrlKey
    if (command) return NUDGE_LARGE
    return event.shiftKey ? NUDGE_MEDIUM : NUDGE
  }

  /** A press begins: the window follows the pointer until it is released. */
  #startPress(press) {
    this.#endPress()
    this.#press = press
    this.#moving = false
    const moves = new AbortController()
    this.#moves = moves
    const options = { signal: moves.signal, capture: true, passive: false }
    window.addEventListener("pointermove", (event) => this.#pointerMoved(event), options)
    window.addEventListener("pointerup", () => this.#release(), options)
    window.addEventListener("pointercancel", () => this.#release(), options)
    this.#write("data-dragging", true)
    this.#write("data-drawing", Boolean(press.drawing))
  }

  #endPress() {
    this.#moves?.abort()
    this.#moves = null
    this.#press = null
    this.#moving = false
  }

  /** The pointer moved during a press. */
  #pointerMoved(event) {
    const press = this.#press
    if (!press || !this.#crop) return
    if (event.cancelable) event.preventDefault()
    this.#moving = true
    press.clientX = event.clientX
    press.clientY = event.clientY
    const box = this.#frame()
    this.#change(press.resize ? this.#resized(box) : this.#dragged(box), box)
  }

  /** The press ended: the box is complete. */
  #release() {
    if (!this.#press) return
    this.#endPress()
    this.#write("data-dragging", false)
    this.#write("data-drawing", false)
    if (!this.#crop) return
    this.#paint()
    this.#complete(this.#frame())
  }

  /** The box moved by the pointer's travel, inside the image. */
  #dragged(box) {
    const press = this.#press
    const next = toPixels(this.#crop, box.width, box.height)
    next.x = clamp(press.startCropX + (press.clientX - press.startClientX), 0, box.width - next.width)
    next.y = clamp(press.startCropY + (press.clientY - press.startClientY), 0, box.height - next.height)
    return next
  }

  /** The corner the pointer is in, seen from where the resize started. */
  #region(box, ord, minWidth, minHeight) {
    const press = this.#press
    const relativeX = press.clientX - box.x
    const relativeY = press.clientY - box.y
    const top = minHeight && ord ? ["nw", "n", "ne"].includes(ord) : relativeY < press.startCropY
    const left = minWidth && ord ? ["nw", "w", "sw"].includes(ord) : relativeX < press.startCropX
    if (left) return top ? "nw" : "sw"
    return top ? "ne" : "se"
  }

  /** The smallest box, the aspect taken into account. */
  #minimum(box, aspect) {
    const width = Math.min(this.minWidthValue, box.width)
    const height = Math.min(this.minHeightValue, box.height)
    if (!aspect || (!width && !height)) return [width, height]
    if (aspect > 1) return width ? [width, width / aspect] : [height * aspect, height]
    return height ? [height * aspect, height] : [width, width / aspect]
  }

  /** The box resized by the pointer's travel from the handle it pressed. */
  #resized(box) {
    const press = this.#press
    const aspect = this.aspectValue
    const [minWidth, minHeight] = this.#minimum(box, aspect)
    let next = toPixels(this.#crop, box.width, box.height)
    const area = this.#region(box, press.ord, minWidth, minHeight)
    const ord = press.ord || area
    let xDiff = press.clientX - press.startClientX
    let yDiff = press.clientY - press.startClientY

    // Past the other side with a minimum, the box stops rather than moves.
    if ((minWidth && ord === "nw") || ord === "w" || ord === "sw") xDiff = Math.min(xDiff, -minWidth)
    if ((minHeight && ord === "nw") || ord === "n" || ord === "ne") yDiff = Math.min(yDiff, -minHeight)

    const draft = { unit: "px", x: 0, y: 0, width: 0, height: 0 }
    if (area === "ne") {
      draft.x = press.startCropX
      draft.width = xDiff
      draft.height = aspect ? draft.width / aspect : Math.abs(yDiff)
      draft.y = press.startCropY - draft.height
    } else if (area === "se") {
      draft.x = press.startCropX
      draft.y = press.startCropY
      draft.width = xDiff
      draft.height = aspect ? draft.width / aspect : yDiff
    } else if (area === "sw") {
      draft.x = press.startCropX + xDiff
      draft.y = press.startCropY
      draft.width = Math.abs(xDiff)
      draft.height = aspect ? draft.width / aspect : yDiff
    } else {
      draft.x = press.startCropX + xDiff
      draft.width = Math.abs(xDiff)
      if (aspect) {
        draft.height = draft.width / aspect
        draft.y = press.startCropY - draft.height
      } else {
        draft.height = Math.abs(yDiff)
        draft.y = press.startCropY + yDiff
      }
    }

    const contained = contain(draft, aspect, area, box.width, box.height, minWidth, minHeight,
                              this.maxWidthValue || undefined, this.maxHeightValue || undefined)
    if (aspect || CORNERS.includes(ord)) {
      next = contained
    } else if (X_EDGES.includes(ord)) {
      next.x = contained.x
      next.width = contained.width
    } else if (Y_EDGES.includes(ord)) {
      next.y = contained.y
      next.height = contained.height
    }
    next.x = clamp(next.x, 0, box.width - next.width)
    next.y = clamp(next.y, 0, box.height - next.height)
    return next
  }

  /** A person's box: kept in percents, shown, and dispatched when it changed. */
  #change(pixels, box) {
    const next = toPercent(pixels, box.width, box.height)
    if (same(next, this.#crop)) {
      this.#paint()
      return false
    }
    this.#crop = next
    this.#paint()
    this.dispatch("change", { detail: { crop: toPixels(next, box.width, box.height), percentCrop: { ...next } } })
    return true
  }

  #complete(box) {
    if (!this.#crop) return
    this.dispatch("complete", { detail: { crop: toPixels(this.#crop, box.width, box.height), percentCrop: { ...this.#crop } } })
  }

  // --- the PNG ---

  /**
   * The box drawn from the image's own pixels onto a canvas the size the
   * box is shown, a tenth smaller each time the PNG is larger than the
   * limit.
   *
   * @returns {string | null} a PNG data URL, or null when none fits
   */
  #drawPng(image, pixels) {
    const scaleX = image.naturalWidth / image.width
    const scaleY = image.naturalHeight / image.height
    let scale = 1
    while (pixels.width * scale >= 1 && pixels.height * scale >= 1) {
      const canvas = document.createElement("canvas")
      const context = canvas.getContext("2d")
      if (!context) return null
      canvas.width = pixels.width * scale
      canvas.height = pixels.height * scale
      context.imageSmoothingEnabled = false
      context.drawImage(image, pixels.x * scaleX, pixels.y * scaleY, pixels.width * scaleX, pixels.height * scaleY,
                        0, 0, canvas.width, canvas.height)
      const url = canvas.toDataURL("image/png")
      if (bytesOf(url) <= this.maxImageSizeValue) return url
      scale *= 0.9
    }
    this.dispatch("error", { detail: { error: new Error("The crop does not fit maxImageSize at any size.") } })
    return null
  }

  // --- the image ---

  /** A file: its image takes the old one's place, and the box starts again. */
  #load(file) {
    if (!file || !file.type?.startsWith("image/") || !this.hasMediaTarget) return
    this.#focusBox = this.element.contains(document.activeElement)
    this.#endPress()
    this.#revoke()
    this.#objectUrl = URL.createObjectURL(file)
    if (this.hasImageTarget) this.imageTarget.remove()
    if (this.hasResultTarget) this.resultTarget.replaceChildren()
    this.#crop = null
    this.#first = null
    const image = document.createElement("img")
    image.setAttribute("data-slot", "kibo-ui-image-crop-image")
    image.setAttribute(IMAGE_TARGET, "image")
    image.setAttribute("draggable", "false")
    image.alt = this.altValue
    image.src = this.#objectUrl
    this.mediaTarget.prepend(image)
    this.#setState("cropping")
  }

  #revoke() {
    if (this.#objectUrl) URL.revokeObjectURL(this.#objectUrl)
    this.#objectUrl = null
  }

  /** A file field elsewhere on the page that names this cropper. */
  #follow(event) {
    const id = this.element.id
    const field = event.target
    if (!id || !field?.matches?.(`input[type="file"][${FOR}]`) || field.getAttribute(FOR) !== id) return
    this.#load(field.files?.[0])
  }

  // --- the page ---

  #setState(state) {
    if (this.element.dataset.state !== state) this.element.dataset.state = state
    this.#paint()
  }

  /** The box's place and the states the stylesheet reads, written when they change. */
  #paint() {
    const crop = this.#crop
    if (crop) {
      this.#var("--kibo-ui-image-crop-x", `${crop.x}%`)
      this.#var("--kibo-ui-image-crop-y", `${crop.y}%`)
      this.#var("--kibo-ui-image-crop-width", `${crop.width}%`)
      this.#var("--kibo-ui-image-crop-height", `${crop.height}%`)
    }
    this.#write("data-invisible", !crop || (!this.#moving && !crop.width && !crop.height))
    this.#write("data-circular", this.circularValue)
    this.#write("data-fixed-aspect", Boolean(this.aspectValue))
  }

  #var(name, value) {
    if (this.element.style.getPropertyValue(name) !== value) this.element.style.setProperty(name, value)
  }

  #write(name, on) {
    if (this.element.hasAttribute(name) !== on) this.element.toggleAttribute(name, on)
  }

  /** A morph put the server's attributes back: show the box and the state again. */
  #morphed(event) {
    if (event.target !== this.element) return
    let state = "empty"
    if (this.hasResultTarget && this.resultTarget.childElementCount) state = "cropped"
    else if (this.hasImageTarget) state = "cropping"
    this.#setState(state)
  }

  /** A morph keeps an image or a result the browser made. */
  #keep(event) {
    const media = this.hasMediaTarget && event.target === this.mediaTarget && this.#objectUrl
    const result = this.hasResultTarget && event.target === this.resultTarget && this.resultTarget.childElementCount
    if (media || result) event.preventDefault()
  }
}
