// Loading carousel: a tip per picture on Poetry's carousel, moving on by
// itself. Every interval it glides the carousel's viewport to the next
// picture (0.6 s, easing out, snapping held off meanwhile) and back round
// to the first after the last; the bars mark the tips before as complete
// and the new one as current, and the current bar's fill grows over the
// interval. The fill's animation is the timer: it pauses while the
// carousel is off screen or the tab is hidden, and goes on from where it
// was. A bar, the previous and next buttons (which wrap round) and the
// arrow keys at either end move it too, and the wait starts over; a swipe
// or Poetry's own paging moves the picture, and the bars and words follow
// the picture nearest the start. Under reduced motion there is no timer
// and every move is at once. Words a press brings in are read out; words
// the timer brings in are not. Every change dispatches
// community--cult-ui-loading-carousel:change with the tip's index.
//
// Adapted from cult-ui's loading-carousel (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"
import { useInView } from "@poetry/controllers/behaviors/in_view"
import { useMutation } from "@poetry/controllers/behaviors/mutation"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// How long a glide to the next picture takes (ms).
const GLIDE = 600
const VIEWPORT = '[data-slot="carousel-content"]'
const SLIDE = '[data-slot="carousel-item"]'

export default class extends Controller {
  static targets = ["indicator", "fill", "caption", "words"]
  static values = {
    interval: { type: Number, default: 4500 },
    progress: { type: Boolean, default: true }
  }

  #index = 0
  #viewport = null
  #clock = null
  #glide = null
  #frame = 0
  #onScreen = true
  #pending = false

