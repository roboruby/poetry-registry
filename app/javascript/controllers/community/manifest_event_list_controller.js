// The event list. Carousel: slides one, two or three compact cards to a
// view (whatever the slide's width says), with dots and arrows that stop
// at the last full view. Fullwidth: a pin per event on mapcn_map's MapLibre
// map, kept in step with the rows; hovering or focusing a row lifts its
// pin, a pin scrolls its row into the middle of the list, and the Filters
// panel holds a draft of checked options until "Show N events" applies it.
// Every pick dispatches community--manifest-event-list:select ({ index }).
// The rows, cards and counts are server-rendered; the pins come from
// <template>s.
//
// Adapted from manifest's event-list (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"
import { whenMap } from "controllers/community/mapcn_map_controller"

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
  static targets = ["viewport", "track", "slide", "dot", "previous", "next",
    "pin", "row", "list", "count", "empty", "filterButton", "appliedBadge",
    "backdrop", "panel", "draftBadge", "checkbox", "applyLabel", "resetAll"]
  static values = { variant: String }

  connect() {
    this.current = 0
    this.selected = null
    this.applied = {}
    this.drafted = {}
    this.pins = new Map()
    const connection = (this.connection = {})
    if (this.variantValue === "carousel") {
      this.resizer = new ResizeObserver(() => this.#slide())
      if (this.hasViewportTarget) this.resizer.observe(this.viewportTarget)
      this.#slide()
    }
    if (this.variantValue !== "fullwidth") return
    this.#reflect()
    const mapRoot = this.element.querySelector("[data-slot='mapcn-map']")
    if (!mapRoot) return
    whenMap(mapRoot)
      .then(({ map, maplibregl }) => {
        if (connection.cancelled) return
        this.map = map
        this.navigation = new maplibregl.NavigationControl({ showCompass: false })
        map.addControl(this.navigation, "top-left")
        this.pinTargets.forEach((template) => {
          const element = template.content.firstElementChild.cloneNode(true)
          const marker = new maplibregl.Marker({ element, anchor: "bottom" })
            .setLngLat([Number(template.dataset.lng), Number(template.dataset.lat)])
            .addTo(map)
          this.pins.set(Number(template.dataset.index), { marker, element })
        })
        this.#reflect()
      })
      .catch(() => {})
  }

  disconnect() {
    this.connection.cancelled = true
    this.resizer?.disconnect()
    this.pins.forEach(({ marker }) => marker.remove())
    this.pins.clear()
    if (this.map && this.navigation) this.map.removeControl(this.navigation)
    this.map = null
  }

  // A Turbo morph puts the server's markup back; lay the slide, selection and filters over it again.
  reapply(event) {
    if (event.target !== this.element) return
    if (this.variantValue === "carousel") this.#slide()
    if (this.variantValue === "fullwidth") {
      this.#syncCheckboxes()
      this.#reflect()
    }
  }

  // Carousel.
  previous() {
    this.current = Math.max(0, this.current - 1)
    this.#slide()
  }

  next() {
    this.current += 1
    this.#slide()
  }

  goTo(event) {
    this.current = event.params.index
    this.#slide()
  }

  // Fullwidth: a row pressed (a row with a url goes on to it).
  pick(event) {
    this.#select(event.params.index)
  }

  hover(event) {
    this.selected = event.params.index
    this.#reflect()
  }

  unhover() {
    this.selected = null
    this.#reflect()
  }

  pickPin(event) {
    const index = event.params.index
    this.#select(index)
    this.#centerRow(index)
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
    button.closest("[data-section]").querySelectorAll("label[data-extra='true']").forEach((label) => { label.hidden = showing })
    button.dataset.showing = String(!showing)
    button.textContent = showing ? button.dataset.more : button.dataset.less
  }

  // How many slides one view holds, from the first slide's width.
  #perView() {
    const slide = this.slideTargets[0]
    if (!slide || !this.hasViewportTarget || !slide.offsetWidth) return 1
    return Math.max(1, Math.round(this.viewportTarget.clientWidth / slide.offsetWidth))
  }

  #slide() {
    if (!this.hasTrackTarget) return
    const perView = this.#perView()
    const last = Math.max(0, this.slideTargets.length - perView)
    this.current = Math.min(Math.max(0, this.current), last)
    this.trackTarget.style.transform = `translateX(-${(this.current * 100) / perView}%)`
    this.dotTargets.forEach((dot, index) => {
      const active = index === this.current
      dot.dataset.active = String(active)
      dot.setAttribute("aria-current", String(active))
    })
    if (this.hasPreviousTarget) this.previousTarget.disabled = this.current === 0
    if (this.hasNextTarget) this.nextTarget.disabled = this.current >= last
  }

  #select(index) {
    this.selected = index
    this.#reflect()
    this.dispatch("select", { detail: { index } })
  }

  #centerRow(index) {
    if (!this.hasListTarget) return
    const row = this.rowTargets.find((target) => Number(target.dataset.index) === index)
    if (!row || row.hidden) return
    const list = this.listTarget
    const offset = row.getBoundingClientRect().top - list.getBoundingClientRect().top + list.scrollTop
    list.scrollTo({ top: offset - list.clientHeight / 2 + row.offsetHeight / 2, behavior: reducedMotion() ? "auto" : "smooth" })
  }

  #passes(row, filters) {
    const matches = JSON.parse(row.dataset.matches || "{}")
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
    const shown = this.rowTargets.filter((row) => this.#passes(row, this.drafted)).length
    if (this.hasDraftBadgeTarget) {
      this.draftBadgeTarget.hidden = active === 0
      this.draftBadgeTarget.textContent = String(active)
    }
    if (this.hasApplyLabelTarget) this.applyLabelTarget.textContent = `Show ${shown} events`
    if (this.hasResetAllTarget) this.resetAllTarget.hidden = active === 0
  }

  // One pass over everything the selection and the applied filters decide.
  #reflect() {
    let shown = 0
    this.rowTargets.forEach((row) => {
      const index = Number(row.dataset.index)
      const visible = this.#passes(row, this.applied)
      const selected = index === this.selected
      row.hidden = !visible
      row.dataset.selected = String(selected)
      if (visible) shown += 1
      const entry = this.pins.get(index)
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
