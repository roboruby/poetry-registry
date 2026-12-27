// The stars move, as the original's do: each lives 5 to 15 seconds, then a
// new one takes its place, at a new spot over the text, in either colour,
// with a new size and a new wait of up to 2 seconds before it twinkles.
// The server draws the first stars, so the text never waits for this. As
// the original, the stars stay where they are for visitors who ask for
// reduced motion.
//
// Adapted from Magic UI's sparkles-text (MIT, Copyright (c) Magic UI),
// https://github.com/magicuidesign/magicui.
import { Controller } from "@hotwired/stimulus"
import { teardown } from "@poetry/controllers/helpers/scope"
import { useInterval } from "@poetry/controllers/behaviors/interval"

const TICK = 100

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = ["star"]

  static values = {
    first: String,
    second: String
  }

  connect() {
    this.lives = new Map()
    useInterval(this, () => this.#tick(), TICK)
  }

  disconnect() {
    teardown(this)
  }

  // The original's clock: every tenth of a second each star's life runs
  // down, and a star whose life is over is drawn anew.
  #tick() {
    if (reducedMotion()) return
    for (const star of this.starTargets) {
      if (!this.lives.has(star)) this.lives.set(star, lifespan())
      const left = this.lives.get(star) - TICK / 1000
      if (left > 0) {
        this.lives.set(star, left)
        continue
      }
      this.#reroll(star)
      this.lives.set(star, lifespan())
    }
  }

  // A new star in the old one's place: where, which colour, how big and
  // how long it waits, then its twinkle from the start.
  #reroll(star) {
    const delay = Math.random() * 2
    star.style.left = `${(Math.random() * 100).toFixed(2)}%`
    star.style.top = `${(Math.random() * 100).toFixed(2)}%`
    star.style.color = Math.random() > 0.5 ? this.firstValue : this.secondValue
    star.style.setProperty("--sparkle-scale", (Math.random() + 0.3).toFixed(2))
    star.style.animation = "none"
    void star.getBoundingClientRect()
    star.style.animation = ""
    star.style.animationDelay = `${delay.toFixed(2)}s`
  }
}

function lifespan() {
  return Math.random() * 10 + 5
}
