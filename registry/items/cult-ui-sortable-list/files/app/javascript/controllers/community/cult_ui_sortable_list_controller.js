// Sortable list: the browser half. The server renders the rows in order,
// their checkboxes and the open row; the checked look (the row narrowing,
// Delete in place of the title, the seam and the trash pod sliding out) is
// CSS on the row's own checkbox. This controller moves rows: dragged by
// the pointer (a checked row stays put), the row follows it and the others
// slide out of its way, or moved one place by Up and Down while the row has
// focus. Starting a move unchecks every checked row. It deletes a row from
// its trash button, opens a row on its panel from the settings button and
// closes it from the panel's close button, and answers the page's --add,
// --reset and --close commands. An input marked data-cult-ui-sortable-list-
// field="title" retitles its row as it is typed in. Each change dispatches
// check, reorder, remove, add or reset with the row's id and the order of
// ids, and a move, an addition or a deletion is announced politely in the
// server's words. Under reduced motion (the visitor's setting, or
// data-motion="reduce" on <html> unless data-motion="full") every change
// lands at once.
//
// Adapted from cult-ui's sortable-list (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

// Rows sliding to a new place: the original's layout transition.
const LAYOUT = "cubic-bezier(0.4, 0, 0.1, 1)"
const LAYOUT_MS = 450
// The original's row spring (0.4 s, no bounce: stiffness 532.8, damping
// 46.17): the height of a row opening or closing, a new row fading in.
const ROW = "linear(0, 0.079, 0.236, 0.404, 0.552, 0.672, 0.764, 0.833, 0.884, 0.919, 0.945, 0.962, 0.974, 0.983, 0.988, 0.992, 0.995, 0.997, 0.998, 0.998, 1)"
const ROW_MS = 401
// A dragged row let go returns to its place (stiffness 200, damping 40).
const SETTLE = "linear(0, 0.18, 0.41, 0.584, 0.708, 0.795, 0.856, 0.899, 0.929, 0.95, 0.965, 0.976, 0.983, 0.988, 0.992, 0.994, 0.996, 0.997, 0.998, 0.999, 1)"
const SETTLE_MS = 1212
// A deleted row fades out this fast (ms).
const LEAVE_MS = 50
// The open and close marks stay this long: the longest entrance they start.
const MARK_MS = 2040
// A press becomes a drag once the pointer has moved this far (px).
const THRESHOLD = 3
const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
const FLIP = "cult-ui-sortable-list-flip"
const PREFIX = "cult-ui-sortable-list-"
const ITEM = '[data-slot="cult-ui-sortable-list-item"]'
const FIELD = '[data-cult-ui-sortable-list-field="title"]'
const ECHO = "[data-cult-ui-sortable-list-echo]"
// What a press on starts no drag: the row's controls and the panel's.
const CONTROL = 'button, a[href], input, textarea, select, label, [contenteditable], [role="slider"], [role="tab"], ' +
  '[role="checkbox"], [tabindex]:not([tabindex="-1"])'

export default class extends Controller {
  static targets = ["list", "item", "live", "blank"]
  static events = ["check", "reorder", "remove", "add", "reset"]

  static values = {
    // The most rows --add makes; 0 for no limit.
    maxItems: Number,
    // A new row's title, with %{number}.
    newText: String,
    // The announcement of a move, with %{item}, %{position} and %{count}.
    movedMessage: String,
    // The announcement of a deletion, with %{item}.
    removedMessage: String,
    // The announcement of an addition, with %{item}.
    addedMessage: String
  }

  #pristine = []
  #drag = null
  #marks = new Map()
  #added = 0
  #speaking = 0
  #move = (event) => this.#follow(event)
  #release = (event) => this.#drop(event)

  initialize() {
    const list = this.element.querySelector('[data-slot="cult-ui-sortable-list-list"]')
    this.#pristine = list ? [...list.children].map((item) => item.cloneNode(true)) : []
  }

