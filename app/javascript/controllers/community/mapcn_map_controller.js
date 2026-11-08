// The base map every mapcn part builds on: it loads MapLibre GL, mounts a
// map in the canvas target, follows the page's light or dark theme with the
// matching style, keeps the viewport in step with its values, and hides the
// loader once the style has loaded.
//
// Parts that draw on the map (markers, popups, routes, layers, controls)
// reach it one of two ways, both resolving to { map, maplibregl }:
//
//   import { whenMap } from "controllers/community/mapcn_map_controller"
//   const { map, maplibregl } = await whenMap(this.element)
//
// or the events this controller dispatches on its root, which bubble:
//   community--mapcn-map:load        once, after the first style has loaded
//   community--mapcn-map:style-load  after every style load (first one and each
//                                    theme swap); sources and layers a part added
//                                    are gone after a swap, so re-add them here
//   community--mapcn-map:move        { viewport: { center, zoom, bearing, pitch } }
//                                    on every move the person makes
//   community--mapcn-map:error       { error } when MapLibre or WebGL is unavailable
//
// Adapted from mapcn's map (MIT, Copyright (c) 2025 Anmoldeep Singh),
// https://github.com/anmolsaini16/mapcn.
import { Controller } from "@hotwired/stimulus"

const MAPCN_MAP_BLANK = {
  version: 8,
  sources: {},
  layers: [{ id: "background", type: "background", paint: { "background-color": "rgba(0, 0, 0, 0)" } }]
}
// On a globe the background covers only the sphere, so a tint gives it an edge in both themes.
const MAPCN_MAP_BLANK_GLOBE = {
  ...MAPCN_MAP_BLANK,
  layers: [{ id: "background", type: "background", paint: { "background-color": "rgba(128, 128, 128, 0.12)" } }]
}

const mapcnMapLibraries = new Map()
const mapcnMapWaiters = new WeakMap()

// One import per library address; a failure is forgotten so the next map retries.
function loadMapLibre(address) {
  if (!mapcnMapLibraries.has(address)) {
    const promise = import(/* @vite-ignore */ address)
      .then((module) => {
        const lib = module.Map ? module : module.default
        if (!lib.getWorkerUrl()) {
          lib.setWorkerUrl(`https://cdn.jsdelivr.net/npm/maplibre-gl@${lib.getVersion()}/dist/maplibre-gl-worker.mjs`)
        }
        return lib
      })
      .catch((error) => {
        mapcnMapLibraries.delete(address)
        throw error
      })
    mapcnMapLibraries.set(address, promise)
  }
  return mapcnMapLibraries.get(address)
}

function waiterFor(root) {
  let waiter = mapcnMapWaiters.get(root)
  if (!waiter) {
    waiter = {}
    waiter.promise = new Promise((resolve, reject) => Object.assign(waiter, { resolve, reject }))
    waiter.promise.catch(() => {})
    mapcnMapWaiters.set(root, waiter)
  }
  return waiter
}

// Resolves to { map, maplibregl } for the map that holds element (or is
// element), once its first style has loaded; rejects if the map cannot load.
export function whenMap(element) {
  const root = element.closest("[data-slot='mapcn-map']")
  if (!root) return Promise.reject(new Error("whenMap: the element is not inside a mapcn_map"))
  return waiterFor(root).promise
}

// Poetry marks a dark page with a .dark class on <html> (data-theme="dark"
// also counts); light is its absence.
function documentTheme() {
  const root = document.documentElement
  return root.classList.contains("dark") || root.dataset.theme === "dark" ? "dark" : "light"
}

export default class extends Controller {
  static targets = ["canvas", "loader", "error"]
  static values = {
    center: { type: Array, default: [0, 0] },
    zoom: Number,
    bearing: Number,
    pitch: Number,
    theme: String,
    lightStyle: String,
    darkStyle: String,
    blank: Boolean,
    projection: String,
    options: Object,
    loading: Boolean,
    library: String,
    stylesheet: String
  }

  connect() {
    this.ready = false
    this.styleLoaded = false
    this.waiter = waiterFor(this.element)
    this.#linkStylesheet()
    this.#reflectLoader()
    this.#watchTheme()

    // A Turbo morph would strip the canvas MapLibre drew; keep it, and let
    // the root's values carry what changed.
    this.keepCanvas = (event) => { if (event.target === this.canvasTarget) event.preventDefault() }
    this.canvasTarget.addEventListener("turbo:before-morph-element", this.keepCanvas)

    const connection = (this.connection = {})
    loadMapLibre(this.libraryValue)
      .then((lib) => {
        if (connection.cancelled) return
        this.#mount(lib)
      })
      .catch((error) => {
        if (!connection.cancelled) this.#fail(error)
      })
  }

  disconnect() {
    this.connection.cancelled = true
    this.canvasTarget.removeEventListener("turbo:before-morph-element", this.keepCanvas)
    this.themeObserver?.disconnect()
    this.mapInstance?.remove()
    this.mapInstance = null
    this.ready = false
    mapcnMapWaiters.delete(this.element)
  }

