// Liquid glass popover: plays the glass's opening and closing on Poetry's popover.
// The server renders Poetry's popover finished: its trigger a translucent pill and its panel a
// frosted card, the look that stays without WebGL2. In a browser with WebGL2 this loads the
// liquid-glass-liquid-glass item's popup (glass_popup.js) with its morph opening, makes the
// trigger the popup's anchor and, each time Poetry's popover opens, its panel the popup's
// surface: the button lets go of its label and its glass grows over it into the panel, and
// closing slides the panel back into the button, whose label comes back letter by letter.
// Poetry owns the behaviour: placement, focus moving into the panel and back to the trigger,
// Escape and the press outside.
//
// The popup reads the popover's state from the panel: data-open while open, data-ending-style
// while it closes, which Poetry's presence writes. The panel stays shown until the glass is back
// inside the trigger, where Poetry's popover hides it once the panel's own exit has finished:
// the item's stylesheet gives the closing panel a long transition of its own, and this finishes
// it the moment the glass's hold has finished. The panel is found through the trigger's
// aria-controls, since Poetry moves it to the body while it is open. A press on a close part
// dispatches community--liquid-glass-popover:close with its value and closes the popover through
// Poetry's open value, with or without the glass; focus leaving a non-modal panel for another
// control closes it too, and the panel is described by its description. A Turbo morph puts the
// server's markup back: the glass is mounted again.
//
// Ported from glass-popover.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: GlassPopover's props are this controller's values.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const POPUP = "controllers/community/liquid_glass_liquid_glass/glass_popup"
// Poetry's popover reads its open state from this value: false closes it, focus back on the trigger.
const OPEN = "data-poetry--core--popover-open-value"
const CLOSE = '[data-slot="liquid-glass-popover-close"]'
const DESCRIPTION = '[data-slot="liquid-glass-popover-description"]'
// What the popup writes on the panel and the trigger, cleared when the glass is mounted again.
const CONTENT_MARKS = ["data-liquid-glass-popup", "data-liquid-glass-skip", "data-liquid-glass-off", "data-liquid-glass-tone"]
const TRIGGER_MARKS = ["data-liquid-glass-anchor", "data-liquid-glass-ready", "data-liquid-glass-tone", "data-liquid-glass-tempo"]

export default class extends Controller {
  static targets = ["trigger", "label"]

  static values = {
    // top (the panel comes down from above) or bottom (up from below).
    from: { type: String, default: "bottom" },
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
    if (content) {
      scope.listen(content, "click", (event) => this.#press(event))
      scope.listen(content, "focusout", (event) => this.#leaveFocus(event))
    }
    this.#mount()
  }

  disconnect() {
    teardown(this)
  }

  /** The popover's panel, through the trigger's aria-controls (Poetry moves it to the body while open). */
  #content() {
    return this.hasTriggerTarget ? document.getElementById(this.triggerTarget.getAttribute("aria-controls") || "") : null
  }

  /**
   * A press on a close part (a click, or Enter and Space on it): says which, then closes the
   * popover as Poetry's own Escape does, focus going back to the trigger.
   */
  #press(event) {
    const close = event.target instanceof Element ? event.target.closest(CLOSE) : null
    if (!close || !event.currentTarget.contains(close) || close.disabled || close.getAttribute("aria-disabled") === "true") return
    this.dispatch("close", { detail: { value: close.value || null } })
    this.element.setAttribute(OPEN, "false")
  }

  /**
   * Focus leaving an open, non-modal panel for another control on the page closes it, as the
   * original's does, and stays where it went: Poetry's close for a press outside, which gives no
   * focus back. Focus going to the trigger is the trigger's own business (its press toggles).
   */
  #leaveFocus(event) {
    const content = event.currentTarget
    const next = event.relatedTarget
    if (!(next instanceof Element) || content.contains(next) || this.#trigger()?.contains(next)) return
    if (!content.hasAttribute("data-open") || content.hasAttribute("data-ending-style")) return
    if (this.element.getAttribute("data-poetry--core--popover-modal-value") === "true") return
    const popover = this.application.getControllerForElementAndIdentifier(this.element, "poetry--core--popover")
    popover?.close("outside-press")
  }

  /** The trigger, when the controller has it. */
  #trigger() {
    return this.hasTriggerTarget ? this.triggerTarget : null
  }

  /** The panel is described by its description, which the server renders inside the glass's list. */
  #describe(content) {
    const description = content.querySelector(DESCRIPTION)
    if (description?.id && content.getAttribute("aria-describedby") !== description.id) {
      content.setAttribute("aria-describedby", description.id)
    }
  }

  // A browser without WebGL2 never fetches the popup: Poetry's popover keeps its frosted look.
  #mount() {
    const content = this.#content()
    if (content) this.#describe(content)
    if (!this.hasTriggerTarget || !content || typeof WebGL2RenderingContext === "undefined") return
    const trigger = this.triggerTarget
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
    const popup = createGlassPopup({
      opening: "morph",
      from: this.fromValue === "top" ? "top" : "bottom",
      tempo: this.tempoValue || undefined
    })
    content.setAttribute("data-liquid-glass-popup", "")
    content.setAttribute("data-liquid-glass-skip", "")
    const unanchor = mountGlassPopupAnchor(trigger, popup)
    const unspell = this.hasLabelTarget ? spellLabel(this.labelTarget) : null
    const observer = new MutationObserver(() => this.#follow())
    observer.observe(content, { attributes: true, attributeFilter: ["data-open", "data-ending-style", "hidden"] })
    this.#glass = { popup, content, mountGlassPopupSurface, unanchor, unspell, observer }
    this.#follow()
  }

  // Poetry's state, as the popup reads it: the surface is mounted as the panel opens (the
  // original mounts it then), held while the panel closes, and taken away once it is hidden.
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

  // The panel leaves when the glass's hold has finished (the glass is back inside the trigger),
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
