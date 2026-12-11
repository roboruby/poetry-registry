// A window splitter that sizes the element its aria-controls names. The
// server renders the region's starting size and the separator's value; on
// connect this controller resolves the sizes against their basis (the
// window, or the container value's element), restores a saved size, and
// from then on owns the region's width (or height): it writes it as an
// inline style, which a content security policy allows from script.
//
// A pointer drag on the grab zone or the pill holds its pointer and moves
// the region's edge with it, within the minimum and the maximum, on the
// nearest snap point when there are any. A collapsed region opens once the
// pointer passes the collapsed size; an open one never collapses mid-drag:
// the lift decides, from where the pointer is and where its speed would
// carry it. The arrow keys step 10px (50px with Shift), or to the next snap
// point; Home and End go to the minimum and the maximum; Enter and a
// double-click collapse and restore. A collapsed region is inert, after
// focus inside it has moved to the handle. Each change dispatches
// community--astryx-component-resize-handle:resize with { size, collapsed },
// and a collapse or an expand :collapse or :expand with { size }. Buttons
// command it: --collapse, --expand, and --resize with the button's value in
// pixels. A morph puts the server's attributes back, so it writes again
// after one.
//
// Adapted from Astryx's ResizeHandle and useResizable (MIT, Copyright (c)
// 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/Resizable/ at v0.7.22: the gesture from
// resizeGesture.ts, the region from createResizable.ts and
// resizableModel.ts, the value from separatorAttributes.ts.
import { Controller } from "@hotwired/stimulus"

const STORAGE_PREFIX = "astryx-resizable:"
const KEYBOARD_STEP = 10
const KEYBOARD_LARGE_STEP = 50
const DEFAULT_MIN = 50
const DEFAULT_SIZE = 250
// The basis a percentage takes while its container measures nothing.
const STAND_IN_BASIS = 1200
// The release projection: where a lift at a speed would come to rest.
const DECELERATION = 0.998
// A pointer still for this long before its lift releases at no speed.
const STILLNESS_MS = 40
// How far back the release speed is read.
const VELOCITY_WINDOW_MS = 100
const GRAB_PARTS = "[data-slot=\"astryx-component-resize-handle-zone\"], [data-slot=\"astryx-component-resize-handle-pill\"]"
const COLLAPSED_ATTRIBUTE = "data-astryx-component-resize-handle-collapsed"
const SIZED_ATTRIBUTE = "data-astryx-component-resize-handle-sized"
const PANE_PROPERTY = "--astryx-component-resize-handle-pane"

export default class extends Controller {
  static values = {
    direction: { type: String, default: "horizontal" },
    reversed: Boolean,
    disabled: Boolean,
    defaultSize: Object,
    minSize: Object,
    maxSize: Object,
    collapsible: Boolean,
    collapsedSize: { type: Number, default: 40 },
    collapsed: Boolean,
    snaps: Array,
    autoSaveId: String,
    container: String,
    collapsedLabel: { type: String, default: "Collapsed" },
    pillPlacement: { type: String, default: "auto" }
  }

