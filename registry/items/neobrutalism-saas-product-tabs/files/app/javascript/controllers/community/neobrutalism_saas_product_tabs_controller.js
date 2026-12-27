// The product tabs section. Three jobs:
//
// - Autoplay. While the tab set is in view (the browser's 40% crossing, as
//   the original observes it) the active tab's bar fills over the duration
//   the server hands down, then the next tab opens (the last wraps to the
//   first). Out of view the bar pauses where it is. The first tab a person
//   picks (a click or the keyboard) stops it for good and the bar goes.
//   Under reduced motion it never starts, and no bar shows. The bar shows
//   while the section carries data-autoplay; its fill is a Web Animation, so
//   no style attribute is written.
// - The roadmap: hovering, focusing or clicking a bar selects it
//   (aria-pressed) and writes its name, status, owner and progress into the
//   detail row; the square's fill and the meter's width are classes the bar
//   carries, swapped here.
// - The analytics chart: hovering, focusing or clicking a week selects it
//   and writes its numbers into the live line.
// - The automations: a rule's look follows its switch in the stylesheet;
//   this writes the rule's On or Off word and the title's count of active
//   rules from the switches.
//
// A Turbo morph puts the server's markup back, so all of it is applied again
// after one.
//
// Adapted from neobrutalism components' saas-product-tabs (MIT, Copyright
// (c) 2023 Samuel Breznjak), https://github.com/ekmas/neobrutalism-components.
import { Controller } from "@hotwired/stimulus"

const TABS = '[data-slot="tabs"]'
const TRIGGER = '[data-slot="tabs-trigger"]'
const SWITCH = '[data-slot="switch"]'

/** Whether motion is reduced: data-motion on <html> ("reduce" or "full") over the visitor's setting. */
function reducedMotion() {
  const setting = document.documentElement.dataset.motion
  return setting === "reduce" || (setting !== "full" && window.matchMedia("(prefers-reduced-motion: reduce)").matches)
}

export default class extends Controller {
  static targets = [
    "progress", "bar", "detailSquare", "detailName", "detailStatus", "detailOwner", "detailMeter", "detailPercent",
    "week", "weekNumber", "weekClosed", "weekOpened", "rule", "ruleWord", "activeCount"
  ]
  static values = { duration: { type: Number, default: 6000 }, onWord: String, offWord: String }

  connect() {
    this.tabSet = this.element.querySelector(TABS)
    this.current = this.#activeValue()
    this.barIndex = Math.max(0, this.barTargets.findIndex((bar) => bar.getAttribute("aria-pressed") === "true"))
    this.weekIndex = Math.max(0, this.weekTargets.findIndex((week) => week.getAttribute("aria-pressed") === "true"))
    this.morphQueued = false
    this.inView = false
    this.advancing = false
    this.playing = !reducedMotion() && Boolean(this.tabSet)

    this.#applyBar()
    this.#applyWeek()
    this.#applyRules()
    this.#applyAutoplay()

    if (!this.playing) return
    this.observer = new IntersectionObserver(([entry]) => {
      this.inView = entry.isIntersecting
      this.#playOrPause()
    }, { threshold: 0.4 })
    this.observer.observe(this.tabSet)
    this.#startBar()
  }

  disconnect() {
    this.observer?.disconnect()
    this.observer = null
    this.animation?.cancel()
    this.animation = null
  }

  // The tab set's change: the controller's own advance, or a person's pick,
  // which ends autoplay. A click on the tab already open changes nothing.
  tabChanged(event) {
    if (event.target !== this.tabSet || this.advancing) return
    const value = event.detail?.value
    if (value === this.current) return
    this.current = value
    this.#stop()
  }

  pickBar(event) {
    const index = this.barTargets.indexOf(event.currentTarget)
    if (index < 0 || index === this.barIndex) return
    this.barIndex = index
    this.#applyBar()
  }

  pickWeek(event) {
    const index = this.weekTargets.indexOf(event.currentTarget)
    if (index < 0 || index === this.weekIndex) return
    this.weekIndex = index
    this.#applyWeek()
  }

  ruleChanged() {
    this.#applyRules()
  }

  morphed() {
    if (this.morphQueued) return
    this.morphQueued = true
    queueMicrotask(() => {
      this.morphQueued = false
      this.#applyBar()
      this.#applyWeek()
      this.#applyRules()
      this.#applyAutoplay()
      // A morph that brought another tab back runs its bar from empty.
      const active = this.#activeValue()
      if (active !== this.current) {
        this.current = active
        if (this.playing) this.#startBar()
      }
    })
  }

