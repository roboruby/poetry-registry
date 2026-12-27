// An outline's scroll spy, its links and, with from:, its items. The server
// renders the links and marks the active one; CSS anchor positioning puts
// the bar beside it and slides it when the mark moves. This controller moves
// the mark: uncontrolled, to the last heading whose top has passed its
// resting line as the scroller scrolls; on a click or Space, to the link's
// heading once the scroll that brings it there settles. It dispatches
// community--astryx-component-outline:active-change, :navigate-start and
// :navigate-end, each with { id }. Controlled (the server gave active_id:),
// it never follows the scroll and shows whatever the active-id value says.
// With from:, it lists the h1-h6 of that container and lists them again as
// they change. What it showed is written again after a Turbo morph.
//
// Adapted from Astryx's Outline (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/Outline/
// Outline.tsx, useScrollSpy.ts and useOutlineFromDOM.ts,
// packages/core/src/utils/scrollingAncestor.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"

const ID = "data-astryx-component-outline-id"
const LINK = `[${ID}]`
const HEADINGS = "h1, h2, h3, h4, h5, h6"
// How long a scroll the outline started may take to settle when no
// scrollend arrives (a target already in place scrolls nothing).
const SETTLE_TIMEOUT = 1200
// Keys that scroll the page: one pressed mid-scroll takes the scroll over.
const SCROLL_KEYS = new Set(["ArrowUp", "ArrowDown", "PageUp", "PageDown", "Home", "End", " ", "Spacebar"])
const SCROLLABLE = new Set(["auto", "scroll", "overlay"])
const RTL = /[\p{Script=Adlam}\p{Script=Arabic}\p{Script=Hebrew}\p{Script=Mandaic}\p{Script=Nko}\p{Script=Samaritan}\p{Script=Syriac}\p{Script=Thaana}؛؜؟ـ‏]/u
const LETTER = /\p{Letter}/u

/**
 * The direction a cut label keeps: text with no right-to-left letter runs
 * left to right, text all in right-to-left letters right to left, and
 * mixed text follows the page (null).
 *
 * @param {string} text
 * @returns {"ltr" | "rtl" | null}
 */
function direction(text) {
  if (!RTL.test(text)) return "ltr"
  for (const character of text) {
    if (LETTER.test(character) && !RTL.test(character)) return null
  }
  return "rtl"
}

/**
 * Whether a click or key carries a modifier the browser keeps (a new tab).
 *
 * @param {MouseEvent | KeyboardEvent} event
 * @returns {boolean}
 */
