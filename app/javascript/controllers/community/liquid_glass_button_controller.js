// Liquid glass button: what the button says or shows, changing as it does in every glass button.
// The glass itself is the core's controller (community--liquid-glass-liquid-glass) on the same
// element; this one watches the label and the icon (the swap targets). When the page changes one
// of them after it loaded (a Turbo morph that turns Save into Saved, or a script of the host's),
// the new look comes in through the core's swapContent: plain text letter by letter, each letter
// out of a blur and the dark, read once by a screen reader from a visually hidden copy; an icon
// or other markup rises in as one piece out of a soft blur. Nothing plays for what the server
// rendered, and a morph that puts back what is already shown plays nothing either.
//
// swapContent lives in the core's glass layer, the module the core's controller loads for a glass
// that is not disabled in a browser with WebGL2: this one loads it on the same terms at connect,
// so it adds no request of its own and a change is drawn in the same frame. A disabled button
// loads it at its first change, which then comes in a frame late. Without WebGL2 the label
// simply changes.
//
// Ported from glass-button.tsx of Liquid Glass (MIT, Copyright (c) 2026 Bilal Abdullah Gürşen),
// https://github.com/bilalgursen/liquid-glass: its GlassSwap around the label and the icon.
import { Controller } from "@hotwired/stimulus"

const LAYER = "controllers/community/liquid_glass_liquid_glass/glass_layer"

export default class extends Controller {
  static targets = ["swap"]

  /** What each swap target showed last, as the page wrote it (never the animated copy). */
  #shown = new Map()
  #observer = null
  #swapContent = null
  #loading = null

  connect() {
    this.#observer = new MutationObserver((records) => this.#changed(records))
    for (const target of this.swapTargets) this.#watch(target)
    if (!this.element.matches(":disabled, [aria-disabled='true']")) this.#load()
  }

  disconnect() {
    this.#observer?.disconnect()
    this.#observer = null
    this.#shown.clear()
  }

  /**
   * A label or an icon that came in later (a morph that added the icon) is watched from now on.
   * @param {HTMLElement} target
   */
  swapTargetConnected(target) {
    if (this.#observer) this.#watch(target)
  }

  /** @param {HTMLElement} target */
  swapTargetDisconnected(target) {
    this.#shown.delete(target)
  }

  /** Starts watching a swap target, from what it shows now. */
  #watch(target) {
    if (this.#shown.has(target)) return
    this.#shown.set(target, target.innerHTML)
    this.#observer.observe(target, { childList: true, characterData: true, attributes: true, subtree: true })
  }

  /** The page changed what a target shows: a new look comes in, the same one again plays nothing. */
  #changed(records) {
    const changed = new Set()
    for (const record of records) {
      const node = record.target.nodeType === Node.ELEMENT_NODE ? record.target : record.target.parentElement
      if (!node) continue
      for (const target of this.#shown.keys()) if (target.contains(node)) changed.add(target)
    }
    for (const target of changed) {
      const look = target.innerHTML
      if (look === this.#shown.get(target)) continue
      this.#shown.set(target, look)
      this.#swap(target)
    }
    // What the swap itself wrote is no change of the page's.
    this.#observer?.takeRecords()
  }

  /** The core's glass layer, for its swapContent: a promise of whether it loaded. */
  #load() {
    if (typeof WebGL2RenderingContext === "undefined") return Promise.resolve(false)
    this.#loading ??= import(LAYER)
      .then(({ swapContent }) => {
        this.#swapContent = swapContent
        return true
      })
      .catch(() => false)
    return this.#loading
  }

  /** Plain text letter by letter; anything else (an icon, markup) as one piece. */
  #swap(target) {
    if (!target.isConnected) return
    if (!this.#swapContent) {
      this.#load().then((loaded) => {
        if (loaded && this.#shown.get(target) === target.innerHTML) this.#swap(target)
      })
      return
    }
    if (target.children.length === 0) {
      this.#swapContent(target, target.textContent)
    } else {
      const piece = document.createDocumentFragment()
      piece.append(...target.childNodes)
      this.#swapContent(target, piece)
    }
    this.#observer?.takeRecords()
  }
}
