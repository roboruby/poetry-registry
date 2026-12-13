// The messaging shell's browser work, nothing the server owns. Every
// conversation's header and messages are drawn on the server; choosing a
// channel or a direct message row marks the row, shows that
// conversation's header and messages (or the empty state), sets the
// composer's hint, takes the row's unread count away and closes the thread.
// A group's replies button opens its thread: in the panel beside the
// stream, or, when the block itself is 1024px wide or less (the width the
// stylesheet's container query hides the panel at), in the drawer, the
// thread moved in while it is open. Close thread shuts it either way. A
// send appends a group of yours to the stream, or a row to the thread and
// recounts its replies, at the browser's time; while the block has a
// route to post to, the composer posts instead. Jump to filters the rows
// by name as you type. The demo buttons stamp their toasts, one of each at
// a time. A Turbo morph puts the server's markup back, so the state is
// written again after one.
//
// Adapted from Astryx's template-messaging-shell (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

// The container query's breakpoint, measured on the block, not the window.
const NARROW = 1024
const ATTR = "data-astryx-template-messaging-shell"
const DRAWER = "poetry--core--drawer"
const SCROLLER = "poetry--core--message-scroller"
const COMPOSER = "poetry--core--composer"
const TOAST = "poetry--core--toast"
const TIME = new Intl.DateTimeFormat("en-US", { hour: "numeric", minute: "2-digit" })

export default class extends Controller {
  static values = {
    id: String,
    placeholders: Object,
    replyWords: Object,
    postMessages: Boolean,
    postReplies: Boolean
  }

  connect() {
    this.conversation = this.element.dataset.conversation || ""
    this.thread = this.element.dataset.thread || ""
    this.read = new Set()
    this.sent = 0
    const threads = this.#threads()
    this.threadsHome = threads?.parentElement ?? null

    const scope = scopeOf(this)
    const dialog = this.#drawerRoot()?.querySelector("dialog")
    if (dialog) scope.listen(dialog, "close", () => this.#bringThreadHome())
    scope.listen(this.element, "turbo:morph-element", () => queueMicrotask(() => this.#paint()))

    // A block that grows past the breakpoint with the drawer open shows the
    // thread in its panel instead.
    if (typeof ResizeObserver === "function") {
      const observer = new ResizeObserver(() => { if (!this.#narrow() && this.#drawerOpen()) this.#drawer()?.close() })
      observer.observe(this.element)
      scope.defer(() => observer.disconnect())
    }
  }

  disconnect() {
    this.#bringThreadHome()
    teardown(this)
  }

  // --- the controls ---------------------------------------------------------

  /** A click in the block: a conversation row, a replies button, Close thread or a demo button. */
  command(event) {
    const control = event.target.closest?.(`[${ATTR}-open], [${ATTR}-thread], [${ATTR}-close-thread], [${ATTR}-toast]`)
    if (!control || !this.element.contains(control)) return

    if (control.hasAttribute(`${ATTR}-open`)) this.#open(control.getAttribute(`${ATTR}-open`))
    else if (control.hasAttribute(`${ATTR}-thread`)) this.#openThread(control.getAttribute(`${ATTR}-thread`))
    else if (control.hasAttribute(`${ATTR}-close-thread`)) this.#closeThread({ refocus: true })
    else this.#toast(control.getAttribute(`${ATTR}-toast`))
  }

  /** Either composer's submit, after its own guard: appends the text, unless the block posts it. */
  send(event) {
    if (event.defaultPrevented) return
    const composer = event.target.closest?.(`[${ATTR}-composer]`)
    if (!composer || !this.element.contains(composer)) return

    const where = composer.getAttribute(`${ATTR}-composer`)
    const stream = where === "stream"
    if (stream ? this.postMessagesValue : this.postRepliesValue) return

    event.preventDefault()
    const field = composer.querySelector("textarea")
    const text = field?.value.trim() ?? ""
    if (!text) return

    if (stream) this.#appendMessage(text)
    else this.#appendReply(where, text)
    this.#clear(composer, field)
  }

  /** Jump to: the rows whose name holds the query, any case. */
  filter(event) {
    const query = String(event.detail?.value ?? "").trim().toLowerCase()
    for (const row of this.element.querySelectorAll(`[${ATTR}-name]`)) {
      const item = row.closest(".astryx-component-side-nav-item") ?? row
      this.#show(item, row.getAttribute(`${ATTR}-name`).toLowerCase().includes(query))
    }
  }

  // --- the state ------------------------------------------------------------

  #open(key) {
    this.conversation = key
    this.thread = ""
    this.read.add(key)
    if (this.#drawerOpen()) this.#drawer()?.close()
    this.#paint()
    this.#scrollStreamToEnd()
  }

  #openThread(key) {
    this.thread = key
    this.#paint()
    if (this.#narrow()) this.#openDrawer()
  }

  #closeThread({ refocus = false } = {}) {
    const key = this.thread
    const inside = this.#threads()?.contains(document.activeElement)
    this.thread = ""
    this.#paint()
    if (this.#drawerOpen()) {
      this.#drawer()?.close()
    } else if (refocus && inside) {
      // The panel goes with its close button: focus returns to the replies button.
      this.element.querySelector(`[${ATTR}-thread="${CSS.escape(key)}"]`)?.focus()
    }
  }

  // Writes the chosen conversation and the open thread into the page.
  #paint() {
    const key = this.conversation
    this.#write(this.element, "data-conversation", key)
    this.#write(this.element, "data-thread", this.thread)

    for (const row of this.element.querySelectorAll(`[${ATTR}-open]`)) {
      const chosen = row.getAttribute(`${ATTR}-open`) === key
      this.#write(row, "data-selected", chosen ? "" : null)
      this.#write(row, "aria-current", chosen ? "page" : null)
    }
    for (const header of this.element.querySelectorAll(`[${ATTR}-header]`)) {
      this.#show(header, header.getAttribute(`${ATTR}-header`) === key)
    }
    let shown = 0
    for (const item of this.element.querySelectorAll(`[${ATTR}-in]`)) {
      const ours = item.getAttribute(`${ATTR}-in`) === key
      this.#show(item, ours)
      if (ours) shown += 1
    }
    const empty = this.element.querySelector('[data-slot="astryx-template-messaging-shell-empty"]')
    if (empty) this.#show(empty, shown === 0)

    const field = this.#streamField()
    const hint = this.placeholdersValue[key]
    if (field && hint && field.placeholder !== hint) field.placeholder = hint

    for (const read of this.read) {
      this.element.querySelectorAll(`[${ATTR}-unread="${CSS.escape(read)}"]`).forEach((badge) => badge.remove())
    }
    for (const view of this.element.querySelectorAll(`[${ATTR}-thread-view]`)) {
      this.#show(view, view.getAttribute(`${ATTR}-thread-view`) === this.thread)
    }
  }

  // --- what a send appends --------------------------------------------------

  #appendMessage(text) {
    const list = document.getElementById(`${this.idValue}-stream-messages`)
    const row = this.#stamp("message", text)
    if (!list || !row) return

    this.sent += 1
    row.setAttribute("data-message-id", `${this.idValue}-sent-${this.conversation}-${this.sent}`)
    row.setAttribute(`${ATTR}-in`, this.conversation)
    list.append(row)
    this.#paint()
    this.#scrollStreamToEnd()
  }

  #appendReply(key, text) {
    const list = this.element.querySelector(`[${ATTR}-replies="${CSS.escape(key)}"]`)
    const row = this.#stamp("reply", text)
    if (!list || !row) return

    list.append(row)
    const count = list.querySelectorAll(`[${ATTR}-reply]`).length
    const words = count === 1 ? this.replyWordsValue.one : String(this.replyWordsValue.other).replace("%{count}", count)
    this.element.querySelectorAll(`[${ATTR}-count="${CSS.escape(key)}"]`).forEach((label) => {
      if (label.textContent !== words) label.textContent = words
    })
  }

  // A copy of a server-drawn template holding the text, at the browser's time.
  #stamp(kind, text) {
    const template = this.element.querySelector(`template[${ATTR}-template="${kind}"]`)
    const row = template?.content.firstElementChild?.cloneNode(true)
    if (!row) return null

    const now = new Date()
    const slot = row.querySelector(`[${ATTR}-text]`)
    if (slot) slot.textContent = text
    const time = row.querySelector("time")
    if (time) {
      time.setAttribute("datetime", now.toISOString())
      time.textContent = TIME.format(now).replace(/ /g, " ")
    }
    return row
  }

  // The sent text leaves the field, which keeps focus.
  #clear(composer, field) {
    const element = composer.matches(`[data-controller~="${COMPOSER}"]`) ? composer : composer.querySelector(`[data-controller~="${COMPOSER}"]`)
    const controller = element && this.application.getControllerForElementAndIdentifier(element, COMPOSER)
    if (controller) controller.setText("")
    else if (field) field.value = ""
  }

