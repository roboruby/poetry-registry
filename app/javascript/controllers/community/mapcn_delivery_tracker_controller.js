// The delivery tracker's live part: takes the road route from the route
// value ({ coordinates, duration, distance }) or fetches it from routeUrl
// (OSRM's JSON with GeoJSON geometry), draws it on the mapcn map as the road
// still ahead with the stretch already covered on top, pins the store, the
// door and the courier (at progress along the route), and fills in the
// remaining time and distance. Lines are re-added after every style load, so
// a theme swap keeps them, in the theme's colours.
//
// Adapted from mapcn's delivery-tracker and its MapRoute, RouteProgress and
// RouteMarker (MIT, Copyright (c) 2025 Anmoldeep Singh),
// https://github.com/anmolsaini16/mapcn.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const ROUTE = "mapcn-delivery-tracker-route"
const TRAVELED = "mapcn-delivery-tracker-traveled"

// Equirectangular segment lengths: enough to cut a route at a fraction.
function measure(coordinates) {
  const cumulative = [0]
  let total = 0
  for (let i = 1; i < coordinates.length; i += 1) {
    const [lng1, lat1] = coordinates[i - 1]
    const [lng2, lat2] = coordinates[i]
    const midLat = ((lat1 + lat2) / 2) * (Math.PI / 180)
    total += Math.hypot((lng2 - lng1) * Math.cos(midLat), lat2 - lat1)
    cumulative.push(total)
  }
  return { cumulative, total }
}

// The covered slice of the route and the point where it ends.
function cut(coordinates, fraction) {
  if (coordinates.length < 2) return { traveled: [], point: coordinates[0] || null }
  const { cumulative, total } = measure(coordinates)
  const t = Math.min(1, Math.max(0, Number.isFinite(fraction) ? fraction : 0))
  if (total === 0) return { traveled: [], point: coordinates[0] }
  const target = total * t
  let index = cumulative.findIndex((distance) => distance >= target)
  index = Math.min(Math.max(index - 1, 0), coordinates.length - 2)
  const [lng1, lat1] = coordinates[index]
  const [lng2, lat2] = coordinates[index + 1]
  const segment = cumulative[index + 1] - cumulative[index]
  const ratio = segment === 0 ? 0 : (target - cumulative[index]) / segment
  const point = [lng1 + (lng2 - lng1) * ratio, lat1 + (lat2 - lat1) * ratio]
  const traveled = t <= 0 ? [] : [...coordinates.slice(0, index + 1), point]
  return { traveled, point }
}

function formatDistance(meters) {
  if (meters === undefined) return "--"
  if (meters < 1000) return `${Math.round(meters)} m`
  return `${(meters / 1000).toFixed(1)} km`
}

function formatDuration(seconds) {
  if (seconds === undefined) return "--"
  const minutes = Math.round(seconds / 60)
  if (minutes < 60) return `${minutes} min`
  return `${Math.floor(minutes / 60)}h ${minutes % 60}m`
}

function line(coordinates) {
  return { type: "Feature", properties: {}, geometry: { type: "LineString", coordinates } }
}

export default class extends Controller {
  static targets = ["courier", "pickup", "dropoff", "eta", "duration", "distance"]
  static values = { route: Object, routeUrl: String, progress: Number, pickup: Array, dropoff: Array }

