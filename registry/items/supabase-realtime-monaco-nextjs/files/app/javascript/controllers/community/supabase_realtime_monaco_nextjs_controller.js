// A collaborative code editor over Supabase Realtime: keeps the line numbers
// in step with the textarea, indents on Tab, broadcasts the whole document
// after each edit (the newest edit wins, by a Lamport clock with the client
// id breaking ties), shares this viewer's caret and selection as awareness
// and draws everyone else's in their colour. With the form the server
// renders (save_url:), each pause in typing PATCHes the text to the host.
//
// It speaks Realtime's websocket directly, the Phoenix protocol supabase-js
// uses (vsn 1.0.0): phx_join on realtime:<channel>, presence track,
// broadcast events named monaco-update and monaco-awareness, and a
// heartbeat. Without url and publishable-key values it opens no connection.
//
// A host or a test can drive it without a server: dispatch
//   supabase-realtime-monaco-nextjs:update     detail = { id, clock, text }
//   supabase-realtime-monaco-nextjs:awareness  detail = { id, color, anchor, head }
//   supabase-realtime-monaco-nextjs:leave      detail = { id }
// on the element.
//
// Adapted from Supabase UI's realtime-monaco-nextjs (Apache-2.0,
// Copyright Supabase), https://github.com/supabase/supabase.
import { Controller } from "@hotwired/stimulus"

const UPDATE = "monaco-update"
const AWARENESS = "monaco-awareness"
const PREFIX = "supabase-realtime-monaco-nextjs"
const COLOR_PROPERTY = `--${PREFIX}-color`
const HEARTBEAT_MS = 25000
const RETRY_MS = [1000, 2000, 5000, 10000]
const THROTTLE_MS = 50
const SAVE_MS = 1000
const INDENT = "    "
const TAB_SIZE = 4

export default class extends Controller {
  static targets = ["input", "numbers", "layer", "template"]
  static values = { channel: String, url: String, publishableKey: String, awareness: { type: Boolean, default: true } }

  connect() {
    this.clientId = Math.floor(Math.random() * 2 ** 31)
    this.color = `hsl(${Math.floor(Math.random() * 360)}, 80%, 60%)`
    this.clock = 0
    this.peerStates = new Map()
    this.retries = 0
    this.lastSent = { [UPDATE]: 0, [AWARENESS]: 0 }
    this.pendingSend = {}
    this.escaped = false
    this.onSelection = () => { if (document.activeElement === this.inputTarget) this.#shareSelection() }
    this.onUpdate = (event) => this.#receiveUpdate(event.detail)
    this.onAwareness = (event) => this.#receiveAwareness(event.detail)
    this.onLeave = (event) => this.#leave(event.detail?.id)
    this.onMorph = (event) => {
      if (event.target === this.element || event.target.contains?.(this.element)) queueMicrotask(() => this.#redraw())
    }
    document.addEventListener("selectionchange", this.onSelection)
    this.element.addEventListener(`${PREFIX}:update`, this.onUpdate)
    this.element.addEventListener(`${PREFIX}:awareness`, this.onAwareness)
    this.element.addEventListener(`${PREFIX}:leave`, this.onLeave)
    document.addEventListener("turbo:morph-element", this.onMorph)
    this.#renumber()
    this.#open()
  }

  disconnect() {
    document.removeEventListener("selectionchange", this.onSelection)
    this.element.removeEventListener(`${PREFIX}:update`, this.onUpdate)
    this.element.removeEventListener(`${PREFIX}:awareness`, this.onAwareness)
    this.element.removeEventListener(`${PREFIX}:leave`, this.onLeave)
    document.removeEventListener("turbo:morph-element", this.onMorph)
    Object.values(this.pendingSend).forEach(clearTimeout)
    clearTimeout(this.saveTimer)
    clearTimeout(this.retry)
    this.#stopHeartbeat()
    const socket = this.socket
    this.socket = null
    socket?.close()
  }

  // ---- local editing ----

  edited() {
    this.clock += 1
    this.#renumber()
    this.#drawPeers()
    this.#send(UPDATE)
    this.#shareSelection()
    this.#scheduleSave()
  }

  // Tab indents and Shift+Tab outdents, as in Monaco; Escape first lets the next Tab leave the editor.
  keydown(event) {
    if (event.key === "Escape") { this.escaped = true; return }
    if (event.key !== "Tab" || event.altKey || event.ctrlKey || event.metaKey || event.isComposing) { this.escaped = false; return }
    if (this.escaped) { this.escaped = false; return }
    event.preventDefault()
    const input = this.inputTarget
    if (event.shiftKey) {
      const start = input.value.lastIndexOf("\n", input.selectionStart - 1) + 1
      const remove = input.value.slice(start, start + TAB_SIZE).match(/^ */)[0].length
      if (!remove) return
      input.setSelectionRange(start, start + remove)
      this.#insert("")
    } else {
      this.#insert(INDENT)
    }
  }

  scrolled() {
    const { scrollTop, scrollLeft } = this.inputTarget
    this.numbersTarget.style.transform = `translateY(${-scrollTop}px)`
    this.layerTarget.style.transform = `translate(${-scrollLeft}px, ${-scrollTop}px)`
  }

  // execCommand keeps the browser's undo stack; setRangeText is the fallback.
  #insert(text) {
    const input = this.inputTarget
    if (!document.execCommand?.("insertText", false, text)) {
      input.setRangeText(text, input.selectionStart, input.selectionEnd, "end")
      input.dispatchEvent(new Event("input", { bubbles: true }))
    }
  }

  #renumber() {
    const lines = this.inputTarget.value.split("\n").length
    if (lines === this.lines) return
    this.lines = lines
    this.numbersTarget.textContent = Array.from({ length: lines }, (_, index) => index + 1).join("\n")
  }

