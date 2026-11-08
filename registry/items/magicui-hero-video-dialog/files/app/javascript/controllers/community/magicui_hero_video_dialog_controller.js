// Hero video dialog: a thumbnail that opens a video in a native modal
// <dialog> (the platform's focus trap, Escape and top layer). Opening
// shows the dialog, gives the player iframe its src and locks the page's
// scroll; the dialog's data-open runs the entrance keyframes. Closing
// (Escape, the close button, or a click anywhere outside the player)
// flips it to data-closed, holds it through the exit keyframes, then
// closes it and removes the iframe's src so the video stops. Dispatches
// community--magicui-hero-video-dialog:open and :close. The Turbo cache
// gets the closed dialog, and a morph gets back what this controller
// wrote.
//
// Adapted from magicui/hero-video-dialog (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { useBeforeCache } from "@poetry/controllers/behaviors/before_cache"
import { useListen } from "@poetry/controllers/behaviors/listen"
import { useScrollLock } from "@poetry/controllers/behaviors/scroll_lock"
import { exitPresence } from "@poetry/controllers/helpers/presence"
import { teardown } from "@poetry/controllers/helpers/scope"
import { setState } from "@poetry/controllers/helpers/state"

export default class extends Controller {
  static targets = ["trigger", "content", "video"]
  static events = ["open", "close"]

  #open = false
  #exit = null
  #scrollLock = null

  connect() {
    this.#scrollLock = useScrollLock(this)
    useListen(this, this.element, "turbo:morph-element", (event) => {
      if (event.target === this.element || this.element.contains(event.target)) this.#reapply()
    })
    useBeforeCache(this, () => this.#rest())
  }

  disconnect() {
    this.#abandonExit()
    teardown(this)
  }

  /** Opens the dialog and loads the player. */
  open() {
    if (this.#open) return

    this.#abandonExit()
    this.#open = true
    this.#show()
    this.dispatch("open")
  }

  /**
   * Closes the dialog after its exit animation. Escape's cancel, the close
   * button and any click outside the player land here.
   *
   * @param {Event} [event]
   */
  close(event) {
    if (event?.type === "cancel") event.preventDefault()
    if (!this.#open) return

    this.#open = false
    this.triggerTarget.setAttribute("aria-expanded", "false")
    this.dispatch("close")
    let settled = false
    const abandon = exitPresence(this.contentTarget, {
      onRemove: () => {
        settled = true
        this.#exit = null
        this.#hide()
      }
    })
    if (!settled) this.#exit = abandon
  }

  /** The dialog closed by itself (a browser close request): rest closed. */
  closed() {
    if (this.contentTarget.open) return
    if (this.#open || this.#exit) {
      const wasOpen = this.#open
      this.#rest()
      if (wasOpen) this.dispatch("close")
    }
  }

  #show() {
    const dialog = this.contentTarget
    if (dialog.open && !this.#modal(dialog)) dialog.close()
    if (!dialog.open) dialog.showModal()
    const src = this.videoTarget.dataset.src
    if (src && this.videoTarget.getAttribute("src") !== src) this.videoTarget.setAttribute("src", src)
    // A morph of the body drops the lock's inline overflow: take it again.
    if (document.body.style.overflow !== "hidden") this.#scrollLock.unlock()
    this.#scrollLock.lock()
    setState(dialog, "open")
    this.triggerTarget.setAttribute("aria-expanded", "true")
  }

  #hide() {
    if (this.contentTarget.open) this.contentTarget.close()
    this.videoTarget.removeAttribute("src")
    this.#scrollLock.unlock()
    setState(this.contentTarget, "closed")
    this.triggerTarget.setAttribute("aria-expanded", "false")
  }

  #rest() {
    this.#abandonExit()
    this.#open = false
    this.#hide()
  }

  #reapply() {
    if (this.#open) this.#show()
    else if (!this.#exit) this.#hide()
  }

  #abandonExit() {
    this.#exit?.()
    this.#exit = null
  }

  #modal(dialog) {
    try {
      return dialog.matches(":modal")
    } catch {
      return true
    }
  }
}
