// The map carousel: one price marker per place on mapcn_map's MapLibre
// map, kept in step with the cards. Inline, the cards ride a carousel a
// mouse can drag; picking a card or a marker selects that place and
// centres its card. Fullscreen, hovering or focusing a row selects it, a
// marker scrolls its row into the middle of the list, and the Filters
// panel holds a draft of checked options until Show N locations applies it.
// Every pick dispatches community--manifest-map-carousel:select
// ({ index, link }); the expand button dispatches :expand. The cards, the
// list and the counts are server-rendered; the markers come from <template>s.
//
// Adapted from manifest's map-carousel (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

const DRAG_THRESHOLD = 5

function copyFilters(filters) {
  const copy = {}
  Object.entries(filters).forEach(([id, values]) => { copy[id] = new Set(values) })
  return copy
}

function countFilters(filters) {
  return Object.values(filters).reduce((sum, values) => sum + values.size, 0)
}

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["marker", "card", "carousel", "list", "count", "empty", "filterButton", "appliedBadge",
    "backdrop", "panel", "draftBadge", "checkbox", "applyLabel", "resetAll"]
  static values = { mode: String }

  connect() {
    this.selected = null
    this.applied = {}
    this.drafted = {}
    this.markers = new Map()
    this.#reflect()
    const connection = (this.connection = {})
    const mapRoot = this.element.querySelector("[data-slot='mapcn-map']")
    if (!mapRoot) return
    whenMap(mapRoot)
      .then(({ map, maplibregl }) => {
        if (connection.cancelled) return
        this.map = map
        this.navigation = new maplibregl.NavigationControl({ showCompass: false })
        map.addControl(this.navigation, "top-left")
        this.markerTargets.forEach((template) => {
          const element = template.content.firstElementChild.cloneNode(true)
          const marker = new maplibregl.Marker({ element })
            .setLngLat([Number(template.dataset.lng), Number(template.dataset.lat)])
            .addTo(map)
          this.markers.set(Number(template.dataset.index), { marker, element })
        })
        this.#reflect()
      })
      .catch(() => {})
  }

  disconnect() {
    this.connection.cancelled = true
    this.markers.forEach(({ marker }) => marker.remove())
    this.markers.clear()
    if (this.map && this.navigation) this.map.removeControl(this.navigation)
    this.map = null
  }

  // A Turbo morph puts the server's markup back; lay the selection and filters over it again.
  reapply(event) {
    if (event.target !== this.element) return
    this.#syncCheckboxes()
    this.#reflect()
  }

  // Inline: a card, unless the press was a drag.
  pickCard(event) {
    if (this.dragged) {
      this.dragged = false
      return
    }
    const index = event.params.index
    this.#select(index)
    this.#centerCard(index)
    this.#open(event.currentTarget)
  }

  // Fullscreen: a row of the list.
  pick(event) {
    this.#select(event.params.index)
    this.#open(event.currentTarget)
  }

  hover(event) {
    this.selected = event.params.index
    this.#reflect()
  }

  unhover() {
    this.selected = null
    this.#reflect()
  }

  pickMarker(event) {
    const index = event.params.index
    this.#select(index)
    if (this.modeValue === "fullscreen") this.#centerRow(index)
    else this.#centerCard(index)
  }

  expand() {
    this.dispatch("expand")
  }

  // Mouse drag scrolls the carousel at one and a half times the pointer's
  // travel; touch keeps the browser's own scrolling.
  dragStart(event) {
    if (event.pointerType !== "mouse" || event.button !== 0 || !this.hasCarouselTarget) return
    this.drag = { x: event.clientX, scroll: this.carouselTarget.scrollLeft, pointer: event.pointerId }
    this.dragged = false
    this.carouselTarget.dataset.dragging = "true"
  }

  dragMove(event) {
    if (!this.drag || event.pointerId !== this.drag.pointer) return
    const walk = (event.clientX - this.drag.x) * 1.5
    if (!this.dragged && Math.abs(walk) > DRAG_THRESHOLD) {
      this.dragged = true
      try { this.carouselTarget.setPointerCapture(event.pointerId) } catch {}
    }
    if (!this.dragged) return
    event.preventDefault()
    this.carouselTarget.scrollLeft = this.drag.scroll - walk
  }

  dragEnd(event) {
    if (!this.drag || event.pointerId !== this.drag.pointer) return
    try {
      if (this.carouselTarget.hasPointerCapture(event.pointerId)) this.carouselTarget.releasePointerCapture(event.pointerId)
    } catch {}
    this.drag = null
    this.carouselTarget.dataset.dragging = "false"
    // A captured drag sends its click to the carousel, not the card; clear the flag after that click.
    if (this.dragged) setTimeout(() => { this.dragged = false }, 0)
  }

  openFilters() {
    if (!this.hasPanelTarget) return
    this.drafted = copyFilters(this.applied)
    this.#syncCheckboxes()
    this.#setPanel(true)
    this.#reflectDraft()
    this.panelTarget.querySelector("button")?.focus()
  }

  closeFilters() {
    if (!this.hasPanelTarget || this.panelTarget.dataset.open !== "true") return
    this.#setPanel(false)
    if (this.hasFilterButtonTarget) this.filterButtonTarget.focus()
  }

  // A checkbox in the panel changed.
  draft(event) {
    const box = event.target.closest("[data-section-id]")
    if (!box) return
    const id = box.dataset.sectionId
    const values = (this.drafted[id] ||= new Set())
    if (event.detail?.checked) values.add(box.dataset.option)
    else values.delete(box.dataset.option)
    this.#reflectDraft()
  }

  apply() {
    this.applied = copyFilters(this.drafted)
    this.#setPanel(false)
    this.#reflect()
    if (this.hasFilterButtonTarget) this.filterButtonTarget.focus()
  }

  reset() {
    this.drafted = {}
    this.applied = {}
    this.#syncCheckboxes()
    this.#reflectDraft()
    this.#reflect()
  }

  toggleSection(event) {
    const button = event.currentTarget
    const open = button.getAttribute("aria-expanded") !== "true"
    button.setAttribute("aria-expanded", String(open))
    const body = button.nextElementSibling
    body.dataset.open = String(open)
    body.inert = !open
  }

  toggleMore(event) {
    const button = event.currentTarget
    const showing = button.dataset.showing === "true"
    button.closest(".space-y-2").querySelectorAll("label[data-extra='true']").forEach((label) => { label.hidden = showing })
    button.dataset.showing = String(!showing)
    button.textContent = showing ? button.dataset.more : button.dataset.less
  }

  #select(index) {
    this.selected = index
    this.#reflect()
    const card = this.cardTargets.find((target) => Number(target.dataset.index) === index)
    this.dispatch("select", { detail: { index, link: card?.dataset.link || null } })
  }

  #open(card) {
    const link = card.dataset.link
    if (link) window.open(link, "_blank", "noopener,noreferrer")
  }

  #centerCard(index) {
    if (!this.hasCarouselTarget) return
    const card = this.cardTargets.find((target) => Number(target.dataset.index) === index)
    if (!card) return
    const container = this.carouselTarget
    const left = card.offsetLeft - container.offsetWidth / 2 + card.offsetWidth / 2
    container.scrollTo({ left, behavior: reducedMotion() ? "auto" : "smooth" })
  }

  #centerRow(index) {
    if (!this.hasListTarget) return
    const row = this.cardTargets.find((target) => Number(target.dataset.index) === index)
    if (!row || row.hidden) return
    const list = this.listTarget
    const offset = row.getBoundingClientRect().top - list.getBoundingClientRect().top + list.scrollTop
    list.scrollTo({ top: offset - list.clientHeight / 2 + row.offsetHeight / 2, behavior: reducedMotion() ? "auto" : "smooth" })
  }

  #passes(card, filters) {
    if (this.modeValue !== "fullscreen") return true
    const matches = JSON.parse(card.dataset.matches || "{}")
    return Object.entries(filters).every(([id, values]) =>
      values.size === 0 || (matches[id] || []).some((option) => values.has(option)))
  }

  #setPanel(open) {
    this.panelTarget.dataset.open = String(open)
    this.panelTarget.inert = !open
    if (this.hasBackdropTarget) this.backdropTarget.dataset.open = String(open)
  }

  // Each checkbox to the draft, through its own click so Poetry's controller writes every attribute.
  #syncCheckboxes() {
    this.checkboxTargets.forEach((box) => {
      const want = this.drafted[box.dataset.sectionId]?.has(box.dataset.option) || false
      if ((box.getAttribute("aria-checked") === "true") !== want) box.click()
    })
  }

  #reflectDraft() {
    const active = countFilters(this.drafted)
    const shown = this.cardTargets.filter((card) => this.#passes(card, this.drafted)).length
    if (this.hasDraftBadgeTarget) {
      this.draftBadgeTarget.hidden = active === 0
      this.draftBadgeTarget.textContent = String(active)
    }
    if (this.hasApplyLabelTarget) this.applyLabelTarget.textContent = `Show ${shown} locations`
    if (this.hasResetAllTarget) this.resetAllTarget.hidden = active === 0
  }

  // One pass over everything the selection and the applied filters decide.
  #reflect() {
    let shown = 0
    this.cardTargets.forEach((card) => {
      const index = Number(card.dataset.index)
      const visible = this.#passes(card, this.applied)
      const selected = index === this.selected
      card.hidden = !visible
      card.dataset.selected = String(selected)
      card.setAttribute("aria-pressed", String(selected))
      if (visible) shown += 1
      const entry = this.markers.get(index)
      if (entry) {
        entry.element.dataset.selected = String(selected)
        entry.element.setAttribute("aria-pressed", String(selected))
        entry.element.style.display = visible ? "" : "none"
        entry.element.style.zIndex = selected ? "1000" : "1"
      }
    })
    if (this.hasCountTarget) this.countTarget.textContent = `| ${shown}`
    if (this.hasEmptyTarget) this.emptyTarget.hidden = shown > 0
    if (this.hasAppliedBadgeTarget) {
      const active = countFilters(this.applied)
      this.appliedBadgeTarget.hidden = active === 0
      this.appliedBadgeTarget.textContent = String(active)
    }
  }
}
