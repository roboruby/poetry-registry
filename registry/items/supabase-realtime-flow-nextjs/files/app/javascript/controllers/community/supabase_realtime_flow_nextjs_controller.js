// The flow canvas: drag nodes (poetry-motion's useDrag), pan the pane,
// zoom with the wheel and the controls, fit the view, lock editing, join
// two nodes by dragging from a handle to another node's handle, select a
// node or edge by clicking or tabbing to it, move it with the arrow keys
// and delete it with Delete or Backspace. Every finished change dispatches
// community--supabase-realtime-flow-nextjs:change with the whole diagram,
// for the host to save. Given url, key and channel values it joins that
// Supabase Realtime channel over the Phoenix websocket and shares the
// diagram as broadcast snapshots, the last writer winning; without them it
// opens no connection. A socket that closes, errors on the channel or
// misses a heartbeat reply is opened again after 1, 2, 5, then every 10
// seconds, as the original's client retries, and rejoins: it then
// sends the diagram if it changed while away, else asks the others for
// theirs.
//
// Adapted from Supabase UI's realtime-flow-nextjs (Apache-2.0, Copyright
// Supabase), https://github.com/supabase/supabase.
import { Controller } from "@hotwired/stimulus"
import { useDrag } from "@poetry/motion/behaviors/drag"

const NODE_HEIGHT = 38
const MIN_ZOOM = 0.5
const MAX_ZOOM = 2
const FIT_PADDING = 0.1
const GAP = 20
const CONNECT_RADIUS = 20
const INITIAL_SYNC_MS = 350
const HEARTBEAT_MS = 25000
const BROADCAST_MS = 50
const RECONNECT_MS = [1000, 2000, 5000, 10000]

const clamp = (value, low, high) => Math.min(high, Math.max(low, value))

export default class extends Controller {
  static targets = ["pane", "viewport", "edges", "nodes", "overlay", "template"]
  static values = { url: String, key: String, channel: String, status: { type: String, default: "synced" } }
  static events = ["change"]

  connect() {
    this.view = { x: 0, y: 0, zoom: 1 }
    this.moved = false
    this.locked = false
    this.synced = this.statusValue === "synced"
    this.wired = new WeakMap()
    this.read()
    this.wirePane()
    this.fit()
    this.resizer = new ResizeObserver(() => this.moved || this.fit())
    this.resizer.observe(this.paneTarget)
    this.morphed = () => this.restore()
    this.element.addEventListener("turbo:morph-element", this.morphed)
    if (this.urlValue && this.keyValue && this.channelValue) this.join()
  }

  disconnect() {
    this.resizer?.disconnect()
    this.element.removeEventListener("turbo:morph-element", this.morphed)
    this.paneTarget.removeEventListener("wheel", this.wheeled)
    this.leave()
  }

  // Controls

  zoomIn() {
    this.zoomAt(1.2, this.paneTarget.clientWidth / 2, this.paneTarget.clientHeight / 2)
  }

  zoomOut() {
    this.zoomAt(1 / 1.2, this.paneTarget.clientWidth / 2, this.paneTarget.clientHeight / 2)
  }

  fit() {
    const width = this.paneTarget.clientWidth
    const height = this.paneTarget.clientHeight
    const nodes = [...this.flow.nodes.values()]
    if (!width || !height || nodes.length === 0) return

    const left = Math.min(...nodes.map((node) => node.x))
    const right = Math.max(...nodes.map((node) => node.x + node.width))
    const top = Math.min(...nodes.map((node) => node.y))
    const bottom = Math.max(...nodes.map((node) => node.y + node.height))
    const zoom = clamp(Math.min(width / ((right - left) * (1 + FIT_PADDING)), height / ((bottom - top) * (1 + FIT_PADDING))),
      MIN_ZOOM, MAX_ZOOM)
    this.view = { x: width / 2 - ((left + right) / 2) * zoom, y: height / 2 - ((top + bottom) / 2) * zoom, zoom }
    this.place()
  }

  toggleLock(event) {
    this.locked = !this.locked
    this.element.toggleAttribute("data-locked", this.locked)
    event.currentTarget.setAttribute("aria-pressed", String(this.locked))
    if (this.locked) this.select(null)
  }

