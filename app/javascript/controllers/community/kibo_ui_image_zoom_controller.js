// Image zoom: the first image inside the content target, once loaded,
// zooms. A click on it, or the zoom button (out of sight until it has
// focus, laid over the image's top right by the ghost target), opens the
// native modal dialog, places a copy of the image over the original at its
// own scale and moves it on the image's transform transition to the middle
// of the window, at the largest size the window allows less the zoom
// margin, and never past the picture's natural size unless a larger file
// (zoomSrc) or an SVG source can scale. The backdrop fades in with it.
// A click anywhere in the dialog, Escape, a turn of the wheel or a vertical
// swipe of more than 10px moves it back and closes the dialog when the
// transition ends; focus then returns where it was, as the dialog does.
// The page's scroll is locked while zoomed, and a resize places the zoomed
// copy again at once.
//
// The zoomed value is kept current. A person's zoom and unzoom dispatch
// change with { zoomed }; a script or a morph that writes the value zooms
// or unzooms with no event, and zoomed from the server opens the dialog
// at once as the controller connects.
//
// Adapted from Kibo UI's image-zoom (MIT, Copyright (c) 2023 — Present
// shadcnblocks), https://github.com/shadcnblocks/kibo.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { lockScroll, unlockScroll } from "@poetry/controllers/helpers/scroll_lock"
import { isImeKeydown } from "@poetry/controllers/helpers/escape"
import { claimAttributes } from "@poetry/controllers/helpers/morph_guard"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"