function modified(event) {
  return event.metaKey || event.altKey || event.ctrlKey || event.shiftKey
}

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["list", "template"]
  static values = {
    activeId: String,
    controlled: Boolean,
    offset: Number,
    scrollOnClick: { type: Boolean, default: true },
    from: String,
    scrollContainer: String
  }
  static events = ["active-change", "navigate-start", "navigate-end"]

  #booted = false
  #active = ""
  #root = null
  #scroller = null
  #frame = 0
  #suppressed = false
  #navigation = null
  #observer = null
  #signature = ""
  #morphQueued = false
  #onScroll = () => this.#schedule()

  /** Lists the container's headings with from:, then follows the scroll unless controlled. */
  connect() {
    this.#active = this.activeIdValue || this.#ids()[0] || ""
    if (this.fromValue && this.hasTemplateTarget) this.#observe()
    this.#listen()
    this.#booted = true
  }

  /** Drops the scroll listeners, a navigation in flight and the heading observer. */
  disconnect() {
    this.#booted = false
    this.#unlisten()
    this.#navigation?.teardown()
    this.#observer?.disconnect()
    this.#observer = null
  }

  /**
   * A controlled outline shows the item the value names; a host's script
   * sets it.
   *
   * @param {string} id
   */
  activeIdValueChanged(id) {
    if (!this.#booted || !this.controlledValue) return
    this.#show(id)
  }

  /** A morph that turns the outline controlled or back stops or starts the spy. */
  controlledValueChanged() {
    if (this.#booted) this.#listen()
  }

  /**
   * click on the outline: a link whose heading is on the page scrolls to
   * it; a modified click, or one whose heading is not on the page, is the
   * browser's.
   *
   * @param {MouseEvent} event
   */
  click(event) {
    const link = event.target.closest?.(LINK)
    if (!link || !this.element.contains(link) || event.defaultPrevented || modified(event)) return

    const id = link.getAttribute(ID)
    if (!document.getElementById(id)) return

    event.preventDefault()
    this.#go(id)
  }

  /**
   * keydown on the outline: Space activates a link as Enter does.
   *
   * @param {KeyboardEvent} event
   */
  keydown(event) {
    if (event.key !== " " && event.key !== "Spacebar") return
    const link = event.target.closest?.(LINK)
    if (!link || event.defaultPrevented || modified(event)) return

    event.preventDefault()
    this.#go(link.getAttribute(ID))
  }

  /**
   * A button's command (commandfor: the outline's id): --previous and
   * --next move the active item one step, as a host's script setting the
   * value would.
   *
   * @param {CommandEvent} event
   */
  command(event) {
    const step = { "--previous": -1, "--next": 1 }[event.command]
    const ids = this.#ids()
    if (!step || ids.length === 0) return

    const index = Math.max(0, ids.indexOf(this.#active))
    const id = ids[Math.min(ids.length - 1, Math.max(0, index + step))]
    this.activeIdValue = id
    this.#show(id)
  }

  /** turbo:morph-element: a morph puts the server's list and marks back; show this outline's again. */
  morphed() {
    if (this.#morphQueued) return
    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      if (!this.#booted) return
      if (this.fromValue && this.hasTemplateTarget) {
        this.#signature = ""
        this.#render(this.#collect())
      }
      if (this.controlledValue) {
        this.#show(this.activeIdValue)
      } else {
        this.#show(this.#active)
        if (this.#active) this.activeIdValue = this.#active
        this.#schedule()
      }
    })
  }

  /** Follows the scroll root's scroll and the window's size, unless controlled. */
  #listen() {
    this.#unlisten()
    if (this.controlledValue) {
      this.#show(this.activeIdValue)
      return
    }
    this.#root = this.#scrollRoot()
    this.#scroller = this.#root ?? window
    this.#scroller.addEventListener("scroll", this.#onScroll, { passive: true })
    window.addEventListener("resize", this.#onScroll, { passive: true })
    this.#update()
  }

  /** Stops following the scroll. */
  #unlisten() {
    this.#scroller?.removeEventListener("scroll", this.#onScroll)
    window.removeEventListener("resize", this.#onScroll)
    this.#scroller = null
    if (this.#frame) cancelAnimationFrame(this.#frame)
    this.#frame = 0
  }

  /** One reading of the scroll a frame, however many scroll events arrive. */
  #schedule() {
    if (this.#frame === 0) this.#frame = requestAnimationFrame(() => this.#update())
  }

  /** Marks the heading the scroll has reached, unless a navigation is scrolling. */
  #update() {
    this.#frame = 0
    if (this.#suppressed || this.controlledValue) return
    const id = this.#resolve()
    if (id && id !== this.#active) this.#activate(id)
  }

  /**
   * The last heading whose top has reached its resting line; the first
   * above them all, the last at the end of the scroll.
   *
   * @returns {string | undefined}
   */
  #resolve() {
    const ids = this.#ids()
    if (ids.length === 0) return undefined

    const root = this.#root
    const atEnd = root
      ? root.scrollTop + root.clientHeight >= root.scrollHeight - 2
      : window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 2
    if (atEnd) return ids[ids.length - 1]

    let active = ids[0]
    for (const id of ids) {
      const heading = document.getElementById(id)
      if (!heading) continue
      // A pixel of slack for the rounding after a scroll lands.
      if (heading.getBoundingClientRect().top <= this.#restingTop(heading, root) + 1) active = id
      else break
    }
    return active
  }

  /**
   * Where a heading comes to rest, in the window's coordinates: the scroll
   * root's top, then offset:, then the heading's own scroll-margin-top.
   *
   * @param {HTMLElement} heading
   * @param {HTMLElement | null} root
   * @returns {number}
   */
  #restingTop(heading, root) {
    const top = root ? root.getBoundingClientRect().top : 0
    return top + this.offsetValue + (Number.parseFloat(getComputedStyle(heading).scrollMarginTop) || 0)
  }

  /**
   * The element whose scroll the outline follows: scroll_container:, else
   * the nearest ancestor that scrolls on the block axis; null for the page.
   *
   * @returns {HTMLElement | null}
   */
  #scrollRoot() {
    let root = this.scrollContainerValue ? document.querySelector(this.scrollContainerValue) : null
    for (let node = this.element.parentElement; !root && node; node = node.parentElement) {
      if (SCROLLABLE.has(getComputedStyle(node).overflowY) && node.scrollHeight > node.clientHeight) root = node
    }
    const page = [document.body, document.documentElement, document.scrollingElement]
    return root && !page.includes(root) ? root : null
  }

  /**
   * Activation by click or key: scroll to the heading, push its #id, and
   * move focus there without scrolling, as a followed in-page link does.
   *
   * @param {string} id
   */
  #go(id) {
    if (!this.#navigate(id)) return
    window.history.pushState(null, "", `#${id}`)
    this.#focus(id)
  }

  /**
   * The one way to a heading. Dispatches :navigate-start, scrolls (unless
   * scroll_on_click: false), and dispatches :navigate-end once, when the
   * scroll settles or a person takes it over. Uncontrolled, the spy holds
   * still meanwhile and the link becomes active when the scroll arrives;
   * controlled, :active-change only tells the host.
   *
   * @param {string} id
   * @returns {boolean} false when no element on the page has the id
   */
  #navigate(id) {
    const target = document.getElementById(id)
    if (!target) return false

    this.#navigation?.supersede()
    this.dispatch("navigate-start", { detail: { id } })
    const controlled = this.controlledValue
    if (controlled) this.dispatch("active-change", { detail: { id } })
    else this.#suppressed = true

    const root = this.#scrollRoot()
    const scroller = root ?? window
    let timer = 0
    let settled = false
    const onSettle = () => finish(true)
    const onManual = () => finish(false)
    // The Space that activated a link was prevented, so it scrolled nothing.
    const onKey = (event) => {
      if (!event.defaultPrevented && SCROLL_KEYS.has(event.key)) finish(false)
    }
    const cleanup = () => {
      scroller.removeEventListener("scrollend", onSettle)
      scroller.removeEventListener("wheel", onManual)
      scroller.removeEventListener("touchmove", onManual)
      window.removeEventListener("keydown", onKey)
      clearTimeout(timer)
      this.#navigation = null
    }
    const finish = (arrived, resume = true) => {
      if (settled) return
      settled = true
      cleanup()
      if (!controlled) {
        this.#suppressed = false
        if (arrived) this.#activate(id)
        else if (resume) this.#update()
      }
      this.dispatch("navigate-end", { detail: { id } })
    }

    if (!this.scrollOnClickValue) {
      finish(true)
      return true
    }
    // Listening before the scroll, so a jump that lands at once is heard.
    scroller.addEventListener("scrollend", onSettle, { once: true })
    scroller.addEventListener("wheel", onManual, { passive: true })
    scroller.addEventListener("touchmove", onManual, { passive: true })
    window.addEventListener("keydown", onKey)
    timer = setTimeout(onSettle, SETTLE_TIMEOUT)
    this.#navigation = { supersede: () => finish(false, false), teardown: cleanup }
    this.#scrollTo(target, root, scroller)
    return true
  }

  /**
   * Brings a heading to its resting line: by scrollIntoView, which honours
   * scroll-margin-top, when nothing covers the scroller, else by the
   * distance to the line that offset: moves down. At once under reduced
   * motion.
   *
   * @param {HTMLElement} target
   * @param {HTMLElement | null} root
   * @param {HTMLElement | Window} scroller
   */
  #scrollTo(target, root, scroller) {
    const behavior = reducedMotion() ? "instant" : "smooth"
    if (this.offsetValue === 0) {
      target.scrollIntoView({ behavior, block: "start" })
      return
    }
    scroller.scrollBy({ top: target.getBoundingClientRect().top - this.#restingTop(target, root), behavior })
  }

  /**
   * Moves focus to the heading without scrolling, so the next Tab goes on
   * inside its section. A heading that takes no focus is given
   * tabindex="-1"; a tabindex of the page's own is kept.
   *
   * @param {string} id
   */
  #focus(id) {
    const target = document.getElementById(id)
    if (!target) return
    target.focus({ preventScroll: true })
    if (document.activeElement !== target && !target.hasAttribute("tabindex")) {
      target.setAttribute("tabindex", "-1")
      target.focus({ preventScroll: true })
    }
  }

  /**
   * Marks a new active item uncontrolled, keeps the value true to it and
   * tells the host.
   *
   * @param {string} id
   */
  #activate(id) {
    this.#show(id)
    this.activeIdValue = id
    this.dispatch("active-change", { detail: { id } })
  }

  /**
   * Marks the link for id active (data-active and aria-current), and no
   * other; the bar follows the mark.
   *
   * @param {string} id
   */
  #show(id) {
    this.#active = id || ""
    for (const link of this.#links()) {
      const on = link.getAttribute(ID) === this.#active
      if (on === link.hasAttribute("data-active")) continue
      if (on) {
        link.setAttribute("data-active", "")
        link.setAttribute("aria-current", "location")
      } else {
        link.removeAttribute("data-active")
        link.removeAttribute("aria-current")
      }
    }
  }

  /** @returns {HTMLAnchorElement[]} the links in order */
  #links() {
    return this.hasListTarget ? [...this.listTarget.querySelectorAll(LINK)] : []
  }

  /** @returns {string[]} the headings' ids in order */
  #ids() {
    return this.#links().map((link) => link.getAttribute(ID))
  }

  /** Lists from:'s headings now and each time they change. */
  #observe() {
    this.#render(this.#collect())
    const container = document.querySelector(this.fromValue)
    if (!container) return
    this.#observer = new MutationObserver(() => this.#render(this.#collect()))
    this.#observer.observe(container, {
      childList: true, subtree: true, characterData: true, attributes: true, attributeFilter: ["id"]
    })
  }

  /**
   * from:'s h1-h6 with an id and text, in order: the heading's id, its
   * trimmed text and its level. A heading without an id is left out.
   *
   * @returns {{ id: string, label: string, level: number }[]}
   */
  #collect() {
    const container = document.querySelector(this.fromValue)
    if (!container) return []
    const items = []
    for (const heading of container.querySelectorAll(HEADINGS)) {
      const label = heading.textContent?.trim() ?? ""
      if (!label || !heading.id) continue
      items.push({ id: heading.id, label, level: Number(heading.tagName.slice(1)) })
    }
    return items
  }

  /**
   * Writes the list again from items, copying the template's row, when
   * they differ from what it shows; keeps the active item when it is still
   * listed, else the first.
   *
   * @param {{ id: string, label: string, level: number }[]} items
   */
  #render(items) {
    const signature = JSON.stringify(items)
    if (signature === this.#signature) return
    this.#signature = signature

    const rows = items.map((item) => {
      const row = this.templateTarget.content.firstElementChild.cloneNode(true)
      const link = row.querySelector("a")
      link.setAttribute("href", `#${item.id}`)
      link.setAttribute("data-level", String(Math.min(6, Math.max(1, item.level))))
      link.setAttribute(ID, item.id)
      const label = link.firstElementChild
      label.textContent = item.label
      const dir = direction(item.label)
      if (dir) label.setAttribute("dir", dir)
      return row
    })
    this.listTarget.replaceChildren(...rows)

    const ids = items.map((item) => item.id)
    const wanted = this.controlledValue ? this.activeIdValue : this.#active
    this.#show(ids.includes(wanted) ? wanted : ids[0] || "")
    if (this.controlledValue) return
    if (this.#active) this.activeIdValue = this.#active
    if (this.#booted) this.#schedule()
  }
}