  keydown(event) {
    const selected = this.selected
    if (!selected || this.locked || event.target.closest("input, textarea, [contenteditable]")) return

    if (event.key === "Delete" || event.key === "Backspace") {
      event.preventDefault()
      if (selected.kind === "node") this.removeNode(selected.id)
      else this.removeEdge(selected.id)
      this.select(null)
      this.commit()
      return
    }
    const steps = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[event.key]
    if (!steps || selected.kind !== "node") return

    event.preventDefault()
    const node = this.flow.nodes.get(selected.id)
    const distance = event.shiftKey ? 20 : 5
    node.x += steps[0] * distance
    node.y += steps[1] * distance
    this.placeNode(node)
    this.commit()
  }

  // The diagram, read from the server's markup

  read() {
    this.flow = { nodes: new Map(), edges: new Map() }
    for (const element of this.nodesTarget.querySelectorAll("[data-id]")) this.adoptNode(element)
    for (const element of this.edgesTarget.querySelectorAll("g[data-id]")) {
      this.flow.edges.set(element.dataset.id, {
        id: element.dataset.id, source: element.dataset.source, target: element.dataset.target,
        animated: element.hasAttribute("data-animated"), element,
        label: this.labelFor(element.dataset.id)?.textContent ?? null,
      })
    }
  }

  adoptNode(element) {
    const node = {
      id: element.dataset.id, type: element.dataset.type, element,
      label: element.querySelector("[data-label]").textContent,
      x: parseFloat(element.dataset.x), y: parseFloat(element.dataset.y),
      width: element.offsetWidth || parseFloat(element.style.width), height: element.offsetHeight || NODE_HEIGHT,
    }
    this.flow.nodes.set(node.id, node)
    this.wireNode(node)
    return node
  }

  labelFor(id) {
    return this.viewportTarget.querySelector(`[data-edge-label="${CSS.escape(id)}"]`)
  }

  snapshot() {
    return {
      nodes: [...this.flow.nodes.values()].map(({ id, type, label, x, y }) => ({ id, type, label, x, y })),
      edges: [...this.flow.edges.values()].map(({ id, source, target, animated, label }) => ({ id, source, target, animated, label })),
    }
  }

  // A snapshot from elsewhere (a peer, or this controller after a morph).
  apply(snapshot) {
    this.applying = true
    const nodeIds = new Set(snapshot.nodes.map((node) => node.id))
    for (const id of [...this.flow.nodes.keys()]) if (!nodeIds.has(id)) this.removeNode(id)
    for (const data of snapshot.nodes) {
      const node = this.flow.nodes.get(data.id) ?? this.createNode(data)
      Object.assign(node, { x: data.x, y: data.y, label: data.label })
      node.element.querySelector("[data-label]").textContent = data.label
      this.placeNode(node)
    }
    const edgeIds = new Set(snapshot.edges.map((edge) => edge.id))
    for (const id of [...this.flow.edges.keys()]) if (!edgeIds.has(id)) this.removeEdge(id)
    for (const data of snapshot.edges) if (!this.flow.edges.has(data.id)) this.addEdge(data)
    this.applying = false
  }

  restore() {
    const snapshot = this.snapshot()
    this.read()
    this.apply(snapshot)
    this.place()
    this.element.toggleAttribute("data-locked", this.locked)
    this.status(this.synced ? "synced" : this.element.dataset.status)
  }

  // Nodes and edges

  createNode(data) {
    const element = this.templateTarget.content.querySelector("[data-id]").cloneNode(true)
    element.dataset.id = data.id
    element.dataset.type = ["input", "output"].includes(data.type) ? data.type : "default"
    if (element.dataset.type === "input") element.querySelector('[data-handle="target"]').remove()
    if (element.dataset.type === "output") element.querySelector('[data-handle="source"]').remove()
    element.querySelector("[data-label]").textContent = data.label
    element.dataset.x = data.x
    element.dataset.y = data.y
    this.nodesTarget.append(element)
    return this.adoptNode(element)
  }

  removeNode(id) {
    const node = this.flow.nodes.get(id)
    if (!node) return
    this.wired.get(node.element)?.()
    node.element.remove()
    this.flow.nodes.delete(id)
    for (const edge of [...this.flow.edges.values()]) if (edge.source === id || edge.target === id) this.removeEdge(edge.id)
  }