  #triggers() {
    return this.tabSet ? [...this.tabSet.querySelectorAll(TRIGGER)] : []
  }

  #activeValue() {
    return this.#triggers().find((trigger) => trigger.hasAttribute("data-active"))?.dataset.value
  }

  #applyAutoplay() {
    if (this.playing) this.element.setAttribute("data-autoplay", "")
    else this.element.removeAttribute("data-autoplay")
  }

  // A new run of the active tab's bar, from empty: paused until in view.
  #startBar() {
    this.animation?.cancel()
    this.animation = null
    if (!this.playing) return
    const trigger = this.#triggers().find((each) => each.hasAttribute("data-active"))
    const fill = this.progressTargets.find((each) => trigger?.contains(each))
    if (!fill) return

    const animation = fill.animate([{ transform: "scaleX(0)" }, { transform: "scaleX(1)" }],
                                   { duration: this.durationValue, fill: "both" })
    animation.pause()
    animation.onfinish = () => {
      if (this.animation === animation) this.#advance()
    }
    this.animation = animation
    this.#playOrPause()
  }

  #playOrPause() {
    const animation = this.animation
    if (!animation || animation.playState === "finished") return
    if (this.inView) animation.play()
    else animation.pause()
  }

  // Opens the next tab through the tab set's own controller.
  #advance() {
    const triggers = this.#triggers()
    const index = triggers.findIndex((trigger) => trigger.hasAttribute("data-active"))
    const next = triggers[(index + 1) % triggers.length]?.dataset.value
    const tabs = this.application.getControllerForElementAndIdentifier(this.tabSet, "poetry--core--tabs")
    if (!next || !tabs) return

    this.advancing = true
    try {
      tabs.setValue(next)
    } finally {
      this.advancing = false
    }
    this.current = this.#activeValue()
    this.#startBar()
  }

  #stop() {
    if (!this.playing) return
    this.playing = false
    this.observer?.disconnect()
    this.observer = null
    this.animation?.cancel()
    this.animation = null
    this.#applyAutoplay()
  }

  #applyBar() {
    const selected = this.barTargets[this.barIndex]
    if (!selected) return
    this.barTargets.forEach((bar) => this.#press(bar, bar === selected))

    const data = selected.dataset
    if (this.hasDetailSquareTarget) this.#swap(this.detailSquareTarget, this.barTargets.map((bar) => bar.dataset.fill), data.fill)
    if (this.hasDetailMeterTarget) this.#swap(this.detailMeterTarget, this.barTargets.map((bar) => bar.dataset.meter), data.meter)
    if (this.hasDetailNameTarget) this.#write(this.detailNameTarget, data.name)
    if (this.hasDetailStatusTarget) this.#write(this.detailStatusTarget, data.status)
    if (this.hasDetailOwnerTarget) this.#write(this.detailOwnerTarget, data.owner)
    if (this.hasDetailPercentTarget) this.#write(this.detailPercentTarget, data.progress)
  }

  #applyWeek() {
    const selected = this.weekTargets[this.weekIndex]
    if (!selected) return
    this.weekTargets.forEach((week) => this.#press(week, week === selected))

    const data = selected.dataset
    if (this.hasWeekNumberTarget) this.#write(this.weekNumberTarget, data.week)
    if (this.hasWeekClosedTarget) this.#write(this.weekClosedTarget, data.closed)
    if (this.hasWeekOpenedTarget) this.#write(this.weekOpenedTarget, data.opened)
  }

  // Each rule's word, and the count of rules on, read from the switches.
  #applyRules() {
    let active = 0
    this.ruleTargets.forEach((rule) => {
      const on = rule.querySelector(SWITCH)?.getAttribute("aria-checked") === "true"
      if (on) active += 1
      const word = this.ruleWordTargets.find((each) => rule.contains(each))
      if (word) this.#write(word, on ? this.onWordValue : this.offWordValue)
    })
    if (this.hasActiveCountTarget) this.#write(this.activeCountTarget, String(active))
  }

  #press(button, pressed) {
    const value = String(pressed)
    if (button.getAttribute("aria-pressed") !== value) button.setAttribute("aria-pressed", value)
  }

  #write(element, text) {
    if (text !== undefined && element.textContent !== text) element.textContent = text
  }

  // Puts the one class of a set on the element, and takes the others off.
  #swap(element, classes, wanted) {
    classes.forEach((name) => {
      if (name && name !== wanted && element.classList.contains(name)) element.classList.remove(name)
    })
    if (wanted && !element.classList.contains(wanted)) element.classList.add(wanted)
  }
}