  /** Resolves the region, restores a saved one, and takes its size over. */
  connect() {
    this.drag = null
    this.samples = []
    this.gesture = null
    this.hasBeenResized = false
    this.written = null
    this.basis = this.#measureBasis()
    this.#resolveBounds()
    const saved = this.#load()
    const initial = this.#toPixels(this.defaultSizeValue, DEFAULT_SIZE)
    this.chosen = this.#clamp(saved?.size ?? initial, this.snapsValue)
    this.isCollapsed = this.collapsibleValue && (saved?.isCollapsed ?? this.collapsedValue)
    this.onViewportResize = () => this.#basisChanged()
    this.onMorph = (event) => {
      if (event.target === this.region) queueMicrotask(() => this.#apply(true))
    }
    document.addEventListener("turbo:morph-element", this.onMorph)
    this.#observeBasis()
    this.#apply(true)
  }

  /** Ends a drag in flight and stops watching; the region keeps its size. */
  disconnect() {
    this.#interrupt()
    this.observer?.disconnect()
    this.observer = null
    window.removeEventListener("resize", this.onViewportResize)
    document.removeEventListener("turbo:morph-element", this.onMorph)
  }

  /** A morph put the server's attributes back: writes them again once it has finished. */
  morphed(event) {
    if (event.target !== this.element) return
    queueMicrotask(() => {
      if (this.element.isConnected) this.#apply(true)
    })
  }

  // --- Pointer -------------------------------------------------------------

  /** A press on the grab zone or the pill starts a drag that holds its pointer. */
  pointerDown(event) {
    if (this.disabledValue || this.drag) return
    const part = event.target.closest?.(GRAB_PARTS)
    if (!part || !this.element.contains(part)) return
    event.preventDefault()
    event.stopPropagation()
    try {
      part.setPointerCapture?.(event.pointerId)
    } catch {
      // A pointer the browser no longer tracks cannot be held; the drag goes on uncaptured.
    }
    const horizontal = this.#horizontal()
    this.drag = {
      pointerId: event.pointerId,
      start: horizontal ? event.clientX : event.clientY,
      rtl: horizontal ? this.#rtl() : 1,
      part
    }
    this.samples = [{ at: event.timeStamp, position: this.drag.start }]
    this.element.setAttribute("data-resizing", "")
    this.#start(true)
    document.body.style.cursor = horizontal ? "col-resize" : "row-resize"
    document.body.style.userSelect = "none"
  }

  /** The held pointer moves the region's edge. */
  pointerMove(event) {
    if (!this.drag || this.drag.pointerId !== event.pointerId) return
    const position = this.#horizontal() ? event.clientX : event.clientY
    this.samples.push({ at: event.timeStamp, position })
    if (this.samples.length > 20) this.samples.shift()
    this.#move((position - this.drag.start) * this.drag.rtl * this.#sign())
  }

  /** The lift ends the drag, with the pointer's speed along the axis. */
  pointerUp(event) {
    if (!this.drag || this.drag.pointerId !== event.pointerId) return
    const velocity = this.#velocity(event.timeStamp) * this.drag.rtl * this.#sign()
    this.#clearDrag()
    this.#end(velocity)
  }

  /** A cancelled or lost pointer ends the drag without a collapse. */
  pointerCancel(event) {
    if (!this.drag || this.drag.pointerId !== event.pointerId) return
    this.#clearDrag()
    this.#cancel()
  }

  // --- Keys, double-click and commands --------------------------------------

  /** The arrows step, Home and End go to the bounds, Enter collapses and restores. */
  keydown(event) {
    if (this.disabledValue) return
    if (event.altKey || event.ctrlKey || event.metaKey || (event.shiftKey && !event.key.startsWith("Arrow"))) return
    const horizontal = this.#horizontal()
    const keyStep = event.shiftKey ? KEYBOARD_LARGE_STEP : KEYBOARD_STEP
    const rtl = horizontal ? this.#rtl() : 1
    const sign = this.#sign()
    const size = this.#size()
    const grows = (key) => {
      const toward = key === "ArrowRight" || key === "ArrowDown" ? 1 : key === "ArrowLeft" || key === "ArrowUp" ? -1 : 0
      return toward * (horizontal ? rtl : 1) * sign > 0
    }
    switch (event.key) {
      case "ArrowRight":
      case "ArrowDown":
      case "ArrowLeft":
      case "ArrowUp": {
        event.preventDefault()
        if (this.isCollapsed) {
          // A collapsed region answers only the arrow that grows it, and
          // opens one step above its minimum, or at the collapsed size.
          if (grows(event.key)) this.#step(Math.max(this.min + keyStep, this.collapsedSizeValue))
          break
        }
        if (this.snapsValue.length > 0) {
          this.#step(this.#adjacentSnap(grows(event.key) ? 1 : -1, event.shiftKey ? 2 : 1) - size)
          break
        }
        const toward = event.key === "ArrowRight" || event.key === "ArrowDown" ? 1 : -1
        this.#step(toward * keyStep * rtl * sign)
        break
      }
      case "Home":
        event.preventDefault()
        this.#step(this.min - size)
        break
      case "End":
        event.preventDefault()
        if (this.max !== Infinity) this.#step(this.max - size)
        break
      case "Enter":
        event.preventDefault()
        if (this.collapsibleValue) this.#toggle()
        break
    }
  }

  /** A double-click collapses and restores a collapsible region. */
  doubleClick() {
    if (this.disabledValue || !this.collapsibleValue) return
    this.#toggle()
  }

  /** A button's command (commandfor this handle): --collapse, --expand, or --resize with its value in pixels. */
  command(event) {
    if (event.command === "--collapse") this.#collapse()
    else if (event.command === "--expand") this.#expand()
    else if (event.command === "--resize") this.#resize(Number(event.source?.value))
  }

  // --- The region ------------------------------------------------------------

  /** The region's size: 0 while it is collapsed. */
  #size() {
    return this.isCollapsed ? 0 : this.chosen
  }