  connect() {
    this.#syncAdd()
    if (this.#reduced()) return

    for (const item of this.#rows()) this.#fadeIn(item)
  }

  disconnect() {
    this.#unlisten()
    this.#drag = null
    for (const timer of this.#marks.values()) clearTimeout(timer)
    this.#marks.clear()
    cancelAnimationFrame(this.#speaking)
  }

  /**
   * A page button's command, by commandfor: --add appends a blank row,
   * --reset puts back the server's rows, --close closes the open row.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    if (event.command === "--add") this.#add(event.source)
    else if (event.command === "--reset") this.#reset()
    else if (event.command === "--close") {
      const open = this.#rows().find((item) => item.hasAttribute("data-open"))
      if (open) this.#setOpen(open, false)
    }
  }

  /**
   * A row's checkbox changed: tell the page.
   *
   * @param {CustomEvent} event - poetry:checkbox:change
   */
  checked(event) {
    const item = event.target.closest(ITEM)
    if (!item || this.#checkbox(item) !== event.target) return

    this.dispatch("check", { detail: { id: item.dataset.itemId, checked: Boolean(event.detail?.checked) } })
  }

  /**
   * Typing in a row's title field retitles the row.
   *
   * @param {InputEvent} event
   */
  typed(event) {
    const field = event.target
    if (!(field instanceof Element) || !field.matches(FIELD)) return

    const item = field.closest(ITEM)
    if (item && this.#rows().includes(item)) this.#retitle(item, field.value, field)
  }

  /**
   * A morph put the server's list back: --reset now restores these rows,
   * and the add buttons follow them.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target !== this.element) return

    if (this.hasListTarget) this.#pristine = [...this.listTarget.children].map((item) => item.cloneNode(true))
    this.#syncAdd()
  }

  /**
   * A row's keydown: Up and Down move it one place, keeping focus.
   *
   * @param {KeyboardEvent} event
   */
  key(event) {
    if (event.target !== event.currentTarget || event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return

    const step = { ArrowUp: -1, ArrowDown: 1 }[event.key]
    if (!step) return

    event.preventDefault()
    const item = event.currentTarget
    const rows = this.#rows()
    const from = rows.indexOf(item)
    const other = rows[from + step]
    if (!other || this.#isChecked(item)) return

    this.#uncheckAll()
    this.#flip([item, other], () => (step > 0 ? item.before(other) : item.after(other)))
    this.#moved(item, from)
  }

  /**
   * A press on a row: it becomes a drag once the pointer moves, unless it
   * landed on a control or the row is checked.
   *
   * @param {PointerEvent} event
   */
  press(event) {
    if (this.#drag || event.button !== 0 || event.isPrimary === false) return

    const item = event.currentTarget
    const control = event.target.closest(CONTROL)
    if ((control && control !== item && item.contains(control)) || this.#isChecked(item)) return
    if (item.hasAttribute("data-leaving")) return

    this.#drag = { item, pointer: event.pointerId, startY: event.clientY, lastY: event.clientY, grab: 0, y: 0,
                   started: false, from: this.#rows().indexOf(item) }
    window.addEventListener("pointermove", this.#move)
    window.addEventListener("pointerup", this.#release)
    window.addEventListener("pointercancel", this.#release)
  }

  /**
   * The settings button: the row opens on its panel, and focus goes to the
   * close button.
   *
   * @param {Event} event
   */
  open(event) {
    const item = event.currentTarget.closest(ITEM)
    if (item) this.#setOpen(item, true)
  }

  /**
   * The panel's close button: the row closes, and focus goes back to the
   * settings button.
   *
   * @param {Event} event
   */
  close(event) {
    const item = event.currentTarget.closest(ITEM)
    if (item) this.#setOpen(item, false)
  }

  /**
   * The trash button: the row fades out, the rows under it slide up, and
   * focus goes to the row that takes its place.
   *
   * @param {Event} event
   */
  remove(event) {
    const item = event.currentTarget.closest(ITEM)
    const rows = this.#rows()
    const index = rows.indexOf(item)
    if (index < 0) return

    const words = this.#title(item)
    const next = rows[index + 1] ?? rows[index - 1]
    item.setAttribute("data-leaving", "")
    item.inert = true
    ;(next ?? this.listTarget).focus({ preventScroll: true })
    const gone = () => {
      this.#flip(rows.slice(index + 1), () => item.remove())
      this.#syncAdd()
    }
    if (this.#reduced()) gone()
    else item.animate([{ opacity: 1 }, { opacity: 0 }], { duration: LEAVE_MS, easing: "ease-out", fill: "forwards" })
      .finished.then(gone, gone)
    this.#renumber()
    this.#announce(this.removedMessageValue, { item: words })
    this.dispatch("remove", { detail: { id: item.dataset.itemId, order: this.#order() } })
  }

  /** The pointer moved: past the threshold the row follows it, and passes its neighbours. */
  #follow(event) {
    const drag = this.#drag
    if (!drag || event.pointerId !== drag.pointer) return

    const { item } = drag
    if (!drag.started) {
      if (Math.abs(event.clientY - drag.startY) < THRESHOLD) return

      drag.started = true
      drag.grab = drag.startY - this.listTarget.getBoundingClientRect().top - item.offsetTop
      this.#uncheckAll()
      item.setAttribute("data-dragging", "")
      try { item.setPointerCapture(drag.pointer) } catch {}
    }
    event.preventDefault()
    const direction = Math.sign(event.clientY - drag.lastY)
    drag.lastY = event.clientY
    this.#place(event.clientY)
    if (!direction) return

    const rows = this.#rows()
    const other = rows[rows.indexOf(item) + direction]
    if (!other) return

    const center = other.offsetTop + other.offsetHeight / 2
    const top = item.offsetTop + drag.y
    if ((direction > 0 && top + item.offsetHeight > center) || (direction < 0 && top < center)) {
      this.#flip([other], () => (direction > 0 ? item.before(other) : item.after(other)))
      this.#place(event.clientY)
    }
  }

  /** The pointer let go: the row returns to its place, and a move is told. */
  #drop(event) {
    const drag = this.#drag
    if (!drag || event.pointerId !== drag.pointer) return

    this.#unlisten()
    this.#drag = null
    if (!drag.started) return

    const { item } = drag
    try { item.releasePointerCapture(drag.pointer) } catch {}
    item.style.removeProperty("translate")
    if (this.#reduced() || !drag.y) item.removeAttribute("data-dragging")
    else {
      item.animate([{ translate: `0 ${drag.y}px` }, { translate: "0 0" }], { duration: SETTLE_MS, easing: SETTLE })
        .finished.finally(() => item.removeAttribute("data-dragging"))
    }
    if (this.#rows().indexOf(item) !== drag.from) this.#moved(item, drag.from)
  }

  /** Keeps the dragged row under the pointer, from wherever its place is now. */
  #place(clientY) {
    const drag = this.#drag
    drag.y = clientY - this.listTarget.getBoundingClientRect().top - drag.grab - drag.item.offsetTop
    drag.item.style.setProperty("translate", `0 ${drag.y}px`)
  }

  /** Stops following the pointer. */
  #unlisten() {
    window.removeEventListener("pointermove", this.#move)
    window.removeEventListener("pointerup", this.#release)
    window.removeEventListener("pointercancel", this.#release)
  }

  /** A row moved from a place: number the rows, say it and tell the page. */
  #moved(item, from) {
    const rows = this.#renumber()
    const to = rows.indexOf(item)
    this.#announce(this.movedMessageValue, { item: this.#title(item), position: to + 1, count: rows.length })
    this.dispatch("reorder", { detail: { id: item.dataset.itemId, from, to, order: this.#order() } })
  }

  /**
   * Runs a change to the rows, then slides each row named from where it
   * was drawn (a running slide included) to its new place.
   */
  #flip(items, change) {
    const motion = !this.#reduced()
    const before = new Map(items.map((item) => [item, item.getBoundingClientRect().top]))
    change()
    if (!motion) return

    for (const [item, was] of before) {
      if (!item.isConnected || item === this.#drag?.item) continue

      for (const animation of item.getAnimations()) if (animation.id === FLIP) animation.cancel()
      const delta = was - item.getBoundingClientRect().top
      if (!delta) continue

      const slide = item.animate([{ translate: `0 ${delta}px` }, { translate: "0 0" }], { duration: LAYOUT_MS, easing: LAYOUT })
      slide.id = FLIP
    }
  }

  /** Opens or closes a row: one row is open at a time, and focus is moved before a button hides. */
  #setOpen(item, open) {
    if (open === item.hasAttribute("data-open")) return

    if (open) for (const other of this.#rows()) if (other !== item && other.hasAttribute("data-open")) this.#setOpen(other, false)
    const row = this.#part(item, "row")
    const from = row?.offsetHeight ?? 0
    const focused = item.contains(document.activeElement) && document.activeElement !== item
    item.toggleAttribute("data-open", open)
    this.#part(item, "open")?.setAttribute("aria-expanded", String(open))
    this.#mark(item, open ? "data-opening" : "data-closing")
    if (open) this.#part(item, "close")?.focus()
    else if (focused) this.#part(item, "open")?.focus()
    if (!row || this.#reduced()) return

    const to = row.offsetHeight
    if (from !== to) row.animate([{ height: `${from}px` }, { height: `${to}px` }], { duration: ROW_MS, easing: ROW })
  }

  /** Sets an entrance mark on a row for as long as its entrances play. */
  #mark(item, name) {
    clearTimeout(this.#marks.get(item))
    item.removeAttribute("data-opening")
    item.removeAttribute("data-closing")
    if (this.#reduced()) return

    item.setAttribute(name, "")
    this.#marks.set(item, setTimeout(() => {
      item.removeAttribute(name)
      this.#marks.delete(item)
    }, MARK_MS))
  }

  /** --add: a copy of the blank row, with ids of its own, titled by its number. */
  #add(source) {
    if (!this.hasBlankTarget || !this.hasListTarget) return

    const rows = this.#rows()
    if (this.maxItemsValue > 0 && rows.length >= this.maxItemsValue) return

    const item = this.blankTarget.content.querySelector(ITEM)?.cloneNode(true)
    if (!item) return

    this.#added += 1
    this.#uniquify(item, `added-${this.#added}`)
    item.dataset.itemId = `new-${this.#added}`
    const words = (this.newTextValue || "%{number}").replace("%{number}", String(rows.length + 1))
    this.#retitle(item, words)
    this.listTarget.append(item)
    this.#renumber()
    this.#syncAdd()
    if (!this.#reduced()) this.#fadeIn(item)
    if (source?.disabled) item.focus()
    this.#announce(this.addedMessageValue, { item: words })
    this.dispatch("add", { detail: { id: item.dataset.itemId, order: this.#order() } })
  }

  /** --reset: the rows the server rendered, as it rendered them. */
  #reset() {
    if (!this.hasListTarget) return

    for (const timer of this.#marks.values()) clearTimeout(timer)
    this.#marks.clear()
    this.listTarget.replaceChildren(...this.#pristine.map((item) => item.cloneNode(true)))
    this.#syncAdd()
    this.dispatch("reset", { detail: { order: this.#order() } })
  }

  /**
   * Gives every id in a copied row a suffix, and every attribute in it that
   * names one of those ids the new name.
   */
  #uniquify(root, suffix) {
    const ids = new Map()
    for (const element of [root, ...root.querySelectorAll("[id]")]) {
      if (!element.id) continue

      ids.set(element.id, `${element.id}-${suffix}`)
      element.id = ids.get(element.id)
    }
    if (!ids.size) return

    for (const element of [root, ...root.querySelectorAll("*")]) {
      for (const { name, value } of [...element.attributes]) {
        if (name === "id" || name === "class" || name === "style") continue

        const tokens = value.split(/\s+/)
        if (tokens.some((token) => ids.has(token))) element.setAttribute(name, tokens.map((token) => ids.get(token) ?? token).join(" "))
      }
    }
  }

  /** Writes a row's title, its echoes and its title fields (but the one typed in). */
  #retitle(item, words, source = null) {
    const title = this.#part(item, "title")
    if (title && title.textContent !== words) title.textContent = words
    for (const echo of item.querySelectorAll(ECHO)) {
      if (echo.closest(ITEM) !== item) continue

      const size = Number.parseInt(echo.getAttribute("data-cult-ui-sortable-list-echo"), 10)
      const text = size > 0 ? words.slice(0, size) : words
      if (echo.textContent !== text) echo.textContent = text
    }
    for (const field of item.querySelectorAll(FIELD)) {
      if (field !== source && field.closest(ITEM) === item && field.value !== words) field.value = words
    }
  }

  /** Writes each row's number where it changed, and answers the rows. */
  #renumber() {
    const rows = this.#rows()
    rows.forEach((item, index) => {
      const number = this.#part(item, "number")
      if (number && number.textContent !== String(index + 1)) number.textContent = String(index + 1)
    })
    return rows
  }

  /** Disables the page's --add buttons while the list is full. */
  #syncAdd() {
    if (!this.element.id) return

    const full = this.maxItemsValue > 0 && this.#rows().length >= this.maxItemsValue
    for (const button of document.querySelectorAll(`[commandfor="${CSS.escape(this.element.id)}"][command="--add"]`)) {
      if (button.disabled !== full) button.disabled = full
    }
  }

  /** Clicks every checked row's checkbox, so its own controller unchecks it. */
  #uncheckAll() {
    for (const item of this.#rows()) if (this.#isChecked(item)) this.#checkbox(item)?.click()
  }

  /** Fades a row in on the row spring. */
  #fadeIn(item) {
    item.animate([{ opacity: 0 }, { opacity: 1 }], { duration: ROW_MS, easing: ROW })
  }

  /** Says a message in the live region, a frame after clearing it. */
  #announce(message, values) {
    if (!this.hasLiveTarget || !message) return

    const words = Object.entries(values).reduce((text, [name, value]) => text.replace(`%{${name}}`, String(value)), message)
    this.liveTarget.textContent = ""
    cancelAnimationFrame(this.#speaking)
    this.#speaking = requestAnimationFrame(() => { this.liveTarget.textContent = words })
  }

  /** The rows in order, but a deleted one fading out. */
  #rows() {
    if (!this.hasListTarget) return []

    return [...this.listTarget.children].filter((item) => item.matches(ITEM) && !item.hasAttribute("data-leaving"))
  }

  /** The row ids, in order. */
  #order() {
    return this.#rows().map((item) => item.dataset.itemId)
  }

  /** A row's own part, never one in a list nested in its panel. */
  #part(item, name) {
    for (const element of item.querySelectorAll(`[data-slot="${PREFIX}${name}"]`)) {
      if (element.closest(ITEM) === item) return element
    }
    return null
  }

  /** A row's own checkbox. */
  #checkbox(item) {
    return this.#part(item, "check")?.querySelector(':scope > [role="checkbox"]') ?? null
  }

  /** Whether a row's own checkbox is checked. */
  #isChecked(item) {
    return this.#checkbox(item)?.getAttribute("aria-checked") === "true"
  }

  /** A row's title, as it reads now. */
  #title(item) {
    return this.#part(item, "title")?.textContent.trim() ?? ""
  }

  /** The page's motion setting: data-motion on <html> over the media query. */
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
  }
}