  connect() {
    this.markers = []
    this.route = null
    this.mapRoot = this.element.querySelector("[data-slot='mapcn-map']")
    if (!this.mapRoot) return
    this.onStyleLoad = () => this.#drawLines()
    this.onMorph = () => requestAnimationFrame(() => this.#placeMarkers())
    this.mapRoot.addEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    this.element.addEventListener("turbo:morph-element", this.onMorph)

    const connection = (this.connection = {})
    whenMap(this.mapRoot)
      .then(({ map, maplibregl }) => {
        if (connection.cancelled) return
        this.map = map
        this.maplibregl = maplibregl
        this.#placeMarkers()
        if (this.#givenRoute()) this.#useRoute(this.#givenRoute())
        else this.#fetchRoute(connection)
      })
      .catch(() => {})
  }

  disconnect() {
    if (this.connection) this.connection.cancelled = true
    this.mapRoot?.removeEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    this.markers.forEach((marker) => marker.remove())
    this.markers = []
  }

// A route the server passed in, when it has one with coordinates.
#givenRoute() {
  const route = this.hasRouteValue ? this.routeValue : null
  return Array.isArray(route?.coordinates) && route.coordinates.length > 1 ? route : null
}

#useRoute(route) {
  this.route = { coordinates: route.coordinates, duration: route.duration, distance: route.distance }
  this.#drawLines()
  this.#placeCourier()
  this.mapRoot.setAttribute("data-community--mapcn-map-loading-value", "false")
}

async #fetchRoute(connection) {
    try {
      const response = await fetch(this.routeUrlValue)
      const data = await response.json()
      const route = data?.routes?.[0]
      if (connection.cancelled || !route?.geometry?.coordinates) return
      this.route = { coordinates: route.geometry.coordinates, duration: route.duration, distance: route.distance }
      this.#drawLines()
      this.#placeCourier()
    } catch (error) {
      console.error("Failed to fetch route:", error)
    } finally {
      if (!connection.cancelled) this.mapRoot.setAttribute("data-community--mapcn-map-loading-value", "false")
    }
  }

  // Theme tokens resolved to rgb, since WebGL paint cannot read CSS variables.
  #color(variable) {
    const probe = document.createElement("span")
    probe.style.color = `var(${variable})`
    this.element.append(probe)
    const css = getComputedStyle(probe).color
    probe.remove()
    const context = document.createElement("canvas").getContext("2d")
    if (!context) return css
    context.fillStyle = css
    context.fillRect(0, 0, 1, 1)
    const [r, g, b] = context.getImageData(0, 0, 1, 1).data
    return `rgb(${r}, ${g}, ${b})`
  }

  #drawLines() {
    const map = this.map
    if (!map || !this.route || !map.isStyleLoaded?.()) {
      if (map && this.route) map.once("idle", () => this.#drawLines())
      return
    }
    const { coordinates } = this.route
    const { traveled } = cut(coordinates, this.progressValue)
    const layers = [
      [ROUTE, coordinates, { color: this.#color("--muted-foreground"), width: 5.2, opacity: 0.5 }],
      [TRAVELED, traveled.length < 2 ? [] : traveled, { color: this.#color("--chart-2"), width: 6, opacity: 0.95 }]
    ]
    for (const [id, data, paint] of layers) {
      const source = map.getSource(id)
      if (source) source.setData(line(data))
      else map.addSource(id, { type: "geojson", data: line(data) })
      if (!map.getLayer(id)) {
        map.addLayer({
          id, type: "line", source: id,
          layout: { "line-join": "round", "line-cap": "round" },
          paint: { "line-color": paint.color, "line-width": paint.width, "line-opacity": paint.opacity }
        })
      } else {
        map.setPaintProperty(id, "line-color", paint.color)
      }
    }
  }

  // Store, door and (once the route is known) the courier, as MapLibre markers
  // around the server-rendered elements. After a morph Turbo renders fresh
  // copies of them, so the markers are rebuilt around those.
  #placeMarkers() {
    if (!this.map) return
    this.markers.forEach((marker) => marker.remove())
    this.markers = []
    const courier = this.route && cut(this.route.coordinates, this.progressValue).point
    const pins = [
      [this.hasCourierTarget && this.courierTarget, courier],
      [this.hasPickupTarget && this.pickupTarget, this.pickupValue],
      [this.hasDropoffTarget && this.dropoffTarget, this.dropoffValue]
    ]
    for (const [element, at] of pins) {
      if (!element || !at || at.length !== 2) continue
      element.hidden = false
      this.markers.push(new this.maplibregl.Marker({ element }).setLngLat(at).addTo(this.map))
    }
    if (this.route) this.#fillText()
  }
  
  // The courier joins the pins once the route says where it is.
  #placeCourier() {
    if (!this.hasCourierTarget) return
    const element = this.courierTarget
    const at = cut(this.route.coordinates, this.progressValue).point
    if (!at) return
    element.hidden = false
    this.markers.push(new this.maplibregl.Marker({ element }).setLngLat(at).addTo(this.map))
    this.#fillText()
  }
  
  #fillText() {
    const left = 1 - this.progressValue
    const duration = formatDuration(this.route.duration * left)
    const distance = formatDistance(this.route.distance * left)
    this.durationTargets.forEach((target) => (target.textContent = duration))
    this.distanceTargets.forEach((target) => (target.textContent = distance))
    this.etaTargets.forEach((target) => (target.textContent = duration))
  }
}