  addEdge(data) {
    if (!this.flow.nodes.has(data.source) || !this.flow.nodes.has(data.target)) return
    const element = this.templateTarget.content.querySelector("g").cloneNode(true)
    element.dataset.id = data.id
    element.dataset.source = data.source
    element.dataset.target = data.target
    element.toggleAttribute("data-animated", Boolean(data.animated))
    element.setAttribute("aria-label", `Edge from ${this.flow.nodes.get(data.source).label} to ${this.flow.nodes.get(data.target).label}`)
    this.edgesTarget.append(element)
    if (data.label) {
      const label = this.templateTarget.content.querySelector("[data-edge-label]").cloneNode(true)
      label.dataset.edgeLabel = data.id
      label.textContent = data.label
      this.viewportTarget.querySelector("[data-labels]").append(label)
    }
    const edge = { ...data, label: data.label ?? null, element }
    this.flow.edges.set(edge.id, edge)
    this.drawEdge(edge)
  }

  removeEdge(id) {
    this.flow.edges.get(id)?.element.remove()
    this.labelFor(id)?.remove()
    this.flow.edges.delete(id)
  }

  placeNode(node) {
    node.element.style.left = `${node.x}px`
    node.element.style.top = `${node.y}px`
    node.element.dataset.x = node.x
    node.element.dataset.y = node.y
    for (const edge of this.flow.edges.values()) if (edge.source === node.id || edge.target === node.id) this.drawEdge(edge)
    this.share()
  }

  // The original's default bezier, from the source's bottom to the target's top.
  curve(sx, sy, tx, ty) {
    const distance = ty - sy
    const offset = distance >= 0 ? distance / 2 : 0.25 * 25 * Math.sqrt(-distance)
    const c1 = sy + offset
    const c2 = ty - offset
    return { d: `M${sx},${sy} C${sx},${c1} ${tx},${c2} ${tx},${ty}`, x: (sx + tx) / 2, y: sy * 0.125 + c1 * 0.375 + c2 * 0.375 + ty * 0.125 }
  }

  drawEdge(edge) {
    const source = this.flow.nodes.get(edge.source)
    const target = this.flow.nodes.get(edge.target)
    const { d, x, y } = this.curve(source.x + source.width / 2, source.y + source.height, target.x + target.width / 2, target.y)
    for (const path of edge.element.querySelectorAll("path")) path.setAttribute("d", d)
    const label = this.labelFor(edge.id)
    if (label) Object.assign(label.style, { left: `${x}px`, top: `${y}px` })
  }

  select(item) {
    this.element.querySelectorAll("[data-selected]").forEach((element) => element.removeAttribute("data-selected"))
    this.selected = item
    item?.element.setAttribute("data-selected", "")
  }

  // Pointer input

  wirePane() {
    const pane = this.paneTarget
    let start = null
    useDrag(this, pane, {
      onMove: (offset) => {
        pane.style.translate = ""
        start ??= { ...this.view }
        this.moved = true
        this.view = { ...this.view, x: start.x + offset.x, y: start.y + offset.y }
        this.place()
      },
      onEnd: () => {
        start = null
        this.settle(pane)
        return true
      },
    })
    pane.addEventListener("pointerdown", (event) => {
      const edge = event.target.closest("g[data-id]")
      if (edge && !this.locked) edge.focus({ preventScroll: true })
      else this.select(null)
    })
    this.element.addEventListener("focusin", (event) => {
      if (this.locked) return
      const element = event.target.closest("[data-id]")
      if (!element || !this.element.contains(element)) return
      const kind = element.matches("g") ? "edge" : "node"
      this.select({ kind, id: element.dataset.id, element })
    })
    this.wheeled = (event) => {
      event.preventDefault()
      const rect = pane.getBoundingClientRect()
      const delta = -event.deltaY * (event.deltaMode === 1 ? 0.05 : event.deltaMode ? 1 : 0.002)
      this.zoomAt(2 ** delta, event.clientX - rect.left, event.clientY - rect.top)
    }
    pane.addEventListener("wheel", this.wheeled, { passive: false })
  }

  wireNode(node) {
    if (this.wired.has(node.element)) return
    const element = node.element
    let start = null
    const stop = useDrag(this, element, {
      onMove: (offset) => {
        element.style.translate = ""
        if (this.locked) return
        const current = this.flow.nodes.get(element.dataset.id)
        start ??= { x: current.x, y: current.y }
        current.x = start.x + offset.x / this.view.zoom
        current.y = start.y + offset.y / this.view.zoom
        this.placeNode(current)
      },
      onEnd: () => {
        if (start) this.commit()
        start = null
        this.settle(element)
        return true
      },
    })
    element.addEventListener("pointerdown", (event) => event.stopPropagation())
    for (const handle of element.querySelectorAll("[data-handle]")) this.wireHandle(handle)
    this.wired.set(element, stop)
  }

