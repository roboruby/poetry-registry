// Draws the analytics card's map content on a mapcn map: the country shapes
// from a GeoJSON address and one bubble per target at its data-lng and
// data-lat. The bubbles are server-rendered spans; they wait in a hidden
// holder until the map has loaded, then become MapLibre markers.
//
// Adapted from mapcn's analytics-card (MIT, Copyright (c) 2025 Anmoldeep Singh),
// https://github.com/anmolsaini16/mapcn.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

export default class extends Controller {
  static targets = ["bubble"]
  static values = { geojson: String }

  connect() {
    this.markers = []
    this.root = this.element.closest("[data-slot='mapcn-map']")
    this.connection = {}
    const connection = this.connection
    whenMap(this.element)
      .then(({ map, maplibregl }) => {
        if (connection.cancelled) return
        this.map = map
        this.#mark(maplibregl, map)
        this.#shapes()
        // A theme swap reloads the style and drops the layer; add it again.
        this.styleLoad = () => this.#shapes()
        this.root.addEventListener("community--mapcn-map:style-load", this.styleLoad)
      })
      .catch(() => {})
  }

  disconnect() {
    this.connection.cancelled = true
    if (this.styleLoad) this.root.removeEventListener("community--mapcn-map:style-load", this.styleLoad)
    this.markers.forEach((marker) => {
      const element = marker.getElement()
      marker.remove()
      this.element.append(element)
    })
    this.markers = []
  }

  #mark(maplibregl, map) {
    this.bubbleTargets.forEach((element) => {
      const lng = parseFloat(element.dataset.lng)
      const lat = parseFloat(element.dataset.lat)
      this.markers.push(new maplibregl.Marker({ element }).setLngLat([lng, lat]).addTo(map))
    })
  }

  // The element's text colour as an rgba string MapLibre can always read.
  #color() {
    const canvas = document.createElement("canvas")
    canvas.width = canvas.height = 1
    const context = canvas.getContext("2d")
    context.fillStyle = getComputedStyle(this.element).color
    context.fillRect(0, 0, 1, 1)
    const [r, g, b] = context.getImageData(0, 0, 1, 1).data
    return `rgb(${r}, ${g}, ${b})`
  }

  async #shapes() {
    const map = this.map
    if (!map || map.getSource("analytics-countries")) return
    try {
      const data = await fetch(this.geojsonValue).then((response) => response.json())
      if (this.connection.cancelled || map.getSource("analytics-countries")) return
      map.addSource("analytics-countries", { type: "geojson", data })
      map.addLayer({
        id: "analytics-countries-fill",
        type: "fill",
        source: "analytics-countries",
        paint: { "fill-color": this.#color(), "fill-opacity": 0.25 }
      })
    } catch (error) {
      // The shapes are decoration; the bubbles still stand without them.
    }
  }
}
