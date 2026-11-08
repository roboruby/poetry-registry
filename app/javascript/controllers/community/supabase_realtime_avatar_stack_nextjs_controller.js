// Realtime presence for the avatar stack: joins a Supabase Realtime
// channel over its websocket (the Phoenix protocol, vsn 1.0.0), tracks the
// current user's name and image, and re-renders the stack from the
// presence state on every sync, cloning the server-rendered avatar and
// "+N" templates. The component only wires this controller when it has a
// project URL, a publishable key and a room name, so without them nothing
// connects. Until the first sync, and after the socket drops, the stack
// the server rendered stays.
//
// Adapted from Supabase UI's realtime-avatar-stack-nextjs (Apache-2.0,
// Copyright Supabase), https://github.com/supabase/supabase.
import { Controller } from "@hotwired/stimulus"

const HEARTBEAT_MS = 25000
const RETRY_MS = [1000, 2000, 5000, 10000]

export default class extends Controller {
  static targets = ["list", "avatarTemplate", "overflowTemplate"]
  static values = { url: String, key: String, room: String, max: { type: Number, default: 3 }, name: String, image: String }

  connect() {
    this.serverMarkup = this.listTarget.innerHTML
    this.presence = null
    this.presenceKey = crypto.randomUUID()
    this.topic = `realtime:${this.roomValue}`
    this.ref = 0
    this.attempt = 0
    this.closing = false
    this.#open()
  }

  disconnect() {
    this.closing = true
    clearTimeout(this.retryTimer)
    this.#close()
  }

  // A morph puts the server's stack back; paint the live room over it again.
  morphed() {
    this.serverMarkup = this.listTarget.innerHTML
    if (this.presence) this.#render()
  }

  #open() {
    const base = this.urlValue.replace(/^http/, "ws").replace(/\/+$/, "")
    const query = new URLSearchParams({ apikey: this.keyValue, vsn: "1.0.0" })
    const socket = new WebSocket(`${base}/realtime/v1/websocket?${query}`)
    this.socket = socket
    socket.addEventListener("open", () => this.#join())
    socket.addEventListener("message", (event) => this.#receive(JSON.parse(event.data)))
    socket.addEventListener("close", () => this.#dropped(socket))
  }

  #close() {
    clearInterval(this.heartbeat)
    if (!this.socket) return
    if (this.socket.readyState === WebSocket.OPEN) this.#send(this.topic, "phx_leave", {}, this.joinRef)
    this.socket.close()
    this.socket = null
  }

  #dropped(socket) {
    if (socket !== this.socket) return
    clearInterval(this.heartbeat)
    this.socket = null
    // As the original empties its room when the channel leaves SUBSCRIBED,
    // the live state goes; the host's known members show again.
    this.presence = null
    this.listTarget.innerHTML = this.serverMarkup
    if (this.closing) return
    const delay = RETRY_MS[Math.min(this.attempt++, RETRY_MS.length - 1)]
    this.retryTimer = setTimeout(() => this.#open(), delay)
  }

  #join() {
    this.joinRef = this.#nextRef()
    const payload = {
      config: { broadcast: { self: false, ack: false }, presence: { key: this.presenceKey }, postgres_changes: [], private: false }
    }
    // A legacy anon key is a JWT and doubles as the access token; a
    // publishable key (sb_publishable_...) is not one.
    if (this.keyValue.split(".").length === 3) payload.access_token = this.keyValue
    this.#send(this.topic, "phx_join", payload, this.joinRef, this.joinRef)
    clearInterval(this.heartbeat)
    this.heartbeat = setInterval(() => this.#send("phoenix", "heartbeat", {}), HEARTBEAT_MS)
  }

  #receive({ topic, event, payload, ref }) {
    if (topic !== this.topic) return
    if (event === "phx_reply" && ref === this.joinRef && payload?.status === "ok") {
      this.attempt = 0
      this.presence = {}
      this.#send(this.topic, "presence", { type: "presence", event: "track", payload: { name: this.nameValue, image: this.imageValue } }, this.joinRef)
    } else if (event === "presence_state" && this.presence) {
      this.presence = {}
      this.#applyJoins(payload)
      this.#render()
    } else if (event === "presence_diff" && this.presence) {
      this.#applyJoins(payload.joins || {})
      for (const [key, { metas }] of Object.entries(payload.leaves || {})) {
        const gone = new Set(metas.map((meta) => meta.phx_ref))
        const kept = (this.presence[key] || []).filter((meta) => !gone.has(meta.phx_ref))
        if (kept.length) this.presence[key] = kept
        else delete this.presence[key]
      }
      this.#render()
    } else if (event === "phx_error" || event === "phx_close") {
      this.socket?.close()
    }
  }

