// The lightbox: a trigger in the block opens the native modal dialog at
// its item; Close, Escape and a mouse click beside the media close it and give
// focus back to the trigger. In a gallery, Previous and Next, the arrow
// keys (by the reading direction) and a finger's swipe move between
// items, stopping at the ends. With zoom, a double-click zooms an image
// 2x about the point (Enter, Space and + about the centre) and back (-
// and 0 too); a zoomed image pans with a drag, a trackpad's scroll or the
// arrow keys, and ctrl with the wheel (a trackpad's pinch) zooms about
// the pointer. A caption two lines cut short shows a "more" link that
// opens it over the photo. A script writes the root's open and index
// values; the viewer dispatches community--astryx-component-lightbox:
// open-change ({ open }) and :index-change ({ index }) for what it does
// itself. Moves, zooms and the position are said in a polite live region
// inside the dialog.
//
// Adapted from Astryx's Lightbox (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx, packages/core/src/Lightbox/
// Lightbox.tsx, useLightbox.tsx, zoomStage.ts and useZoomCore.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { lockScroll, unlockScroll } from "@poetry/controllers/helpers/scroll_lock"
import { directionOf } from "@poetry/controllers/helpers/direction"

const SLOT = "astryx-component-lightbox"
const TRIGGER = "data-astryx-component-lightbox-trigger"
// A double-click and the keys zoom this many times.
const ZOOM_STEP = 2
// The most zoom: this many times the zoom that shows one image pixel per
// device pixel, and never less than a double tap's.
const MAX_PIXEL_ZOOM = 6
// Within this of the fitted size the image counts as not zoomed.
const ZOOMED_EPSILON = 0.001
// What an arrow key pans a zoomed image by, px: the arrow's way shows
// more of the image on that side, so the image moves the other way.
const PAN_STEP = 50
const PANS = { ArrowLeft: [PAN_STEP, 0], ArrowRight: [-PAN_STEP, 0], ArrowUp: [0, PAN_STEP], ArrowDown: [0, -PAN_STEP] }
// A press that moves less than this is a click, px.
const DRAG_SLOP = 3
// A finger's sideways travel that pages a gallery, px.
const SWIPE_DISTANCE = 40
const IDENTITY = Object.freeze({ x: 0, y: 0, scale: 1 })

export default class extends Controller {
  static targets = ["dialog", "viewport", "page", "close", "previous", "next", "counter", "status"]
  static values = { open: Boolean, index: Number, zoom: Boolean, autoPlay: Boolean, messages: Object }

  #booted = false
  #open = false
  #index = 0
  #opener = null
  #locked = false
  #zoomed = false
  #transform = IDENTITY
  #captionOpen = false
  #drag = null
  #dragged = false
  #press = null
  #pointerType = "mouse"
  #frame = 0
  #onWheel = null

