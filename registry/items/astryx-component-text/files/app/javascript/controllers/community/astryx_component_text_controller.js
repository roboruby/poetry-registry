// Text truncation: a text the stylesheet clamps (data-max-lines on the
// element) shows its full text in Poetry's tooltip only while its box
// really cuts it short. The element is the tooltip's trigger, inside the
// tooltip's wrapper; this controller stands between them for the opening
// actions. It measures at the first move of each hover and at each focus
// inside the text, and passes the move on to the tooltip, which opens after
// its delay, or opens it at once for keyboard focus on a link inside. The
// tooltip's own leave, press, click and Escape close it. A text that fits
// opens nothing. The tooltip shows the element's own words, so it adds no
// description: the trigger's aria-describedby is taken off as it opens.
//
// It attaches to any element with data-max-lines inside a Poetry tooltip's
// wrapper, as a heading built on this item does.
//
// Adapted from Astryx's Text (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/Text/
// useTruncation.ts and TruncationTooltip.tsx at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { teardown } from "@poetry/controllers/helpers/scope"

const TOOLTIP = "poetry--core--tooltip"
const WRAPPER = '[data-slot="tooltip"]'

export default class extends Controller {
  // Whether the box cut the text when this hover first moved; null until
  // it moves.
  #cutThisHover = null

  /** Takes the description off the trigger each time the tooltip opens. */
  connect() {
    const wrapper = this.element.closest(WRAPPER)

    if (wrapper) useListen(this, wrapper, "poetry:tooltip:open", () => this.element.removeAttribute("aria-describedby"))
  }

  /** Removes the listener. */
  disconnect() {
    teardown(this)
  }

  /**
   * A mouse or pen moving over the text: measures once per hover, and
   * passes the move to the tooltip while the text is cut.
   *
   * @param {PointerEvent} event
   */
  pointerMove(event) {
    if (event.pointerType === "touch") return

    this.#cutThisHover ??= this.#isCut()
    if (this.#cutThisHover) this.#tooltip()?.pointerMove(event)
  }

  /** The pointer left: the next hover measures again. */
  pointerLeave() {
    this.#cutThisHover = null
  }

  /**
   * Keyboard focus on something inside the text (a link): opens the tooltip
   * at once while the text is cut. A pointer's focus does not count.
   *
   * @param {FocusEvent} event
   */
  focusIn(event) {
    if (!event.target.matches?.(":focus-visible")) return
    if (this.#isCut()) this.#tooltip()?.focusOpen()
  }

  /**
   * Focus left the text: closes the tooltip. Focus moving between two
   * links inside it keeps it open.
   *
   * @param {FocusEvent} event
   */
  focusOut(event) {
    if (event.relatedTarget instanceof Node && this.element.contains(event.relatedTarget)) return

    this.#tooltip()?.blurClose()
  }

  /**
   * The tooltip controller on the wrapper, once it has connected.
   *
   * @returns {Object|null}
   */
  #tooltip() {
    const wrapper = this.element.closest(WRAPPER)

    return wrapper ? this.application.getControllerForElementAndIdentifier(wrapper, TOOLTIP) : null
  }

  /**
   * Whether the box cuts the text. One line: the text is wider than the
   * box. More lines: the text's lines reach below the box, a line counting
   * by its vertical centre, so padding is never taken for a hidden line.
   *
   * @returns {boolean}
   */
  #isCut() {
    const element = this.element
    const lines = Number(element.dataset.maxLines) || 0

    if (lines <= 0) return false
    if (lines === 1) return element.scrollWidth > element.offsetWidth

    const range = document.createRange()
    range.selectNodeContents(element)
    const rects = range.getClientRects()
    const height = element.offsetHeight

    if (rects.length === 0) return element.scrollHeight > height
    if (range.getBoundingClientRect().height <= height) return false
    if (height === 0) return true

    const box = element.getBoundingClientRect()
    const scale = box.height / height
    const paddingBottom = parseFloat(getComputedStyle(element).paddingBottom) || 0
    const bottom = box.top + (element.clientTop + element.clientHeight - paddingBottom) * scale

    return Array.from(rects).some((rect) => rect.height > 0 && rect.top + rect.height / 2 > bottom)
  }
}
