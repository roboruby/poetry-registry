// Draws the uptime monitor's map content on a mapcn map: the country shapes
// from a GeoJSON address (a fill, no borders), one status dot per marker
// target at its data-lng and data-lat with a tooltip that opens on hover or
// focus, and the zoom buttons. The dots and tooltips are server-rendered;
// they wait in a hidden holder until the map has loaded, then become
// MapLibre markers and popups.
//
// Adapted from mapcn's uptime-monitor (MIT, Copyright (c) 2025 Anmoldeep Singh),
// https://github.com/anmolsaini16/mapcn.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const SOURCE = "uptime-monitor-countries"
const LAYER = "uptime-monitor-countries-fill"

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["marker"]
  static values = { geojson: String }

  connect() {
    this.markers = []
    this.root = this.element.closest("[data-slot='mapcn-map']")
    const connection = (this.connection = {})
    whenMap(this.element)
      .then(({ map, maplibregl }) => {
        if (connection.cancelled) return
        this.map = map
        this.#mark(maplibregl, map)
        this.#shapes()
        // A theme swap reloads the style and drops the layer; add it again.
        this.styleLoad = () => this.#shapes()
        this.root.addEventListener("community--mapcn-map:style-load", this.styleLoad)
        // The fill follows the theme's muted foreground.
        this.themeObserver = new MutationObserver(() => this.#recolor())
        this.themeObserver.observe(document.documentElement, { attributes: true, attributeFilter: ["class", "data-theme"] })
      })
      .catch(() => {})
  }

  disconnect() {
    this.connection.cancelled = true
    if (this.styleLoad) this.root.removeEventListener("community--mapcn-map:style-load", this.styleLoad)
    this.themeObserver?.disconnect()
    const holder = this.element.firstElementChild
    this.markers.forEach(({ marker, popup, tooltip, element, listeners }) => {
      listeners.forEach(([type, handler]) => element.removeEventListener(type, handler))
      popup.remove()
      marker.remove()
      tooltip.hidden = true
      element.append(tooltip)
      holder?.append(element)
    })
    this.markers = []
  }

  zoomIn() {
    this.map?.zoomTo(this.map.getZoom() + 1, { duration: this.#duration() })
  }

  zoomOut() {
    this.map?.zoomTo(this.map.getZoom() - 1, { duration: this.#duration() })
  }

  #duration() {
    return reducedMotion() ? 0 : 300
  }

  #mark(maplibregl, map) {
    this.markerTargets.forEach((element) => {
      const tooltip = element.querySelector("[data-slot='mapcn-uptime-monitor-tooltip']")
      tooltip.remove()
      tooltip.hidden = false
      const lngLat = [parseFloat(element.dataset.lng), parseFloat(element.dataset.lat)]
      const marker = new maplibregl.Marker({ element }).setLngLat(lngLat).addTo(map)
      const popup = new maplibregl.Popup({ offset: 10, closeButton: false, closeOnClick: true, maxWidth: "none" })
        .setDOMContent(tooltip)
      const open = () => popup.setLngLat(lngLat).addTo(map)
      const close = () => popup.remove()
      const escape = (event) => { if (event.key === "Escape") close() }
      const listeners = [["mouseenter", open], ["mouseleave", close], ["focus", open], ["blur", close], ["keydown", escape]]
      listeners.forEach(([type, handler]) => element.addEventListener(type, handler))
      this.markers.push({ marker, popup, tooltip, element, listeners })
    })
  }

  // The element's text colour as an rgb string MapLibre can always read.
  #color() {
    const canvas = document.createElement("canvas")
    canvas.width = canvas.height = 1
    const context = canvas.getContext("2d")
    context.fillStyle = getComputedStyle(this.element).color
    context.fillRect(0, 0, 1, 1)
    const [r, g, b] = context.getImageData(0, 0, 1, 1).data
    return `rgb(${r}, ${g}, ${b})`
  }

  #recolor() {
    if (this.map?.getLayer(LAYER)) this.map.setPaintProperty(LAYER, "fill-color", this.#color())
  }

  async #shapes() {
    const map = this.map
    if (!map || map.getSource(SOURCE)) return
    try {
      this.countries ||= await fetch(this.geojsonValue).then((response) => response.json())
      if (this.connection.cancelled || map.getSource(SOURCE)) return
      map.addSource(SOURCE, { type: "geojson", data: this.countries })
      map.addLayer({
        id: LAYER,
        type: "fill",
        source: SOURCE,
        paint: { "fill-color": this.#color(), "fill-opacity": 0.3 }
      })
    } catch (error) {
      // The shapes are decoration; the dots still stand without them.
    }
  }
}