  #start(pointer = false) {
    this.gesture = {
      pointer,
      startSize: this.#size(),
      pointerSize: this.#size(),
      sizeBefore: this.isCollapsed ? null : this.chosen,
      before: { size: this.chosen, collapsed: this.isCollapsed }
    }
  }

  // A collapsed region opens once the pointer passes the collapsed size. An
  // open one never collapses mid-drag.
  #move(delta) {
    const gesture = this.gesture
    if (!gesture) return
    const raw = gesture.startSize + delta
    gesture.pointerSize = raw
    if (this.isCollapsed && raw < this.collapsedSizeValue) return
    const reopens = this.isCollapsed
    const next = this.#clamp(raw, this.snapsValue)
    if (!reopens && next === this.chosen) return
    this.isCollapsed = false
    this.chosen = next
    this.#apply()
    if (reopens) this.#dispatchCollapse(false)
    this.#dispatchResize()
  }

  // The lift decides a close: under the collapsed size, or released fast
  // enough to come to rest under it. A close keeps the size the gesture
  // started from, for the region to open to.
  #end(velocity = 0) {
    const gesture = this.gesture
    if (!gesture) return
    const resting = gesture.pointerSize + ((velocity / 1000) * DECELERATION) / (1 - DECELERATION)
    const closes = this.collapsibleValue && !this.isCollapsed && Math.min(gesture.pointerSize, resting) < this.collapsedSizeValue
    if (closes) {
      if (gesture.sizeBefore != null) this.chosen = gesture.sizeBefore
      this.#setCollapsed(true)
    }
    this.#endGesture()
  }

  #cancel() {
    this.#endGesture()
  }

  #endGesture() {
    const before = this.gesture?.before
    this.gesture = null
    if (before && (before.size !== this.chosen || before.collapsed !== this.isCollapsed)) this.hasBeenResized = true
    this.#persist()
  }

  /** One key's change: a gesture of its own that starts, moves and ends. */
  #step(delta) {
    this.#start(false)
    this.#move(delta)
    this.#end(0)
  }

  #toggle() {
    if (this.isCollapsed) this.#expand()
    else this.#collapse()
  }

  #collapse() {
    if (!this.collapsibleValue || this.isCollapsed) return
    this.hasBeenResized = true
    this.#setCollapsed(true)
    this.#persist()
  }

  #expand() {
    if (!this.isCollapsed) return
    this.hasBeenResized = true
    this.isCollapsed = false
    this.#apply()
    this.#dispatchCollapse(false)
    this.#dispatchResize()
    this.#persist()
  }

  #resize(size) {
    if (!Number.isFinite(size) || size < 0) return
    const next = this.#clamp(size, this.snapsValue)
    const wasCollapsed = this.isCollapsed
    if (!wasCollapsed && next === this.chosen) return
    this.hasBeenResized = true
    this.chosen = next
    this.isCollapsed = false
    this.#apply()
    if (wasCollapsed) this.#dispatchCollapse(false)
    this.#dispatchResize()
    this.#persist()
  }

  #setCollapsed(collapsed) {
    this.isCollapsed = collapsed
    this.#apply()
    this.#dispatchCollapse(collapsed)
    this.#dispatchResize()
  }

  /** The snap point count points away from the size in direction, within the bounds. */
  #adjacentSnap(direction, count) {
    const points = [...new Set(this.snapsValue.map((point) => Math.min(this.max, Math.max(this.min, point))))].sort((a, b) => a - b)
    const size = this.#size()
    const ahead = direction > 0 ? points.filter((point) => point > size) : points.filter((point) => point < size).reverse()
    if (ahead.length === 0) return size
    return ahead[Math.min(count, ahead.length) - 1]
  }

  /** The size within the bounds (the maximum wins), on the nearest snap point when there are any. */
  #clamp(size, snaps) {
    const clamped = Math.min(this.max, Math.max(this.min, size))
    if (!snaps || snaps.length === 0) return clamped
    const nearest = snaps.reduce((best, point) => (Math.abs(clamped - point) < Math.abs(clamped - best) ? point : best), snaps[0])
    return Math.min(this.max, Math.max(this.min, nearest))
  }

  // --- Sizes and their basis ---------------------------------------------------

  /** A size spec in pixels: { px }, or { percent } of the basis with one { min } or { max }. */
  #toPixels(spec, fallback) {
    if (spec == null || typeof spec !== "object") return fallback
    if (Number.isFinite(spec.px)) return spec.px
    if (!Number.isFinite(spec.percent)) return fallback
    const share = Math.round((spec.percent / 100) * this.basis)
    if (Number.isFinite(spec.min)) return Math.max(share, spec.min)
    if (Number.isFinite(spec.max)) return Math.min(share, spec.max)
    return share
  }

  #resolveBounds() {
    this.min = this.#toPixels(this.minSizeValue, DEFAULT_MIN)
    this.max = this.#toPixels(this.maxSizeValue, Infinity)
  }

  #dependsOnBasis(spec) {
    return spec != null && Number.isFinite(spec.percent)
  }

  /** The container's content box along the axis, or the window's extent. */
  #measureBasis() {
    const container = this.#container()
    if (!container) return this.#windowExtent()
    const style = getComputedStyle(container)
    const size = this.#horizontal()
      ? container.clientWidth - parseFloat(style.paddingLeft) - parseFloat(style.paddingRight)
      : container.clientHeight - parseFloat(style.paddingTop) - parseFloat(style.paddingBottom)
    return Number.isFinite(size) && size > 0 ? size : STAND_IN_BASIS
  }

  #windowExtent() {
    return this.#horizontal() ? window.innerWidth : window.innerHeight
  }

  #container() {
    return this.hasContainerValue && this.containerValue ? document.getElementById(this.containerValue) : null
  }

  /** Follows the basis while a percentage bound depends on it. */
  #observeBasis() {
    const container = this.#container()
    if (container && typeof ResizeObserver !== "undefined") {
      this.observer = new ResizeObserver(() => this.#basisChanged())
      this.observer.observe(container)
    } else if (!container) {
      window.addEventListener("resize", this.onViewportResize)
    }
  }

  /** A new basis re-resolves percentage bounds and holds the size within them; a gesture keeps its basis. */
  #basisChanged() {
    if (this.gesture) return
    const basis = this.#measureBasis()
    const changed = basis !== this.basis
    this.basis = basis
    if (changed && (this.#dependsOnBasis(this.minSizeValue) || this.#dependsOnBasis(this.maxSizeValue))) {
      this.#resolveBounds()
      this.chosen = this.#clamp(this.chosen, this.snapsValue)
    }
    this.#apply()
  }

  // --- Writing -----------------------------------------------------------------

  /** Writes the region's size and state, and the separator's value, only where they changed. */
  #apply(force = false) {
    const region = this.#region()
    const size = this.#size()
    const horizontal = this.#horizontal()
    if (region) {
      const property = horizontal ? "width" : "height"
      const length = `${size}px`
      if (force || region.style.getPropertyValue(property) !== length) region.style.setProperty(property, length)
      this.#toggleOn(region, SIZED_ATTRIBUTE, "")
      if (this.isCollapsed && !region.hasAttribute(COLLAPSED_ATTRIBUTE)) {
        // Focus inside the closing region moves to the handle before the region goes inert.
        if (region.contains(document.activeElement)) this.element.focus({ preventScroll: true })
      }
      this.#toggleOn(region, COLLAPSED_ATTRIBUTE, this.isCollapsed ? this.directionValue : null)
      if (region.inert !== this.isCollapsed) region.inert = this.isCollapsed
    }
    const paneLength = this.isCollapsed || size <= 0 ? null : `${size}px`
    if (paneLength == null) this.element.style.removeProperty(PANE_PROPERTY)
    else if (this.element.style.getPropertyValue(PANE_PROPERTY) !== paneLength) this.element.style.setProperty(PANE_PROPERTY, paneLength)
    this.#toggleOn(this.element, "data-collapsed", this.isCollapsed ? "" : null)
    this.#toggleOn(this.element, "data-pill", this.#pillSide())
    this.#announce()
  }

  /** The separator's value: within its minimum and maximum, the minimum while collapsed, with "Collapsed" as its text. */
  #announce() {
    const size = this.#size()
    const reported = this.max !== Infinity ? this.max : Math.max(this.#reportedExtent(), size, this.min)
    const now = Math.min(Math.max(size, this.min), reported)
    this.#toggleOn(this.element, "aria-valuenow", String(now))
    this.#toggleOn(this.element, "aria-valuemin", String(this.min))
    this.#toggleOn(this.element, "aria-valuemax", Number.isFinite(reported) ? String(reported) : null)
    this.#toggleOn(this.element, "aria-valuetext", this.isCollapsed ? this.collapsedLabelValue : null)
    this.#toggleOn(this.element, "aria-disabled", this.disabledValue ? "true" : null)
  }

  /** What an unbounded region reports as its maximum: its container's extent, or the window's. */
  #reportedExtent() {
    return this.#container() ? this.basis : this.#windowExtent()
  }

  #pillSide() {
    const placement = this.pillPlacementValue
    if (placement !== "auto") return placement
    const own = this.reversedValue ? "end" : "start"
    if (!this.isCollapsed) return own
    return own === "start" ? "end" : "start"
  }

  #region() {
    if (!this.region?.isConnected) {
      const id = this.element.getAttribute("aria-controls")
      this.region = id ? document.getElementById(id) : null
    }
    return this.region
  }

  #dispatchResize() {
    this.dispatch("resize", { detail: { size: this.#size(), collapsed: this.isCollapsed } })
  }

  #dispatchCollapse(collapsed) {
    this.dispatch(collapsed ? "collapse" : "expand", { detail: { size: this.chosen } })
  }

  // --- Storage -------------------------------------------------------------------

  /** The saved size and collapse state, in the original's three formats, or null. */
  #load() {
    if (!this.#saveKey()) return null
    try {
      const raw = localStorage.getItem(this.#saveKey())
      if (raw == null) return null
      const parsed = JSON.parse(raw)
      if (typeof parsed === "number") {
        if (!Number.isFinite(parsed)) return null
        return parsed === 0 ? { size: null, isCollapsed: true } : { size: parsed, isCollapsed: null }
      }
      if (parsed && typeof parsed === "object") {
        const hasSize = typeof parsed.size === "number" && Number.isFinite(parsed.size) && parsed.size > 0
        if (hasSize || parsed.isCollapsed === true) return { size: hasSize ? parsed.size : null, isCollapsed: parsed.isCollapsed === true }
      }
    } catch {
      // Storage refused or held something else: start from the defaults.
    }
    return null
  }

  /** Saves the size the region shows, once a person has changed it and no gesture runs. */
  #persist() {
    const key = this.#saveKey()
    if (!key || !this.hasBeenResized || this.gesture) return
    const next = { size: this.chosen, isCollapsed: this.isCollapsed }
    if (this.written && this.written.size === next.size && this.written.isCollapsed === next.isCollapsed) return
    this.written = next
    try {
      localStorage.setItem(key, JSON.stringify(next))
    } catch {
      // Storage refused: the size holds for this page only.
    }
  }

  #saveKey() {
    return this.hasAutoSaveIdValue && this.autoSaveIdValue ? STORAGE_PREFIX + this.autoSaveIdValue : null
  }

  // --- Helpers -------------------------------------------------------------------

  #horizontal() {
    return this.directionValue !== "vertical"
  }

  #sign() {
    return this.reversedValue ? -1 : 1
  }

  #rtl() {
    return getComputedStyle(this.element).direction === "rtl" ? -1 : 1
  }

  /** The pointer's speed along the axis at its lift, in px per second; 0 after it stood still. */
  #velocity(now) {
    const samples = this.samples
    const last = samples[samples.length - 1]
    if (!last || now - last.at > STILLNESS_MS) return 0
    const recent = samples.filter((sample) => last.at - sample.at <= VELOCITY_WINDOW_MS)
    const first = recent[0]
    const elapsed = last.at - first.at
    return elapsed > 0 ? ((last.position - first.position) / elapsed) * 1000 : 0
  }

  #clearDrag() {
    const drag = this.drag
    this.drag = null
    if (drag?.part?.hasPointerCapture?.(drag.pointerId)) drag.part.releasePointerCapture(drag.pointerId)
    this.element.removeAttribute("data-resizing")
    document.body.style.cursor = ""
    document.body.style.userSelect = ""
  }

  /** Ends a drag in flight as cancelled, for a handle that goes away mid-drag. */
  #interrupt() {
    if (!this.drag) return
    this.#clearDrag()
    this.#cancel()
  }

  /** Sets an attribute, or removes it for null, touching it only when it differs. */
  #toggleOn(element, name, value) {
    if (value == null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }
}