  connect() {
    this.#viewport = this.element.querySelector(VIEWPORT)
    if (!this.#viewport) return

    const scope = scopeOf(this)
    scope.listen(this.#viewport, "scroll", () => this.#scrolled(), { passive: true })
    // A person taking hold of the carousel ends a glide where it is, and
    // snapping settles it; a wheel turned up or down scrolls the page past.
    scope.listen(this.#viewport, "pointerdown", () => this.#stopGlide())
    scope.listen(this.#viewport, "touchstart", () => this.#stopGlide(), { passive: true })
    scope.listen(this.#viewport, "wheel", (event) => {
      if (Math.abs(event.deltaX) > Math.abs(event.deltaY)) this.#stopGlide()
    }, { passive: true })
    scope.listen(document, "visibilitychange", () => this.#run())
    const query = typeof window.matchMedia === "function" ? window.matchMedia(REDUCE_QUERY) : null
    if (query) scope.listen(query, "change", () => this.#restart())
    useMutation(this, document.documentElement, () => this.#restart(), { attributes: true, attributeFilter: ["data-motion"] })
    useInView(this, this.element, (inView) => {
      this.#onScreen = inView
      this.#run()
    })
    scope.defer(() => {
      this.#stopClock()
      this.#stopGlide()
      cancelAnimationFrame(this.#frame)
      this.#frame = 0
    })

    this.#index = this.#nearest()
    this.#paint()
    this.#restart()
  }

  disconnect() {
    teardown(this)
  }

  // A bar's click: its tip.
  go(event) {
    const index = this.indicatorTargets.indexOf(event.currentTarget)
    if (index >= 0) this.#move(index)
  }

  // The previous button: the tip before, the last from the first.
  previous() {
    this.#move(this.#wrap(this.#index - 1))
  }

  // The next button: the tip after, the first from the last.
  next() {
    this.#move(this.#wrap(this.#index + 1))
  }

  // The carousel's arrow keys page it; at either end they wrap round.
  keydown(event) {
    if (!event.target.closest?.('[data-slot="carousel"]')) return
    const last = this.#count() - 1
    if (event.key === "ArrowRight" && this.#index === last) this.#move(0)
    else if (event.key === "ArrowLeft" && this.#index === 0) this.#move(last)
  }

  // A morph puts the server's first tip back: show this one again.
  morphed() {
    if (this.#pending) return
    this.#pending = true
    queueMicrotask(() => {
      this.#pending = false
      if (this.#glide && !this.element.hasAttribute("data-gliding")) this.element.setAttribute("data-gliding", "")
      this.#paint()
    })
  }

  // A press: glide to the tip, show it and read it out.
  #move(index) {
    this.#glideTo(index)
    if (index !== this.#index) this.#show(index, true)
  }

  // Marks the tip shown, starts the wait over and says so.
  #show(index, pressed) {
    this.#index = index
    this.#announce(pressed)
    this.#paint()
    this.#restart()
    this.dispatch("change", { detail: { index } })
  }

  // The bars, the words and the count for the current tip. A focused
  // link that is about to hide hands its focus on first.
  #paint() {
    const current = this.#index
    this.indicatorTargets.forEach((indicator, index) => {
      const state = index < current ? "complete" : index === current ? "current" : "upcoming"
      if (indicator.getAttribute("data-state") !== state) indicator.setAttribute("data-state", state)
      if (index === current) {
        if (indicator.getAttribute("aria-current") !== "true") indicator.setAttribute("aria-current", "true")
      } else if (indicator.hasAttribute("aria-current")) {
        indicator.removeAttribute("aria-current")
      }
    })
    const shown = this.wordsTargets[current]
    const focused = this.wordsTargets.find((words) => words !== shown && words.contains(document.activeElement))
    if (shown?.hidden) shown.hidden = false
    if (focused) (shown?.matches("a[href]") ? shown : this.indicatorTargets[current])?.focus({ preventScroll: true })
    this.wordsTargets.forEach((words, index) => {
      const hidden = index !== current
      if (words.hidden !== hidden) words.hidden = hidden
    })
  }

  // The timer for the tip shown, drawn as its bar's fill when bars fill.
  #restart() {
    this.#stopClock()
    if (this.#reduced() || this.#count() < 2 || !(this.intervalValue > 0)) return

    const fill = this.progressValue ? this.fillTargets[this.#index] ?? null : null
    const keyframes = fill ? [{ scale: "0 1" }, { scale: "1 1" }] : []
    const clock = new Animation(new KeyframeEffect(fill, keyframes, { duration: this.intervalValue, easing: "linear" }),
      document.timeline)
    clock.onfinish = () => {
      if (this.#clock !== clock) return
      this.#clock = null
      this.#advance()
    }
    this.#clock = clock
    this.#run()
  }

  // Runs the timer while the carousel is on screen and the tab is shown.
  #run() {
    const clock = this.#clock
    if (!clock) return
    const going = this.#onScreen && !document.hidden
    if (going && clock.playState !== "running") clock.play()
    else if (!going && clock.playState !== "paused") clock.pause()
  }

  #stopClock() {
    const clock = this.#clock
    this.#clock = null
    clock?.cancel()
  }

  // The timer's end: the next tip, quietly.
  #advance() {
    const index = this.#wrap(this.#index + 1)
    this.#glideTo(index)
    this.#show(index, false)
  }

  // Scrolls the viewport to a tip: a glide with motion, at once without.
  #glideTo(index) {
    this.#stopGlide()
    const viewport = this.#viewport
    const slide = this.#slides()[index]
    if (!viewport || !slide) return

    const from = viewport.scrollLeft
    const to = from + this.#offset(slide)
    if (Math.abs(to - from) < 1) return
    if (this.#reduced()) {
      viewport.scrollTo({ left: to, behavior: "instant" })
      return
    }

    this.element.setAttribute("data-gliding", "")
    const start = performance.now()
    const glide = { frame: 0 }
    const step = (now) => {
      const progress = Math.min(1, (now - start) / GLIDE)
      viewport.scrollLeft = from + (to - from) * (1 - (1 - progress) ** 3)
      if (progress < 1) glide.frame = requestAnimationFrame(step)
      else this.#stopGlide()
    }
    glide.frame = requestAnimationFrame(step)
    this.#glide = glide
  }

  #stopGlide() {
    const glide = this.#glide
    if (!glide) return
    this.#glide = null
    cancelAnimationFrame(glide.frame)
    this.element.removeAttribute("data-gliding")
  }

  // The viewport scrolled: outside a glide, the picture nearest the start is the tip.
  #scrolled() {
    if (this.#glide || this.#frame) return
    this.#frame = requestAnimationFrame(() => {
      this.#frame = 0
      if (this.#glide) return
      const index = this.#nearest()
      if (index !== this.#index) this.#show(index, true)
    })
  }

  // Whether the words that come in next are read out.
  #announce(polite) {
    if (!this.hasCaptionTarget) return
    const live = polite ? "polite" : "off"
    if (this.captionTarget.getAttribute("aria-live") !== live) this.captionTarget.setAttribute("aria-live", live)
  }

  // The slide nearest the viewport's start edge.
  #nearest() {
    if (!this.#viewport) return 0
    const left = this.#viewport.getBoundingClientRect().left
    let nearest = 0
    let distance = Infinity
    this.#slides().forEach((slide, index) => {
      const gap = Math.abs(slide.getBoundingClientRect().left - left)
      if (gap < distance) {
        nearest = index
        distance = gap
      }
    })
    return nearest
  }

  // How far the viewport scrolls to bring a slide to its snap place.
  #offset(slide) {
    const margin = parseFloat(getComputedStyle(slide).scrollMarginLeft) || 0
    return slide.getBoundingClientRect().left - margin - this.#viewport.getBoundingClientRect().left
  }

  #slides() {
    return this.#viewport ? [...this.#viewport.querySelectorAll(SLIDE)] : []
  }

  #count() {
    return this.#slides().length
  }

  #wrap(index) {
    const count = this.#count()
    return count ? (index + count) % count : 0
  }

  // The page's motion setting: data-motion on <html> over the media query.
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return typeof window.matchMedia === "function" && window.matchMedia(REDUCE_QUERY).matches
  }
}
