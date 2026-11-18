// The assistant modal's browser work: the trigger's Open/Close label, the
// Threads toggle that lays the thread list over the chat (the chat inert
// meanwhile, focus to the heading when it would be lost), where focus goes
// when the window opens, and the corner handle that resizes the window.
// The popover panel portals to body while open, so every listener rides
// the panel itself, not Stimulus actions.
//
// The resize is assistant-ui's elements-modal-size hook ported inline:
// pointer drag from the start corner, arrow keys 16px (Shift 64px), Enter,
// Space or a double click to reset, clamped to 320x400 and the viewport
// less its insets, mirrored for RTL, kept in localStorage "aui-modal-size".
//
// Adapted from assistant-ui's assistant-modal and modal-size (MIT,
// Copyright (c) 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const SIZE_STORAGE_KEY = "aui-modal-size"
const MIN_SIZE = { width: 320, height: 400 }
// The trigger and its offsets sit below the window, so the height leaves room for them.
const VIEWPORT_INSET = { width: 32, height: 96 }
const RESIZE_STEP = 16
const part = (name) => `[data-slot="assistant-ui-assistant-modal-${name}"]`

const clampSize = ({ width, height }) => ({
  width: Math.round(Math.max(MIN_SIZE.width, Math.min(width, window.innerWidth - VIEWPORT_INSET.width))),
  height: Math.round(Math.max(MIN_SIZE.height, Math.min(height, window.innerHeight - VIEWPORT_INSET.height)))
})

const readStoredSize = () => {
  try {
    const stored = JSON.parse(window.localStorage.getItem(SIZE_STORAGE_KEY) ?? "null")
    if (typeof stored !== "object" || stored === null) return null
    const { width, height } = stored
    if (typeof width !== "number" || typeof height !== "number") return null
    return clampSize({ width, height })
  } catch {
    return null
  }
}

const storeSize = (size) => {
  try {
    if (size) window.localStorage.setItem(SIZE_STORAGE_KEY, JSON.stringify(size))
    else window.localStorage.removeItem(SIZE_STORAGE_KEY)
  } catch {
    // Without storage the size lasts until the page reloads.
  }
}

const isRtl = (element) => getComputedStyle(element).direction === "rtl"