  connect() {
    this.#index = this.#clamp(this.indexValue)
    this.#onWheel = (event) => this.#wheel(event)
    this.viewportTarget.addEventListener("wheel", this.#onWheel, { passive: false })
    this.#reflect()
    if (this.openValue) this.#show()
    this.#booted = true
  }

  disconnect() {
    this.#booted = false
    this.viewportTarget.removeEventListener("wheel", this.#onWheel)
    cancelAnimationFrame(this.#frame)
    if (this.#open) {
      this.#pause()
      if (this.dialogTarget.open) this.dialogTarget.close()
      this.#open = false
    }
    this.#unlock()
  }

  // A script opened or closed it.
  openValueChanged(value) {
    if (!this.#booted || value === this.#open) return
    if (value) this.#show()
    else this.#hide()
  }

  // A script moved it.
  indexValueChanged(value) {
    if (!this.#booted) return
    const index = this.#clamp(value)
    if (index !== this.#index) this.#go(index)
  }

  // A click on a trigger in the block opens the viewer at its item.
  trigger(event) {
    const trigger = event.target.closest?.(`[${TRIGGER}]`)
    if (!trigger || !this.element.contains(trigger) || this.dialogTarget.contains(trigger)) return
    if (trigger.matches(":disabled, [aria-disabled='true']")) return

    this.#opener = trigger
    this.#go(this.#clamp(Number(trigger.getAttribute(TRIGGER))))
    this.#show({ dispatch: true })
  }

  close() {
    this.#hide({ dispatch: true })
  }

  previous(event) {
    if (event.currentTarget.querySelector("[aria-disabled='true']")) return
    this.#step(-1)
  }

  next(event) {
    if (event.currentTarget.querySelector("[aria-disabled='true']")) return
    this.#step(1)
  }

  // Escape: the viewer closes itself, so its state and its event follow.
  cancel(event) {
    if (event.target !== this.dialogTarget) return
    event.preventDefault()
    this.#hide({ dispatch: true })
  }

  // The browser closed the dialog on its own (a second Escape in Chrome).
  closed(event) {
    if (event.target !== this.dialogTarget || !this.#open) return
    this.#hide({ dispatch: true })
  }

  // Where a press began, for the click that follows; a new press clears
  // the last drag's hold on its click.
  press(event) {
    this.#press = { x: event.clientX, y: event.clientY }
    this.#pointerType = event.pointerType
    this.#dragged = false
  }

  // A click beside the media closes the viewer: on the backdrop or the
  // viewer's own surface, or a mouse's or a pen's where the press or the
  // release was off the image, its rows, the caption and its band. A
  // finger's tap there, a click a drag made, a control's and the
  // counter's do not.
  dismiss(event) {
    if (this.#dragged) {
      this.#dragged = false
      return
    }
    const target = event.target
    if (target === this.dialogTarget || target === this.dialogTarget.firstElementChild) {
      this.#hide({ dispatch: true })
      return
    }
    if (event.detail === 0 || this.#pointerType === "touch" || !this.viewportTarget.contains(target)) return
    if (target.closest(`button, a, video, [data-slot="${SLOT}-caption"]`)) return

    const click = { x: event.clientX, y: event.clientY }
    if (!this.#onMedia(click) || (this.#press && !this.#onMedia(this.#press))) this.#hide({ dispatch: true })
  }

  keydown(event) {
    if (event.defaultPrevented || event.isComposing) return
    const key = event.key
    if (this.#zoomable()) {
      if (key === "+" || key === "=") return this.#claim(event, () => this.#zoomIn())
      if (key === "-") return this.#claim(event, () => this.#zoomOut())
      if (key === "0" && !event.ctrlKey && !event.metaKey && !event.altKey) return this.#claim(event, () => this.#zoomOut())
      if (this.#zoomed && PANS[key]) return this.#claim(event, () => this.#panBy(...PANS[key]))
    }
    if (key !== "ArrowLeft" && key !== "ArrowRight") return

    const towardEnd = (key === "ArrowRight") !== (directionOf(this.dialogTarget) === "rtl")
    this.#claim(event, () => this.#step(towardEnd ? 1 : -1))
  }

  // Enter or Space on the image's box toggles the zoom about the centre.
  zoomKey(event) {
    if (event.target !== event.currentTarget || (event.key !== "Enter" && event.key !== " ")) return
    event.preventDefault()
    if (this.#zoomed) this.#zoomOut()
    else this.#zoomIn()
  }

  // A double-click in the photo's box zooms 2x about its point, or back
  // when zoomed. The box is read, not the target: a zoomed photo's drag
  // captures the pointer, which makes the stage the target.
  zoomAt(event) {
    if (!this.#zoomable()) return
    const geometry = this.#geometry()
    if (!geometry) return

    const point = { x: event.clientX - geometry.left, y: event.clientY - geometry.top }
    if (point.x < 0 || point.y < 0 || point.x > geometry.width || point.y > geometry.height) return
    if (this.#zoomed) this.#apply(this.#rest(geometry, IDENTITY))
    else this.#apply(this.#rest(geometry, this.#keeping(geometry, this.#transform, point, point, this.#stepScale(geometry))))
  }

  // A press on the stage: the start of a zoomed image's pan, or of a
  // finger's swipe through a gallery.
  dragStart(event) {
    if (!this.#open || event.button !== 0 || this.#drag) return
    if (event.target.closest(`button, a, video, [data-slot="${SLOT}-caption"]`)) return

    const start = { id: event.pointerId, x: event.clientX, y: event.clientY, moved: false }
    if (this.#zoomed) {
      const geometry = this.#geometry()
      if (!geometry) return
      this.#drag = { ...start, kind: "pan", geometry, from: this.#transform }
      try {
        this.viewportTarget.setPointerCapture(event.pointerId)
      } catch {
        // A pointer that has already gone keeps no capture.
      }
    } else if (event.pointerType === "touch" && this.pageTargets.length > 1) {
      this.#drag = { ...start, kind: "swipe" }
    }
  }

  // A drag's move; a mouse or a pen that only hovers marks whether it is
  // over the photo, for the zoom-in cursor.
  dragMove(event) {
    const drag = this.#drag
    if (!drag && event.pointerType !== "touch" && event.buttons === 0) {
      const rect = this.#image()?.getBoundingClientRect()
      const over = !!rect && event.clientX >= rect.left && event.clientX <= rect.right && event.clientY >= rect.top && event.clientY <= rect.bottom
      if (this.viewportTarget.hasAttribute("data-over-photo") !== over) this.viewportTarget.toggleAttribute("data-over-photo", over)
    }
    if (!drag || event.pointerId !== drag.id) return
    const dx = event.clientX - drag.x
    const dy = event.clientY - drag.y
    if (!drag.moved && Math.hypot(dx, dy) < DRAG_SLOP) return

    drag.moved = true
    if (drag.kind !== "pan") return
    this.viewportTarget.toggleAttribute("data-dragging", true)
    this.#apply(this.#rest(drag.geometry, { x: drag.from.x + dx, y: drag.from.y + dy, scale: drag.from.scale }), { animate: false })
  }

  dragEnd(event) {
    const drag = this.#drag
    if (!drag || event.pointerId !== drag.id) return
    this.#drag = null
    this.viewportTarget.removeAttribute("data-dragging")
    if (this.viewportTarget.hasPointerCapture?.(event.pointerId)) this.viewportTarget.releasePointerCapture(event.pointerId)
    if (!drag.moved) return

    this.#dragged = true
    if (drag.kind !== "swipe" || event.type !== "pointerup") return
    const dx = event.clientX - drag.x
    const dy = event.clientY - drag.y
    if (Math.abs(dx) < SWIPE_DISTANCE || Math.abs(dx) < Math.abs(dy)) return
    const towardEnd = (dx < 0) !== (directionOf(this.dialogTarget) === "rtl")
    this.#step(towardEnd ? 1 : -1)
  }

  // The caption's more and less.
  toggleCaption() {
    this.#captionOpen = !this.#captionOpen
    this.#reflectCaption()
  }

  // A new window size: the zoomed image stays inside the stage, and the
  // caption is measured again.
  resized() {
    if (!this.#open) return
    if (this.#zoomed) {
      const geometry = this.#geometry()
      if (geometry) this.#apply(this.#rest(geometry, this.#transform), { animate: false })
    }
    this.#reflectCaption()
  }

  // A morph put the server's attributes back: write the viewer's own again.
  morphed(event) {
    if (event.target !== this.element) return
    if (this.openValue !== this.#open) this.openValue = this.#open
    if (this.indexValue !== this.#index) this.indexValue = this.#index
    this.#reflect()
    if (this.#open && !this.dialogTarget.open) this.dialogTarget.showModal()
  }

  #show({ dispatch = false } = {}) {
    if (this.#open) return
    const dialog = this.dialogTarget
    this.#open = true
    this.openValue = true
    this.#opener ||= document.activeElement
    this.#transform = IDENTITY
    this.#zoomed = false
    this.#captionOpen = false
    // A dialog left open and not modal (a cached page) opens again as modal.
    if (dialog.open) dialog.close()
    dialog.showModal()
    this.#clearImage(this.#page())
    this.closeTarget.querySelector("button")?.focus()
    if (!this.#locked) {
      lockScroll()
      this.#locked = true
    }
    this.#reflect()
    this.#play()
    if (dispatch) this.dispatch("open-change", { detail: { open: true } })
  }

  #hide({ dispatch = false } = {}) {
    if (!this.#open) return
    this.#open = false
    this.openValue = false
    this.#transform = IDENTITY
    this.#zoomed = false
    this.#captionOpen = false
    this.#drag = null
    this.#pause()
    if (this.dialogTarget.open) this.dialogTarget.close()
    this.#unlock()
    this.#clearImage(this.#page())
    this.#reflect()
    const opener = this.#opener
    this.#opener = null
    if (opener?.isConnected && opener !== document.body) opener.focus({ preventScroll: true })
    if (dispatch) this.dispatch("open-change", { detail: { open: false } })
  }

  #unlock() {
    if (!this.#locked) return
    unlockScroll()
    this.#locked = false
  }

  #step(delta) {
    const index = this.#index + delta
    if (index < 0 || index >= this.pageTargets.length) return
    this.#go(index, { dispatch: true })
  }

  // Shows another item. It starts unzoomed with its caption shut; focus
  // left in the page that leaves goes to the new image's zoom button, or
  // to Close.
  #go(index, { dispatch = false } = {}) {
    if (index === this.#index) return
    const leaving = this.#page()
    const hadFocus = !!leaving?.contains(document.activeElement)
    this.#transform = IDENTITY
    this.#zoomed = false
    this.#captionOpen = false
    this.#index = index
    this.indexValue = index
    this.#reflect()
    if (hadFocus) (this.#zoomable() ? this.#box() : this.closeTarget.querySelector("button"))?.focus()
    if (!this.#open) return

    this.#play()
    const alt = this.#page()?.dataset.alt
    const position = { alt, index: index + 1, total: this.pageTargets.length }
    this.#announce(this.#format(alt ? this.messagesValue.mediaPosition : this.messagesValue.imagePosition, position))
    if (dispatch) this.dispatch("index-change", { detail: { index } })
  }

  // Writes everything the viewer shows from its own state: the page, the
  // dialog's name and description, the ends, the position, the zoom and
  // the caption.
  #reflect() {
    const count = this.pageTargets.length
    this.pageTargets.forEach((page, index) => {
      const current = index === this.#index
      if (page.hidden === current) page.hidden = !current
      if (page.hasAttribute("data-current") !== current) page.toggleAttribute("data-current", current)
      if (!current) this.#clearImage(page)
    })
    const page = this.#page()
    const dialog = this.dialogTarget
    this.#write(dialog, "aria-label", page?.dataset.alt || this.messagesValue.mediaViewer || null)
    this.#write(dialog, "aria-describedby", page?.querySelector(`[data-slot="${SLOT}-caption-text"]`)?.id || null)
    if (this.hasPreviousTarget) this.#write(this.previousTarget.querySelector("button"), "aria-disabled", this.#index === 0 ? "true" : null)
    if (this.hasNextTarget) this.#write(this.nextTarget.querySelector("button"), "aria-disabled", this.#index === count - 1 ? "true" : null)
    if (this.hasCounterTarget) {
      const text = `${this.#index + 1} / ${count}`
      if (this.counterTarget.textContent !== text) this.counterTarget.textContent = text
    }
    this.#reflectZoom()
    this.#reflectCaption()
  }

  #reflectZoom() {
    if (this.element.hasAttribute("data-zoomed") !== this.#zoomed) this.element.toggleAttribute("data-zoomed", this.#zoomed)
    const box = this.#box()
    if (box?.getAttribute("role") === "button") this.#write(box, "aria-pressed", String(this.#zoomed))
    const image = this.#image()
    if (!image || !this.#zoomed) return
    const { x, y, scale } = this.#transform
    image.style.translate = `${x}px ${y}px`
    image.style.scale = String(scale)
  }

  // The current caption: clamped to two lines with its toggle when they
  // cut it short, or open over the photo with its toggle reading "less".
  #reflectCaption() {
    this.pageTargets.forEach((page, index) => {
      if (index !== this.#index) this.#shutCaption(page)
    })
    const caption = this.#page()?.querySelector(`[data-slot="${SLOT}-caption"]`)
    if (!caption) return
    const text = caption.querySelector(`[data-slot="${SLOT}-caption-text"]`)
    const place = caption.querySelector(`[data-slot="${SLOT}-place"]`)
    const toggle = caption.querySelector(`[data-slot="${SLOT}-toggle"]`)
    const open = this.#open && this.#captionOpen
    const label = open ? this.messagesValue.captionLess : this.messagesValue.captionMore
    if (caption.hasAttribute("data-open") !== open) caption.toggleAttribute("data-open", open)
    this.#write(toggle, "aria-expanded", String(open))
    if (toggle.textContent !== label) toggle.textContent = label
    if (place.textContent !== label) place.textContent = label
    if (!this.#open) return

    // Measured without the toggle's room, which only follows the words.
    place.hidden = true
    if (open) {
      const scrolling = text.scrollHeight > text.clientHeight + 1
      if (caption.hasAttribute("data-scrolling") !== scrolling) caption.toggleAttribute("data-scrolling", scrolling)
      toggle.hidden = false
      caption.style.setProperty("--astryx-component-lightbox-toggle-width", `${toggle.offsetWidth}px`)
      place.hidden = scrolling
    } else {
      if (caption.hasAttribute("data-scrolling")) caption.removeAttribute("data-scrolling")
      const clamped = text.scrollHeight > text.clientHeight + 1
      if (caption.hasAttribute("data-clamped") !== clamped) caption.toggleAttribute("data-clamped", clamped)
      toggle.hidden = !clamped
      place.hidden = !clamped
    }
  }

  #shutCaption(page) {
    const caption = page.querySelector(`[data-slot="${SLOT}-caption"]`)
    if (!caption?.hasAttribute("data-open")) return
    caption.removeAttribute("data-open")
    caption.removeAttribute("data-scrolling")
    this.#write(caption.querySelector(`[data-slot="${SLOT}-toggle"]`), "aria-expanded", "false")
  }

  #clearImage(page) {
    const image = page?.querySelector("img")
    if (!image || (!image.style.translate && !image.style.scale)) return
    image.style.removeProperty("translate")
    image.style.removeProperty("scale")
    image.style.removeProperty("transition-duration")
  }

  #zoomIn() {
    const geometry = this.#geometry()
    if (!geometry || this.#zoomed) return
    const centre = { x: geometry.width / 2, y: geometry.height / 2 }
    this.#apply(this.#rest(geometry, this.#keeping(geometry, this.#transform, centre, centre, this.#stepScale(geometry))))
  }

  #zoomOut() {
    const geometry = this.#geometry()
    if (!geometry || !this.#zoomed) return
    this.#apply(this.#rest(geometry, IDENTITY))
  }

  #panBy(dx, dy) {
    const geometry = this.#geometry()
    if (!geometry || !this.#zoomed) return
    const { x, y, scale } = this.#transform
    this.#apply(this.#rest(geometry, { x: x + dx, y: y + dy, scale }))
  }

  // Ctrl with the wheel (a trackpad's pinch) zooms about the pointer; the
  // wheel alone (a trackpad's scroll) pans a zoomed image.
  #wheel(event) {
    if (!this.#open || !this.#zoomable()) return
    const geometry = this.#geometry()
    if (!geometry) return
    const { x, y, scale } = this.#transform
    if (event.ctrlKey) {
      event.preventDefault()
      const point = { x: event.clientX - geometry.left, y: event.clientY - geometry.top }
      const next = Math.min(geometry.maxScale, Math.max(1, scale * Math.exp(-event.deltaY * 0.01)))
      this.#apply(this.#rest(geometry, this.#keeping(geometry, this.#transform, point, point, next)), { animate: false })
    } else if (this.#zoomed) {
      event.preventDefault()
      const unit = event.deltaMode === 1 ? 16 : 1
      this.#apply(this.#rest(geometry, { x: x - event.deltaX * unit, y: y - event.deltaY * unit, scale }), { animate: false })
    }
  }

  // Moves and scales the image; a step that settles eases on the
  // stylesheet's transition, a gesture follows at once.
  #apply(transform, { animate = true } = {}) {
    const image = this.#image()
    if (!image) return
    const zoomed = transform.scale > 1 + ZOOMED_EPSILON
    this.#transform = zoomed ? transform : IDENTITY
    image.style.transitionDuration = animate ? "" : "0s"
    image.style.translate = `${transform.x}px ${transform.y}px`
    image.style.scale = String(transform.scale)
    if (zoomed === this.#zoomed) return
    this.#zoomed = zoomed
    this.#reflectZoom()
    this.#announce(zoomed ? this.messagesValue.zoomedIn : this.messagesValue.zoomedOut)
  }

  // The stage (the current item's box) and the image's fitted box in it,
  // and the zoom limits.
  #geometry() {
    const stage = this.#box()
    const image = this.#image()
    if (!stage || !image) return null
    const rect = stage.getBoundingClientRect()
    const fitWidth = image.offsetWidth
    const fitHeight = image.offsetHeight
    if (!(rect.width > 0 && rect.height > 0 && fitWidth > 0 && fitHeight > 0)) return null
    const doubleTap = Math.max(ZOOM_STEP, rect.width / fitWidth, rect.height / fitHeight)
    const natural = image.naturalWidth > 0 ? image.naturalWidth : fitWidth
    const pixel = natural / (fitWidth * (window.devicePixelRatio || 1))
    return {
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      fit: { x: (rect.width - fitWidth) / 2, y: (rect.height - fitHeight) / 2, width: fitWidth, height: fitHeight },
      maxScale: Math.max(doubleTap, MAX_PIXEL_ZOOM * pixel)
    }
  }

  #stepScale(geometry) {
    return Math.min(geometry.maxScale, ZOOM_STEP)
  }

  // Where the image may rest on one axis at a scale: centred while it is
  // smaller than the stage, else with no gap at either edge.
  #axis(stage, start, size, scale) {
    const scaled = size * scale
    if (scaled <= stage) {
      const centred = (stage - scaled) / 2 - start
      return { min: centred, max: centred }
    }
    return { min: stage - scaled - start, max: 0 - start }
  }

  #rest(geometry, { x, y, scale }) {
    const { fit } = geometry
    const across = this.#axis(geometry.width, fit.x, fit.width, scale)
    const down = this.#axis(geometry.height, fit.y, fit.height, scale)
    return {
      x: Math.min(across.max, Math.max(across.min, x)),
      y: Math.min(down.max, Math.max(down.min, y)),
      scale
    }
  }

  // The transform at a scale that shows the image point under the anchor
  // under the point.
  #keeping(geometry, from, anchor, point, scale) {
    const { fit } = geometry
    const u = (anchor.x - fit.x - from.x) / from.scale
    const v = (anchor.y - fit.y - from.y) / from.scale
    return { x: point.x - fit.x - u * scale, y: point.y - fit.y - v * scale, scale }
  }

  // Whether a point is on the current item: the image as it shows, its
  // fitted rows across its width, or the caption and its band.
  #onMedia({ x, y }) {
    const page = this.#page()
    const media = page?.querySelector("img, video")
    if (!media) return false
    const inside = (rect) => !!rect && rect.width > 0 && x >= rect.left && x <= rect.right && y >= rect.top && y <= rect.bottom
    if (inside(media.getBoundingClientRect())) return true
    const box = media.parentElement.getBoundingClientRect()
    const top = box.top + (box.height - media.offsetHeight) / 2
    const middle = box.left + box.width / 2
    if (y >= top && y <= top + media.offsetHeight && Math.abs(x - middle) <= media.offsetWidth / 2) return true
    const caption = page.querySelector(`[data-slot="${SLOT}-caption"]`)
    return !!caption && (inside(caption.getBoundingClientRect()) || inside(caption.closest(`[data-slot="${SLOT}-band"]`)?.getBoundingClientRect()))
  }

  // Plays the current video when auto_play asks, and stops any other.
  #play() {
    this.pageTargets.forEach((page, index) => {
      const video = page.querySelector("video")
      if (!video) return
      if (index !== this.#index) {
        if (!video.paused) video.pause()
      } else if (this.autoPlayValue && this.#open && video.paused) {
        video.play()?.catch?.(() => {})
      }
    })
  }

  #pause() {
    this.element.querySelectorAll("video").forEach((video) => {
      if (!video.paused) video.pause()
    })
  }

  // The live region is cleared at once and written a frame later, so a
  // repeated message is said again.
  #announce(message) {
    if (!message || !this.hasStatusTarget) return
    cancelAnimationFrame(this.#frame)
    this.statusTarget.textContent = ""
    this.#frame = requestAnimationFrame(() => {
      this.statusTarget.textContent = message
    })
  }

  #format(template, values) {
    return String(template || "").replace(/%\{(\w+)\}/g, (match, name) => (values[name] ?? match))
  }

  #claim(event, action) {
    event.preventDefault()
    action()
  }

  #write(element, name, value) {
    if (!element) return
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  #clamp(value) {
    const last = Math.max(0, this.pageTargets.length - 1)
    const index = Number.isFinite(value) ? Math.round(value) : 0
    return Math.min(last, Math.max(0, index))
  }

  #zoomable() {
    return this.zoomValue && this.#page()?.dataset.type === "image"
  }

  #page() {
    return this.pageTargets[this.#index]
  }

  #box() {
    return this.#page()?.querySelector(`[data-slot="${SLOT}-media"]`)
  }

  #image() {
    return this.#page()?.querySelector("img")
  }
}
