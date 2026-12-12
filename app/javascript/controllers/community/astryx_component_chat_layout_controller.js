// Chat layout: keeps the transcript's end above the dock and drives the
// scroll-to-bottom pill. The dock's height goes on the root as
// --astryx-component-chat-layout-dock (the rows' end padding holds it),
// and the transcript's scrollbar width as
// --astryx-component-chat-layout-gutter (the dock stops short of the
// scrollbar). Each time the dock's height is written (the first measure,
// a composer that grows), a transcript following the bottom is brought to
// its new end at once; a reader who has scrolled up is left where they
// are. The pill shows while the reader is more than 100px from the
// bottom and Poetry's message scroller is not following it, expands to
// its New messages label when a row arrives while they are away, and
// collapses and hides when they reach the bottom or press it. Following,
// releasing and the scroll itself are the message scroller's: a press
// calls its scrollToEnd.
//
// Adapted from Astryx's ChatLayout (MIT, Copyright (c) 2026 Meta
// Platforms, Inc.), https://github.com/meta/astryx,
// packages/core/src/Chat/ChatLayout.tsx and useChatNewMessages.ts at
// v0.7.22.
import { Controller } from "@hotwired/stimulus"

const SCROLLER = "poetry--core--message-scroller"
const DOCK = "--astryx-component-chat-layout-dock"
const GUTTER = "--astryx-component-chat-layout-gutter"

export default class extends Controller {
  static targets = ["scroller", "dock", "button"]
  static values = {
    // How far from the bottom, in pixels, the reader is before the pill shows.
    threshold: { type: Number, default: 100 }
  }

  #viewport = null
  #rows = null
  #frame = null
  #fresh = false
  #lastRow = null
  #rowCount = 0
  #arrived = false
  #sizes = null
  #rowWatch = null

  connect() {
    this.#viewport = this.hasScrollerTarget
      ? this.scrollerTarget.querySelector('[data-slot="message-scroller-viewport"]')
      : null
    this.#rows = this.hasScrollerTarget
      ? this.scrollerTarget.querySelector('[data-slot="message-scroller-content"]')
      : null
    this.#viewport?.addEventListener("scroll", this.#schedule, { passive: true })

    if (typeof ResizeObserver !== "undefined") {
      this.#sizes = new ResizeObserver(() => this.#measure())
      if (this.hasDockTarget) this.#sizes.observe(this.dockTarget)
      if (this.#viewport) this.#sizes.observe(this.#viewport)
    }
    this.#measure()

    ;[this.#lastRow, this.#rowCount] = this.#lastRowOf()
    if (this.#rows && typeof MutationObserver !== "undefined") {
      this.#rowWatch = new MutationObserver(() => this.#rowsChanged())
      this.#rowWatch.observe(this.#rows, { childList: true })
    }
    this.#schedule()
  }

  disconnect() {
    this.#viewport?.removeEventListener("scroll", this.#schedule)
    this.#sizes?.disconnect()
    this.#rowWatch?.disconnect()
    this.#sizes = null
    this.#rowWatch = null
    if (this.#frame !== null) cancelAnimationFrame(this.#frame)
    this.#frame = null
  }

  // The pill's press: collapse it and hand the scroll to the scroller,
  // moving focus to the transcript first if it was on the pill, which is
  // about to be hidden.
  scrollToEnd() {
    this.#fresh = false
    this.#release()
    const scroller = this.hasScrollerTarget
      ? this.application.getControllerForElementAndIdentifier(this.scrollerTarget, SCROLLER)
      : null
    scroller?.scrollToEnd({ behavior: "smooth" })
    this.#schedule()
  }

  // The scroller is following the bottom again: the new rows are seen.
  pinned() {
    this.#fresh = false
    this.#schedule()
  }

  // The scroller's mode or edges changed, or a morph put the server's
  // attributes back: draw the pill again.
  refresh() {
    this.#measure()
    this.#schedule()
  }

  #schedule = () => {
    if (this.#frame !== null) return
    this.#frame = requestAnimationFrame(() => {
      this.#frame = null
      this.#update()
    })
  }

  #update() {
    if (!this.hasScrollerTarget || !this.#viewport) return

    const following = this.scrollerTarget.dataset.mode === "following-bottom"
    // A row that arrived while the scroller was not following (read a
    // frame later, once the scroller has handled it) is unseen.
    if (this.#arrived) {
      this.#arrived = false
      if (this.scrollerTarget.dataset.mode === "free-scrolling") this.#fresh = true
    }
    const viewport = this.#viewport
    const distance = viewport.scrollHeight - viewport.clientHeight - viewport.scrollTop
    const away = !following && distance > this.thresholdValue
    this.#draw(away || this.#fresh, this.#fresh)
  }

  // Writes the pill's state, only where it changed (a morph puts the
  // server's hidden state back, so the DOM is compared, not a cache).
  #draw(shown, expanded) {
    if (!this.hasButtonTarget) return

    const pill = this.buttonTarget
    if (!shown) this.#release()
    this.#set(pill, "data-active", String(shown))
    this.#set(pill, "data-expanded", String(expanded))
    if (pill.hasAttribute("inert") === shown) pill.toggleAttribute("inert", !shown)
  }

  #set(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }

  // Focus on the pill moves to the transcript before the pill is hidden,
  // so it never drops to the page.
  #release() {
    if (!this.hasButtonTarget || !this.#viewport) return
    if (!this.buttonTarget.contains(document.activeElement)) return

    this.#viewport.focus({ preventScroll: true })
  }

  #rowsChanged() {
    const [last, count] = this.#lastRowOf()
    const grew = count >= this.#rowCount
    const changed = last !== this.#lastRow
    this.#lastRow = last
    this.#rowCount = count
    if (!changed || !grew || last === null) return

    this.#arrived = true
    this.#schedule()
  }

  // The last row (by its message id where it has one, so a row drawn
  // again is the same row) and the number of rows.
  #lastRowOf() {
    if (!this.#rows) return [null, 0]

    const rows = Array.from(this.#rows.children).filter(
      (row) => row.dataset.slot !== "message-scroller-spacer"
    )
    const last = rows[rows.length - 1]
    return [last ? (last.dataset.messageId ?? last) : null, rows.length]
  }

  // Writes the dock's height and the scrollbar's width. A new dock height
  // moves the transcript's end (the rows' end padding holds it), and the
  // scroller sees no resize for a padding, so the end is kept here.
  #measure() {
    let docked = false
    if (this.hasDockTarget) {
      docked = this.#setProperty(DOCK, `${Math.round(this.dockTarget.getBoundingClientRect().height)}px`)
    }
    if (this.#viewport) {
      this.#setProperty(GUTTER, `${Math.max(0, this.#viewport.offsetWidth - this.#viewport.clientWidth)}px`)
    }
    if (docked) this.#keepEnd()
  }

  // A transcript following the bottom goes to its new end at once, the
  // first measure included. Any other mode is the reader's (scrolled up,
  // or held on a turn), and stays. A scroller not connected yet has no
  // mode: its own opening scroll comes after this write and counts it.
  #keepEnd() {
    if (!this.hasScrollerTarget || this.scrollerTarget.dataset.mode !== "following-bottom") return

    this.application.getControllerForElementAndIdentifier(this.scrollerTarget, SCROLLER)?.scrollToEnd({ behavior: "auto" })
  }

  // Answers whether the value changed.
  #setProperty(name, value) {
    if (this.element.style.getPropertyValue(name) === value) return false

    this.element.style.setProperty(name, value)
    return true
  }
}