  // The MapLibre map, or null before it has been created.
  getMap() {
    return this.mapInstance || null
  }

  // Resolves to { map, maplibregl } once the first style has loaded.
  whenReady() {
    return this.waiter.promise
  }

  // True once the map and its current style have loaded.
  isLoaded() {
    return this.ready && this.styleLoaded
  }

  loadingValueChanged() {
    this.#reflectLoader()
  }

  centerValueChanged() { this.#jump() }
  zoomValueChanged() { this.#jump() }
  bearingValueChanged() { this.#jump() }
  pitchValueChanged() { this.#jump() }

  themeValueChanged() { this.#applyTheme() }

  #mount(lib) {
    this.maplibregl = lib
    this.currentStyle = this.#style()
    const map = new lib.Map({
      container: this.canvasTarget,
      style: this.#styleSpec(this.currentStyle),
      renderWorldCopies: false,
      attributionControl: { compact: true },
      ...this.optionsValue,
      ...this.#viewport()
    })
    // No painter means WebGL2 is unavailable.
    if (!map.painter) {
      map.remove()
      this.#fail(new Error("WebGL2 is unavailable"))
      return
    }
    this.mapInstance = map

    map.on("load", () => {
      this.ready = true
      this.#settled()
    })
    map.on("style.load", () => {
      this.styleLoaded = true
      if (this.projectionValue) map.setProjection({ type: this.projectionValue })
      this.#settled()
    })
    map.on("move", () => {
      if (this.jumping) return
      this.dispatch("move", { detail: { viewport: this.#current() } })
    })
  }

  #settled() {
    if (!this.isLoaded()) return
    this.#reflectLoader()
    const detail = { map: this.mapInstance, maplibregl: this.maplibregl }
    if (!this.announced) {
      this.announced = true
      this.waiter.resolve(detail)
      this.dispatch("load", { detail })
    }
    this.dispatch("style-load", { detail })
  }

  #fail(error) {
    this.waiter.reject(error)
    if (this.hasLoaderTarget) this.loaderTarget.hidden = true
    if (this.hasErrorTarget) this.errorTarget.hidden = false
    this.dispatch("error", { detail: { error } })
  }

  #reflectLoader() {
    if (!this.hasLoaderTarget) return
    this.loaderTarget.hidden = this.isLoaded() && !this.loadingValue
  }

  #linkStylesheet() {
    const href = this.stylesheetValue
    if (!href || document.querySelector(`link[rel="stylesheet"][href="${CSS.escape(href)}"]`)) return
    const link = document.createElement("link")
    link.rel = "stylesheet"
    link.href = href
    document.head.append(link)
  }

  // The theme the map follows: the theme value, else the page's class. The
  // system preference is not consulted, so a light page on a dark OS keeps a
  // light map, as Poetry's own components do.
  #theme() {
    if (this.themeValue === "dark" || this.themeValue === "light") return this.themeValue
    return documentTheme()
  }

  #watchTheme() {
    this.themeObserver = new MutationObserver(() => this.#applyTheme())
    this.themeObserver.observe(document.documentElement, { attributes: true, attributeFilter: ["class", "data-theme"] })
  }

  #style() {
    if (this.blankValue && !this.lightStyleValue && !this.darkStyleValue) return "blank"
    return this.#theme() === "dark" ? this.darkStyleValue : this.lightStyleValue
  }

  #styleSpec(style) {
    if (style === "blank") return this.projectionValue === "globe" ? MAPCN_MAP_BLANK_GLOBE : MAPCN_MAP_BLANK
    return style.trimStart().startsWith("{") ? JSON.parse(style) : style
  }

  #applyTheme() {
    const map = this.mapInstance
    if (!map) return
    const style = this.#style()
    if (style === this.currentStyle) return
    this.currentStyle = style
    this.styleLoaded = false
    // A full reload, so style.load fires every time.
    map.setStyle(this.#styleSpec(style), { diff: false })
  }

  #viewport() {
    return { center: this.centerValue, zoom: this.zoomValue, bearing: this.bearingValue, pitch: this.pitchValue }
  }

  #current() {
    const map = this.mapInstance
    const center = map.getCenter()
    return { center: [center.lng, center.lat], zoom: map.getZoom(), bearing: map.getBearing(), pitch: map.getPitch() }
  }

  // The values are the viewport: when one changes (a morph, or a host
  // writing the attribute) the map jumps there, without echoing a move.
  #jump() {
    const map = this.mapInstance
    if (!map || map.isMoving()) return
    const next = this.#viewport()
    const now = this.#current()
    if (next.center[0] === now.center[0] && next.center[1] === now.center[1] && next.zoom === now.zoom &&
        next.bearing === now.bearing && next.pitch === now.pitch) return
    this.jumping = true
    map.jumpTo(next)
    this.jumping = false
  }
}