  // Drag from a handle to the nearest handle of the other kind on another node.
  wireHandle(handle) {
    const line = this.edgesTarget.querySelector("[data-connection]")
    let from = null
    handle.addEventListener("pointerdown", (event) => {
      event.stopPropagation()
      if (this.locked || event.button !== 0) return
      event.preventDefault()
      try { handle.setPointerCapture(event.pointerId) } catch (_error) { /* the pointer is gone */ }
      from = { node: handle.closest("[data-id]").dataset.id, kind: handle.dataset.handle, pointer: event.pointerId }
    })
    handle.addEventListener("pointermove", (event) => {
      if (!from || event.pointerId !== from.pointer) return
      const start = this.handlePoint(from.node, from.kind)
      const end = this.toFlow(event)
      const [s, t] = from.kind === "source" ? [start, end] : [end, start]
      line.setAttribute("d", this.curve(s.x, s.y, t.x, t.y).d)
      line.removeAttribute("hidden")
    })
    const end = (event) => {
      if (!from || event.pointerId !== from.pointer) return
      line.setAttribute("hidden", "")
      const match = this.nearestHandle(event, from)
      if (match) {
        const [source, target] = from.kind === "source" ? [from.node, match] : [match, from.node]
        const taken = [...this.flow.edges.values()].some((edge) => edge.source === source && edge.target === target)
        if (!taken) {
          this.addEdge({ id: `xy-edge__${source}-${target}`, source, target, animated: false, label: null })
          this.commit()
        }
      }
      from = null
    }
    handle.addEventListener("pointerup", end)
    handle.addEventListener("pointercancel", (event) => {
      line.setAttribute("hidden", "")
      if (from && event.pointerId === from.pointer) from = null
    })
  }

  nearestHandle(event, from) {
    const kind = from.kind === "source" ? "target" : "source"
    let best = null
    for (const handle of this.nodesTarget.querySelectorAll(`[data-handle="${kind}"]`)) {
      const node = handle.closest("[data-id]").dataset.id
      if (node === from.node) continue
      const rect = handle.getBoundingClientRect()
      const distance = Math.hypot(rect.left + rect.width / 2 - event.clientX, rect.top + rect.height / 2 - event.clientY)
      if (distance <= CONNECT_RADIUS && (!best || distance < best.distance)) best = { node, distance }
    }
    return best?.node
  }

  handlePoint(id, kind) {
    const node = this.flow.nodes.get(id)
    return { x: node.x + node.width / 2, y: kind === "source" ? node.y + node.height : node.y }
  }

  toFlow(event) {
    const rect = this.paneTarget.getBoundingClientRect()
    return { x: (event.clientX - rect.left - this.view.x) / this.view.zoom, y: (event.clientY - rect.top - this.view.y) / this.view.zoom }
  }

  settle(element) {
    element.style.removeProperty("--motion-drag-x")
    element.style.removeProperty("--motion-drag-y")
    element.style.removeProperty("translate")
  }

  // The view

  zoomAt(factor, x, y) {
    const zoom = clamp(this.view.zoom * factor, MIN_ZOOM, MAX_ZOOM)
    const scale = zoom / this.view.zoom
    this.moved = true
    this.view = { x: x - (x - this.view.x) * scale, y: y - (y - this.view.y) * scale, zoom }
    this.place()
  }

  place() {
    const { x, y, zoom } = this.view
    Object.assign(this.viewportTarget.style, { left: "0px", top: "0px", transform: `translate(${x}px, ${y}px) scale(${zoom})` })
    const pane = this.paneTarget.style
    pane.setProperty("--flow-gap", `${GAP * zoom}px`)
    pane.setProperty("--flow-zoom", zoom)
    pane.setProperty("--flow-x", `${x}px`)
    pane.setProperty("--flow-y", `${y}px`)
  }

  // Saving and sharing

  commit() {
    this.dispatch("change", { detail: this.snapshot() })
    this.share()
  }

  share() {
    if (this.away && this.synced && !this.applying) this.changedAway = true
    if (!this.joined || !this.synced || this.applying || this.pending) return
    this.pending = setTimeout(() => {
      this.pending = null
      this.broadcast("sync", this.snapshot())
    }, BROADCAST_MS)
  }

  status(name, message) {
    this.element.dataset.status = name
    this.overlayTarget.hidden = name === "synced"
    const text = this.overlayTarget.querySelector("[data-status]")
    text.dataset.status = name
    if (name === "error") text.textContent = message || "Failed to sync flow"
  }

