// The shortcut's platform flip. The server renders what every platform but
// Apple's shows (Ctrl, Alt, Shift, Win) and the spoken name that goes with
// it ("Control + K"), and writes into this controller's values what an
// Apple platform shows instead: each key's text (⌘ for mod and meta, ⌃ ⌥ ⇧
// for ctrl, alt and shift) and the name that speaks mod as Command. On an
// Apple platform the controller writes those; elsewhere it writes nothing.
// A morph puts the server's text back, so the flip runs again after one.
//
// Adapted from Astryx's Kbd (MIT, Copyright (c) 2026 Meta Platforms, Inc.),
// https://github.com/meta/astryx, packages/core/src/Kbd/Kbd.tsx at v0.7.22,
// with its platform test from packages/core/src/utils/isApplePlatform.ts.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["key"]
  static values = { appleKeys: Array, appleLabel: String }

  /** Shows the Apple keys and name when the platform is Apple's. */
  connect() {
    this.#flip()
  }

  /** A morph put the server's text back: flips again once it has finished. */
  morphed() {
    queueMicrotask(() => this.#flip())
  }

  /** Writes each key's Apple text and the Apple name where they differ from what shows. */
  #flip() {
    if (!isApplePlatform()) return

    this.keyTargets.forEach((key, index) => {
      const shown = this.appleKeysValue[index]
      if (typeof shown === "string" && key.textContent !== shown) key.textContent = shown
    })
    const name = this.appleLabelValue
    if (name && this.element.getAttribute("aria-label") !== name) this.element.setAttribute("aria-label", name)
  }
}

/**
 * Whether the browser runs on macOS or iOS: the client hints' platform when
 * they name one ("" and "Unknown" name none), else navigator.platform.
 *
 * @returns {boolean}
 */
function isApplePlatform() {
  if (typeof navigator === "undefined") return false

  const hints = "userAgentData" in navigator ? navigator.userAgentData : null
  if (hints && typeof hints === "object" && "platform" in hints) {
    const named = typeof hints.platform === "string" ? hints.platform.trim() : ""
    if (named !== "" && named.toLowerCase() !== "unknown") return /mac/i.test(named)
  }
  return /Mac|iPhone|iPad|iPod/.test(navigator.platform ?? "")
}
