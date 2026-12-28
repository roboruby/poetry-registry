// Liquid glass dropdown menu: plays the glass's opening and closing on Poetry's dropdown menu.
// The server renders Poetry's menu finished: its trigger a translucent pill and its list a
// frosted pane, the look that stays without WebGL2. In a browser with WebGL2 this loads the
// liquid-glass-liquid-glass item's popup (glass_popup.js), makes the trigger the popup's anchor
// and, each time Poetry's menu opens, its content the popup's surface: the list swells out of the
// button on a neck that thins and snaps (with over, the button itself unfolds into the menu), and
// closing plays the same motion backwards. A key opens and closes it at once, as the original
// does. Poetry owns the behaviour: the keyboard, typeahead, focus, placement and ARIA.
//
// The popup reads the menu's state from the content: data-open while open, data-ending-style
// while it closes, which Poetry's presence writes. The popup's content stays shown until the
// glass is back inside the trigger, where Poetry's menu hides it once the content's own exit has
// finished: the item's stylesheet gives the closing content a long transition of its own, and
// this finishes it the moment the glass's hold has finished. The content is found through the
// trigger's aria-controls, since Poetry moves it to the body while it is open. Each row of the
// list takes its place in the queue (--liquid-glass-i), and with over the trigger's text is
// spelled letter by letter, to come back that way when the menu folds into it. Opened by a
// pointer, the first ArrowDown goes to the first row (Poetry's menu would skip it). A Turbo morph
// puts the server's markup back: the glass is mounted again.
//
// Ported from glass-dropdown-menu.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah
// Gürşen), https://github.com/bilalgursen/liquid-glass: GlassDropdownMenu's props are this
// controller's values.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const POPUP = "controllers/community/liquid_glass_liquid_glass/glass_popup"
// What the popup writes on the content and the trigger, cleared when the glass is mounted again.
const CONTENT_MARKS = ["data-liquid-glass-popup", "data-liquid-glass-skip", "data-liquid-glass-off", "data-liquid-glass-tone"]
const TRIGGER_MARKS = ["data-liquid-glass-anchor", "data-liquid-glass-ready", "data-liquid-glass-tone", "data-liquid-glass-tempo"]

export default class extends Controller {
  static targets = ["trigger", "label"]

  static values = {
    // center or edge: the button itself unfolds into the menu. Empty: the list swells out of it.
    over: String,
    // With over: top (the menu comes down from above) or bottom.
    from: { type: String, default: "top" },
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
    const content = this.#content()
    if (content) scope.listen(content, "keydown", (event) => this.#enter(event), { capture: true })
    this.#mount()
  }

  disconnect() {
    teardown(this)
  }

  /** The menu's content, through the trigger's aria-controls (Poetry moves it to the body while open). */
  #content() {
    return this.hasTriggerTarget ? document.getElementById(this.triggerTarget.getAttribute("aria-controls") || "") : null
  }

  // Opened by a pointer, Poetry's menu focuses its content, and its first arrow then moves past
  // the first row. As in the original, the first ArrowDown from the content goes to the first
  // row and ArrowUp to the last, with or without the glass.
  #enter(event) {
    const content = event.currentTarget
    if (event.target !== content || event.defaultPrevented || event.ctrlKey || event.altKey || event.metaKey) return
    if (event.key !== "ArrowDown" && event.key !== "ArrowUp") return
    const rows = Array.from(content.querySelectorAll("[data-poetry-collection-item]"))
      .filter((row) => !row.hasAttribute("data-disabled") && !row.closest("[hidden]"))
    const row = event.key === "ArrowDown" ? rows[0] : rows.at(-1)
    if (!row) return
    event.preventDefault()
    row.focus()
  }

  // A browser without WebGL2 never fetches the popup: Poetry's menu keeps its frosted look.
  #mount() {
    if (!this.hasTriggerTarget || typeof WebGL2RenderingContext === "undefined") return
    const trigger = this.triggerTarget
    const content = this.#content()
    if (!content) return
    this.#scrub(trigger, content)
    const ticket = ++this.#mounting
    import(POPUP)
      .then((popup) => {
        if (ticket !== this.#mounting || !this.element.isConnected) return
        this.#start(popup, trigger, content)
      })
      .catch((error) => console.warn("Liquid glass unavailable", error))
  }

  #start({ createGlassPopup, mountGlassPopupAnchor, mountGlassPopupSurface, spellLabel }, trigger, content) {
    const over = this.overValue
    const popup = createGlassPopup({
      opening: over ? "morph" : "stretch",
      from: this.fromValue === "bottom" ? "bottom" : "top",
      tempo: this.tempoValue || undefined
    })
    content.setAttribute("data-liquid-glass-popup", "")
    content.setAttribute("data-liquid-glass-skip", "")
    const rows = this.#rows(content)
    rows.forEach((row, i) => row.style.setProperty("--liquid-glass-i", String(i)))
    const unanchor = mountGlassPopupAnchor(trigger, popup)
    const unspell = over && this.hasLabelTarget ? spellLabel(this.labelTarget) : null
    const observer = new MutationObserver(() => this.#follow())
    observer.observe(content, { attributes: true, attributeFilter: ["data-open", "data-ending-style", "hidden"] })
    this.#glass = { popup, content, rows, mountGlassPopupSurface, unanchor, unspell, observer }
    this.#follow()
  }

  /** The list's rows, items and separators, in their order. */
  #rows(content) {
    return Array.from(content.querySelector("[data-liquid-glass-list]")?.children ?? [])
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
    glass.unspell?.()
    glass.unanchor()
    for (const row of glass.rows) row.style.removeProperty("--liquid-glass-i")
    for (const name of CONTENT_MARKS) glass.content.removeAttribute(name)
  }

  // A morph puts the server's markup back (no canvas, no marks, the trigger's plain text): the
  // glass is mounted again, once for the whole burst of morphed elements.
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