  #scheduleSave() {
    const form = this.inputTarget.form
    if (!form) return
    clearTimeout(this.saveTimer)
    this.saveTimer = setTimeout(() => {
      fetch(form.action, { method: "POST", body: new FormData(form), headers: { Accept: "application/json" }, credentials: "same-origin" })
        .catch(() => {})
    }, SAVE_MS)
  }

  #shareSelection() {
    if (this.awarenessValue) this.#send(AWARENESS)
  }

  // ---- remote state ----

  #receiveUpdate(payload) {
    const id = Number(payload?.id)
    const clock = Number(payload?.clock)
    if (typeof payload?.text !== "string" || !Number.isFinite(id) || !Number.isFinite(clock) || id === this.clientId) return
    if (clock < this.clock || (clock === this.clock && id < this.clientId)) return
    this.clock = clock
    const input = this.inputTarget
    const before = input.value
    if (before === payload.text) return
    const focused = document.activeElement === input
    const [start, end, direction] = [input.selectionStart, input.selectionEnd, input.selectionDirection]
    input.value = payload.text
    if (focused) input.setSelectionRange(this.#shift(before, payload.text, start), this.#shift(before, payload.text, end), direction)
    this.#renumber()
    this.#drawPeers()
    this.#scheduleSave()
  }

  // Where an offset in the old text lands in the new one, across the single changed span.
  #shift(before, after, offset) {
    let prefix = 0
    while (prefix < before.length && prefix < after.length && before[prefix] === after[prefix]) prefix++
    let suffix = 0
    while (suffix < before.length - prefix && suffix < after.length - prefix &&
           before[before.length - 1 - suffix] === after[after.length - 1 - suffix]) suffix++
    if (offset <= prefix) return offset
    if (offset >= before.length - suffix) return offset + after.length - before.length
    return after.length - suffix
  }

  #receiveAwareness(payload) {
    const id = Number(payload?.id)
    if (!this.awarenessValue || !Number.isFinite(id) || id === this.clientId) return
    const color = String(payload.color ?? "")
    this.peerStates.set(String(id), {
      color: /^hsl\(\d{1,3},\s*\d{1,3}%,\s*\d{1,3}%\)$/.test(color) ? color : "",
      anchor: Number(payload.anchor) || 0,
      head: Number(payload.head) || 0
    })
    this.#drawPeers()
  }

  #leave(id) {
    if (id === undefined || id === null) return
    this.peerStates.delete(String(id))
    this.#drawPeers()
  }

  #redraw() {
    if (!this.element.isConnected) return
    this.lines = null
    this.#renumber()
    this.scrolled()
    this.#drawPeers()
  }

  #clone(slot) {
    return this.templateTarget.content.querySelector(`[data-slot="${PREFIX}-${slot}"]`).cloneNode(true)
  }

  // Line and visual column (tabs to the next stop) of an offset, so ch and lh place it.
  #position(text, offset) {
    const at = Math.max(0, Math.min(offset, text.length))
    const lineStart = text.lastIndexOf("\n", at - 1) + 1
    const line = text.slice(0, lineStart).split("\n").length - 1
    let column = 0
    for (const char of text.slice(lineStart, at)) column = char === "\t" ? column + TAB_SIZE - (column % TAB_SIZE) : column + 1
    return { line, column }
  }

  #lineWidth(text, line) {
    const content = text.split("\n")[line] ?? ""
    return this.#position(content, content.length).column
  }

  #drawPeers() {
    const text = this.inputTarget.value
    const marks = []
    for (const [id, peer] of this.peerStates) {
      const [from, to] = [Math.min(peer.anchor, peer.head), Math.max(peer.anchor, peer.head)]
      const a = this.#position(text, from)
      const b = this.#position(text, to)
      for (let line = a.line; from !== to && line <= b.line; line++) {
        const left = line === a.line ? a.column : 0
        const right = line === b.line ? b.column : this.#lineWidth(text, line) + 1
        marks.push(this.#mark("selection", id, peer.color, left, line, Math.max(right - left, 0)))
      }
      marks.push(this.#mark("caret", id, peer.color, this.#position(text, peer.head).column, this.#position(text, peer.head).line))
    }
    this.layerTarget.replaceChildren(...marks)
  }

  #mark(slot, id, color, column, line, width) {
    const element = this.#clone(slot)
    element.dataset.clientId = id
    element.style.left = `${column}ch`
    element.style.top = `${line}lh`
    if (width !== undefined) element.style.width = `${width}ch`
    if (color) element.style.setProperty(COLOR_PROPERTY, color)
    return element
  }

  // ---- broadcasting, at most once per THROTTLE_MS per event, the latest state each time ----

  #payload(event) {
    if (event === UPDATE) return { id: this.clientId, clock: this.clock, text: this.inputTarget.value }
    const input = this.inputTarget
    const backward = input.selectionDirection === "backward"
    return {
      id: this.clientId, color: this.color,
      anchor: backward ? input.selectionEnd : input.selectionStart,
      head: backward ? input.selectionStart : input.selectionEnd
    }
  }

  #send(event) {
    if (!this.joined) return
    const remaining = THROTTLE_MS - (Date.now() - this.lastSent[event])
    if (remaining <= 0) {
      clearTimeout(this.pendingSend[event])
      this.pendingSend[event] = null
      this.#broadcast(event)
    } else if (!this.pendingSend[event]) {
      this.pendingSend[event] = setTimeout(() => {
        this.pendingSend[event] = null
        this.#broadcast(event)
      }, remaining)
    }
  }

  #broadcast(event) {
    this.lastSent[event] = Date.now()
    this.#push("broadcast", { type: "broadcast", event, payload: this.#payload(event) })
  }

  // Someone arrived: hand them the document and where we are.
  #greet() {
    this.#broadcast(UPDATE)
    if (this.awarenessValue) this.#broadcast(AWARENESS)
  }

  // ---- Realtime over a plain websocket ----

  #endpoint() {
    if (!this.urlValue || !this.publishableKeyValue || !this.channelValue) return null
    try {
      const url = new URL(this.urlValue)
      if (url.protocol !== "https:" && url.protocol !== "http:") return null
      url.protocol = url.protocol === "https:" ? "wss:" : "ws:"
      url.pathname = "/realtime/v1/websocket"
      url.search = new URLSearchParams({ apikey: this.publishableKeyValue, vsn: "1.0.0" }).toString()
      return url.toString()
    } catch {
      return null
    }
  }

  #open() {
    const endpoint = this.#endpoint()
    if (!endpoint) return
    this.topic = `realtime:${this.channelValue}`
    this.ref = 0
    this.joined = false
    const socket = new WebSocket(endpoint)
    this.socket = socket
    socket.addEventListener("open", () => {
      this.joinRef = this.#push("phx_join", {
        config: { broadcast: { self: false, ack: false }, presence: { key: "" }, private: false },
        access_token: this.publishableKeyValue
      })
      this.heartbeat = setInterval(() => this.#push("heartbeat", {}, "phoenix"), HEARTBEAT_MS)
    })
    socket.addEventListener("message", (event) => this.#message(event.data))
    socket.addEventListener("close", () => this.#closed(socket))
  }

  #push(event, payload, topic = this.topic) {
    if (this.socket?.readyState !== WebSocket.OPEN) return null
    const ref = String(++this.ref)
    const joinRef = topic === "phoenix" ? null : (this.joinRef ?? ref)
    this.socket.send(JSON.stringify({ topic, event, payload, ref, join_ref: joinRef }))
    return ref
  }

  #message(data) {
    let message
    try { message = JSON.parse(data) } catch { return }
    if (message.topic !== this.topic) return
    const { event, payload, ref } = message
    if (event === "phx_reply" && ref === this.joinRef) {
      if (payload?.status === "ok") {
        this.joined = true
        this.retries = 0
        this.#push("presence", { type: "presence", event: "track", payload: { key: this.clientId } })
      } else {
        this.#unsubscribed()
      }
    } else if (event === "broadcast" && payload?.event === UPDATE) {
      this.#receiveUpdate(payload.payload)
    } else if (event === "broadcast" && payload?.event === AWARENESS) {
      this.#receiveAwareness(payload.payload)
    } else if (event === "presence_state") {
      if (Object.keys(payload ?? {}).length) this.#greet()
    } else if (event === "presence_diff") {
      for (const presence of Object.values(payload?.leaves ?? {})) {
        for (const meta of presence.metas ?? []) if (meta.key !== undefined) this.#leave(meta.key)
      }
      if (Object.keys(payload?.joins ?? {}).length) this.#greet()
    } else if (event === "phx_error" || event === "phx_close") {
      this.socket?.close()
    }
  }

  #unsubscribed() {
    this.joined = false
    this.peerStates.clear()
    this.#drawPeers()
  }

  #closed(socket) {
    if (socket !== this.socket) return
    this.#stopHeartbeat()
    this.#unsubscribed()
    this.socket = null
    const wait = RETRY_MS[Math.min(this.retries++, RETRY_MS.length - 1)]
    this.retry = setTimeout(() => this.#open(), wait)
  }

  #stopHeartbeat() {
    clearInterval(this.heartbeat)
    this.heartbeat = null
  }
}
