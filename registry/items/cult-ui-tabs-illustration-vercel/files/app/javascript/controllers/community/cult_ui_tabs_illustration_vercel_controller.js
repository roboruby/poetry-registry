// Tabs illustration vercel: a section of feature buttons, the shown one's
// description open under it and its panel beside them. The shown button's
// bar drains over six seconds on a CSS animation; when it ends this shows
// the next feature, so the bar and the change never disagree. A press
// shows its feature at once, and the new button's bar starts full again
// (a press on the shown one does nothing). Each feature that comes in
// dispatches change with its index and id.
//
// The panel that comes in plays from its start: the Text panel streams
// its reply two characters every 16 ms behind a blinking caret, the Image
// panel's globe runs its SVG animation elements from 0, and the Video
// panel's 32 bars and clock run on one frame loop from 0:00, looping every
// twelve seconds. A panel that leaves stops.
//
// Under reduced motion (the visitor's setting, or data-motion on <html>,
// as Poetry's motion policy reads it) the bar does not drain, so the
// section stays on its feature until a press; the reply shows whole, the
// bars and the clock hold at 0:00, and the globe's timeline is paused on a
// moment that shows every trail lit. A change of the setting is followed.
//
// Adapted from cult-ui's tabs-illustration-vercel (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"
import { scopeOf, teardown } from "@poetry/controllers/helpers/scope"

const REDUCE_QUERY = "(prefers-reduced-motion: reduce)"
// The reply streams this many characters at a time, this often (ms).
const STREAM_STEP = 2
const STREAM_EVERY = 16
// The moment (s) the still globe shows: all seven trails lit on their way.
const GLOBE_STILL = 1
// The video's clock runs this long (s) and starts over.
const VIDEO_LOOP = 12
// The box the bars are centred in (px).
const WAVE_HEIGHT = 80

export default class extends Controller {
  static targets = ["tab", "drain", "description", "panel", "words", "stream", "caret", "globe", "bar", "clock", "elapsed"]
  static events = ["change"]

  #index = 0
  #reducedNow = false
  #streamTimer = null
  #frame = null

