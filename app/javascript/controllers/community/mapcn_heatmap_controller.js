// The heat and point layers of mapcn's heatmap, on the mapcn_map inside
// this element: a GeoJSON source, a heatmap layer weighted by one numeric
// property that fades out past zoom 4.5, and circles sized and coloured by
// that property that fade in as it goes. The layers are added once the map
// has loaded and again after every style load (a theme swap drops them),
// and the five colours are resolved from CSS each time, so theme tokens
// follow the page.
//
// Adapted from mapcn's heatmap (MIT, Copyright (c) 2025 Anmoldeep Singh),
// https://github.com/anmolsaini16/mapcn.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const SOURCE = "community-mapcn-heatmap-source"
const HEAT = "community-mapcn-heatmap-heat"
const POINTS = "community-mapcn-heatmap-points"

export default class extends Controller {
  static values = {
    data: String,
    colors: Array,
    property: { type: String, default: "mag" },
    max: { type: Number, default: 6 }
  }

  connect() {
    this.mapRoot = this.element.querySelector("[data-slot='mapcn-map']")
    if (!this.mapRoot) return
    this.onStyleLoad = () => this.#apply()
    this.onMorph = (event) => { if (event.target === this.element) this.#apply(true) }
    this.mapRoot.addEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    whenMap(this.mapRoot).then(({ map }) => {
      this.map = map
      this.#apply()
    }).catch(() => {})
  }

  disconnect() {
    this.mapRoot?.removeEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
    this.map = null
  }

  dataValueChanged() { this.#apply(true) }
  colorsValueChanged() { this.#apply(true) }
  propertyValueChanged() { this.#apply(true) }
  maxValueChanged() { this.#apply(true) }

  // Adds what is missing; with rebuild, replaces the layers so changed
  // values take effect.
  #apply(rebuild = false) {
    const map = this.map
    if (!map) return
    try {
      if (rebuild) this.#remove(map)
      const data = this.#data()
      if (!map.getSource(SOURCE)) map.addSource(SOURCE, { type: "geojson", data })
      const colors = this.#colors()
      const weight = ["to-number", ["get", this.propertyValue], 0]
      const max = this.maxValue || 6
      if (!map.getLayer(HEAT)) {
        map.addLayer({
          id: HEAT,
          type: "heatmap",
          source: SOURCE,
          maxzoom: 6,
          paint: {
            "heatmap-weight": ["interpolate", ["linear"], weight, 0, 0, max, 0.8],
            "heatmap-intensity": ["interpolate", ["linear"], ["zoom"], 0, 0.55, 6, 1.25],
            "heatmap-color": [
              "interpolate", ["linear"], ["heatmap-density"],
              0, "rgba(0, 0, 0, 0)",
              0.15, colors[0], 0.35, colors[1], 0.55, colors[2], 0.75, colors[3], 1, colors[4]
            ],
            "heatmap-radius": ["interpolate", ["linear"], ["zoom"], 0, 8, 6, 34],
            "heatmap-opacity": ["interpolate", ["linear"], ["zoom"], 4.5, 0.75, 6.5, 0.08]
          }
        })
      }
      if (!map.getLayer(POINTS)) {
        map.addLayer({
          id: POINTS,
          type: "circle",
          source: SOURCE,
          minzoom: 4.5,
          paint: {
            "circle-radius": ["interpolate", ["linear"], weight, max / 6, 3, max, 10],
            "circle-color": [
              "interpolate", ["linear"], weight,
              max / 6, colors[1], max * 2.5 / 6, colors[2], max * 4 / 6, colors[3], max, colors[4]
            ],
            "circle-stroke-width": 1,
            "circle-stroke-color": "rgba(255, 255, 255, 0.8)",
            "circle-opacity": ["interpolate", ["linear"], ["zoom"], 4.5, 0, 6.5, 0.7]
          }
        })
      }
    } catch (error) {
      // The style is between loads; style-load brings us back.
    }
  }

  #remove(map) {
    if (map.getLayer(POINTS)) map.removeLayer(POINTS)
    if (map.getLayer(HEAT)) map.removeLayer(HEAT)
    if (map.getSource(SOURCE)) map.removeSource(SOURCE)
  }

  #data() {
    const data = this.dataValue.trim()
    return data.startsWith("{") ? JSON.parse(data) : data
  }

  // MapLibre reads rgb and hex, not var() or oklch: paint each colour
  // through CSS on this element (so tokens resolve in its theme) and read
  // the pixel back.
  #colors() {
    const values = this.colorsValue.length >= 5 ? this.colorsValue : ["var(--chart-1)", "var(--chart-2)", "var(--chart-3)", "var(--chart-4)", "var(--chart-5)"]
    const probe = document.createElement("span")
    probe.hidden = true
    this.element.append(probe)
    const canvas = document.createElement("canvas")
    canvas.width = canvas.height = 1
    const context = canvas.getContext("2d", { willReadFrequently: true })
    const colors = values.slice(0, 5).map((value) => {
      probe.style.color = ""
      probe.style.color = value
      const computed = getComputedStyle(probe).color
      if (!context) return computed
      context.clearRect(0, 0, 1, 1)
      context.fillStyle = computed
      context.fillRect(0, 0, 1, 1)
      const [r, g, b, a] = context.getImageData(0, 0, 1, 1).data
      return `rgba(${r}, ${g}, ${b}, ${(a / 255).toFixed(3)})`
    })
    probe.remove()
    return colors
  }
}
