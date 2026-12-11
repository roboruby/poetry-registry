// App shell: the skip link's focus, the auto height's held side panel,
// and the phone drawer. The phone form itself is the stylesheet's (a media
// query), so the page renders it with no script. When the toggle is
// pressed, this moves the real nodes into the drawer before the sheet
// opens: the bar's heading over the drawer's header row, the bar's start
// and center links into the rows, and the side navigation after them (with
// no bar, its header becomes the drawer's heading). What the bar showed
// leaves an inert copy behind, so it looks the same under the scrim. When
// the sheet closes, everything goes back where it was, so no id or
// landmark is ever in the page twice and each navigation's own controller
// keeps working. A row followed in the drawer closes it; a disclosure, a
// disabled row and a link opened elsewhere (a modified click the row did
// not cancel) do not.
// Crossing to the wide form closes the drawer.
//
// Adapted from Astryx's AppShell (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/AppShell/
// AppShell.tsx, AppShellMobileContext.tsx and
// useCloseMobileDrawerOnActivate.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"

const SHEET = "poetry--core--sheet"
// Below each width the shell takes its phone form; equality is wide.
const BREAKPOINTS = { sm: 640, md: 768, lg: 1024, xl: 1280, "2xl": 1536 }
const TOP_NAV = '[data-slot="astryx-component-top-nav"]'
const SIDE_NAV = '[data-slot="astryx-component-side-nav"]'
// What counts as a navigation row in the drawer, and the rows that only
// open something in place.
const ROW = '[data-slot="astryx-component-top-nav-item"], .astryx-component-side-nav-row, .astryx-component-side-nav-primary'
const IN_PLACE = '[aria-expanded], [aria-controls], [aria-haspopup], [aria-disabled="true"], :disabled'
// What an inert copy must not keep: ids, wiring and references by id.
const SCRUBBED = ["id", "name", "for", "data-controller", "data-action", "aria-controls", "aria-labelledby", "aria-describedby", "aria-owns", "popovertarget"]

export default class extends Controller {
  static targets = ["header", "main", "toggle", "heading", "drawer", "items", "sideHolder"]
  static values = { breakpoint: String }

  connect() {
    this.moves = []
    const scope = scopeOf(this)
    const dialog = this.hasDrawerTarget ? this.drawerTarget.closest("dialog") : null

    if (dialog) scope.listen(dialog, "close", () => this.restore())
    useBeforeCache(this, () => this.restore())

    const width = BREAKPOINTS[this.breakpointValue]
    if (width && typeof window.matchMedia === "function") {
      const query = window.matchMedia(`(width < ${width}px)`)
      scope.listen(query, "change", () => { if (!query.matches) this.close() })
    }

    if (this.element.dataset.height === "auto" && this.hasHeaderTarget && typeof ResizeObserver === "function") {
      const observer = new ResizeObserver(() => this.#writeHeaderHeight())
      observer.observe(this.headerTarget)
      scope.defer(() => observer.disconnect())
    }
  }

  disconnect() {
    this.restore()
    teardown(this)
  }

  /**
   * The skip link: focuses main without changing the address.
   *
   * @param {MouseEvent} event
   */
  skip(event) {
    if (!this.hasMainTarget) return
    event.preventDefault()
    this.mainTarget.focus()
  }

  /** The toggle, before the sheet opens: moves the navigation in. */
  fill() {
    if (this.moves.length) return

    const topNav = this.element.querySelector(`[data-slot="astryx-component-app-shell-bar"] ${TOP_NAV}`)
    const sideNav = this.element.querySelector(`[data-slot="astryx-component-app-shell-side"] ${SIDE_NAV}`)

    if (topNav) {
      const heading = topNav.querySelector('[data-slot="astryx-component-top-nav-heading"]')
      if (heading) this.#move(heading, this.headingTarget, { copy: true })
      for (const region of topNav.querySelectorAll('[data-slot="astryx-component-top-nav-start"], [data-slot="astryx-component-top-nav-center"]')) {
        for (const node of [...region.children]) this.#move(node, this.itemsTarget)
      }
      if (sideNav) this.#move(sideNav, this.sideHolderTarget)
    } else if (sideNav) {
      // The side navigation is the bar: it leaves a copy, then its header
      // moves on to the drawer's heading.
      this.#move(sideNav, this.sideHolderTarget, { copy: true })
      const header = sideNav.querySelector(":scope > .astryx-component-side-nav-sticky-top > .astryx-component-side-nav-header")
      if (header) this.#move(header, this.headingTarget)
    }

    if (this.hasToggleTarget) this.toggleTarget.setAttribute("aria-expanded", "true")
  }

  /** Puts every moved node back where it was, newest first. */
  restore() {
    while (this.moves?.length) {
      const { node, holder } = this.moves.pop()
      const home = holder.parentNode

      if (home) home.replaceChild(node, holder)
      else node.remove() // its home was replaced (a morph): drop it rather than strand it
    }
    if (this.hasToggleTarget) this.toggleTarget.setAttribute("aria-expanded", "false")
  }

  /**
   * A click in the drawer: a navigation row followed closes it.
   *
   * @param {MouseEvent} event
   */
  activate(event) {
    const control = event.target.closest("a[href], button")
    if (!control || !this.drawerTarget.contains(control) || !control.matches(ROW)) return
    if (control.matches(IN_PLACE)) return
    // A modified click on a link opens it elsewhere, so the drawer stays;
    // one the row's own handler cancelled opens nothing, so it closes.
    const modified = event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey
    if (control.hasAttribute("href") && modified && !event.defaultPrevented) return

    this.close()
  }

  /** Closes the drawer; its close event brings the nodes back. */
  close() {
    const root = this.hasDrawerTarget ? this.drawerTarget.closest('[data-slot="sheet"]') : null
    const sheet = root && this.application.getControllerForElementAndIdentifier(root, SHEET)

    if (sheet) sheet.close()
    else this.restore()
  }

  // Moves node into place, leaving an inert copy (copy: true) or a
  // comment where it was.
  #move(node, place, { copy = false } = {}) {
    const holder = copy ? this.#inertCopy(node) : document.createComment("astryx-component-app-shell")
    node.parentNode.insertBefore(holder, node)
    place.append(node)
    this.moves.push({ node, holder })
  }

  #inertCopy(node) {
    const copy = node.cloneNode(true)
    for (const element of [copy, ...copy.querySelectorAll("*")]) {
      for (const name of SCRUBBED) element.removeAttribute(name)
      for (const { name } of [...element.attributes]) {
        if (name.endsWith("-target") && name.startsWith("data-")) element.removeAttribute(name)
      }
    }
    copy.inert = true
    copy.setAttribute("aria-hidden", "true")
    return copy
  }

  // The header's height, for the side panel held under it.
  #writeHeaderHeight() {
    this.element.style.setProperty("--astryx-component-app-shell-header-height", `${this.headerTarget.offsetHeight}px`)
  }
}