export default class extends Controller {
  connect() {
    this.view = "thread"
    this.drag = null
    this.size = readStoredSize()
    this.wires = new AbortController()
    this.trigger = this.element.querySelector(`${part("trigger")} [data-slot="popover-trigger"]`)
    this.panel = document.getElementById(this.trigger?.getAttribute("aria-controls") || "")
    if (!this.trigger || !this.panel) return

    const signal = this.wires.signal
    const on = (node, type, handler) => node.addEventListener(type, handler, { signal })
    on(this.panel, "click", (event) => this.#clicked(event))
    on(this.panel, "pointerdown", (event) => this.#pointerDown(event))
    on(this.panel, "pointermove", (event) => this.#pointerMove(event))
    on(this.panel, "pointerup", (event) => this.#pointerUp(event))
    on(this.panel, "pointercancel", (event) => this.#pointerCancel(event))
    on(this.panel, "keydown", (event) => this.#keyDown(event))
    on(this.panel, "dblclick", (event) => { if (this.#handleOf(event)) this.#reset() })
    on(this.panel, "poetry--core--focus-scope:mount-auto-focus", (event) => this.#openFocus(event))
    for (const node of [this.element, this.panel]) on(node, "turbo:morph-element", () => this.#scheduleReflect())

    this.wasOpen = this.#isOpen()
    this.observer = new MutationObserver((records) => this.#observed(records))
    this.observer.observe(this.trigger, { attributes: true, attributeFilter: ["aria-expanded"] })
    const thread = this.#part("thread")
    if (thread) this.observer.observe(thread, { attributes: true, subtree: true, attributeFilter: ["data-status"], attributeOldValue: true })

    this.#reflect()
    // A window the server rendered open took its focus before this
    // controller was there to place it.
    if (this.#isOpen() && document.activeElement === this.#part("resize-handle")) this.#focusOpening()
  }

  disconnect() {
    this.wires?.abort()
    this.observer?.disconnect()
    this.drag = null
  }

  // --- open state and the trigger's label ---

  #isOpen() {
    return this.trigger.getAttribute("aria-expanded") === "true"
  }

  #observed(records) {
    if (records.some((record) => record.target === this.trigger)) {
      const open = this.#isOpen()
      if (open && !this.wasOpen) this.#setView("thread")
      // Closing from inside the window (Escape) hands focus back to the
      // trigger, even when the page loaded with the window open.
      if (!open && this.wasOpen && this.panel.contains(document.activeElement)) {
        this.trigger.focus({ preventScroll: true })
      }
      this.wasOpen = open
      this.#reflectTrigger()
    }
    // A run starting shows the chat, as the original's thread.runStart does.
    const started = records.some((record) => record.target.dataset?.slot === "assistant-ui-thread" &&
      record.target.dataset.status === "running" && record.oldValue !== "running")
    if (started) this.#setView("thread")
  }

  #reflectTrigger() {
    const label = this.#isOpen() ? this.element.dataset.closeLabel : this.element.dataset.openLabel
    this.trigger.setAttribute("aria-label", label)
    const hint = this.trigger.closest('[data-slot="tooltip-trigger"]')
    const bubble = hint && document.getElementById(hint.id.replace(/-trigger$/, "-content"))
    const node = bubble && Array.from(bubble.childNodes).find((child) => child.nodeType === Node.TEXT_NODE && child.textContent.trim())
    if (node && node.textContent.trim() !== label) node.textContent = label
  }

  // --- focus on opening ---

  // The window opens with focus on the field the thread asks it for (a
  // new chat's message input), and on its title otherwise. Left to the
  // popover it would land on the first tab stop, the resize handle, which
  // then draws its corner on a window nobody is resizing.
  #openFocus(event) {
    if (event.target === this.panel && this.#focusOpening()) event.preventDefault()
  }

  #focusOpening() {
    const field = Array.from(this.panel.querySelectorAll("[autofocus]"))
      .find((one) => !one.disabled && one.checkVisibility?.() !== false)
    const wanted = field || this.#part("title")
    wanted?.focus({ preventScroll: true })
    return Boolean(wanted)
  }

  // --- the thread / list view ---

  #part(name) {
    return this.panel.querySelector(part(name))
  }

  #clicked(event) {
    const target = event.target instanceof Element ? event.target : null
    if (!target) return
    const toggle = target.closest(`${part("threads")} button`)
    if (toggle) {
      if (!toggle.disabled) this.#setView(this.view === "list" ? "thread" : "list")
    } else if (target.closest(part("new")) || target.closest('[data-slot="assistant-ui-thread-list-item-trigger"]')) {
      this.#setView("thread")
    }
  }

  #setView(view, { focus = true } = {}) {
    const list = this.#part("thread-list")
    const thread = this.#part("thread")
    const heading = this.#part("title")
    if (!list || !thread || !heading) return

    const changed = this.view !== view
    this.view = view
    // Move focus before hiding what holds it, as the original's effect
    // does when focus would otherwise fall to the body or the dialog.
    if (focus && changed) {
      const active = document.activeElement
      const leaving = view === "list" ? thread : list
      if (!active || active === document.body || active === this.panel || leaving.contains(active)) heading.focus()
    }

    list.hidden = view !== "list"
    thread.inert = view === "list"
    if (view !== "list") this.#clearSearch(list)

    const toggle = this.panel.querySelector(`${part("threads")} button`)
    if (toggle) {
      toggle.setAttribute("aria-pressed", String(view === "list"))
      toggle.disabled = this.element.dataset.hasThreads !== "true" && view === "thread"
    }
    const title = view === "list" ? this.element.dataset.threadsLabel : this.element.dataset.title
    if (heading.textContent !== title) heading.textContent = title
  }

  // The original mounts a fresh list each time; here the search clears.
  #clearSearch(list) {
    const search = list.querySelector('input[type="search"]')
    if (!search || search.value === "") return
    search.value = ""
    search.dispatchEvent(new Event("input", { bubbles: true }))
  }

  // --- resize ---

  #handleOf(event) {
    return event.target instanceof Element ? event.target.closest(part("resize-handle")) : null
  }

  #applySize() {
    this.panel.style.width = this.size ? `${this.size.width}px` : ""
    this.panel.style.height = this.size ? `${this.size.height}px` : ""
  }

  #commitSize(next) {
    this.size = next
    this.#applySize()
    storeSize(next)
  }

  #reset() {
    this.drag = null
    this.#commitSize(null)
  }

  #sizeFromPointer(drag, event) {
    return clampSize({
      width: drag.width - (event.clientX - drag.x) * drag.direction,
      height: drag.height - (event.clientY - drag.y)
    })
  }

