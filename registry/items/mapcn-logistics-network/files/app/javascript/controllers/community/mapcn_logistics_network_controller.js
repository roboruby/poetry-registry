// The logistics network's filters and map content. Each filter button
// switches a transport mode, a status or a region off and on; the
// sidebar's figures, the hubs and the route arcs follow at once. The hubs
// are server-rendered buttons that wait in a hidden holder until the map
// has loaded, then become MapLibre markers; the arcs are one line layer,
// a quadratic curve per route, coloured from the legend's swatches so they
// follow the theme's tokens.
//
// Adapted from mapcn's logistics-network (MIT, Copyright (c) 2025 Anmoldeep Singh),
// https://github.com/anmolsaini16/mapcn.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const SOURCE = "mapcn-logistics-network-arcs"
const LAYER = "mapcn-logistics-network-arcs-line"
const CURVATURE = 0.3
const SAMPLES = 64

// mapcn's MapArc: a quadratic Bezier in lng/lat space, bowed to one side.
function arc(from, to) {
  const [x0, y0] = from
  const rawDx = to[0] - x0
  const x2 = rawDx > 180 ? to[0] - 360 : rawDx < -180 ? to[0] + 360 : to[0]
  const y2 = to[1]
  const dx = x2 - x0
  const dy = y2 - y0
  const distance = Math.hypot(dx, dy)
  if (distance === 0) return [from, [x2, y2]]
  const cx = (x0 + x2) / 2 + (-dy / distance) * distance * CURVATURE
  const cy = (y0 + y2) / 2 + (dx / distance) * distance * CURVATURE
  const points = []
  for (let i = 0; i <= SAMPLES; i += 1) {
    const t = i / SAMPLES
    const inv = 1 - t
    points.push([inv * inv * x0 + 2 * inv * t * cx + t * t * x2, inv * inv * y0 + 2 * inv * t * cy + t * t * y2])
  }
  return points
}

// A computed colour as an rgb string MapLibre can always read (oklch is not).
function readable(color) {
  const canvas = document.createElement("canvas")
  canvas.width = canvas.height = 1
  const context = canvas.getContext("2d")
  context.fillStyle = color
  context.fillRect(0, 0, 1, 1)
  const [r, g, b] = context.getImageData(0, 0, 1, 1).data
  return `rgb(${r}, ${g}, ${b})`
}

export default class extends Controller {
  static targets = ["item", "shipments", "rate", "onTimeBar", "delayedBar", "swatch", "hub"]
  static values = { hubs: Array, routes: Array }

  connect() {
    this.hidden = new Set()
    this.markers = []
    this.connection = {}
    const connection = this.connection
    this.reapply = () => this.#reflect()
    this.element.addEventListener("turbo:morph-element", this.reapply)
    const mapRoot = this.element.querySelector("[data-slot='mapcn-map']")
    if (!mapRoot) return
    this.mapRoot = mapRoot
    whenMap(mapRoot)
      .then(({ map, maplibregl }) => {
        if (connection.cancelled) return
        this.map = map
        this.hubTargets.forEach((element) => {
          const lngLat = [parseFloat(element.dataset.lng), parseFloat(element.dataset.lat)]
          this.markers.push({ element, holder: element.parentElement, marker: new maplibregl.Marker({ element }).setLngLat(lngLat).addTo(map) })
        })
        this.#arcs()
        // A theme swap reloads the style and drops the layer; add it again.
        this.styleLoad = () => this.#arcs()
        mapRoot.addEventListener("community--mapcn-map:style-load", this.styleLoad)
        this.#reflect()
      })
      .catch(() => {})
  }

  disconnect() {
    this.connection.cancelled = true
    this.element.removeEventListener("turbo:morph-element", this.reapply)
    if (this.styleLoad) this.mapRoot.removeEventListener("community--mapcn-map:style-load", this.styleLoad)
    this.markers.forEach(({ element, holder, marker }) => {
      marker.remove()
      holder.append(element)
    })
    this.markers = []
    this.map = null
  }

  toggle({ params: { filter } }) {
    if (this.hidden.has(filter)) this.hidden.delete(filter)
    else this.hidden.add(filter)
    this.#reflect()
  }

  zoomIn() { this.map?.zoomIn() }
  zoomOut() { this.map?.zoomOut() }

  #visible() {
    const hubs = this.hubsValue.filter((hub) => !this.hidden.has(hub.region))
    const ids = new Set(hubs.map((hub) => hub.id))
    const routes = this.routesValue.filter((route) =>
      !this.hidden.has(route.mode) && !this.hidden.has(route.status) && ids.has(route.from) && ids.has(route.to))
    return { hubs, ids, routes }
  }

  #reflect() {
    const { ids, routes } = this.#visible()

    this.itemTargets.forEach((item) => {
      const off = this.hidden.has(item.dataset.filter)
      item.classList.toggle("opacity-50", off)
      item.querySelector("[data-slot='sidebar-menu-button']")?.setAttribute("aria-pressed", String(!off))
    })

    const total = routes.reduce((sum, route) => sum + route.shipments, 0)
    const onTime = routes.filter((route) => route.status === "active").reduce((sum, route) => sum + route.shipments, 0)
    const delayed = total - onTime
    if (this.hasShipmentsTarget) this.shipmentsTarget.textContent = total.toLocaleString("en-US")
    if (this.hasRateTarget) this.rateTarget.textContent = `${total ? Math.round((onTime / total) * 100) : 0}%`
    if (this.hasOnTimeBarTarget) {
      this.onTimeBarTarget.style.flexGrow = onTime
      this.onTimeBarTarget.hidden = onTime === 0
    }
    if (this.hasDelayedBarTarget) {
      this.delayedBarTarget.style.flexGrow = delayed
      this.delayedBarTarget.hidden = delayed === 0
    }

    this.markers.forEach(({ element }) => { element.hidden = !ids.has(element.dataset.hub) })
    this.map?.getSource(SOURCE)?.setData(this.#features(routes))
  }

  #colors() {
    const colors = {}
    this.swatchTargets.forEach((swatch) => { colors[swatch.dataset.color] = readable(getComputedStyle(swatch).backgroundColor) })
    return colors
  }

  #features(routes) {
    const colors = this.#colors()
    const hubs = Object.fromEntries(this.hubsValue.map((hub) => [hub.id, hub]))
    return {
      type: "FeatureCollection",
      features: routes.flatMap((route) => {
        const from = hubs[route.from]
        const to = hubs[route.to]
        if (!from || !to) return []
        return [{
          type: "Feature",
          properties: { id: `${route.from}-${route.to}`, color: route.status === "delayed" ? colors.delayed : colors[route.mode] },
          geometry: { type: "LineString", coordinates: arc([from.lng, from.lat], [to.lng, to.lat]) }
        }]
      })
    }
  }

  #arcs() {
    const map = this.map
    if (!map || map.getSource(SOURCE)) return
    map.addSource(SOURCE, { type: "geojson", data: this.#features(this.#visible().routes) })
    map.addLayer({
      id: LAYER,
      type: "line",
      source: SOURCE,
      layout: { "line-join": "round", "line-cap": "round" },
      paint: { "line-color": ["get", "color"], "line-width": 2, "line-opacity": 0.65 }
    })
  }
}
