// Draws the analytics map's layers on the mapcn_map it sits in: the country
// shapes from a GeoJSON address (a muted fill, no borders), one marker per
// city from the server-rendered template (each with its own hover and focus
// tooltip), and the zoom buttons.
//
// Adapted from mapcn's analytics-map (MIT, Copyright (c) 2025 Anmoldeep Singh),
// https://github.com/anmolsaini16/mapcn.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const SOURCE = "community-mapcn-analytics-map-countries"
const FILL_LAYER = "community-mapcn-analytics-map-countries-fill"
// mapcn's own monochrome fill, for a browser that cannot resolve the token colour.
const FALLBACK_FILL = { light: "#d4d4d4", dark: "#404040" }

export default class extends Controller {
  static targets = ["markers", "fill"]
  static values = { geojson: String }

  connect() {
    const connection = (this.connection = {})
    this.markerInstances = []
    whenMap(this.element)
      .then(({ map, maplibregl }) => {
        if (connection.cancelled) return
        this.map = map
        this.#addCountries()
        this.#addMarkers(maplibregl)
        // A style reload (a theme swap) drops sources and layers: add them back.
        this.onStyleLoad = () => this.#addCountries()
        this.root = this.element.closest("[data-slot='mapcn-map']")
        this.root.addEventListener("community--mapcn-map:style-load", this.onStyleLoad)
        // The fill follows the page's light or dark scheme.
        this.themeObserver = new MutationObserver(() => this.#paint())
        this.themeObserver.observe(document.documentElement, { attributes: true, attributeFilter: ["class", "data-theme"] })
      })
      .catch(() => {})
  }

  disconnect() {
    this.connection.cancelled = true
    this.themeObserver?.disconnect()
    this.root?.removeEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    this.markerInstances.forEach((marker) => marker.remove())
    this.markerInstances = []
    this.map = null
  }

  zoomIn() {
    this.map?.zoomTo(this.map.getZoom() + 1, { duration: 300 })
  }

  zoomOut() {
    this.map?.zoomTo(this.map.getZoom() - 1, { duration: 300 })
  }

  #addCountries() {
    const map = this.map
    if (!map || !this.geojsonValue) return
    if (!map.getSource(SOURCE)) map.addSource(SOURCE, { type: "geojson", data: this.geojsonValue })
    if (!map.getLayer(FILL_LAYER)) {
      map.addLayer({ id: FILL_LAYER, type: "fill", source: SOURCE, paint: { "fill-color": this.#fillColor() } })
    }
  }

  #paint() {
    if (this.map?.getLayer(FILL_LAYER)) this.map.setPaintProperty(FILL_LAYER, "fill-color", this.#fillColor())
  }

  // The fill target carries the colour as a token mix; a 1px canvas turns
  // whatever the browser computes (oklch, color-mix) into rgba for MapLibre.
  #fillColor() {
    const scheme = document.documentElement.classList.contains("dark") ? "dark" : "light"
    if (!this.hasFillTarget) return FALLBACK_FILL[scheme]
    const computed = getComputedStyle(this.fillTarget).color
    const context = (this.swatch ||= document.createElement("canvas").getContext("2d", { willReadFrequently: true }))
    if (!context || !computed) return FALLBACK_FILL[scheme]
    context.clearRect(0, 0, 1, 1)
    context.fillStyle = FALLBACK_FILL[scheme]
    context.fillStyle = computed
    context.fillRect(0, 0, 1, 1)
    const [r, g, b, a] = context.getImageData(0, 0, 1, 1).data
    return `rgba(${r}, ${g}, ${b}, ${(a / 255).toFixed(3)})`
  }

  #addMarkers(maplibregl) {
    if (!this.hasMarkersTarget || this.markerInstances.length) return
    const elements = this.markersTarget.content.cloneNode(true).querySelectorAll("[data-lng][data-lat]")
    elements.forEach((element) => {
      const label = element.getAttribute("aria-label")
      const marker = new maplibregl.Marker({ element })
        .setLngLat([Number(element.dataset.lng), Number(element.dataset.lat)])
        .addTo(this.map)
      if (label) element.setAttribute("aria-label", label)
      this.markerInstances.push(marker)
    })
  }
}