  markSynced() {
    clearTimeout(this.initialSync)
    if (this.synced) return
    this.synced = true
    this.status("synced")
    requestAnimationFrame(() => this.moved || this.fit())
  }

  failed(message) {
    clearTimeout(this.initialSync)
    if (!this.synced) this.status("error", message)
  }

  // Supabase Realtime over the Phoenix websocket (protocol 1.0.0)

  join() {
    const base = this.urlValue.replace(/^http/, "ws").replace(/\/+$/, "")
    this.topic = `realtime:${this.channelValue}`
    this.ref = 1
    this.heartbeatRef = null
    const socket = (this.socket = new WebSocket(`${base}/realtime/v1/websocket?apikey=${encodeURIComponent(this.keyValue)}&vsn=1.0.0`))
    socket.onopen = () => {
      this.send(this.topic, "phx_join", {
        config: { broadcast: { self: false, ack: false }, presence: { key: "" }, private: false },
        access_token: this.keyValue,
      }, "1")
      clearInterval(this.heartbeat)
      this.heartbeat = setInterval(() => this.beat(), HEARTBEAT_MS)
    }
    socket.onmessage = (message) => this.receive(JSON.parse(message.data))
    socket.onerror = () => this.failed()
    socket.onclose = () => {
      this.joined = false
      this.failed()
      this.reconnect()
    }
  }

  // A heartbeat; one still unanswered when the next is due means the
  // socket has gone quiet, so it is closed and opened again.
  beat() {
    if (this.heartbeatRef) {
      this.heartbeatRef = null
      this.socket?.close()
      return
    }
    this.heartbeatRef = String(++this.ref)
    this.send("phoenix", "heartbeat", {}, this.heartbeatRef)
  }

  // Opens the socket again after the next wait, keeping the controller's
  // diagram; a socket that joins resets the count.
  reconnect() {
    clearInterval(this.heartbeat)
    clearTimeout(this.retry)
    const old = this.socket
    if (old) {
      old.onclose = old.onerror = old.onmessage = old.onopen = null
      if (old.readyState === WebSocket.CONNECTING || old.readyState === WebSocket.OPEN) old.close()
    }
    this.socket = null
    this.away = true
    const wait = RECONNECT_MS[Math.min(this.tries || 0, RECONNECT_MS.length - 1)]
    this.tries = (this.tries || 0) + 1
    this.retry = setTimeout(() => {
      if (this.element.isConnected) this.join()
    }, wait)
  }

  leave() {
    clearTimeout(this.initialSync)
    clearTimeout(this.pending)
    clearTimeout(this.retry)
    this.away = false
    clearInterval(this.heartbeat)
    if (!this.socket) return
    this.socket.onclose = this.socket.onerror = this.socket.onmessage = null
    this.socket.close()
    this.socket = null
    this.joined = false
  }

  receive({ topic, event, payload, ref }) {
    if (topic === "phoenix" && ref === this.heartbeatRef) this.heartbeatRef = null
    if (topic !== this.topic) return
    if (event === "phx_reply" && ref === "1") {
      if (payload.status !== "ok") return this.failed(payload.response?.reason)
      this.joined = true
      this.tries = 0
      this.away = false
      if (this.synced && this.changedAway) {
        this.changedAway = false
        this.broadcast("sync", this.snapshot())
        return
      }
      this.broadcast("request", {})
      if (!this.synced) this.initialSync = setTimeout(() => this.markSynced(), INITIAL_SYNC_MS)
    } else if (event === "broadcast") {
      if (payload.event === "request" && this.synced) this.broadcast("sync", this.snapshot())
      if (payload.event === "sync") {
        this.apply(payload.payload)
        this.markSynced()
      }
    } else if (event === "phx_error" || event === "phx_close") {
      this.failed()
      // The channel went away under an open socket: start again.
      if (this.joined) {
        this.joined = false
        this.reconnect()
      }
    }
  }

  broadcast(event, payload) {
    this.send(this.topic, "broadcast", { type: "broadcast", event, payload }, String(++this.ref))
  }

  send(topic, event, payload, ref = String(++this.ref)) {
    if (this.socket?.readyState !== WebSocket.OPEN) return
    this.socket.send(JSON.stringify({ topic, event, payload, ref, join_ref: topic === this.topic ? "1" : undefined }))
  }
}
