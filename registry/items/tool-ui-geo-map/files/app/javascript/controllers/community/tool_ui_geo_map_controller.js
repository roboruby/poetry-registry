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
// A route, as the original's: its tooltip sits at the middle of its line,
// shown while the pointer is over the line (or always), and a click on
// the line opens its popup there and dispatches
// community--tool-ui-geo-map:route-click with the route's id and index.
// With clustering, markers that sit close together at the map's zoom
// give way to one numbered cluster, gathered as the original gathers
// them: greedily, each zoom's clusters from the zoom above's, in its
// units (a radius out of a 512-unit tile, its zoom scale); a click on one
// zooms in to where it parts.
//
// Adapted from tool-ui's geo-map (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
// https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const ROUTE = "community-tool-ui-geo-map-route-"

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["marker", "route", "cluster", "zoomIn", "zoomOut"]
  static values = { bounds: Array, padding: Number, maxZoom: Number, routes: Array, clustering: Object }
  static events = ["marker-click", "route-click"]

  connect() {
    this.placed = new Map()
    this.overlays = new Map()
    this.clusters = new Map()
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
          if (event.originalEvent?.target?.closest?.("[data-slot=tool-ui-geo-map-marker], [data-slot=tool-ui-geo-map-route], [data-slot=tool-ui-geo-map-cluster]")) return
          const index = this.#routeAt(event.point)
          if (index === null) this.#open(null)
          else this.#clickRoute(index, event.lngLat)
        }
        this.onMouseMove = (event) => this.#hoverRoute(this.#routeAt(event.point))
        this.onMouseOut = () => this.#hoverRoute(null)
        this.onMoveEnd = () => this.#cluster()
        this.onMoveStart = (event) => {
          if (!event.originalEvent) return
          this.moved = true
          this.handled = true
        }
        map.on("zoom", this.onZoom)
        map.on("click", this.onMapClick)
        map.on("movestart", this.onMoveStart)
        map.on("mousemove", this.onMouseMove)
        map.on("mouseout", this.onMouseOut)
        map.on("moveend", this.onMoveEnd)
        // MapLibre can size its canvas before the card has its width and
        // let the change that follows pass: size it to the box it has now
        // and fit the view to it, and again whenever the box changes.
        this.#resize()
        this.resizeObserver = new ResizeObserver(() => this.#resize())
        this.resizeObserver.observe(this.mapRoot)
        this.#placeMarkers()
        this.#placeOverlays()
        this.#drawRoutes()
        this.#gather()
        this.#cluster()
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
      this.map.off("mousemove", this.onMouseMove)
      this.map.off("mouseout", this.onMouseOut)
      this.map.off("moveend", this.onMoveEnd)
    }
    this.placed?.forEach(({ marker }) => marker.remove())
    this.placed?.clear()
    this.overlays?.forEach(({ marker }) => marker.remove())
    this.overlays?.clear()
    this.clusters?.forEach(({ marker }) => marker.remove())
    this.clusters?.clear()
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
      this.#refocus(marker)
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
    if (marker) this.#refocus(marker)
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
      const openId = this.opened?.matches("[data-slot=tool-ui-geo-map-marker]") ? this.opened.dataset.id : null
      this.placed.forEach(({ marker }) => marker.remove())
      this.placed.clear()
      this.overlays.forEach(({ marker }) => marker.remove())
      this.overlays.clear()
      this.clusters.forEach(({ marker }) => marker.remove())
      this.clusters.clear()
      this.opened = null
      this.#placeMarkers()
      this.#placeOverlays()
      const reopen = openId && this.placed.get(openId)
      if (reopen) this.#open(reopen.element)
      this.#drawRoutes()
      this.#gather()
      this.#cluster()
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
      // With clustering a marker waits for the clusters to say it stands alone.
      if (this.#clustering()) element.hidden = true
      const marker = new this.maplibregl.Marker({ element })
        .setLngLat([Number(template.dataset.lng), Number(template.dataset.lat)])
        .addTo(this.map)
      this.placed.set(id, { marker, element })
    })
  }

  // Each route's tooltip and popup, on one overlay that rests at the
  // middle of the line (by length, as the original measures it) and moves
  // to a click while its popup is open.
  #placeOverlays() {
    this.routeTargets.forEach((template) => {
      const index = Number(template.dataset.index)
      const route = this.routesValue[index]
      if (!route || this.overlays.has(index)) return
      const element = template.content.firstElementChild.cloneNode(true)
      const middle = this.#middle(route.points)
      const marker = new this.maplibregl.Marker({ element }).setLngLat(middle).addTo(this.map)
      this.overlays.set(index, { marker, element, middle })
    })
  }

  // The point halfway along a line. Distance is measured on the projected
  // map, where every zoom scales it alike, so it holds at any zoom.
  #middle(points) {
    const pixels = points.map((point) => this.map.project(point))
    const lengths = pixels.slice(1).map((pixel, index) => Math.hypot(pixel.x - pixels[index].x, pixel.y - pixels[index].y))
    let left = lengths.reduce((sum, length) => sum + length, 0) / 2
    for (let index = 0; index < lengths.length; index++) {
      if (left <= lengths[index] && lengths[index] > 0) {
        const share = left / lengths[index]
        const from = pixels[index]
        const to = pixels[index + 1]
        return this.map.unproject([from.x + (to.x - from.x) * share, from.y + (to.y - from.y) * share])
      }
      left -= lengths[index]
    }
    return points[0]
  }

  // The route whose line is under a point, as its index, or null.
  #routeAt(point) {
    if (!this.map) return null
    const layers = this.routesValue.map((_, index) => `${ROUTE}${index}`).filter((id) => this.map.getLayer(id))
    if (layers.length === 0) return null
    const box = [[point.x - 2, point.y - 2], [point.x + 2, point.y + 2]]
    const [feature] = this.map.queryRenderedFeatures(box, { layers })
    return feature ? Number(feature.layer.id.slice(ROUTE.length)) : null
  }

  #hoverRoute(index) {
    if (index === this.hoveredRoute) return
    if (this.hoveredRoute != null) this.overlays.get(this.hoveredRoute)?.element.removeAttribute("data-hover")
    this.hoveredRoute = index
    if (index != null) this.overlays.get(index)?.element.setAttribute("data-hover", "")
    this.map.getCanvas().style.cursor = index == null ? "" : "pointer"
  }

  // A click on a route's line opens its popup at the click, as the
  // original's path popups do, and tells the page.
  #clickRoute(index, lngLat) {
    const overlay = this.overlays.get(index)
    this.#open(null)
    if (overlay?.element.querySelector("[role=dialog]")) {
      overlay.marker.setLngLat(lngLat)
      this.#open(overlay.element)
    }
    const route = this.routesValue[index]
    this.dispatch("route-click", { detail: { id: route?.id, index } })
  }

  #clustering() {
    return Number(this.clusteringValue?.radius) > 0
  }

  // The original's clusters for every zoom from its max_zoom down: at each
  // zoom a node not yet taken gathers the untaken nodes within the radius
  // (in world units, a radius out of a 512-unit tile at that zoom) into
  // one cluster at their weighted middle when they reach min_points.
  #gather() {
    this.levels = null
    if (!this.#clustering()) return
    const radius = Number(this.clusteringValue.radius)
    const maxZoom = Number(this.clusteringValue.max_zoom)
    const minPoints = Number(this.clusteringValue.min_points)
    let nodes = this.markerTargets.map((template) => {
      const lat = Math.min(Math.max(Number(template.dataset.lat), -85.05112878), 85.05112878)
      const sin = Math.sin((lat * Math.PI) / 180)
      return { x: Number(template.dataset.lng) / 360 + 0.5, y: 0.5 - Math.log((1 + sin) / (1 - sin)) / (4 * Math.PI), count: 1, id: template.dataset.id }
    })
    const levels = new Map([[maxZoom + 1, nodes]])
    let serial = 0
    for (let zoom = maxZoom; zoom >= 0; zoom--) {
      const reach = radius / (512 * 2 ** zoom)
      const taken = new Set()
      const next = []
      nodes.forEach((node) => {
        if (taken.has(node)) return
        taken.add(node)
        const near = nodes.filter((other) => !taken.has(other) && Math.hypot(other.x - node.x, other.y - node.y) <= reach)
        const count = near.reduce((sum, other) => sum + other.count, node.count)
        if (count > node.count && count >= minPoints) {
          let x = node.x * node.count
          let y = node.y * node.count
          near.forEach((other) => {
            taken.add(other)
            x += other.x * other.count
            y += other.y * other.count
          })
          next.push({ x: x / count, y: y / count, count, key: serial++, zoom })
        } else {
          next.push(node)
          if (count > 1) near.forEach((other) => { taken.add(other); next.push(other) })
        }
      })
      levels.set(zoom, next)
      nodes = next
    }
    this.levels = levels
    this.maxClusterZoom = maxZoom
  }

  // Shows the markers that stand alone at the map's zoom (one above it on
  // the original's scale) and a numbered cluster for each group.
  #cluster() {
    if (!this.map || !this.levels) return
    const zoom = Math.min(Math.max(Math.floor(this.map.getZoom() + 1), 0), this.maxClusterZoom + 1)
    const nodes = this.levels.get(zoom) || []
    const alone = new Set(nodes.filter((node) => node.id !== undefined).map((node) => node.id))
    this.placed.forEach(({ element }, id) => {
      const hidden = !alone.has(id)
      if (hidden && this.opened === element) this.#open(null)
      element.hidden = hidden
    })
    const groups = new Map(nodes.filter((node) => node.key !== undefined).map((node) => [node.key, node]))
    this.clusters.forEach(({ marker }, key) => {
      if (groups.has(key)) return
      marker.remove()
      this.clusters.delete(key)
    })
    groups.forEach((node, key) => {
      if (this.clusters.has(key) || !this.hasClusterTarget) return
      const at = [(node.x - 0.5) * 360, (360 * Math.atan(Math.exp(((180 - node.y * 360) * Math.PI) / 180))) / Math.PI - 90]
      const element = this.clusterTarget.content.firstElementChild.cloneNode(true)
      const button = element.querySelector("button")
      button.dataset.size = node.count >= 100 ? "lg" : node.count >= 10 ? "md" : "sm"
      button.setAttribute("aria-label", (button.dataset.label || "").replace("{count}", String(node.count)))
      button.title = button.getAttribute("aria-label")
      element.querySelector("[data-count]").textContent = String(node.count)
      // A cluster made at a zoom parts one zoom in, on the original's
      // scale: the map's zoom of the same number.
      button.addEventListener("click", (event) => {
        event.stopPropagation()
        this.#expandCluster(at, node.zoom)
      })
      const marker = new this.maplibregl.Marker({ element }).setLngLat(at).addTo(this.map)
      this.clusters.set(key, { marker, element })
    })
  }

  // As the original: fly to the zoom at which the cluster parts.
  #expandCluster(at, zoom) {
    const map = this.map
    if (!map) return
    this.handled = true
    map.flyTo({ center: at, zoom: Math.min(zoom, map.getMaxZoom()), animate: !reducedMotion() })
  }

  // One GeoJSON source and line layer per route.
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
      })
    } catch {
      // The style is between loads; style-load brings the routes back.
    }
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

  // Focus goes back to the marker a popup closed from; a route's line is
  // not focusable, so to the map.
  #refocus(marker) {
    const pin = marker.querySelector(":scope > button")
    if (pin) pin.focus()
    else this.map?.getCanvas().focus()
  }

  #open(marker) {
    const previous = this.opened
    if (previous && previous !== marker) {
      this.#reflect(previous, false)
      // A route's overlay goes back to the middle of its line.
      const overlay = this.overlays.get(Number(previous.dataset.index))
      if (overlay?.element === previous) overlay.marker.setLngLat(overlay.middle)
    }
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
    marker.querySelector(":scope > button")?.setAttribute("aria-expanded", String(open))
  }
}
