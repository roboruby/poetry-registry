// The geo map's parts on the mapcn_map inside this element: once the map
// has loaded it sizes the map to its box and refits the server's view to
// the real size (as the original fits its bounds, in whole zooms), and does both again
// when the box changes until the person moves the map; it places one
// MapLibre marker per <template>, adds
// the routes as line layers (again after every theme swap) and keeps the
// zoom buttons in step. Clicking a marker, or Enter on it, opens its popup
// (one at a time) and dispatches community--tool-ui-geo-map:marker-click;
// Escape, the close button or a click on the map closes it. Drag, wheel,
// arrow-key and +/- zoom are MapLibre's own.
//
// Adapted from tool-ui's geo-map (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
// https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const ROUTE = "community-tool-ui-geo-map-route-"

function reducedMotion() {
  return window.matchMedia("(prefers-reduced-motion: reduce)").matches
}

export default class extends Controller {
  static targets = ["marker", "zoomIn", "zoomOut"]
  static values = { bounds: Array, padding: Number, maxZoom: Number, routes: Array }
  static events = ["marker-click"]

  connect() {
    this.placed = new Map()
    this.mapRoot = this.element.querySelector("[data-slot='mapcn-map']")
    if (!this.mapRoot) return
    const connection = (this.connection = {})
    this.onStyleLoad = () => this.#drawRoutes()
    this.mapRoot.addEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    whenMap(this.mapRoot)
      .then(({ map, maplibregl }) => {
        if (connection.cancelled) return
        this.map = map
        this.maplibregl = maplibregl
        this.onZoom = () => this.#reflectZoom()
        this.onMapClick = (event) => {
          if (!event.originalEvent?.target?.closest?.("[data-slot=tool-ui-geo-map-marker]")) this.#open(null)
        }
        this.onMoveStart = (event) => {
          if (!event.originalEvent) return
          this.moved = true
          this.handled = true
        }
        map.on("zoom", this.onZoom)
        map.on("click", this.onMapClick)
        map.on("movestart", this.onMoveStart)
        // MapLibre can size its canvas before the card has its width and
        // let the change that follows pass: size it to the box it has now
        // and fit the view to it, and again whenever the box changes.
        this.#resize()
        this.resizeObserver = new ResizeObserver(() => this.#resize())
        this.resizeObserver.observe(this.mapRoot)
        this.#placeMarkers()
        this.#drawRoutes()
        this.#reflectZoom()
      })
      .catch(() => {})
  }

  disconnect() {
    if (this.connection) this.connection.cancelled = true
    this.mapRoot?.removeEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    this.resizeObserver?.disconnect()
    this.resizeObserver = null
    if (this.map) {
      this.map.off("zoom", this.onZoom)
      this.map.off("click", this.onMapClick)
      this.map.off("movestart", this.onMoveStart)
    }
    this.placed?.forEach(({ marker }) => marker.remove())
    this.placed?.clear()
    this.opened = null
    this.map = null
  }

  zoomIn() {
    this.handled = true
    this.map?.zoomIn({ duration: reducedMotion() ? 0 : 250 })
  }

  zoomOut() {
    this.handled = true
    this.map?.zoomOut({ duration: reducedMotion() ? 0 : 250 })
  }

  keydown(event) {
    if (event.key === "Escape" && this.opened) {
      const marker = this.opened
      this.#open(null)
      marker.querySelector("button")?.focus()
    }
  }

  // A press on a marker starts a gesture; a drag that follows is not a click.
  press() {
    this.moved = false
  }

  toggle(event) {
    if (this.moved && event.detail !== 0) {
      this.moved = false
      return
    }
    const marker = event.currentTarget.closest("[data-slot=tool-ui-geo-map-marker]")
    const opening = marker !== this.opened
    this.#open(opening && marker.querySelector("[role=dialog]") ? marker : null)
    this.dispatch("marker-click", { detail: { id: marker.dataset.id, index: Number(marker.dataset.index) } })
  }

  close(event) {
    const marker = this.opened
    this.#open(null)
    marker?.querySelector("button")?.focus()
    event.stopPropagation()
  }

  // A morph puts the server's templates, values and zoom bar back: place
  // the markers again (the open one stays open) and redraw the routes.
  morphed() {
    if (this.morphQueued) return
    this.morphQueued = true
    queueMicrotask(() => {
      this.morphQueued = false
      if (!this.map) return
      const openId = this.opened?.dataset.id
      this.placed.forEach(({ marker }) => marker.remove())
      this.placed.clear()
      this.opened = null
      this.#placeMarkers()
      const reopen = openId && this.placed.get(openId)
      if (reopen) this.#open(reopen.element)
      this.#drawRoutes()
      this.#reflectZoom()
    })
  }

  // The server fitted to a nominal width; fit again to the real one, as
  // the original does: whole zooms, and a whole MapLibre zoom is a whole
  // zoom of the original's (whose is one higher for the same view).
  #fit() {
    const bounds = this.boundsValue
    if (bounds.length !== 4) return
    const [west, south, east, north] = bounds
    const camera = this.map.cameraForBounds([[west, south], [east, north]], { padding: this.paddingValue, maxZoom: this.maxZoomValue })
    if (!camera) return
    const zoom = Math.max(Math.min(Math.floor(camera.zoom), this.maxZoomValue), this.map.getMinZoom())
    this.map.jumpTo({ center: camera.center, zoom })
  }

