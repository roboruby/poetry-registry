// The flow island: the original's diagram (React Flow 12, its canvas,
// background and controls) and its useRealtimeFlow hook. Given a document
// grant, the nodes and edges live in two Y.Maps as JSON strings keyed by id,
// as the original stores them, synced through yrby, which saves every update
// in the host's database before it acknowledges it. Without one it is the
// same diagram, local to the page.
//
// Adapted from Supabase UI's realtime-flow-nextjs (Apache-2.0, Copyright 2024
// Supabase): its component and hook, with a yrby document session in place
// of the original's Supabase provider. React Flow (@xyflow/react 12.12.1,
// MIT, Copyright (c) 2019-2025 webkid GmbH) and React 19.3.1 (MIT, Copyright
// (c) Meta Platforms, Inc. and affiliates) load from esm.sh at these pinned
// versions, one copy of React for all three; React Flow's stylesheet from
// jsDelivr. yrby's client (MIT, Copyright (c) 2026 JP Camara) and Yjs come
// from the host's own pins, and only when a grant is given.
//
// Props, from the server:
//   nodes, edges  the diagram, in React Flow's shape: the local diagram, or
//                 the seed of an empty document
//   label         the diagram's accessible name
//   document      { grant, name, channel, refresh }: the document, or absent
//   classes       { overlay, overlay_text }: the syncing overlay's classes
//
// Two departures from the original's hook, both about what a peer receives:
// selection, dragging and measured size stay local (the original writes them
// into the shared JSON, so one person's selection showed for everyone and
// every client rewrote each node when it measured it), and a remote update
// keeps this client's selection and measurements.
//
// Each finished change (a drag that ends, a node or edge added or removed, a
// connection) dispatches community--supabase-realtime-flow-nextjs:change
// from the island with { nodes, edges } in the port's flat shape, for a host
// that saves the diagram itself.
import { createElement as h, useCallback, useEffect, useRef, useState } from "https://esm.sh/react@19.3.1"
import { createRoot } from "https://esm.sh/react-dom@19.3.1/client?deps=react@19.3.1,scheduler@0.28.0"
import {
  ReactFlow, ReactFlowProvider, Background, Controls, applyNodeChanges, applyEdgeChanges, addEdge
} from "https://esm.sh/@xyflow/react@12.12.1?deps=react@19.3.1,react-dom@19.3.1,scheduler@0.28.0&bundle"

const STYLESHEET = "https://cdn.jsdelivr.net/npm/@xyflow/react@12.12.1/dist/style.css"
const CHANGE = "community--supabase-realtime-flow-nextjs:change"
const LOCAL = "local"
const LOCAL_FIELDS = ["selected", "dragging", "measured", "resizing"]
let styled

// React Flow's stylesheet, once per page, in the head (Turbo keeps a
// stylesheet there across visits). The diagram waits for it, so it never
// paints unstyled; a stylesheet that fails to load is not waited for.
function loadStylesheet() {
  return (styled ||= new Promise((resolve) => {
    let link = document.head.querySelector(`link[href="${STYLESHEET}"]`)
    if (link?.sheet) return resolve()
    if (!link) {
      link = document.createElement("link")
      link.rel = "stylesheet"
      link.href = STYLESHEET
      document.head.append(link)
    }
    link.addEventListener("load", resolve, { once: true })
    link.addEventListener("error", resolve, { once: true })
  }))
}

// What peers receive: the node or edge without the fields that are one
// person's view of it.
const shared = (item) => {
  const copy = { ...item }
  for (const field of LOCAL_FIELDS) delete copy[field]
  return JSON.stringify(copy)
}

// The remote state, with this client's selection and measurements kept.
const adopt = (map, current) => {
  const mine = new Map(current.map((item) => [item.id, item]))
  const parsed = []
  map.forEach((value) => {
    try {
      const item = JSON.parse(value)
      const local = mine.get(item.id)
      parsed.push(local ? { ...item, selected: local.selected, measured: local.measured } : item)
    } catch {}
  })
  return parsed
}