  connect() {
    const scope = scopeOf(this)
    const query = window.matchMedia?.(REDUCE_QUERY)
    if (query) scope.listen(query, "change", () => this.#motionChanged())
    const observer = new MutationObserver(() => this.#motionChanged())
    observer.observe(document.documentElement, { attributes: true, attributeFilter: ["data-motion"] })
    scope.defer(() => observer.disconnect())
    scope.listen(this.element, "animationend", (event) => this.#drained(event))
    // A morph puts the server's markup back: show its feature again.
    scope.listen(this.element, "turbo:morph-element", (event) => {
      if (event.target === this.element) this.#restore()
    })
    scope.defer(() => this.#stop())
    this.#restore()
  }

  disconnect() {
    teardown(this)
  }

  // A feature's button: its feature at once, its bar full again.
  select(event) {
    const index = this.tabTargets.indexOf(event.currentTarget)
    if (index < 0 || index === this.#index) return
    this.#show(index)
  }

  // The feature the markup shows, played from its start.
  #restore() {
    this.#stop()
    this.#index = Math.max(0, this.tabTargets.findIndex((tab) => tab.getAttribute("data-state") === "active"))
    this.#reducedNow = this.#reduced()
    this.#mark()
    this.#enter()
  }

  // The shown button's bar has drained: the next feature.
  #drained(event) {
    if (!event.animationName.endsWith("-drain")) return
    if (this.drainTargets.indexOf(event.target) !== this.#index) return
    const next = (this.#index + 1) % this.tabTargets.length
    if (next !== this.#index) {
      this.#show(next)
      return
    }
    // One feature: its bar drains again and its panel plays again.
    event.target.getAnimations?.().forEach((animation) => animation.play())
    this.#stop()
    this.#enter()
  }

  #show(index) {
    this.#stop()
    this.#index = index
    this.#mark()
    this.#enter()
    this.dispatch("change", { detail: { index, id: this.tabTargets[index]?.dataset.id } })
  }

  // Buttons, descriptions and panels as the shown feature has them.
  #mark() {
    this.tabTargets.forEach((tab, index) => {
      const shown = index === this.#index
      this.#attribute(tab, "data-state", shown ? "active" : "inactive")
      this.#attribute(tab, "aria-expanded", String(shown))
    })
    this.descriptionTargets.forEach((description, index) => {
      this.#attribute(description, "data-state", index === this.#index ? "open" : "closed")
    })
    this.panelTargets.forEach((panel, index) => {
      const hidden = index !== this.#index
      if (panel.hidden !== hidden) panel.hidden = hidden
    })
  }

  // The shown panel plays from its start.
  #enter() {
    this.#holdGlobes(true)
    const kind = this.#panel()?.dataset.kind
    if (kind === "text") this.#stream()
    if (kind === "video") this.#play()
  }

  #stop() {
    clearInterval(this.#streamTimer)
    this.#streamTimer = null
    cancelAnimationFrame(this.#frame)
    this.#frame = null
  }

  #motionChanged() {
    const reduced = this.#reduced()
    if (reduced === this.#reducedNow) return
    this.#reducedNow = reduced
    this.#stop()
    this.#holdGlobes(false)
    const kind = this.#panel()?.dataset.kind
    if (kind === "video") this.#play()
    if (kind === "text" && reduced) this.#stream()
  }

  // The reply, two characters at a time behind the caret; whole at once
  // under reduced motion.
  #stream() {
    const words = this.#inPanel(this.wordsTargets)[0]
    const stream = this.#inPanel(this.streamTargets)[0]
    const caret = this.#inPanel(this.caretTargets)[0]
    if (!words || !stream) return
    const full = words.textContent
    if (this.#reduced()) {
      this.#text(stream, full)
      if (caret && !caret.hidden) caret.hidden = true
      return
    }
    let count = 0
    this.#text(stream, "")
    if (caret) caret.hidden = false
    this.#streamTimer = setInterval(() => {
      count += STREAM_STEP
      this.#text(stream, full.slice(0, count))
      if (count < full.length) return
      clearInterval(this.#streamTimer)
      this.#streamTimer = null
      if (caret) caret.hidden = true
    }, STREAM_EVERY)
  }

  // The bars and the clock from 0:00 on one frame loop; held at 0:00
  // under reduced motion.
  #play() {
    this.#draw(0)
    if (this.#reduced()) return
    const start = performance.now()
    const tick = (now) => {
      this.#draw(((now - start) / 1000) % VIDEO_LOOP)
      this.#frame = requestAnimationFrame(tick)
    }
    this.#frame = requestAnimationFrame(tick)
  }

  // The video at +time+ seconds: each bar's height and hue as the
  // original works them out, the clock, and the line.
  #draw(time) {
    this.#inPanel(this.barTargets).forEach((bar, index) => {
      const phase = (time * 2.5 + index * 0.3) % (Math.PI * 2)
      const height = 10 + Math.abs(Math.sin(phase)) * 58
      const hue = (index * 11 + time * 30) % 360
      this.#attribute(bar, "height", height.toFixed(2))
      this.#attribute(bar, "y", ((WAVE_HEIGHT - height) / 2).toFixed(2))
      this.#attribute(bar, "fill", `hsl(${hue.toFixed(1)}, 65%, 58%)`)
    })
    const clock = this.#inPanel(this.clockTargets)[0]
    if (clock) this.#text(clock, `${Math.floor(time / 60)}:${String(Math.floor(time % 60)).padStart(2, "0")}`)
    const elapsed = this.#inPanel(this.elapsedTargets)[0]
    if (elapsed) {
      const width = `${((time / VIDEO_LOOP) * 100).toFixed(2)}%`
      if (elapsed.style.width !== width) elapsed.style.width = width
    }
  }

  // Each globe: still under reduced motion, paused while its panel is
  // hidden, running in the shown panel (from 0 when +restart+).
  #holdGlobes(restart) {
    const panel = this.#panel()
    const reduced = this.#reduced()
    this.globeTargets.forEach((globe) => {
      if (typeof globe.pauseAnimations !== "function") return
      if (reduced) {
        if (!globe.animationsPaused()) globe.pauseAnimations()
        globe.setCurrentTime(GLOBE_STILL)
        return
      }
      if (!panel?.contains(globe)) {
        if (!globe.animationsPaused()) globe.pauseAnimations()
        return
      }
      if (restart) globe.setCurrentTime(0)
      if (globe.animationsPaused()) globe.unpauseAnimations()
    })
  }

  #panel() {
    return this.panelTargets[this.#index]
  }

  // The targets inside the shown panel.
  #inPanel(targets) {
    const panel = this.#panel()
    return panel ? targets.filter((target) => panel.contains(target)) : []
  }

  #attribute(element, name, value) {
    if (element.getAttribute(name) !== value) element.setAttribute(name, value)
  }

  #text(element, value) {
    if (element.textContent !== value) element.textContent = value
  }

  // The page's motion setting: data-motion on <html> over the media query.
  #reduced() {
    const setting = document.documentElement.dataset.motion
    if (setting === "reduce") return true
    if (setting === "full") return false
    return window.matchMedia?.(REDUCE_QUERY).matches ?? false
  }
}
