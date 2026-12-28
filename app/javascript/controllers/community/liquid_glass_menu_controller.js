// Liquid glass menu: plays the glass's grow on Poetry's dropdown menu. The server renders Poetry's
// menu finished: its button a translucent pill and its menu a frosted pane, the look that stays
// without WebGL2. In a browser with WebGL2 this loads the liquid-glass-liquid-glass item's popup
// (glass_popup.js) with the opening the original's menu has: the button's own glass is thrown
// towards where the menu lies, below, above or beside it, swells into it, lands a little past it
// and settles, and its label goes; closing, it shrinks back into the button. Poetry owns the
// behaviour: the keyboard, typeahead, focus, submenus, placement and ARIA.
//
// The popup reads the menu's state from the content: data-open while open, data-ending-style
// while it closes, which Poetry's presence writes. The popup's content stays shown until the
// glass is back inside the button, where Poetry's menu hides it once the content's own exit has
// finished: the item's stylesheet gives the closing content a long transition of its own, and
// this finishes it the moment the glass's hold has finished. The content is found through the
// trigger's aria-controls, since Poetry moves it to the body while it is open. Opened by a
// pointer, the first ArrowDown goes to the first row (Poetry's menu would skip it).
//
// The glass grows out of the anchor: the trigger, or an element of the page marked as this
// controller's anchor target (a button group around a composed trigger, whose whole glass then
// grows into the menu; one painted in its own colour carries data-liquid-glass-fill).
//
// Each submenu is a card of the same glass: Poetry's submenu takes only classes, so its content
// wears the card the server rendered in this controller's card template (a liquid-glass-card):
// the card's classes, custom properties and attributes, the core's controller and its values among
// them, and its canvas and shadow as the content's first children. The core's controller then
// draws the card's glass, with WebGL2, and the card's CSS look stays without it. A Turbo morph
// puts the server's markup back: the glass is mounted again and the submenus dressed again.
//
// Ported from glass-menu.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: GlassMenu's tempo is this controller's value.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const POPUP = "controllers/community/liquid_glass_liquid_glass/glass_popup"
// The core's controller, which draws a card's glass.
const GLASS = "community--liquid-glass-liquid-glass"
// What the popup writes on the content and the anchor, cleared when the glass is mounted again.
const CONTENT_MARKS = ["data-liquid-glass-popup", "data-liquid-glass-skip", "data-liquid-glass-off", "data-liquid-glass-tone"]
const ANCHOR_MARKS = ["data-liquid-glass-anchor", "data-liquid-glass-ready", "data-liquid-glass-tone", "data-liquid-glass-tempo", "data-liquid-glass-morphing"]
// What a submenu's content keeps of its own: its name and its slot. What the core writes on a card.
const SUB_OWN = ["data-slot", "data-component", "data-controller"]
const CARD_MARKS = ["data-liquid-glass-ready", "data-liquid-glass-tone", "data-liquid-glass-skip"]
const CARD_PARTS = ':scope > [data-slot="liquid-glass-liquid-glass-canvas"], :scope > [data-slot="liquid-glass-card-shadow"]'

export default class extends Controller {
  static targets = ["trigger", "anchor", "card"]

  static values = {
    // quick or default; empty takes the page's tempo.
    tempo: String
  }

  #glass = null
  #surface = null
  #leaving = false
  #mounting = 0
  #remounting = false
  #worn = []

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

  /** The element whose glass grows into the menu: the anchor target, else the trigger. */
  #anchor() {
    return this.hasAnchorTarget ? this.anchorTarget : this.triggerTarget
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

  // The submenus wear their card in any browser; one without WebGL2 never fetches the popup, and
  // Poetry's menu keeps its frosted look.
  #mount() {
    if (!this.hasTriggerTarget) return
    const content = this.#content()
    if (!content) return
    const anchor = this.#anchor()
    this.#scrub(anchor, content)
    this.#wear(content)
    if (typeof WebGL2RenderingContext === "undefined") return
    const ticket = ++this.#mounting
    import(POPUP)
      .then((popup) => {
        if (ticket !== this.#mounting || !this.element.isConnected) return
        this.#start(popup, anchor, content)
      })
      .catch((error) => console.warn("Liquid glass unavailable", error))
  }