  #applyJoins(joins) {
    for (const [key, { metas }] of Object.entries(joins)) {
      const known = new Set((this.presence[key] || []).map((meta) => meta.phx_ref))
      this.presence[key] = [...(this.presence[key] || []), ...metas.filter((meta) => !known.has(meta.phx_ref))]
    }
  }

  // The room's people, one per presence key (its first meta), you first.
  #people() {
    return Object.entries(this.presence)
      .sort(([a], [b]) => (a === this.presenceKey ? -1 : b === this.presenceKey ? 1 : 0))
      .map(([, metas]) => ({ name: String(metas[0]?.name || "?"), image: String(metas[0]?.image || "") }))
  }

  #render() {
    const people = this.#people()
    const shown = people.slice(0, this.maxValue)
    const hidden = people.slice(this.maxValue)
    const nodes = shown.map((person, index) => this.#avatar(person, index))
    if (hidden.length) nodes.push(this.#overflow(hidden))
    this.listTarget.replaceChildren(...nodes)
  }

  #avatar({ name, image }, index) {
    const node = this.#clone(this.avatarTemplateTarget, `a${index}`)
    const avatar = node.querySelector("[data-slot=avatar]")
    avatar.setAttribute("aria-label", name)
    node.querySelector("[data-slot=avatar-fallback]").textContent = initials(name)
    const img = node.querySelector("[data-slot=avatar-image]")
    if (image) img.setAttribute("src", image)
    else img.remove()
    node.querySelector("[data-slot=tooltip-content] p").textContent = name
    return node
  }

  #overflow(hidden) {
    const node = this.#clone(this.overflowTemplateTarget, "more")
    const avatar = node.querySelector("[data-slot=avatar]")
    avatar.setAttribute("aria-label", avatar.getAttribute("aria-label").replace("0", hidden.length))
    node.querySelector("[data-slot=avatar-fallback]").textContent = `+${hidden.length}`
    const line = node.querySelector("[data-slot=tooltip-content] p")
    line.replaceWith(...hidden.map(({ name }) => {
      const copy = line.cloneNode()
      copy.textContent = name
      return copy
    }))
    return node
  }

  // A template's tooltip with its ids made unique, so each trigger finds
  // its own bubble through the trigger/content id pair.
  #clone(template, suffix) {
    const node = template.content.firstElementChild.cloneNode(true)
    const ids = new Map()
    for (const element of [node, ...node.querySelectorAll("[id]")]) {
      if (!element.id) continue
      const id = element.id.replace(/(-trigger|-content)?$/, `-${this.presenceKey.slice(0, 8)}-${suffix}$1`)
      ids.set(element.id, id)
      element.id = id
    }
    for (const element of [node, ...node.querySelectorAll("*")]) {
      for (const attribute of [...element.attributes]) {
        if (attribute.name === "id") continue
        let value = attribute.value
        for (const [from, to] of ids) value = value.split(from).join(to)
        if (value !== attribute.value) element.setAttribute(attribute.name, value)
      }
    }
    return node
  }

  #send(topic, event, payload, joinRef = null, ref = this.#nextRef()) {
    if (this.socket?.readyState !== WebSocket.OPEN) return
    this.socket.send(JSON.stringify({ topic, event, payload, ref, join_ref: joinRef }))
  }

  #nextRef() {
    this.ref += 1
    return String(this.ref)
  }
}

function initials(name) {
  return name.split(" ").map((word) => word[0] || "").join("").toUpperCase() || "?"
}
