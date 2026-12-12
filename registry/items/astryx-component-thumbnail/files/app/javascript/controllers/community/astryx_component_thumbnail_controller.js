// Thumbnail: the picture's button dispatches open, and the close button a
// cancelable remove; unless a listener cancels it, the thumbnail leaves the
// page, and when focus was inside it, focus goes to the next thumbnail's
// close button in the same parent (or list), else the previous one's. An
// Open or close button that cannot act (a disabled thumbnail, or Open while
// it uploads) keeps its tab stop: its click stops there and does nothing,
// and Enter and Space make no click. A picture that fails to load, before
// or after connect, is hidden, so the silhouette behind it shows, and a
// morph that shows it again has it hidden again. An upload that starts
// (on connect, or a morph that adds the spinner) is announced once,
// politely.
//
// Adapted from Astryx's Thumbnail (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/Thumbnail/Thumbnail.tsx
// and hooks/useBusyAnnouncement.ts at v0.7.22. The original's onClick is
// the open event and its onRemove the remove event.
import { Controller } from "@hotwired/stimulus"

const THUMBNAIL = ".astryx-component-thumbnail"
const REMOVE = "[data-astryx-component-thumbnail-remove]"
const OPEN = '[data-slot="astryx-component-thumbnail-open"]'
const IMAGE = '[data-slot="astryx-component-thumbnail-image"]'
const OVERLAY = '[data-slot="astryx-component-thumbnail-overlay"]'
const ANNOUNCEMENT = '[data-slot="astryx-component-thumbnail-announcement"]'

export default class extends Controller {
  static values = { label: String }
  static events = [ "open", "remove" ]

  /** Listens for a failed picture and a morph, and hides one that already failed. */
  connect() {
    this.onFailure = (event) => this.hideFailed(event)
    this.onMorph = () => this.morphed()
    // A failed load's error event does not bubble; the capture phase sees it.
    this.element.addEventListener("error", this.onFailure, true)
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.hideBroken()
    this.busy = this.#uploading()
    if (this.busy) this.#announce()
  }

  /** Stops listening. */
  disconnect() {
    this.element.removeEventListener("error", this.onFailure, true)
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  /**
   * The picture's click: an Open that cannot act does nothing and keeps the
   * click from anything around it; a button dispatches open; a link goes.
   *
   * @param {MouseEvent} event
   */
  open(event) {
    const control = event.currentTarget
    if (this.#inert(control)) {
      event.preventDefault()
      event.stopImmediatePropagation()
      return
    }
    if (control.tagName === "BUTTON") this.dispatch("open", { detail: this.#detail() })
  }

  /**
   * The close button's click, which never reaches anything around it:
   * dispatches remove and, unless it is cancelled, takes the thumbnail away.
   *
   * @param {MouseEvent} event
   */
  remove(event) {
    event.stopPropagation()
    if (this.#inert(event.currentTarget)) {
      event.preventDefault()
      event.stopImmediatePropagation()
      return
    }

    const removal = this.dispatch("remove", { cancelable: true, detail: this.#detail() })
    if (removal.defaultPrevented) return

    // Focus moves before the thumbnail goes, so nothing sees it fall to the page.
    const next = this.element.contains(document.activeElement) ? this.#neighbour() : null
    next?.focus()
    this.#frame().remove()
  }

  /**
   * Enter and Space on a control that cannot act make no click.
   *
   * @param {KeyboardEvent} event
   */
  holdKey(event) {
    if ((event.key === "Enter" || event.key === " ") && this.#inert(event.currentTarget)) event.preventDefault()
  }

  /**
   * Hides the picture whose load just failed.
   *
   * @param {Event} event
   */
  hideFailed(event) {
    if (event.target instanceof HTMLImageElement && event.target.matches(IMAGE)) event.target.hidden = true
  }

  /** Hides the picture when it has already finished loading and failed. */
  hideBroken() {
    const image = this.element.querySelector(IMAGE)
    if (!image || !image.complete || image.hidden) return

    image.decode().catch(() => {
      if (image.complete && image.naturalWidth === 0) image.hidden = true
    })
  }

  /** After a morph: a failed picture stays hidden, and an upload that started is announced. */
  morphed() {
    if (this.morphQueued) return

    this.morphQueued = true
    queueMicrotask(() => {
      this.morphQueued = false
      this.hideBroken()
      const uploading = this.#uploading()
      if (uploading && !this.busy) this.#announce()
      this.busy = uploading
    })
  }

  /** @returns {boolean} whether the control says it cannot act */
  #inert(control) {
    return control.getAttribute("aria-disabled") === "true"
  }

  /** @returns {{ label: string, src: string | null }} what the events carry */
  #detail() {
    return { label: this.labelValue, src: this.element.querySelector(IMAGE)?.getAttribute("src") ?? null }
  }

  /** @returns {boolean} whether the upload scrim shows */
  #uploading() {
    return this.element.querySelector(OVERLAY) !== null
  }

  /** Says the region's words a frame after clearing it, so a repeat is heard. */
  #announce() {
    const region = this.element.querySelector(ANNOUNCEMENT)
    if (!region) return

    region.textContent = ""
    requestAnimationFrame(() => {
      region.textContent = region.dataset.loadingText || "Loading"
    })
  }

  /** @returns {Element} what leaves the page: the tooltip round the thumbnail, or the thumbnail */
  #frame() {
    if (!this.element.matches('[data-slot="tooltip-trigger"]')) return this.element

    return this.element.closest('[data-slot="tooltip"]') ?? this.element
  }

  /**
   * The control focus moves to: the next thumbnail's close button in the
   * same parent, else the previous one's; a thumbnail with no close button
   * that can act offers its Open.
   *
   * @returns {HTMLElement | null}
   */
  #neighbour() {
    const frame = this.#frame()
    const group = frame.parentElement?.closest("ul, ol") ?? frame.parentElement
    if (!group) return null

    const thumbnails = [ ...group.querySelectorAll(THUMBNAIL) ]
    const index = thumbnails.indexOf(this.element)
    const ordered = [ ...thumbnails.slice(index + 1), ...thumbnails.slice(0, index).reverse() ]
    for (const thumbnail of ordered) {
      const target = thumbnail.querySelector(`${REMOVE}:not([aria-disabled="true"])`) ??
        thumbnail.querySelector(`${OPEN}:not([aria-disabled="true"])`)
      if (target) return target
    }
    return null
  }
}
