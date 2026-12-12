// The pricing section's billing switch. Turning the switch off shows every
// plan's monthly price and billing line, and turning it on the yearly ones:
// each of those texts carries both versions (data-monthly and data-yearly,
// worked out on the server from the plans), and the controller writes the
// one in force. The word beside the switch that is in force is marked
// data-active, which the stylesheet sets in bold. The switch itself is the
// state, so after a Turbo morph the section is brought back in line with it.
//
// Adapted from neobrutalism components' saas-pricing (MIT, Copyright (c)
// 2023 Samuel Breznjak), https://github.com/ekmas/neobrutalism-components.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["switch", "text", "period"]

  connect() {
    this.morphQueued = false
    this.#apply()
  }

  bill() {
    this.#apply()
  }

  morphed() {
    if (this.morphQueued) return
    this.morphQueued = true
    queueMicrotask(() => {
      this.morphQueued = false
      this.#apply()
    })
  }

  /** Yearly while the switch is on; yearly too when there is no switch. */
  #period() {
    if (!this.hasSwitchTarget) return "yearly"
    return this.switchTarget.getAttribute("aria-checked") === "false" ? "monthly" : "yearly"
  }

  /** Writes the texts and the bold word for the period in force, where they differ. */
  #apply() {
    const period = this.#period()
    for (const element of this.textTargets) {
      const words = element.dataset[period]
      if (words !== undefined && element.textContent !== words) element.textContent = words
    }
    for (const element of this.periodTargets) {
      const active = element.dataset.period === period
      if (element.hasAttribute("data-active") !== active) element.toggleAttribute("data-active", active)
    }
  }
}
