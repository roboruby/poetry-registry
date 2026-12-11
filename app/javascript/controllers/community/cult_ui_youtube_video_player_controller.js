// The YouTube player: a card with the video's thumbnail, a play button and
// its title, and a button in its corner that maximizes it. Play puts
// YouTube's player, which the server renders in a <template>, in place of
// the thumbnail and moves focus into it. Maximize lifts the same card into
// the top layer (it is a manual popover, so it never moves in the page and
// its player plays on) over a blurred backdrop, and moves it from its place
// to the middle of the window on the original's layout transition, while
// the root keeps its space. Minimize, Escape and a click on the backdrop
// move it back, and it leaves the top layer once it is home. The card and
// the title put on the classes the server rendered for each state, the
// corner button the name the server gave it, and focus goes to that button
// both ways. Under reduced motion (the visitor's setting, or
// data-motion="reduce" on <html> unless data-motion="full") the card moves
// at once. A Turbo morph waits while the video plays or the card is lifted,
// and the Turbo cache gets the card at rest.
//
// Adapted from cult-ui's youtube-video-player (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useEscape } from "@poetry/controllers/behaviors/escape"
import { teardown } from "@poetry/controllers/helpers/scope"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// The card's move: the original's layout transition, 0.45 s on
// cubic-bezier(0.4, 0, 0.1, 1).
const MOVE = { duration: 450, easing: "cubic-bezier(0.4, 0, 0.1, 1)", fill: "both" }
// The root's height while the card is out of the page.
const HEIGHT = "--cult-ui-youtube-video-player-height"
const FRAME = '[data-slot="cult-ui-youtube-video-player-frame"]'

/**
 * Whether motion is reduced, as Poetry's motion policy decides it:
 * data-motion on <html> ("reduce" or "full") over the visitor's setting.
 *
 * @returns {boolean}
 */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  if (setting === "reduce" || setting === "full") return setting === "reduce"
  return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
}

/**
 * The keyframe that draws the lifted card on a box of the window.
 *
 * @param {{ top: number, left: number, width: number, height: number }} box
 * @returns {Keyframe}
 */
function placed(box) {
  return {
    top: `${box.top}px`,
    left: `${box.left}px`,
    right: "auto",
    bottom: "auto",
    width: `${box.width}px`,
    height: `${box.height}px`,
    margin: "0px"
  }
}

/** One player: play, maximize and minimize. */
export default class extends Controller {
  static targets = ["card", "player", "title", "frame", "expand", "backdrop"]

  static values = {
    startExpanded: Boolean,
    cardInline: String,
    cardExpanded: String,
    titleInline: String,
    titleExpanded: String,
    maximizeLabel: String,
    minimizeLabel: String
  }

  #expanded = false
  #turn = 0
  #move = null
  // Where the card sits in the root, kept when it leaves the page.
  #home = null