  // The canvas follows the map's box; while nobody has moved the map and
  // no popup is open, the fitted view is fitted again to the new size.
  #resize() {
    if (!this.map) return
    const { clientWidth: width, clientHeight: height } = this.map.getContainer()
    if (width === this.sizedWidth && height === this.sizedHeight) return
    this.sizedWidth = width
    this.sizedHeight = height
    this.map.resize()
    if (!this.handled && !this.opened) this.#fit()
  }

  #placeMarkers() {
    this.markerTargets.forEach((template) => {
      const id = template.dataset.id
      if (this.placed.has(id)) return
      const element = template.content.firstElementChild.cloneNode(true)
      const marker = new this.maplibregl.Marker({ element })
        .setLngLat([Number(template.dataset.lng), Number(template.dataset.lat)])
        .addTo(this.map)
      this.placed.set(id, { marker, element })
    })
  }

  // One GeoJSON source and line layer per route; a label is the canvas's
  // native hover tip over its line.
  #drawRoutes() {
    const map = this.map
    if (!map) return
    try {
      this.routesValue.forEach((route, index) => {
        const id = `${ROUTE}${index}`
        const data = { type: "Feature", properties: {}, geometry: { type: "LineString", coordinates: route.points } }
        const source = map.getSource(id)
        if (source) source.setData(data)
        else map.addSource(id, { type: "geojson", data })
        if (map.getLayer(id)) map.removeLayer(id)
        const paint = {
          "line-color": this.#color(route.color),
          "line-width": route.weight,
          "line-opacity": route.opacity
        }
        const dash = String(route.dash || "").split(/[\s,]+/).map(Number).filter((n) => n > 0)
        if (dash.length) paint["line-dasharray"] = dash.map((n) => n / route.weight)
        map.addLayer({ id, type: "line", source: id, layout: { "line-cap": "round", "line-join": "round" }, paint })
        if (route.label && !this.#hovers(id)) {
          map.on("mouseenter", id, () => { map.getCanvas().title = route.label })
          map.on("mouseleave", id, () => { map.getCanvas().title = "" })
        }
      })
    } catch {
      // The style is between loads; style-load brings the routes back.
    }
  }

  #hovers(id) {
    this.hovered ||= new Set()
    if (this.hovered.has(id)) return true
    this.hovered.add(id)
    return false
  }

  // MapLibre reads rgb, not var() or oklch: paint the colour through CSS on
  // this element (so tokens resolve in its theme) and read the pixel back.
  #color(value) {
    const probe = document.createElement("span")
    probe.hidden = true
    probe.style.color = value
    this.element.append(probe)
    const computed = getComputedStyle(probe).color
    probe.remove()
    const canvas = document.createElement("canvas")
    canvas.width = canvas.height = 1
    const context = canvas.getContext("2d", { willReadFrequently: true })
    if (!context) return computed
    context.fillStyle = computed
    context.fillRect(0, 0, 1, 1)
    const [r, g, b, a] = context.getImageData(0, 0, 1, 1).data
    return `rgba(${r}, ${g}, ${b}, ${(a / 255).toFixed(3)})`
  }

  #reflectZoom() {
    if (!this.map) return
    const zoom = this.map.getZoom()
    if (this.hasZoomInTarget) this.zoomInTarget.disabled = zoom >= this.map.getMaxZoom()
    if (this.hasZoomOutTarget) this.zoomOutTarget.disabled = zoom <= this.map.getMinZoom()
  }

  #open(marker) {
    const previous = this.opened
    if (previous && previous !== marker) this.#reflect(previous, false)
    this.opened = marker || null
    if (marker) {
      this.#reflect(marker, true)
      this.#panIntoView(marker)
    }
  }

  // As the original's popups pan: move the map so an opened popup sits inside it.
  #panIntoView(marker) {
    const popup = marker.querySelector("[role=dialog]")
    if (!popup || !this.map) return
    const pad = 8
    const box = this.mapRoot.getBoundingClientRect()
    const rect = popup.getBoundingClientRect()
    const dx = Math.min(0, rect.left - box.left - pad) || Math.max(0, rect.right - box.right + pad)
    const dy = Math.min(0, rect.top - box.top - pad) || Math.max(0, rect.bottom - box.bottom + pad)
    if (dx || dy) this.map.panBy([dx, dy], { duration: reducedMotion() ? 0 : 250 })
  }

  #reflect(marker, open) {
    const popup = marker.querySelector("[role=dialog]")
    if (popup) popup.hidden = !open
    marker.toggleAttribute("data-open", open)
    marker.querySelector("button")?.setAttribute("aria-expanded", String(open))
  }
}
