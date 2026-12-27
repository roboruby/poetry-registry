// A world choropleth on a mapcn_map: fetches the countries' GeoJSON once
// per address, joins the values onto it by the key property, adds a fill
// and an outline layer, and shows the tooltip over a country that has a
// value. WebGL paint cannot read CSS variables, so the theme colours are
// resolved to rgba here and resolved again when the page's .dark class
// changes.
//
// Adapted from mapcn's choropleth (MIT, Copyright (c) 2025 Anmoldeep Singh),
// https://github.com/anmolsaini16/mapcn.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const mapcnChoroplethData = new Map()

// One fetch per GeoJSON address; a failure is forgotten so the next map retries.
function loadGeojson(address) {
  if (!mapcnChoroplethData.has(address)) {
    const promise = fetch(address)
      .then((response) => {
        if (!response.ok) throw new Error(`GeoJSON ${response.status}`)
        return response.json()
      })
      .catch((error) => {
        mapcnChoroplethData.delete(address)
        throw error
      })
    mapcnChoroplethData.set(address, promise)
  }
  return mapcnChoroplethData.get(address)
}

// The tooltip's anchor, the edge of it that sits on the point, 12px off
// it: for each, the shift that puts that edge on the point and the offset
// away from it. A corner takes the offset's diagonal.
const OFFSET = 12
const CORNER = Math.round(OFFSET / Math.SQRT2)
const ANCHORS = {
  top: ["-50%", "0%", 0, OFFSET],
  "top-left": ["0%", "0%", CORNER, CORNER],
  "top-right": ["-100%", "0%", -CORNER, CORNER],
  bottom: ["-50%", "-100%", 0, -OFFSET],
  "bottom-left": ["0%", "-100%", CORNER, -CORNER],
  "bottom-right": ["-100%", "-100%", -CORNER, -CORNER],
  left: ["0%", "-50%", OFFSET, 0],
  right: ["-100%", "-50%", -OFFSET, 0]
}

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["tooltip", "name", "value"]
  static values = {
    id: String,
    geojson: String,
    property: { type: String, default: "NAME_LONG" },
    values: Object,
    stops: Array,
    base: String,
    ramp: Array,
    hover: String
  }

  connect() {
    this.hovered = null
    this.mapRoot = this.element.querySelector("[data-slot='mapcn-map']")
    this.onStyleLoad = () => this.#install()
    this.mapRoot?.addEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    this.themeObserver = new MutationObserver(() => this.#paint())
    this.themeObserver.observe(document.documentElement, { attributes: true, attributeFilter: ["class", "data-theme"] })

    const connection = (this.connection = {})
    if (!this.mapRoot) return
    Promise.all([whenMap(this.mapRoot), loadGeojson(this.geojsonValue)])
      .then(([{ map }, world]) => {
        if (connection.cancelled) return
        this.map = map
        this.world = world
        this.#listen()
        this.#install()
        this.mapRoot.setAttribute("data-community--mapcn-map-loading-value", "false")
      })
      .catch(() => {
        if (!connection.cancelled) this.mapRoot.setAttribute("data-community--mapcn-map-loading-value", "false")
      })
  }

  disconnect() {
    this.connection.cancelled = true
    this.themeObserver?.disconnect()
    this.mapRoot?.removeEventListener("community--mapcn-map:style-load", this.onStyleLoad)
    if (this.map && this.listeners) {
      for (const [type, handler] of this.listeners) this.map.off(type, this.#fillId(), handler)
    }
    this.map = null
  }

  zoomIn() {
    this.map?.zoomTo(this.map.getZoom() + 1, { duration: reducedMotion() ? 0 : 300 })
  }

  zoomOut() {
    this.map?.zoomTo(this.map.getZoom() - 1, { duration: reducedMotion() ? 0 : 300 })
  }

  // A morph or a host rewriting the values recolours in place.
  valuesValueChanged() { this.#refresh() }
  stopsValueChanged() { this.#paint() }
  baseValueChanged() { this.#paint() }
  rampValueChanged() { this.#paint() }
  hoverValueChanged() { this.#paint() }

  #sourceId() { return `${this.idValue}-source` }
  #fillId() { return `${this.idValue}-fill` }
  #lineId() { return `${this.idValue}-line` }

  #collection() {
    const key = this.propertyValue
    return {
      type: "FeatureCollection",
      features: (this.world?.features || []).map((feature) => {
        const name = feature.properties?.[key]
        return { ...feature, properties: { [key]: name, value: Number(this.valuesValue[name]) || 0 } }
      })
    }
  }

  // Sources and layers go after every style load; a blank map loads one.
  #install() {
    const map = this.map
    if (!map || !this.world || map.getSource(this.#sourceId())) return
    map.addSource(this.#sourceId(), { type: "geojson", data: this.#collection(), promoteId: this.propertyValue })
    map.addLayer({ id: this.#fillId(), type: "fill", source: this.#sourceId(), paint: { "fill-opacity": 0.92 } })
    map.addLayer({ id: this.#lineId(), type: "line", source: this.#sourceId(), paint: { "line-width": 0.5 } })
    this.#paint()
  }

  #refresh() {
    const source = this.map?.getSource(this.#sourceId())
    if (!source) return
    this.#leave()
    source.setData(this.#collection())
  }

  #listen() {
    if (this.listeners) return
    this.listeners = [
      ["mousemove", (event) => this.#move(event)],
      ["mouseleave", () => this.#leave()]
    ]
    for (const [type, handler] of this.listeners) this.map.on(type, this.#fillId(), handler)
  }

  #move(event) {
    const feature = event.features?.[0]
    const value = feature?.properties?.value || 0
    // Only countries with a value answer the pointer.
    if (!feature || value <= 0) {
      this.#leave()
      return
    }
    if (this.hovered !== feature.id) {
      this.#setHover(false)
      this.hovered = feature.id
      this.#setHover(true)
      this.nameTarget.textContent = feature.id
      this.valueTarget.textContent = value.toLocaleString()
    }
    this.map.getCanvas().style.cursor = "pointer"
    this.tooltipTarget.hidden = false
    this.#place(event.point)
  }

  // Above the point by default; below it when the map's top edge leaves no
  // room, and to the right or left of it near the side edges, as the
  // original's popup chooses its anchor.
  #place({ x, y }) {
    const tooltip = this.tooltipTarget
    const { offsetWidth: width, offsetHeight: height } = tooltip
    const box = this.map.getContainer()
    const sides = []
    if (y - OFFSET < height) sides.push("top")
    else if (y > box.clientHeight - height) sides.push("bottom")
    if (x < width / 2) sides.push("left")
    else if (x > box.clientWidth - width / 2) sides.push("right")
    const anchor = sides.join("-") || "bottom"
    const [shiftX, shiftY, offsetX, offsetY] = ANCHORS[anchor]
    tooltip.dataset.anchor = anchor
    tooltip.style.transform = `translate(${shiftX}, ${shiftY}) translate(${Math.round(x + offsetX)}px, ${Math.round(y + offsetY)}px)`
  }

  #leave() {
    this.#setHover(false)
    this.hovered = null
    if (this.map) this.map.getCanvas().style.cursor = ""
    if (this.hasTooltipTarget) this.tooltipTarget.hidden = true
  }

  #setHover(on) {
    if (this.hovered == null || !this.map?.getSource(this.#sourceId())) return
    this.map.setFeatureState({ source: this.#sourceId(), id: this.hovered }, { hover: on })
  }

  #paint() {
    const map = this.map
    if (!map?.getLayer(this.#fillId())) return
    const [s0, s1, s2, s3, s4] = this.stopsValue
    const ramp = this.rampValue.map((colour) => this.#resolve(colour))
    const value = ["coalesce", ["get", "value"], 0]
    const ramped = ["interpolate", ["linear"], value, s0, this.#resolve(this.baseValue),
      s1, ramp[0], s2, ramp[1], s3, ramp[2], s4, ramp[3]]
    map.setPaintProperty(this.#fillId(), "fill-color", [
      "case",
      ["all", ["boolean", ["feature-state", "hover"], false], [">", value, 0]],
      this.#resolve(this.hoverValue),
      ramped
    ])
    map.setPaintProperty(this.#lineId(), "line-color", this.#resolve("var(--card)"))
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
