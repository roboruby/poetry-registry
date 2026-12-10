// Direction aware tabs: the box round Poetry's Tabs. Poetry's tabs
// controller chooses the tab and shows its panel; on its change event this
// one springs the bubble from the tab left (or from where it was, mid-slide)
// to the tab chosen, keeps the old panel on screen to slide out the other
// way while the new one slides in, and springs the box from the old panel's
// height to the new one's. The stylesheet runs the motion and drops it under
// reduced motion, where the swap is at once. While panels are passing, a
// click or an arrow key on the tabs is ignored.
//
// Adapted from cult-ui's direction-aware-tabs (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const TABS = ':scope > [data-slot="tabs"]'
const TRIGGER = '[data-slot="tabs-trigger"]'
const BUBBLE = '[data-slot="cult-ui-direction-aware-tabs-bubble"]'
const ENTRY = "poetry--core--roving-focus:entry"
const PREFIX = "community-cult-ui-direction-aware-tabs-"
// The marks that start the motion: on the bubble, on each passing panel,
// and on the root while its height springs.
const SLIDE = "data-cult-ui-direction-aware-tabs-slide"
const ENTER = "data-cult-ui-direction-aware-tabs-enter"
const LEAVE = "data-cult-ui-direction-aware-tabs-leave"
const RESIZE = "data-cult-ui-direction-aware-tabs-resize"

export default class extends Controller {
  #active = null
  #exchange = null
  #turn = 0
  #guard = (event) => this.#ignore(event)