// A change worth telling the host: not a selection, a measurement or a node
// still moving under the pointer.
const finished = (change) => !(change.type === "select" || change.type === "dimensions" || (change.type === "position" && change.dragging))

// The diagram in the port's flat shape, as the change event carries it.
const flat = (nodes, edges) => ({
  nodes: nodes.map((node) => ({ id: node.id, type: node.type || "default", label: String(node.data?.label ?? ""), x: node.position.x, y: node.position.y })),
  edges: edges.map((edge) => ({ id: edge.id, source: edge.source, target: edge.target, animated: Boolean(edge.animated), label: edge.label ?? null }))
})

function useRealtimeFlow({ document: grant, initialNodes = [], initialEdges = [] }) {
  const collaborative = Boolean(grant?.grant && grant?.name)
  const [nodes, setNodesState] = useState(collaborative ? [] : initialNodes)
  const [edges, setEdgesState] = useState(collaborative ? [] : initialEdges)
  const [synced, setSynced] = useState(!collaborative)
  const [syncError, setSyncError] = useState(null)
  const docRef = useRef(null)
  const syncedRef = useRef(!collaborative)
  const initialNodesRef = useRef(initialNodes)
  const initialEdgesRef = useRef(initialEdges)

  useEffect(() => {
    if (!collaborative) return
    let lease
    let cancelled = false
    let stop = () => {}

    ;(async () => {
      const [{ DocumentSessionStore }, { cable }] = await Promise.all([import("yrby-client"), import("@hotwired/turbo-rails")])
      const consumer = await cable.getConsumer()
      if (cancelled) return
      lease = DocumentSessionStore.for(consumer).acquire({ grant: grant.grant, name: grant.name, channel: grant.channel, refresh: grant.refresh })
      const doc = lease.session.doc
      const yNodes = doc.getMap("nodes")
      const yEdges = doc.getMap("edges")

      const nodesObserver = (event) => {
        if (event.transaction.origin === LOCAL || !syncedRef.current) return
        setNodesState((current) => adopt(yNodes, current))
      }
      const edgesObserver = (event) => {
        if (event.transaction.origin === LOCAL || !syncedRef.current) return
        setEdgesState((current) => adopt(yEdges, current))
      }
      yNodes.observe(nodesObserver)
      yEdges.observe(edgesObserver)
      stop = () => {
        yNodes.unobserve(nodesObserver)
        yEdges.unobserve(edgesObserver)
      }

      lease.signal.addEventListener("abort", () => {
        if (cancelled) return
        docRef.current = null
        syncedRef.current = false
        setSynced(false)
        setSyncError("The diagram's connection was closed")
      }, { once: true })

      await lease.session.whenSynced
      if (cancelled) return
      // The original seeds an empty document with its initial diagram. Keyed
      // by id, two clients seeding at once write the same entries.
      doc.transact(() => {
        if (yNodes.size === 0) for (const node of initialNodesRef.current) yNodes.set(node.id, shared(node))
        if (yEdges.size === 0) for (const edge of initialEdgesRef.current) yEdges.set(edge.id, shared(edge))
      }, LOCAL)
      docRef.current = doc
      syncedRef.current = true
      setNodesState((current) => adopt(yNodes, current))
      setEdgesState((current) => adopt(yEdges, current))
      setSynced(true)
    })().catch((error) => {
      if (!cancelled) setSyncError(error?.message || "Failed to sync flow")
    })

    return () => {
      cancelled = true
      stop()
      lease?.release() // updates not yet acknowledged keep sending
      docRef.current = null
      syncedRef.current = false
    }
  }, [collaborative, grant?.name, grant?.channel])

  const write = (rootName, changes, updated) => {
    const doc = docRef.current
    if (!doc || !syncedRef.current) return
    const root = doc.getMap(rootName)
    doc.transact(() => {
      for (const change of changes) {
        if (change.type === "remove") root.delete(change.id)
        else if (change.type === "add") root.set(change.item.id, shared(change.item))
        else if (change.type === "select" || change.type === "dimensions") continue
        else {
          const item = updated.find((candidate) => candidate.id === change.id)
          if (item) root.set(item.id, shared(item))
        }
      }
    }, LOCAL)
  }

  const onNodesChange = useCallback((changes) => {
    setNodesState((current) => {
      const updated = applyNodeChanges(changes, current)
      write("nodes", changes, updated)
      return updated
    })
  }, [])

  const onEdgesChange = useCallback((changes) => {
    setEdgesState((current) => {
      const updated = applyEdgeChanges(changes, current)
      write("edges", changes, updated)
      return updated
    })
  }, [])

  const onConnect = useCallback((connection) => {
    setEdgesState((current) => {
      const updated = addEdge(connection, current)
      const added = updated.find((edge) => !current.some((existing) => existing.id === edge.id))
      if (added) write("edges", [{ type: "add", item: added }], updated)
      return updated
    })
  }, [])

  return { nodes, edges, synced, syncError, onNodesChange, onEdgesChange, onConnect }
}