  #start({ createGlassPopup, mountGlassPopupAnchor, mountGlassPopupSurface }, anchor, content) {
    const popup = createGlassPopup({ opening: "grow", tempo: this.tempoValue || undefined })
    content.setAttribute("data-liquid-glass-popup", "")
    content.setAttribute("data-liquid-glass-skip", "")
    const unanchor = mountGlassPopupAnchor(anchor, popup)
    const observer = new MutationObserver(() => this.#follow())
    observer.observe(content, { attributes: true, attributeFilter: ["data-open", "data-ending-style", "hidden"] })
    this.#glass = { popup, content, mountGlassPopupSurface, unanchor, observer }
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

  // The content leaves when the glass's hold has finished (the glass is back inside the button),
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

  /** Every submenu's content inside the menu, through its trigger's aria-controls. */
  #subContents(content) {
    return Array.from(content.querySelectorAll('[data-slot$="-sub-trigger"][aria-controls]'))
      .map((trigger) => document.getElementById(trigger.getAttribute("aria-controls")))
      .filter(Boolean)
  }

  // Each submenu's content wears the card of the template: the card's classes, its custom
  // properties and its other attributes, with the core's controller joined to the content's own,
  // and its canvas and shadow as the content's first children. It is left out of what any glass
  // bends, as the menu's own content is.
  #wear(content) {
    const card = this.hasCardTarget ? this.cardTarget.content.firstElementChild : null
    if (!card) return
    for (const sub of this.#subContents(content)) {
      const parts = Array.from(card.children, (child) => child.cloneNode(true))
      const classes = Array.from(card.classList).filter((name) => !sub.classList.contains(name))
      const properties = Array.from(card.style)
      const names = Array.from(card.attributes, ({ name }) => name)
        .filter((name) => name.startsWith("data-") && !SUB_OWN.includes(name) && !sub.hasAttribute(name))
      sub.prepend(...parts)
      sub.classList.add(...classes)
      for (const property of properties) sub.style.setProperty(property, card.style.getPropertyValue(property))
      for (const name of names) sub.setAttribute(name, card.getAttribute(name))
      sub.setAttribute("data-liquid-glass-skip", "")
      this.#retoken(sub, (tokens) => [...tokens, GLASS])
      this.#worn.push({ sub, parts, classes, properties, names })
    }
  }

  // The card off again: the core's controller leaves, and with it the glass.
  #unwear() {
    for (const { sub, parts, classes, properties, names } of this.#worn) {
      this.#retoken(sub, (tokens) => tokens.filter((token) => token !== GLASS))
      for (const part of parts) part.remove()
      sub.classList.remove(...classes)
      for (const property of properties) sub.style.removeProperty(property)
      for (const name of [...names, ...CARD_MARKS]) sub.removeAttribute(name)
    }
    this.#worn = []
  }

  /** Changes the element's data-controller tokens (each once); none left, the attribute goes. */
  #retoken(element, change) {
    const tokens = [...new Set(change((element.getAttribute("data-controller") ?? "").split(/\s+/).filter(Boolean)))]
    if (tokens.length) element.setAttribute("data-controller", tokens.join(" "))
    else element.removeAttribute("data-controller")
  }

  #unmount() {
    this.#mounting++
    this.#unwear()
    const glass = this.#glass
    if (!glass) return
    this.#glass = null
    glass.observer.disconnect()
    this.#dropSurface()
    glass.unanchor()
    for (const name of CONTENT_MARKS) glass.content.removeAttribute(name)
  }

  // A morph puts the server's markup back (no canvas, no marks, no card on a submenu): the glass
  // is mounted again, once for the whole burst of morphed elements.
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

  // A page Turbo restores from its cache keeps what the glass wrote: a blank canvas, the ready
  // mark and a submenu's card. They go, so the CSS look shows until the glass draws again.
  #scrub(anchor, content) {
    for (const name of ANCHOR_MARKS) anchor.removeAttribute(name)
    for (const name of CONTENT_MARKS) content.removeAttribute(name)
    anchor.querySelectorAll(":scope > canvas").forEach((canvas) => canvas.remove())
    content
      .querySelectorAll(":scope > canvas, :scope > [data-liquid-glass-hold], :scope > [data-liquid-glass-card-shadow]")
      .forEach((part) => part.remove())
    for (const sub of this.#subContents(content)) {
      if (!sub.hasAttribute("data-liquid-glass-host")) continue
      sub.querySelectorAll(CARD_PARTS).forEach((part) => part.remove())
      this.#retoken(sub, (tokens) => tokens.filter((token) => token !== GLASS))
      for (const name of CARD_MARKS) sub.removeAttribute(name)
    }
  }
}
