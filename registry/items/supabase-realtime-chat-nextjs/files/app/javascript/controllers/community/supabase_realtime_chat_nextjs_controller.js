// The realtime chat: joins the room's Supabase Realtime broadcast channel
// over its websocket (the Phoenix protocol: phx_join, broadcast events and
// a heartbeat, no client library), appends incoming and sent messages from
// a <template> with textContent, keeps the list scrolled to the bottom, and
// shows the send button only while it can send and the field has text.
// Each new message is dispatched as community--supabase-realtime-chat-nextjs:message
// (detail.message) so the host can store it. With no URL or key it opens
// no connection and the chat is local to the page.
//
// Adapted from Supabase UI's realtime-chat-nextjs (Apache-2.0, Copyright
// Supabase), https://github.com/supabase/supabase.
import { Controller } from "@hotwired/stimulus"

const EVENT = "message"
const HEARTBEAT_MS = 25000
const RETRY_MS = [1000, 2000, 5000, 10000]

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["messages", "empty", "list", "template", "field", "send", "input"]
  static values = { username: String, room: String, url: String, key: String }

  connect() {
    this.added = []
    this.closing = false
    this.live = Boolean(this.urlValue && this.keyValue)
    this.joined = false
    this.ref = 0
    this.attempt = 0
    this.morphHandler = () => {
      if (this.morphQueued) return
      this.morphQueued = true
      queueMicrotask(() => {
        this.morphQueued = false
        this.restore()
      })
    }
    this.element.addEventListener("turbo:morph-element", this.morphHandler)
    this.scrollToBottom(false)
    this.refresh()
    if (this.live) this.open()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.morphHandler)
    this.closing = true
    clearTimeout(this.retryTimer)
    this.stopHeartbeat()
    this.socket?.close()
    this.socket = null
  }

  submit(event) {
    event.preventDefault()
    const content = this.inputTarget.value
    if (!content.trim() || !this.canSend()) return

    const message = {
      id: this.uuid(),
      content,
      user: { name: this.usernameValue },
      createdAt: new Date().toISOString()
    }
    this.add(message)
    if (this.live) this.push("broadcast", { type: "broadcast", event: EVENT, payload: message })
    this.inputTarget.value = ""
    this.refresh()
  }

  refresh() {
    const ready = this.canSend()
    const show = ready && this.inputTarget.value.trim() !== ""
    this.inputTarget.disabled = !ready
    this.sendTarget.hidden = !show
    this.fieldTarget.dataset.ready = String(show)
  }

  // Private

  canSend() {
    return !this.live || this.joined
  }

  add(message, { announce = true } = {}) {
    if (!this.valid(message) || this.has(message.id)) return

    this.listTarget.append(this.row(message))
    this.emptyTarget.hidden = true
    if (announce) {
      this.added.push(message)
      this.dispatch("message", { detail: { message, own: message.user.name === this.usernameValue } })
    }
    this.scrollToBottom(true)
  }

  row(message) {
    const row = this.templateTarget.content.firstElementChild.cloneNode(true)
    const last = this.listTarget.lastElementChild
    const name = message.user.name
    row.dataset.id = message.id
    row.dataset.user = name
    row.dataset.own = String(name !== "" && name === this.usernameValue)
    row.querySelector("[data-slot$='-bubble']").textContent = message.content

    const header = row.querySelector("[data-slot$='-header']")
    if (last && last.dataset.user === name) {
      header.remove()
    } else {
      header.querySelector("[data-field=name]").textContent = name
      const time = header.querySelector("[data-field=time]")
      const date = new Date(message.createdAt)
      if (!Number.isNaN(date.getTime())) {
        time.dateTime = date.toISOString()
        time.textContent = date.toLocaleTimeString("en-US", { hour: "2-digit", minute: "2-digit", hour12: true })
      }
    }
    return row
  }

  valid(message) {
    return message && typeof message.id === "string" && message.id !== "" &&
      typeof message.content === "string" && typeof message.user?.name === "string"
  }

  has(id) {
    return Array.from(this.listTarget.children).some((row) => row.dataset.id === id)
  }

  // A morph puts the server's list and form back: re-append what arrived since.
  restore() {
    this.added.forEach((message) => this.add(message, { announce: false }))
    this.emptyTarget.hidden = this.listTarget.children.length > 0
    this.refresh()
  }

  scrollToBottom(smooth) {
    const reduce = reducedMotion()
    const area = this.messagesTarget
    area.scrollTo({ top: area.scrollHeight, behavior: smooth && !reduce ? "smooth" : "auto" })
  }

  uuid() {
    if (window.crypto?.randomUUID) return window.crypto.randomUUID()
    return `${Date.now().toString(36)}-${Math.random().toString(36).slice(2)}`
  }

  // Realtime over the Phoenix websocket protocol

  topicName() {
    return `realtime:${this.roomValue}`
  }

  open() {
    if (this.closing) return
    let url
    try {
      const base = new URL(this.urlValue)
      base.protocol = base.protocol === "http:" ? "ws:" : "wss:"
      base.pathname = `${base.pathname.replace(/\/+$/, "")}/realtime/v1/websocket`
      base.search = new URLSearchParams({ apikey: this.keyValue, vsn: "1.0.0" }).toString()
      url = base.toString()
    } catch {
      return
    }

    const socket = new WebSocket(url)
    this.socket = socket
    socket.addEventListener("open", () => this.join())
    socket.addEventListener("message", (event) => this.receive(event))
    socket.addEventListener("close", () => {
      if (this.socket !== socket) return
      this.setJoined(false)
      this.stopHeartbeat()
      this.socket = null
      this.retry()
    })
  }

  join() {
    this.attempt = 0
    this.joinRef = this.nextRef()
    this.push("phx_join", {
      config: { broadcast: { ack: false, self: false }, presence: { key: "" }, postgres_changes: [], private: false },
      access_token: this.keyValue
    }, { ref: this.joinRef })
    this.stopHeartbeat()
    this.heartbeat = setInterval(() => {
      this.push("heartbeat", {}, { topic: "phoenix", joinRef: null })
    }, HEARTBEAT_MS)
  }

  receive(event) {
    let frame
    try {
      frame = JSON.parse(event.data)
    } catch {
      return
    }
    if (!frame || frame.topic !== this.topicName()) return

    if (frame.event === "phx_reply" && frame.ref === this.joinRef) {
      this.setJoined(frame.payload?.status === "ok")
    } else if (frame.event === "broadcast" && frame.payload?.event === EVENT) {
      this.add(frame.payload.payload)
    } else if (frame.event === "phx_error" || frame.event === "phx_close") {
      this.setJoined(false)
      this.socket?.close()
    }
  }

  push(event, payload, { ref = this.nextRef(), topic = this.topicName(), joinRef = this.joinRef } = {}) {
    if (this.socket?.readyState !== WebSocket.OPEN) return
    this.socket.send(JSON.stringify({ topic, event, payload, ref, join_ref: joinRef }))
  }

  nextRef() {
    this.ref += 1
    return String(this.ref)
  }

  setJoined(joined) {
    this.joined = joined
    this.refresh()
  }

  retry() {
    if (this.closing) return
    const delay = RETRY_MS[Math.min(this.attempt, RETRY_MS.length - 1)]
    this.attempt += 1
    this.retryTimer = setTimeout(() => this.open(), delay)
  }

  stopHeartbeat() {
    clearInterval(this.heartbeat)
    this.heartbeat = null
  }
}