const IMAGE = 'img:not([aria-hidden="true"])'
const SVG_SOURCE = /\.svg(\?|#|$)/i
const SWIPE = 10

export default class extends Controller {
  static targets = ["content", "ghost", "button", "dialog", "overlay", "image"]
  static events = ["change"]

  static values = {
    // True while the image is zoomed or zooming.
    zoomed: Boolean,
    // The pixels kept clear round the zoomed image.
    zoomMargin: Number,
    // A larger file shown once zoomed.
    zoomSrc: String,
    // The zoom button's name, before the image's alt is added.
    zoomLabel: String
  }

  #booted = false
  // idle, opening, open or closing.
  #phase = "idle"
  #source = null
  #observer = null
  #during = []
  #wheel = null
  #timer = null
  #locked = false
  #pinching = false
  #touchY = null
  #largeReady = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "load", (event) => this.#arrived(event), true)
    scope.listen(this.element, "error", (event) => this.#arrived(event), true)
    scope.listen(this.element, "turbo:morph-element", (event) => this.#morphed(event))
    this.#observer = new ResizeObserver(() => this.#placeGhost())
    this.#observer.observe(this.element)
    // The cached page keeps the zoom at rest, and a dialog a cached page
    // brought back open (not modal) is closed before anything else.
    useBeforeCache(this, () => this.#rest())
    this.#rest()
    this.#booted = true
    this.#find()
    if (this.zoomedValue) this.#open({ instant: true })
  }

  disconnect() {
    this.#booted = false
    if (this.#phase !== "idle") this.#finish()
    this.#observer?.disconnect()
    this.#observer = null
    this.#source = null
    teardown(this)
  }

  // A script or a morph wrote the value: zoom or unzoom, saying nothing.
  zoomedValueChanged(zoomed) {
    if (!this.#booted) return
    if (zoomed && !this.#active()) this.#open()
    else if (!zoomed && this.#active()) this.#close()
  }

  // A click on the image zooms it.
  zoomImage(event) {
    if (this.#source && this.#source.contains(event.target)) this.#person(true)
  }

  // The zoom button.
  zoom() {
    this.#person(true)
  }

  // A click anywhere on the zoomed view, the unzoom button included.
  dismiss() {
    this.#person(false)
  }

  // Escape or a back gesture asks the dialog to close: keep it open and
  // fly back first.
  cancel(event) {
    event.preventDefault()
    this.#person(false)
  }

  // The dialog closed without the controller (a browser that would not
  // hold it open): put everything back at once.
  closed() {
    if (this.#phase === "idle") return
    const was = this.#active()
    this.#finish()
    if (was) this.dispatch("change", { detail: { zoomed: false } })
  }

  // The flight ended.
  settled(event) {
    if (event.target === this.imageTarget && event.propertyName === "transform") this.#settle()
  }

  // A person's zoom or unzoom: do it, then say so.
  #person(zoomed) {
    if (zoomed === this.#active()) return
    if (zoomed && !this.#ready()) return
    if (zoomed) this.#open()
    else this.#close()
    this.dispatch("change", { detail: { zoomed } })
  }

  #active() {
    return this.#phase === "opening" || this.#phase === "open"
  }

  #ready() {
    return Boolean(this.#source?.isConnected && this.#source.complete && this.#source.naturalWidth > 0 &&
      getComputedStyle(this.#source).display !== "none")
  }

  // Opens the dialog with the copy over the original, then moves it to the
  // middle of the window; instant skips the flight.
  #open({ instant = false } = {}) {
    if (!this.#ready()) return
    clearTimeout(this.#timer)
    this.#phase = "opening"
    if (!this.zoomedValue) this.zoomedValue = true
    this.element.toggleAttribute("data-zoomed", true)
    if (!this.dialogTarget.open) {
      this.#lock()
      this.#place(false, true)
      this.dialogTarget.showModal()
      claimAttributes(this.dialogTarget, ["open"])
      this.#hold()
      // The copy and the backdrop are drawn at rest before they change, so
      // the flight starts from the original's place.
      void getComputedStyle(this.imageTarget).transform
      void getComputedStyle(this.overlayTarget).backgroundColor
    }
    this.#loadLarge()
    this.#swap()
    this.#paintOverlay("visible", instant)
    this.#place(true, instant)
    this.#await(instant)
  }

  // Moves the copy back over the original; the dialog closes when it lands.
  #close() {
    clearTimeout(this.#timer)
    this.#phase = "closing"
    if (this.zoomedValue) this.zoomedValue = false
    this.#wheel?.()
    this.#wheel = null
    this.#swap()
    this.#paintOverlay("hidden", false)
    this.#place(false, false)
    this.#await(false)
  }

  // Waits for the transform transition, or a little past its duration,
  // or not at all when there is none.
  #await(instant) {
    const seconds = parseFloat(getComputedStyle(this.imageTarget).transitionDuration) || 0
    if (instant || seconds === 0) {
      this.#settle()
      return
    }
    this.#timer = setTimeout(() => this.#settle(), seconds * 1000 + 50)
  }

  #settle() {
    clearTimeout(this.#timer)
    if (this.#phase === "opening") {
      this.#phase = "open"
      this.#swap()
      this.#wheel ||= scopeOf(this).listen(window, "wheel", (event) => this.#wheeled(event), { passive: true })
    } else if (this.#phase === "closing") {
      this.#finish()
    }
  }

  // Closes the dialog and puts the original back.
  #finish() {
    clearTimeout(this.#timer)
    this.#phase = "idle"
    this.#release()
    if (this.zoomedValue) this.zoomedValue = false
    if (this.dialogTarget.open) this.dialogTarget.close()
    this.element.removeAttribute("data-zoomed")
    this.#write(this.overlayTarget, "data-state", "hidden")
    this.#swap()
    this.#unlock()
  }

  // Back at rest with no flight and no event, the value cleared.
  #rest() {
    if (this.#phase !== "idle" || this.dialogTarget.open || this.element.hasAttribute("data-zoomed")) this.#finish()
  }

  // The listeners a zoom holds: Escape, swipes and resizes (the wheel
  // joins once the image has arrived).
  #hold() {
    const scope = scopeOf(this)
    this.#pinching = false
    this.#touchY = null
    this.#during = [
      scope.listen(document, "keydown", (event) => this.#keyed(event), { capture: true }),
      scope.listen(window, "resize", () => this.#resized(), { passive: true }),
      scope.listen(window, "touchstart", (event) => this.#touchStarted(event), { passive: true }),
      scope.listen(window, "touchmove", (event) => this.#touchMoved(event), { passive: true }),
      scope.listen(window, "touchend", () => (this.#touchY = null), { passive: true }),
      scope.listen(window, "touchcancel", () => (this.#touchY = null), { passive: true })
    ]
  }

  #release() {
    for (const undo of this.#during) undo()
    this.#during = []
    this.#wheel?.()
    this.#wheel = null
  }

  #keyed(event) {
    if (event.key !== "Escape" || isImeKeydown(event) || !this.#active()) return
    event.preventDefault()
    event.stopPropagation()
    this.#person(false)
  }

  // A turn of the wheel zooms out; a pinch (Control held) or a page the
  // browser has zoomed into does not.
  #wheeled(event) {
    if (event.ctrlKey || this.#pinching || (window.visualViewport?.scale ?? 1) > 1) return
    queueMicrotask(() => this.#person(false))
  }

  #touchStarted(event) {
    if (event.touches.length > 1) {
      this.#pinching = true
      return
    }
    if (event.changedTouches.length === 1) this.#touchY = event.changedTouches[0].screenY
  }

  // A vertical swipe of more than 10px zooms out.
  #touchMoved(event) {
    const touch = event.changedTouches[0]
    if (this.#pinching || this.#touchY === null || !touch || (window.visualViewport?.scale ?? 1) > 1) return
    if (Math.abs(touch.screenY - this.#touchY) <= SWIPE) return
    this.#touchY = null
    this.#person(false)
  }

  #resized() {
    if (this.#active()) this.#place(true, true)
    else if (this.#phase === "closing") this.#place(false, false)
    this.#placeGhost()
  }

  // Writes the copy's box and transform: over the original (scaled down to
  // its size) or in the middle of the window.
  #place(zoomed, instant) {
    const box = this.#geometry()
    if (!box) return
    const image = this.imageTarget
    const width = window.innerWidth
    const height = window.innerHeight
    const transform = zoomed
      ? `translate(${width / 2 - (box.left + box.width / 2)}px, ${height / 2 - (box.top + box.height / 2)}px) scale(1)`
      : `translate(0px, 0px) scale(${1 / box.scale})`
    this.#still(image, instant, () => {
      image.style.top = `${box.top}px`
      image.style.left = `${box.left}px`
      image.style.width = `${box.width}px`
      image.style.height = `${box.height}px`
      image.style.transform = transform
    })
  }

  // The copy's box at its zoomed size, where the picture shows inside the
  // original (an object-fit picture is narrower than its element), and the
  // scale from that box to the zoomed one.
  #geometry() {
    const source = this.#source
    if (!source) return null
    const rect = source.getBoundingClientRect()
    const style = getComputedStyle(source)
    const naturalWidth = source.naturalWidth || rect.width
    const naturalHeight = source.naturalHeight || rect.height
    let fit = style.objectFit
    if (fit === "scale-down") fit = naturalWidth <= rect.width && naturalHeight <= rect.height ? "none" : "contain"

    if (fit === "cover" || fit === "contain" || fit === "none") {
      const ratio = fit === "none" ? 1
        : (fit === "cover" ? Math.max : Math.min)(rect.width / naturalWidth, rect.height / naturalHeight)
      const shownWidth = naturalWidth * ratio
      const shownHeight = naturalHeight * ratio
      const [x = "50%", y = "50%"] = style.objectPosition.split(" ")
      const scale = this.#scale(shownWidth, shownHeight, naturalWidth, naturalHeight)
      return {
        left: rect.left + this.#offset(x, rect.width - shownWidth),
        top: rect.top + this.#offset(y, rect.height - shownHeight),
        width: shownWidth * scale,
        height: shownHeight * scale,
        scale
      }
    }

    const ratio = Math.max(rect.width / naturalWidth, rect.height / naturalHeight)
    const scale = this.#scale(naturalWidth * ratio, naturalHeight * ratio, naturalWidth, naturalHeight)
    return { left: rect.left, top: rect.top, width: rect.width * scale, height: rect.height * scale, scale }
  }

  // How much the shown box grows: to fit the window less the margin, but
  // no further than the picture's natural size unless it can scale.
  #scale(width, height, naturalWidth, naturalHeight) {
    if (!width || !height) return 1
    const margin = Math.max(0, this.zoomMarginValue || 0)
    const room = (across, down) => Math.min((window.innerWidth - margin * 2) / across, (window.innerHeight - margin * 2) / down)
    if (this.#scalable() || !naturalWidth || !naturalHeight) return room(width, height)
    const fit = room(naturalWidth, naturalHeight)
    const ratio = naturalWidth > naturalHeight ? naturalWidth / width : naturalHeight / height
    return fit > 1 ? ratio : fit * ratio
  }

  #scalable() {
    const src = this.#source?.currentSrc || this.#source?.getAttribute("src") || ""
    return Boolean(this.zoomSrcValue) || src.startsWith("data:image/svg+xml") || SVG_SOURCE.test(src)
  }

  #offset(position, free) {
    const number = parseFloat(position) || 0
    return position.endsWith("%") ? (free * number) / 100 : number
  }

  // Runs a write with the element's transition held off when instant, so
  // it lands at once.
  #still(element, instant, write) {
    if (!instant) {
      write()
      return
    }
    element.style.transitionDuration = "0s"
    write()
    void getComputedStyle(element).transform
    element.style.transitionDuration = ""
  }

  #paintOverlay(state, instant) {
    this.#still(this.overlayTarget, instant, () => this.#write(this.overlayTarget, "data-state", state))
  }

  // Finds the image, copies it to the zoomed view, names the zoom button
  // after it and marks the root when it can zoom.
  #find() {
    const source = this.hasContentTarget ? this.contentTarget.querySelector(IMAGE) : null
    if (source !== this.#source) {
      if (this.#source) this.#observer?.unobserve(this.#source)
      this.#source = source
      if (source) this.#observer?.observe(source)
    }
    this.#copy()
    const alt = source?.getAttribute("alt") || ""
    const name = alt ? `${this.zoomLabelValue}: ${alt}` : this.zoomLabelValue
    if (name) this.#write(this.buttonTarget, "aria-label", name)
    this.#mark()
  }

  // The zoomed view shows the image's own file, or the larger one once it
  // has loaded and the copy has arrived.
  #copy() {
    const source = this.#source
    const image = this.imageTarget
    if (!source) return
    this.#write(image, "alt", source.getAttribute("alt") || "")
    if (source.crossOrigin) this.#write(image, "crossorigin", source.crossOrigin)
    this.#swap()
  }

  #swap() {
    const source = this.#source
    const image = this.imageTarget
    if (!source) return
    const large = this.#largeReady && this.#phase === "open" && this.zoomSrcValue
    const src = large ? this.zoomSrcValue : source.getAttribute("src") || ""
    const srcset = large ? "" : source.getAttribute("srcset") || ""
    const sizes = large ? "" : source.getAttribute("sizes") || ""
    if (image.getAttribute("srcset") !== srcset) image.setAttribute("srcset", srcset)
    if (image.getAttribute("sizes") !== sizes) image.setAttribute("sizes", sizes)
    if (src && image.getAttribute("src") !== src) image.setAttribute("src", src)
  }

  #loadLarge() {
    const src = this.zoomSrcValue
    if (!src || this.#largeReady) return
    const large = new Image()
    large.src = src
    const ready = () => {
      if (src !== this.zoomSrcValue) return
      this.#largeReady = true
      this.#swap()
    }
    large.decode().then(ready).catch(() => {
      if (large.complete && large.naturalWidth > 0) ready()
      else large.addEventListener("load", ready, { once: true })
    })
  }

  // The root says the image can zoom (the zoom button and cursor follow).
  #mark() {
    const found = this.#ready()
    if (this.element.hasAttribute("data-found") !== found) this.element.toggleAttribute("data-found", found)
    if (found) this.#placeGhost()
  }

  // Lays the ghost over the image's box, so the zoom button sits on its
  // top right wherever the image is inside the root.
  #placeGhost() {
    if (!this.#source || !this.hasGhostTarget) return
    const image = this.#source.getBoundingClientRect()
    const root = this.element.getBoundingClientRect()
    const ghost = this.ghostTarget.style
    const box = {
      left: `${image.left - root.left - this.element.clientLeft}px`,
      top: `${image.top - root.top - this.element.clientTop}px`,
      width: `${image.width}px`,
      height: `${image.height}px`
    }
    for (const [name, value] of Object.entries(box)) if (ghost[name] !== value) ghost[name] = value
  }

  // An image inside loaded (or failed): it may be the one to zoom, and a
  // zoom the server asked for waits for it.
  #arrived(event) {
    if (event.target === this.imageTarget || !this.hasContentTarget || !this.contentTarget.contains(event.target)) return
    this.#find()
    if (this.zoomedValue && !this.#active() && this.#phase === "idle") this.#open({ instant: true })
  }

  // A morph puts the server's markup back: find the image again and show
  // the state the controller holds.
  #morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => {
      if (!this.#booted) return
      this.#find()
      this.element.toggleAttribute("data-zoomed", this.#phase !== "idle")
      this.#write(this.overlayTarget, "data-state", this.#active() ? "visible" : "hidden")
      if (this.#phase !== "idle") this.#place(this.#active(), true)
    })
  }

  #lock() {
    if (this.#locked) return
    lockScroll()
    this.#locked = true
  }

  #unlock() {
    if (!this.#locked) return
    unlockScroll()
    this.#locked = false
  }

  #write(element, name, text) {
    if (element.getAttribute(name) !== text) element.setAttribute(name, text)
  }
}
