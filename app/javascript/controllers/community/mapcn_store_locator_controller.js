// The store locator: filters the list as the person types, keeps the list,
// the pins and the popup on one selected store, and flies the map to it.
// The list, the count and the first selection are server-rendered; this
// controller places one MapLibre marker per <template> pin, opens the
// selected store's popup from its <template>, and drives the map controls.
// The map itself is mapcn_map's (community--mapcn-map), reached through
// whenMap.
//
// Adapted from mapcn's store-locator block (MIT, Copyright (c) 2025
// Anmoldeep Singh), https://github.com/anmolsaini16/mapcn.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const FLY_ZOOM = 14

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["query", "count", "item", "empty", "marker", "popup", "compass"]
  static values = { selected: String }

  connect() {
    this.markers = new Map()
    this.mapReady = false
    this.#reflect()
    const connection = (this.connection = {})
    const mapRoot = this.element.querySelector("[data-slot='mapcn-map']")
    if (!mapRoot) return
    whenMap(mapRoot)
      .then(({ map, maplibregl }) => {
        if (connection.cancelled) return
        this.map = map
        this.maplibregl = maplibregl
        this.mapReady = true
        this.#placeMarkers()
        this.rotateCompass = () => this.#rotateCompass()
        map.on("rotate", this.rotateCompass)
        map.on("pitch", this.rotateCompass)
        this.#rotateCompass()
        this.#reflect({ fly: true })
      })
      .catch(() => {})
  }

  disconnect() {
    this.connection.cancelled = true
    this.popup?.remove()
    this.popup = null
    this.markers.forEach(({ marker }) => marker.remove())
    this.markers.clear()
    if (this.map && this.rotateCompass) {
      this.map.off("rotate", this.rotateCompass)
      this.map.off("pitch", this.rotateCompass)
    }
    this.map = null
  }

  // A list row or a pin: select that store and fly to it.
  select({ params: { id } }) {
    if (!id) return
    this.selectedValue = String(id)
    this.#reflect({ fly: true, scroll: true })
  }

  // The popup's close button.
  clear() {
    this.selectedValue = ""
    this.#reflect()
  }

  // The list is on the page twice, in the column and in the phone's
  // sheet: what is typed in one search field is written to the other.
  filter(event) {
    const typed = event?.target
    if (typed) this.queryTargets.forEach((field) => { if (field !== typed) field.value = typed.value })
    this.#reflect()
  }

  zoomIn() { this.map?.zoomTo(this.map.getZoom() + 1, { duration: reducedMotion() ? 0 : 300 }) }
  zoomOut() { this.map?.zoomTo(this.map.getZoom() - 1, { duration: reducedMotion() ? 0 : 300 }) }
  resetBearing() { this.map?.resetNorthPitch({ duration: reducedMotion() ? 0 : 300 }) }

  fullscreen() {
    const container = this.element.querySelector("[data-slot='mapcn-map']")
    if (!container) return
    if (document.fullscreenElement) document.exitFullscreen()
    else container.requestFullscreen?.()
  }

  // A Turbo morph puts the server's list back; lay this controller's state over it again.
  reapply(event) {
    if (event.target !== this.element) return
    this.#reflect()
  }

  #query() {
    return this.hasQueryTarget ? this.queryTarget.value.trim().toLowerCase() : ""
  }

  #matches(element) {
    const query = this.#query()
    return !query || (element.dataset.search || "").includes(query)
  }

  // One synchronous pass over everything the selection and the query decide.
  #reflect({ fly = false, scroll = false } = {}) {
    const selected = this.selectedValue
    const shown = new Set()
    let selectedShown = false
    this.itemTargets.forEach((item) => {
      const visible = this.#matches(item)
      const active = item.dataset.storeId === selected
      item.closest("li").hidden = !visible
      item.dataset.active = String(active)
      item.setAttribute("aria-current", String(active))
      if (visible) shown.add(item.dataset.storeId)
      if (visible && active) {
        selectedShown = true
        if (scroll) item.scrollIntoView({ block: "nearest", behavior: reducedMotion() ? "auto" : "smooth" })
      }
    })
    const count = `${shown.size} ${shown.size === 1 ? "location" : "locations"} near you`
    this.countTargets.forEach((line) => { line.textContent = count })
    this.emptyTargets.forEach((line) => { line.hidden = shown.size > 0 })

    this.markers.forEach(({ element }, id) => {
      element.style.display = this.#matches(this.#itemFor(id)) ? "" : "none"
      element.dataset.active = String(id === selected)
    })

    this.#showPopup(selectedShown ? selected : null)
    if (fly && selectedShown) this.#flyTo(selected)
  }

  #itemFor(id) {
    return this.itemTargets.find((item) => item.dataset.storeId === id) || this.element
  }

  #placeMarkers() {
    this.markerTargets.forEach((template) => {
      const id = template.dataset.storeId
      if (this.markers.has(id)) return
      const element = template.content.firstElementChild.cloneNode(true)
      const marker = new this.maplibregl.Marker({ element })
        .setLngLat([Number(template.dataset.lng), Number(template.dataset.lat)])
        .addTo(this.map)
      this.markers.set(id, { marker, element })
    })
  }

  #showPopup(id) {
    if (!this.mapReady) return
    if (this.popup && this.popupId === id) return
    this.popup?.remove()
    this.popup = null
    this.popupId = null
    const template = id && this.popupTargets.find((target) => target.dataset.storeId === id)
    const markerTemplate = id && this.markerTargets.find((target) => target.dataset.storeId === id)
    if (!template || !markerTemplate) return
    this.popupId = id
    this.popup = new this.maplibregl.Popup({ offset: 26, closeButton: false, closeOnClick: false, focusAfterOpen: false, maxWidth: "none" })
      .setLngLat([Number(markerTemplate.dataset.lng), Number(markerTemplate.dataset.lat)])
      .setDOMContent(template.content.firstElementChild.cloneNode(true))
      .addTo(this.map)
  }

  #flyTo(id) {
    const template = this.markerTargets.find((target) => target.dataset.storeId === id)
    if (!this.map || !template) return
    const center = [Number(template.dataset.lng), Number(template.dataset.lat)]
    if (reducedMotion()) this.map.jumpTo({ center, zoom: FLY_ZOOM })
    else this.map.flyTo({ center, zoom: FLY_ZOOM, duration: 800 })
  }

  #rotateCompass() {
    if (!this.map || !this.hasCompassTarget) return
    this.compassTarget.style.transform = `rotateX(${this.map.getPitch()}deg) rotateZ(${-this.map.getBearing()}deg)`
  }
}
