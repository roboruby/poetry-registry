// The event detail: steps the image carousel (wrapping at both ends),
// toggles saved at once, pins the venue's label on mapcn_map's MapLibre
// map, and turns the original's callbacks into events on the root:
// community--manifest-event-detail:share, :save ({ saved }), :get-tickets,
// :follow and :contact. A ResizeObserver keeps the map sized to its box. Everything else is server-rendered.
//
// Adapted from manifest's event-detail (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

export default class extends Controller {
  static targets = ["image", "counter", "save", "marker"]

  connect() {
    this.position = 0
    this.saved = false
    this.#reflect()
    const connection = (this.connection = {})
    const mapRoot = this.element.querySelector("[data-slot='mapcn-map']")
    if (!mapRoot || !this.hasMarkerTarget) return
    whenMap(mapRoot)
      .then(({ map, maplibregl }) => {
        if (connection.cancelled) return
        const template = this.markerTarget
        const element = template.content.firstElementChild.cloneNode(true)
        this.pin = new maplibregl.Marker({ element, anchor: "bottom" })
          .setLngLat([Number(template.dataset.lng), Number(template.dataset.lat)])
          .addTo(map)
        // mapcn-map sizes its canvas once (and on window resize); follow the box itself.
        map.resize()
        this.resizer = new ResizeObserver(() => this.map?.resize())
        this.map = map
        this.resizer.observe(mapRoot)
      })
      .catch(() => {})
  }

  disconnect() {
    this.connection.cancelled = true
    this.pin?.remove()
    this.pin = null
    this.resizer?.disconnect()
    this.resizer = null
    this.map = null
  }

  // A Turbo morph puts the server's markup back; lay the image and saved state over it again.
  reapply(event) {
    if (event.target !== this.element) return
    this.#reflect()
  }

  previous() {
    const count = this.imageTargets.length
    this.position = (this.position - 1 + count) % count
    this.#reflect()
  }

  next() {
    this.position = (this.position + 1) % this.imageTargets.length
    this.#reflect()
  }

  toggleSave() {
    this.saved = !this.saved
    this.#reflect()
    this.dispatch("save", { detail: { saved: this.saved } })
  }

  share() { this.dispatch("share") }
  getTickets() { this.dispatch("get-tickets") }
  follow() { this.dispatch("follow") }
  contact() { this.dispatch("contact") }

  #reflect() {
    this.imageTargets.forEach((image, index) => { image.hidden = index !== this.position })
    if (this.hasCounterTarget) this.counterTarget.textContent = `${this.position + 1} / ${this.imageTargets.length}`
    if (this.hasSaveTarget) {
      const button = this.saveTarget
      button.dataset.saved = String(this.saved)
      button.setAttribute("aria-pressed", String(this.saved))
      button.setAttribute("aria-label", this.saved ? button.dataset.labelSaved : button.dataset.labelUnsaved)
    }
  }
}