function Overlay({ status, message, classes }) {
  return h("div", { "data-slot": "supabase-realtime-flow-nextjs-overlay", className: classes?.overlay },
    h("span", { "data-status": status, className: classes?.overlay_text }, status === "error" ? message : "Syncing…"))
}

function RealtimeFlow({ props, onInit, onState, onChange }) {
  const { nodes, edges, synced, syncError, onNodesChange, onEdgesChange, onConnect } =
    useRealtimeFlow({ document: props.document, initialNodes: props.nodes, initialEdges: props.edges })
  const pending = useRef(false)

  useEffect(() => onState(syncError ? "closed" : synced ? (props.document ? "synced" : "ready") : "syncing"), [synced, syncError])
  // A finished change is told once the state it produced is rendered.
  useEffect(() => {
    if (!pending.current) return
    pending.current = false
    onChange(flat(nodes, edges))
  }, [nodes, edges])

  const mark = (handler) => handler && ((changes) => {
    if (changes.some(finished)) pending.current = true
    handler(changes)
  })

  return h("div", { style: { position: "absolute", inset: 0 } },
    h(ReactFlow, {
      nodes: synced ? nodes : [],
      edges: synced ? edges : [],
      onNodesChange: synced ? mark(onNodesChange) : undefined,
      onEdgesChange: synced ? mark(onEdgesChange) : undefined,
      onConnect: synced ? (connection) => { pending.current = true; onConnect(connection) } : undefined,
      onInit,
      fitView: true,
      "aria-label": props.label
    }, h(Background), h(Controls)),
    !synced && !syncError && h(Overlay, { status: "syncing", classes: props.classes }),
    !synced && syncError && h(Overlay, { status: "error", message: syncError, classes: props.classes })
  )
}

export function mount(element, props) {
  element.dataset.state = "loading"
  // The shell, still, until the diagram has painted: the island hides the
  // real one as soon as this returns.
  const placeholder = element.parentElement?.querySelector(':scope > [data-slot="island-shell"]')?.cloneNode(true)
  if (placeholder) {
    placeholder.setAttribute("aria-hidden", "true")
    placeholder.setAttribute("inert", "")
    element.append(placeholder)
  }
  const container = document.createElement("div")
  container.style.cssText = "position:absolute;inset:0"
  element.append(container)
  const root = createRoot(container)
  let unmounted = false

  const onInit = () => requestAnimationFrame(() => placeholder?.remove())
  const onState = (state) => { element.dataset.state = state }
  const onChange = (detail) => element.dispatchEvent(new CustomEvent(CHANGE, { bubbles: true, detail }))

  const { input, focus, ...data } = props
  loadStylesheet().then(() => {
    if (unmounted) return
    root.render(h(ReactFlowProvider, null, h(RealtimeFlow, { props: data, onInit, onState, onChange })))
  })

  return {
    // The diagram is the island's state (or the document's): a refresh's
    // new props change nothing, and the grant, re-signed on every render,
    // does not restart the session.
    update() {},
    unmount() {
      unmounted = true
      root.unmount()
      container.remove()
      placeholder?.remove()
    }
  }
}