  #takeDrag(event) {
    const drag = this.drag
    if (!drag || drag.pointerId !== event.pointerId) return null
    this.drag = null
    try {
      if (drag.handle.hasPointerCapture?.(event.pointerId)) drag.handle.releasePointerCapture(event.pointerId)
    } catch {
      // The capture may already be gone.
    }
    return drag
  }

  #pointerDown(event) {
    const handle = this.#handleOf(event)
    if (!handle || event.button !== 0) return
    const rect = this.panel.getBoundingClientRect()
    this.drag = { pointerId: event.pointerId, x: event.clientX, y: event.clientY, width: rect.width, height: rect.height,
                  direction: isRtl(this.panel) ? -1 : 1, handle, last: null }
    try {
      handle.setPointerCapture(event.pointerId)
    } catch {
      // A pointer that is no longer active cannot be captured; the drag still follows it here.
    }
    event.preventDefault()
  }

  #pointerMove(event) {
    const drag = this.drag
    if (!drag || drag.pointerId !== event.pointerId) return
    if (!drag.last && event.clientX === drag.x && event.clientY === drag.y) return
    drag.last = this.#sizeFromPointer(drag, event)
    this.size = drag.last
    this.#applySize()
  }

  #pointerUp(event) {
    const drag = this.#takeDrag(event)
    if (!drag) return
    if (drag.last || event.clientX !== drag.x || event.clientY !== drag.y) this.#commitSize(this.#sizeFromPointer(drag, event))
  }

  #pointerCancel(event) {
    const drag = this.#takeDrag(event)
    if (drag?.last) this.#commitSize(drag.last)
  }

  #keyDown(event) {
    if (!this.#handleOf(event)) return
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault()
      this.#reset()
      return
    }
    const step = event.shiftKey ? RESIZE_STEP * 4 : RESIZE_STEP
    const rtl = isRtl(this.panel)
    const changes = {
      ArrowUp: [0, step],
      ArrowDown: [0, -step],
      [rtl ? "ArrowRight" : "ArrowLeft"]: [step, 0],
      [rtl ? "ArrowLeft" : "ArrowRight"]: [-step, 0]
    }
    const change = changes[event.key]
    if (!change) return
    event.preventDefault()
    const rect = this.panel.getBoundingClientRect()
    this.#commitSize(clampSize({ width: rect.width + change[0], height: rect.height + change[1] }))
  }

  // --- a morph puts the server's attributes back: re-apply ours ---

  #scheduleReflect() {
    if (this.reflectPending) return
    this.reflectPending = true
    queueMicrotask(() => {
      this.reflectPending = false
      this.#reflect()
    })
  }

  #reflect() {
    const heading = this.#part("title")
    if (heading) {
      this.panel.setAttribute("aria-labelledby", heading.id)
      this.panel.removeAttribute("aria-label")
    }
    this.#applySize()
    this.#setView(this.view, { focus: false })
    this.#reflectTrigger()
  }
}
