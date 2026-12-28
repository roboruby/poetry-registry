// Liquid glass select: plays the glass's opening and closing on Poetry's select.
// The server renders Poetry's select finished, under its label: its trigger a translucent pill
// and its list a frosted pane, the look that stays without WebGL2. In a browser with WebGL2 this
// loads the liquid-glass-liquid-glass item's popup (glass_popup.js), marks the trigger as the
// glass's host and makes it the popup's anchor and, each time Poetry's select opens, its content
// the popup's surface, kept as wide as the trigger: the list swells out of the whole button on a
// neck that thins and snaps, the options arrive one after another, and closing plays the same
// motion backwards. Poetry owns the behaviour: the keyboard, typeahead, focus, placement, ARIA
// and the hidden native select that carries the value to a form.
//
// The popup reads the select's state from the content: data-open while open, data-ending-style
// while it closes, which Poetry's presence writes. The popup's content stays shown until the
// glass is back inside the trigger, where Poetry's select hides it once the content's own exit
// has finished: the item's stylesheet gives the closing content a long transition of its own,
// and this finishes it the moment the glass's hold has finished. The trigger and the content are
// found through Poetry's slots and the trigger's aria-controls, since Poetry takes no attributes
// for its trigger and moves the content to the body while it is open. Each option takes its
// place in the queue (--liquid-glass-i). A Turbo morph puts the server's markup back: the glass
// is mounted again.
//
// Ported from glass-select.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: GlassSelect's tempo prop is this controller's
// value, and its useGlassPopup({ matchWidth: true, tempo }) is createGlassPopup's.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const POPUP = "controllers/community/liquid_glass_liquid_glass/glass_popup"
const TRIGGER = '[data-slot="select-trigger"]'
const OPTION = '[data-slot="select-item"]'
// What the popup writes on the content and the trigger, cleared when the glass is mounted again.
const CONTENT_MARKS = ["data-liquid-glass-popup", "data-liquid-glass-skip", "data-liquid-glass-off", "data-liquid-glass-tone"]
const TRIGGER_MARKS = ["data-liquid-glass-host", "data-liquid-glass-anchor", "data-liquid-glass-ready", "data-liquid-glass-tone", "data-liquid-glass-tempo"]

export default class extends Controller {
  static values = {
    // quick or default; empty takes the page's tempo.
    tempo: String
  }

  #glass = null
  #surface = null
  #leaving = false
  #mounting = 0
  #remounting = false

  connect() {
    const scope = scopeOf(this)
    scope.listen(this.element, "turbo:morph-element", () => this.#remount())
    scope.defer(() => this.#unmount())
    this.#mount()
  }

  disconnect() {
    teardown(this)
  }

  /** Poetry's select trigger, the glass's anchor. */
  #trigger() {
    return this.element.querySelector(TRIGGER)
  }

  /** The select's content, through the trigger's aria-controls (Poetry moves it to the body while open). */
  #content(trigger) {
    return document.getElementById(trigger?.getAttribute("aria-controls") || "")
  }

  // A browser without WebGL2 never fetches the popup: Poetry's select keeps its frosted look.
  #mount() {
    if (typeof WebGL2RenderingContext === "undefined") return
    const trigger = this.#trigger()
    const content = this.#content(trigger)
    if (!trigger || !content) return
    this.#scrub(trigger, content)
    const ticket = ++this.#mounting
    import(POPUP)
      .then((popup) => {
        if (ticket !== this.#mounting || !this.element.isConnected) return
        this.#start(popup, trigger, content)
      })
      .catch((error) => console.warn("Liquid glass unavailable", error))
  }

  #start({ createGlassPopup, mountGlassPopupAnchor, mountGlassPopupSurface }, trigger, content) {
    const popup = createGlassPopup({ matchWidth: true, tempo: this.tempoValue || undefined })
    trigger.setAttribute("data-liquid-glass-host", "")
    content.setAttribute("data-liquid-glass-popup", "")
    content.setAttribute("data-liquid-glass-skip", "")
    const rows = Array.from(content.querySelectorAll(OPTION))
    rows.forEach((row, i) => row.style.setProperty("--liquid-glass-i", String(i)))
    const unanchor = mountGlassPopupAnchor(trigger, popup)
    const observer = new MutationObserver(() => this.#follow())
    observer.observe(content, { attributes: true, attributeFilter: ["data-open", "data-ending-style", "hidden"] })
    this.#glass = { popup, trigger, content, rows, mountGlassPopupSurface, unanchor, observer }
    this.#follow()
  }

  // Poetry's state, as the popup reads it: the surface is mounted as the content opens (the
  // original mounts it then), held while the content closes, and taken away once it is hidden.
  #follow() {
    const glass = this.#glass
    if (!glass) return
    const { content } = glass
    if (content.hasAttribute("data-open") && !content.hasAttribute("data-ending-style")) {
      this.#leaving = false
      if (!this.#surface) {
        content.removeAttribute("data-liquid-glass-off")
        this.#surface = glass.mountGlassPopupSurface(content, glass.popup)
      }
    } else if (content.hidden) {
      this.#dropSurface()
    } else if (content.hasAttribute("data-ending-style") && this.#surface && !this.#leaving) {
      this.#leaving = true
      this.#leave(content)
    }
  }

  // The content leaves when the glass's hold has finished (the glass is back inside the trigger),
  // or at once when the hold has no exit to play (reduced motion). Reopened on the way, it stays.
  // Where the glass cannot draw (WebGL2 refused) there is nothing to wait for or to cut short: the
  // fade without the glass is its own exit.
  #leave(content) {
    if (content.hasAttribute("data-liquid-glass-off")) return
    const hold = content.querySelector(":scope > [data-liquid-glass-hold]")
    const done = () => {
      if (!content.hasAttribute("data-ending-style")) return
      for (const animation of content.getAnimations()) animation.finish()
    }
    Promise.all((hold?.getAnimations() ?? []).map((animation) => animation.finished)).then(done, done)
  }

  #dropSurface() {
    this.#surface?.()
    this.#surface = null
    this.#leaving = false
  }

  #unmount() {
    this.#mounting++
    const glass = this.#glass
    if (!glass) return
    this.#glass = null
    glass.observer.disconnect()
    this.#dropSurface()
    glass.unanchor()
    glass.trigger.removeAttribute("data-liquid-glass-host")
    for (const row of glass.rows) row.style.removeProperty("--liquid-glass-i")
    for (const name of CONTENT_MARKS) glass.content.removeAttribute(name)
  }

  // A morph puts the server's markup back (no canvas, no marks): the glass is mounted again,
  // once for the whole burst of morphed elements.
  #remount() {
    if (this.#remounting) return
    this.#remounting = true
    queueMicrotask(() => {
      this.#remounting = false
      if (!this.element.isConnected) return
      this.#unmount()
      this.#mount()
    })
  }

  // A page Turbo restores from its cache keeps what the glass wrote: a blank canvas and the
  // ready mark. They go, so the CSS look shows until the glass draws again.
  #scrub(trigger, content) {
    for (const name of TRIGGER_MARKS) trigger.removeAttribute(name)
    for (const name of CONTENT_MARKS) content.removeAttribute(name)
    trigger.querySelectorAll(":scope > canvas").forEach((canvas) => canvas.remove())
    content
      .querySelectorAll(":scope > canvas, :scope > [data-liquid-glass-hold], :scope > [data-liquid-glass-card-shadow]")
      .forEach((part) => part.remove())
  }
}
