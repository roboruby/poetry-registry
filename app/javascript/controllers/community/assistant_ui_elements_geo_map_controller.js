// The geo map's browser work, on top of mapcn_map's MapLibre map (reached
// through whenMap): one marker per place from its server-rendered
// <template>, one line per route (added again after every style load,
// since a theme swap drops it), the zoom buttons, and the selection. A row
// or marker click (or Enter / Space on a focused marker) moves aria-current
// and data-selected to that place, pans the map there and dispatches
// community--assistant-ui-elements-geo-map:select with { id }. The list, the
// first selection and the framing are the server's.
//
// Adapted from @assistant-ui/elements-geo-map (MIT, Copyright (c) 2026
// AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const PLACE = '[data-slot="assistant-ui-elements-geo-map-place"]'
const ROUTE = "community-assistant-ui-elements-geo-map-route"
const ROUTE_COLOUR = "color-mix(in oklab, var(--foreground) 70%, transparent)"

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["map", "loading", "controls", "marker"]
  static values = { places: Array, routes: Array, selected: String }
  static events = ["select"]

  connect() {
    this.pins = new Map()
    this.active ??= this.selectedValue
    this.mapRoot = this.element.querySelector("[data-slot='mapcn-map']")
    this.onStyleLoad = (event) => {
      this.#adopt(event.detail)
      this.#drawRoutes()
    }
    this.mapRoot?.addEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    this.themeObserver = new MutationObserver(() => this.#paintRoutes())
    this.themeObserver.observe(document.documentElement, { attributes: true, attributeFilter: ["class", "data-theme"] })
    this.#reflect()

    const connection = (this.connection = {})
    if (!this.mapRoot) return
    whenMap(this.mapRoot)
      .then((detail) => {
        if (connection.cancelled) return
        this.#adopt(detail)
        this.loaded = true
        this.#fit()
        this.#collapseAttribution()
        this.#placeMarkers()
        this.#drawRoutes()
        this.#reflect()
      })
      .catch(() => {
        if (connection.cancelled) return
        this.failed = true
        this.#reflect()
      })
  }

  disconnect() {
    this.connection.cancelled = true
    if (this.map && this.onData) this.map.off("data", this.onData)
    this.themeObserver?.disconnect()
    this.mapRoot?.removeEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    this.pins.forEach(({ marker }) => marker.remove())
    this.pins.clear()
    this.map = null
    this.loaded = false
  }

  // The host changed selected_id (a morph or a stream): follow it.
  selectedValueChanged(value, previous) {
    if (previous === undefined || value === previous) return
    this.active = value
    if (this.pins) this.#reflect()
  }

  // A row's button.
  pick(event) {
    const id = event.currentTarget.dataset.placeId
    if (id) this.#select(id)
  }

  zoomIn() { this.map?.zoomIn({ duration: reducedMotion() ? 0 : 250 }) }
  zoomOut() { this.map?.zoomOut({ duration: reducedMotion() ? 0 : 250 }) }

  // A morph puts the server's aria-current and aria-busy back: lay the
  // local selection and the loaded state over them again, once per burst.
  reapply() {
    if (this.reapplying) return
    this.reapplying = true
    queueMicrotask(() => {
      this.reapplying = false
      this.#reflect()
    })
  }

  // The original fits once the map exists: every place and route point,
  // 24 px padding, no animation; one point keeps the server's first view
  // (the original's zoom 13, which is 12 here), none keeps [0, 0] at the
  // original's world view. resize() first, so
  // the fit reads the box's final size.
  #fit() {
    const points = [
      ...this.placesValue.map((place) => [place.lng, place.lat]),
      ...this.routesValue.flatMap((route) => route.coordinates)
    ]
    if (points.length < 2 || !this.map) return
    const lngs = points.map((point) => point[0])
    const lats = points.map((point) => point[1])
    this.map.resize()
    this.map.fitBounds([[Math.min(...lngs), Math.min(...lats)], [Math.max(...lngs), Math.max(...lats)]], { padding: 24, duration: 0 })
  }

  // MapLibre opens its compact attribution once its sources report their
  // credits; the original's map credit is one small corner line, so
  // close it (the (i) button still opens it) the first time it opens.
  #collapseAttribution() {
    const close = () => {
      const attribution = this.map?.getContainer().querySelector(".maplibregl-ctrl-attrib.maplibregl-compact")
      if (!attribution) return false
      attribution.removeAttribute("open")
      attribution.classList.remove("maplibregl-compact-show")
      return true
    }
    if (close()) return
    this.onData = () => {
      if (!close()) return
      this.map?.off("data", this.onData)
      this.onData = null
    }
    this.map.on("data", this.onData)
  }

  #adopt({ map, maplibregl }) {
    this.map = map
    this.maplibregl = maplibregl
  }

  #select(id) {
    this.active = id
    this.#reflect()
    const place = this.placesValue.find((entry) => entry.id === id)
    if (place && this.map) this.map.panTo([place.lng, place.lat], { duration: reducedMotion() ? 0 : 250 })
    this.dispatch("select", { detail: { id } })
  }

  #reflect() {
    this.element.querySelectorAll(PLACE).forEach((row) => {
      const current = row.dataset.placeId === this.active
      if (current && row.getAttribute("aria-current") !== "true") row.setAttribute("aria-current", "true")
      if (!current && row.hasAttribute("aria-current")) row.removeAttribute("aria-current")
    })
    this.pins.forEach(({ element }, id) => {
      const selected = String(id === this.active)
      if (element.dataset.selected !== selected) element.dataset.selected = selected
    })
    const settled = this.loaded || this.failed
    if (this.hasLoadingTarget) this.loadingTarget.hidden = settled
    if (this.hasControlsTarget) this.controlsTarget.hidden = !this.loaded
    if (this.hasMapTarget && settled) this.mapTarget.removeAttribute("aria-busy")
  }

  #placeMarkers() {
    this.markerTargets.forEach((template) => {
      const element = template.content.firstElementChild?.cloneNode(true)
      const id = element?.dataset.placeId
      const place = this.placesValue.find((entry) => entry.id === id)
      if (!element || !place || this.pins.has(id)) return
      element.addEventListener("click", () => this.#select(id))
      element.addEventListener("keydown", (event) => {
        if (event.key !== "Enter" && event.key !== " ") return
        event.preventDefault()
        this.#select(id)
      })
      const marker = new this.maplibregl.Marker({ element, anchor: "center" })
        .setLngLat([place.lng, place.lat])
        .addTo(this.map)
      this.pins.set(id, { marker, element })
    })
  }

  #drawRoutes() {
    const map = this.map
    if (!map) return
    const colour = this.#resolve(ROUTE_COLOUR)
    this.routesValue.forEach((route, index) => {
      const id = `${ROUTE}-${index}`
      if (!map.getSource(id)) {
        map.addSource(id, {
          type: "geojson",
          data: { type: "Feature", properties: { id: route.id }, geometry: { type: "LineString", coordinates: route.coordinates } }
        })
      }
      if (!map.getLayer(id)) {
        map.addLayer({
          id,
          type: "line",
          source: id,
          layout: { "line-join": "round", "line-cap": "round" },
          paint: { "line-color": colour, "line-width": 2 }
        })
      }
    })
  }

  // A light/dark switch that keeps the style (theme: "light" or "dark")
  // still changes the foreground.
  #paintRoutes() {
    const map = this.map
    if (!map) return
    const colour = this.#resolve(ROUTE_COLOUR)
    this.routesValue.forEach((_, index) => {
      const id = `${ROUTE}-${index}`
      if (map.getLayer(id)) map.setPaintProperty(id, "line-color", colour)
    })
  }

  // Any CSS colour (a token, color-mix, oklch) to rgba MapLibre can parse:
  // the computed colour of a probe, drawn on a one-pixel canvas.
  #resolve(colour) {
    const probe = document.createElement("span")
    probe.style.color = colour
    probe.style.display = "none"
    this.element.append(probe)
    const computed = getComputedStyle(probe).color
    probe.remove()
    this.canvas ||= document.createElement("canvas")
    this.canvas.width = this.canvas.height = 1
    const context = this.canvas.getContext("2d", { willReadFrequently: true })
    context.clearRect(0, 0, 1, 1)
    context.fillStyle = "#000"
    context.fillStyle = computed
    context.fillRect(0, 0, 1, 1)
    const [r, g, b, a] = context.getImageData(0, 0, 1, 1).data
    return `rgba(${r}, ${g}, ${b}, ${(a / 255).toFixed(3)})`
  }
}