  connect() {
    this.#active = this.#current()
    this.element.addEventListener("click", this.#guard, true)
    this.element.addEventListener(ENTRY, this.#guard, true)
  }

  disconnect() {
    this.element.removeEventListener("click", this.#guard, true)
    this.element.removeEventListener(ENTRY, this.#guard, true)
    this.#finish()
  }

  /**
   * Poetry's tabs changed: the bubble springs to the new tab and the panels
   * pass each other, the new one coming from the side of the tab chosen.
   *
   * @param {CustomEvent} event - poetry:tabs:change, with the tab's value
   */
  change(event) {
    if (event.target !== this.#tabs()) return

    const triggers = this.#triggers()
    const next = triggers.find((trigger) => trigger.dataset.value === String(event.detail?.value))
    const previous = this.#active
    if (!next || next === previous) return

    this.#active = next
    if (!previous || !previous.isConnected) return

    this.element.dataset.direction = triggers.indexOf(next) > triggers.indexOf(previous) ? "forward" : "backward"
    this.#slide(previous, next)
    this.#pass(this.#panel(previous), this.#panel(next))
  }

  /**
   * The bubble arrived: drop its mark, so the next change starts a new slide.
   *
   * @param {AnimationEvent} event
   */
  settle(event) {
    if (event.animationName === `${PREFIX}bubble`) event.target.removeAttribute(SLIDE)
  }

  /**
   * A morph put the server's tab back: end any passing and follow it.
   *
   * @param {Event} event
   */
  morphed(event) {
    if (event.target !== this.element) return

    this.#finish()
    this.#active = this.#current()
  }

  /**
   * While panels are passing, a click on a tab or an arrow key's move along
   * them goes no further, as the original ignores a tab change then.
   *
   * @param {Event} event - a click, or the tab list's roving-focus entry
   */
  #ignore(event) {
    if (!this.#exchange) return

    const list = this.#tabs()?.querySelector(':scope > [data-slot="tabs-list"]')
    const target = event.target instanceof Element ? event.target : null
    if (!list || !target || target.closest('[data-slot="tabs-list"]') !== list) return

    event.preventDefault()
    event.stopPropagation()
  }

  /**
   * Starts the new tab's bubble where the bubble is drawn now: its left and
   * right edges, measured from the new tab's.
   *
   * @param {HTMLElement} from - the tab left
   * @param {HTMLElement} to - the tab chosen
   */
  #slide(from, to) {
    const start = from.querySelector(BUBBLE)?.getBoundingClientRect()
    const bubble = to.querySelector(BUBBLE)
    for (const each of this.element.querySelectorAll(BUBBLE)) each.removeAttribute(SLIDE)
    if (!start || !bubble) return

    const end = to.getBoundingClientRect()
    if (!end.width || !start.width) return

    bubble.style.setProperty("--cult-ui-direction-aware-tabs-from-left", `${start.left - end.left}px`)
    bubble.style.setProperty("--cult-ui-direction-aware-tabs-from-right", `${end.right - start.right}px`)
    void bubble.offsetWidth
    bubble.setAttribute(SLIDE, "")
    if (bubble.getAnimations().length === 0) bubble.removeAttribute(SLIDE)
  }

  /**
   * The old panel stays on screen, out of reach, to slide away while the new
   * one slides in; the box springs between their heights. With no motion to
   * run, the old panel is hidden again at once.
   *
   * @param {HTMLElement | null} leaving - the panel of the tab left
   * @param {HTMLElement | null} entering - the panel of the tab chosen
   */
  #pass(leaving, entering) {
    const current = this.#exchange ? this.element.getBoundingClientRect().height : null
    this.#finish()
    if (!leaving || !entering || leaving === entering) return

    leaving.hidden = false
    leaving.inert = true
    leaving.setAttribute(LEAVE, "")
    entering.setAttribute(ENTER, "")

    const box = this.element.getBoundingClientRect().height
    const old = leaving.getBoundingClientRect().height
    const now = entering.getBoundingClientRect().height
    const from = current ?? box - Math.max(old, now) + old
    const to = box - Math.max(old, now) + now
    if (Math.abs(from - to) >= 0.5) {
      this.element.style.setProperty("--cult-ui-direction-aware-tabs-from-height", `${from}px`)
      this.element.style.setProperty("--cult-ui-direction-aware-tabs-to-height", `${to}px`)
      this.element.setAttribute(RESIZE, "")
    }

    const motion = [leaving, entering, this.element]
      .flatMap((element) => element.getAnimations())
      .filter((animation) => animation.animationName?.startsWith(PREFIX))
    const turn = ++this.#turn
    this.#exchange = { leaving, entering, turn }
    if (motion.length === 0) return this.#finish()

    Promise.allSettled(motion.map((animation) => animation.finished)).then(() => {
      if (this.#exchange?.turn === turn) this.#finish()
    })
  }

  /** Ends the passing: the old panel hidden again, the marks gone. */
  #finish() {
    const exchange = this.#exchange
    this.#exchange = null
    this.element.removeAttribute(RESIZE)
    this.element.style.removeProperty("--cult-ui-direction-aware-tabs-from-height")
    this.element.style.removeProperty("--cult-ui-direction-aware-tabs-to-height")
    if (!exchange) return

    const { leaving, entering } = exchange
    leaving.removeAttribute(LEAVE)
    leaving.inert = false
    leaving.hidden = leaving.hasAttribute("data-hidden")
    entering.removeAttribute(ENTER)
  }

  /**
   * @param {HTMLElement} trigger - one of the tabs
   * @returns {HTMLElement | null} its panel
   */
  #panel(trigger) {
    const id = trigger.getAttribute("aria-controls")
    return id ? document.getElementById(id) : null
  }

  /** @returns {HTMLElement | null} the chosen tab */
  #current() {
    return this.#triggers().find((trigger) => trigger.hasAttribute("data-active")) ?? null
  }

  /** @returns {HTMLElement[]} the tabs, in order */
  #triggers() {
    const list = this.#tabs()?.querySelector(':scope > [data-slot="tabs-list"]')
    return list ? [...list.querySelectorAll(`:scope > ${TRIGGER}`)] : []
  }

  /** @returns {HTMLElement | null} Poetry's Tabs root */
  #tabs() {
    return this.element.querySelector(TABS)
  }
}