  // --- the thread's drawer --------------------------------------------------

  #openDrawer() {
    const home = this.element.querySelector('[data-slot="astryx-template-messaging-shell-drawer-home"]')
    const threads = this.#threads()
    if (home && threads && threads.parentElement !== home) home.append(threads)
    this.#drawer()?.open()
  }

  // The drawer closed (Close thread, Escape, the scrim): the thread goes
  // back to its panel.
  #bringThreadHome() {
    const threads = this.#threads()
    if (this.threadsHome && threads && threads.parentElement !== this.threadsHome) this.threadsHome.append(threads)
  }

  #drawerRoot() {
    return document.getElementById(`${this.idValue}-thread-drawer`)
  }

  #drawer() {
    const root = this.#drawerRoot()
    return root ? this.application.getControllerForElementAndIdentifier(root, DRAWER) : null
  }

  #drawerOpen() {
    return Boolean(this.#drawerRoot()?.querySelector("dialog")?.open)
  }

  // --- helpers --------------------------------------------------------------

  #narrow() {
    return this.element.getBoundingClientRect().width <= NARROW
  }

  #threads() {
    return this.element.querySelector('[data-slot="astryx-template-messaging-shell-threads"]')
  }

  #streamField() {
    return this.element.querySelector(`[${ATTR}-composer="stream"] textarea`)
  }

  #scrollStreamToEnd() {
    const scroller = document.getElementById(`${this.idValue}-stream`)
    const controller = scroller && this.application.getControllerForElementAndIdentifier(scroller, SCROLLER)
    controller?.scrollToEnd({ behavior: "auto" })
  }

  #show(element, shown) {
    if (element.hidden === shown) element.hidden = !shown
  }

  // Writes an attribute only when it changes (null removes it).
  #write(element, name, value) {
    if (value === null) {
      if (element.hasAttribute(name)) element.removeAttribute(name)
    } else if (element.getAttribute(name) !== value) {
      element.setAttribute(name, value)
    }
  }

  // One toast of each kind at a time: a second press replaces the first,
  // as the original's uniqueID does.
  #toast(key) {
    if (!key) return
    const name = `${this.idValue}-${key}`
    document.querySelectorAll(`[${ATTR}-toast-key="${CSS.escape(name)}"]`).forEach((toast) => {
      this.application.getControllerForElementAndIdentifier(toast, TOAST)?.dismiss("replaced")
    })
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${key}`, toaster: null } }))
  }
}
