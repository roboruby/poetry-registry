// Realtime cursors: broadcasts this viewer's pointer to a Supabase Realtime
// channel (throttled) and draws everyone else's as a fixed cursor moved by
// transform; a cursor goes when its user leaves the channel's presence.
//
// It speaks Realtime's websocket directly, the Phoenix protocol supabase-js
// uses (vsn 1.0.0): phx_join on realtime:<room>, presence track, broadcast
// events named realtime-cursor-move, and a heartbeat. Without url and
// publishable-key values it opens no connection at all.
//
// A host or a test can drive it without a server: dispatch
//   supabase-realtime-cursor-nextjs:receive  detail = { user: { id, name }, color, position: { x, y } }
//   supabase-realtime-cursor-nextjs:leave    detail = { id }
// on the element (or call receive / leave / clear through Stimulus actions).
//
// Adapted from Supabase UI's realtime-cursor-nextjs (Apache-2.0,
// Copyright Supabase), https://github.com/supabase/supabase.
import { Controller } from "@hotwired/stimulus"

const EVENT_NAME = "realtime-cursor-move"
const HEARTBEAT_MS = 25000
const RETRY_MS = [1000, 2000, 5000, 10000]
const COLOR_PROPERTY = "--supabase-realtime-cursor-nextjs-color"

export default class extends Controller {
  static targets = ["layer", "template"]
  static values = { room: String, username: String, url: String, publishableKey: String, throttle: { type: Number, default: 50 } }

  connect() {
    this.remote = new Map()
    this.color = `hsl(${Math.floor(Math.random() * 360)}, 100%, 70%)`
    this.userId = Math.floor(Math.random() * 2 ** 31)
    this.lastPayload = null
    this.lastSent = 0
    this.retries = 0
    this.onMove = (event) => this.#throttled(event)
    this.onReceive = (event) => this.receive(event)
    this.onLeave = (event) => this.leave(event)
    this.onMorph = (event) => {
      if (event.target === this.element || event.target.contains?.(this.element)) queueMicrotask(() => this.#redraw())
    }
    window.addEventListener("mousemove", this.onMove, { passive: true })
    this.element.addEventListener("supabase-realtime-cursor-nextjs:receive", this.onReceive)
    this.element.addEventListener("supabase-realtime-cursor-nextjs:leave", this.onLeave)
    document.addEventListener("turbo:morph-element", this.onMorph)
    this.#open()
  }

  disconnect() {
    window.removeEventListener("mousemove", this.onMove)
    this.element.removeEventListener("supabase-realtime-cursor-nextjs:receive", this.onReceive)
    this.element.removeEventListener("supabase-realtime-cursor-nextjs:leave", this.onLeave)
    document.removeEventListener("turbo:morph-element", this.onMorph)
    clearTimeout(this.pending)
    clearTimeout(this.retry)
    this.#stopHeartbeat()
    const socket = this.socket
    this.socket = null
    socket?.close()
  }

  // A remote cursor moved (or arrived): a Realtime payload, or an event whose detail is one.
  receive(eventOrPayload) {
    const payload = eventOrPayload?.detail ?? eventOrPayload
    const id = payload?.user?.id
    const x = Number(payload?.position?.x)
    const y = Number(payload?.position?.y)
    if (id === undefined || id === null || id === this.userId || !Number.isFinite(x) || !Number.isFinite(y)) return
    this.remote.set(String(id), { name: String(payload.user.name ?? ""), color: String(payload.color ?? ""), x, y })
    this.#draw(String(id))
  }

  // A user left: an id, or an event whose detail is { id }.
  leave(eventOrId) {
    const id = String(eventOrId?.detail?.id ?? eventOrId?.params?.id ?? eventOrId)
    this.remote.delete(id)
    this.#cursor(id)?.remove()
  }

  clear() {
    this.remote.clear()
    this.layerTarget.replaceChildren()
  }

  #cursor(id) {
    return [...this.layerTarget.children].find((element) => element.dataset.userId === id)
  }

  #draw(id) {
    const cursor = this.remote.get(id)
    let element = this.#cursor(id)
    if (!element) {
      element = this.templateTarget.content.firstElementChild.cloneNode(true)
      element.dataset.userId = id
      this.layerTarget.append(element)
    }
    element.lastElementChild.textContent = cursor.name
    if (CSS.supports("color", cursor.color)) element.style.setProperty(COLOR_PROPERTY, cursor.color)
    element.style.transform = `translate(${cursor.x}px, ${cursor.y}px)`
  }

  // A morph puts back the server's markup; draw what the browser knows again.
  #redraw() {
    if (!this.element.isConnected) return
    for (const id of this.remote.keys()) this.#draw(id)
  }

  // Leading call at once, then at most one trailing call per window, carrying the latest position.
  #throttled(event) {
    this.latest = event
    const remaining = this.throttleValue - (Date.now() - this.lastSent)
    if (remaining <= 0) {
      clearTimeout(this.pending)
      this.pending = null
      this.#broadcastPointer(event)
    } else if (!this.pending) {
      this.pending = setTimeout(() => {
        this.pending = null
        this.#broadcastPointer(this.latest)
      }, remaining)
    }
  }

  #broadcastPointer(event) {
    this.lastSent = Date.now()
    this.lastPayload = {
      position: { x: event.clientX, y: event.clientY },
      user: { id: this.userId, name: this.usernameValue },
      color: this.color,
      timestamp: Date.now()
    }
    this.#broadcast()
  }

  // ---- Realtime over a plain websocket ----

  #endpoint() {
    if (!this.urlValue || !this.publishableKeyValue || !this.roomValue) return null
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
    this.topic = `realtime:${this.roomValue}`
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

  #broadcast() {
    if (!this.joined || !this.lastPayload) return
    this.#push("broadcast", { type: "broadcast", event: EVENT_NAME, payload: this.lastPayload })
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
        this.#push("presence", { type: "presence", event: "track", payload: { key: this.userId } })
      } else {
        this.#unsubscribed()
      }
    } else if (event === "broadcast" && payload?.event === EVENT_NAME) {
      this.receive(payload.payload)
    } else if (event === "presence_state") {
      if (Object.keys(payload ?? {}).length) this.#broadcast()
    } else if (event === "presence_diff") {
      for (const presence of Object.values(payload?.leaves ?? {})) {
        for (const meta of presence.metas ?? []) if (meta.key !== undefined) this.leave(meta.key)
      }
      if (Object.keys(payload?.joins ?? {}).length) this.#broadcast()
    } else if (event === "phx_error" || event === "phx_close") {
      this.socket?.close()
    }
  }

  #unsubscribed() {
    this.joined = false
    this.clear()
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