  connect() {
    useEscape(this, (event) => {
      if (!this.#expanded) return
      event.preventDefault()
      this.minimize()
    })
    useBeforeCache(this, () => this.#rest(true))
    if (this.startExpandedValue && !document.documentElement.hasAttribute("data-turbo-preview")) {
      this.#maximize({ animate: false, focus: false })
    }
  }

  disconnect() {
    this.#rest(false)
    teardown(this)
  }

  /** The play button: YouTube's player in place of the thumbnail. */
  play() {
    if (this.element.hasAttribute("data-playing")) return

    const frame = this.frameTarget.content.firstElementChild.cloneNode(true)
    this.frameTarget.before(frame)
    // Focus moves into the player before the play button leaves.
    if (this.playerTarget.contains(document.activeElement)) frame.focus()
    this.element.setAttribute("data-playing", "")
  }

  /** The corner button: maximize, or minimize while maximized. */
  toggle() {
    if (this.#expanded) {
      this.minimize()
    } else {
      this.#maximize({ animate: !reducedMotion(), focus: true })
    }
  }

  /** Moves the card back to its place in the page; the backdrop's click. */
  minimize() {
    if (!this.#expanded) return

    this.#expanded = false
    const turn = ++this.#turn
    const card = this.cardTarget
    const from = card.getBoundingClientRect()
    this.#stopMove()
    this.#dress(false)
    this.#hide(this.backdropTarget)
    this.expandTarget.focus({ preventScroll: true })
    if (!card.matches(":popover-open") || reducedMotion()) {
      this.#settle()
      return
    }
    this.#run(from, this.#homeBox(), () => {
      if (turn === this.#turn) this.#settle()
    })
  }

  /**
   * A Turbo morph of the root waits while the video plays or the card is
   * lifted: it would take the player out and put the card's classes back.
   *
   * @param {CustomEvent} event
   */
  holdMorph(event) {
    if (event.target !== this.element) return
    if (this.element.hasAttribute("data-playing") || this.element.hasAttribute("data-lifted")) event.preventDefault()
  }

  /**
   * Lifts the card over the backdrop and moves it to the middle of the
   * window.
   *
   * @param {{ animate: boolean, focus: boolean }} options
   */
  #maximize({ animate, focus }) {
    const card = this.cardTarget
    if (this.#expanded || typeof card.showPopover !== "function") return

    this.#expanded = true
    this.#turn += 1
    const from = card.getBoundingClientRect()
    if (card.matches(":popover-open")) {
      // Still on its way home: it sets out again from where it is drawn,
      // and goes back above the backdrop.
      this.#stopMove()
      card.hidePopover()
    } else {
      const root = this.element.getBoundingClientRect()
      this.#home = { x: from.left - root.left, y: from.top - root.top, width: from.width, height: from.height }
      this.element.style.setProperty(HEIGHT, `${root.height}px`)
      this.element.setAttribute("data-lifted", "")
    }
    this.#dress(true)
    this.#show(this.backdropTarget)
    card.showPopover()
    if (focus) this.expandTarget.focus({ preventScroll: true })
    if (animate) this.#run(from, card.getBoundingClientRect(), () => this.#stopMove())
  }

  /**
   * Draws the lifted card moving from one box of the window to another.
   *
   * @param {DOMRect | Object} from
   * @param {DOMRect | Object} to
   * @param {() => void} done - runs when the move ends
   */
  #run(from, to, done) {
    const move = this.cardTarget.animate([placed(from), placed(to)], MOVE)
    this.#move = move
    move.finished.then(
      () => {
        if (this.#move === move) done()
      },
      () => {}
    )
  }

  /** Ends the move under way; the card is drawn where its classes put it. */
  #stopMove() {
    const move = this.#move
    this.#move = null
    move?.cancel()
  }

  /**
   * The card's box in the page: the root's place now, the card's place
   * and size in it when it left.
   *
   * @returns {{ top: number, left: number, width: number, height: number }}
   */
  #homeBox() {
    const root = this.element.getBoundingClientRect()
    const home = this.#home || { x: 0, y: 0, width: root.width, height: root.height }
    return { top: root.top + home.y, left: root.left + home.x, width: home.width, height: home.height }
  }

  /** The card back in the page: out of the top layer, the root's space released. */
  #settle() {
    this.#stopMove()
    if (this.hasCardTarget) this.#hide(this.cardTarget)
    this.element.removeAttribute("data-lifted")
    this.element.style.removeProperty(HEIGHT)
  }

  /**
   * Everything at rest at once, for a disconnect; for the Turbo cache the
   * player goes too, so a page restored from it shows the thumbnail.
   *
   * @param {boolean} unplay
   */
  #rest(unplay) {
    this.#turn += 1
    if (this.#expanded) {
      this.#expanded = false
      this.#dress(false)
      if (this.hasBackdropTarget) this.#hide(this.backdropTarget)
    }
    this.#settle()
    if (!unplay) return

    this.element.querySelectorAll(FRAME).forEach((frame) => frame.remove())
    this.element.removeAttribute("data-playing")
  }

  /**
   * The marks of each state: data-expanded on the root, the classes of the
   * card and the title, and the corner button's name.
   *
   * @param {boolean} expanded
   */
  #dress(expanded) {
    this.element.toggleAttribute("data-expanded", expanded)
    if (this.hasCardTarget) this.cardTarget.className = expanded ? this.cardExpandedValue : this.cardInlineValue
    if (this.hasTitleTarget) this.titleTarget.className = expanded ? this.titleExpandedValue : this.titleInlineValue
    if (this.hasExpandTarget) {
      this.expandTarget.setAttribute("aria-label", expanded ? this.minimizeLabelValue : this.maximizeLabelValue)
    }
  }

  /**
   * Shows a popover that is not shown.
   *
   * @param {HTMLElement} element
   */
  #show(element) {
    if (!element.matches(":popover-open")) element.showPopover()
  }

  /**
   * Hides a popover that is shown.
   *
   * @param {HTMLElement} element
   */
  #hide(element) {
    if (element.matches(":popover-open")) element.hidePopover()
  }
}
