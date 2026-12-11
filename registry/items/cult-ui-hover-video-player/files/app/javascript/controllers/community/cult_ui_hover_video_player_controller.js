// The hover video player: a pointer resting on it plays the video after
// the start delay and leaving pauses it (back to the start with restart),
// a touch toggles the controls and playback instead, and the controls
// play, pause, mute, set the volume, seek and open picture in picture.
// The video takes its source once the player is near the window and
// pauses when it leaves it. The root's data-hovering, data-touched,
// data-playing, data-loading, data-muted and data-pip drive the
// stylesheet (thumbnail, overlays, controls, icons); the buttons' names
// come from the server. A Vimeo address plays in the player's iframe
// through Vimeo's postMessage commands. Each hover dispatches
// community--cult-ui-hover-video-player:hover-start and :hover-end.
//
// Adapted from cult-ui's hover-video-player (MIT, Copyright (c) 2023
// Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
import { Controller } from "@hotwired/stimulus"

const SLIDER = "poetry--core--slider"
const VIMEO = /^https:\/\/(player\.|www\.)?vimeo\.com$/
const VIMEO_EVENTS = ["play", "pause", "timeupdate", "error"]

export default class extends Controller {
  static targets = ["video", "frame", "toggle", "mute", "pip", "volume", "progress"]
  static values = {
    src: String,
    delay: Number,
    restart: Boolean,
    rangeStart: Number,
    muted: Boolean,
    playLabel: String,
    pauseLabel: String,
    muteLabel: String,
    unmuteLabel: String,
    enterPipLabel: String,
    exitPipLabel: String
  }

  static events = ["hover-start", "hover-end"]

  connect() {
    this.#muted = this.mutedValue
    this.#observer = new IntersectionObserver((entries) => this.#viewed(entries), { rootMargin: "50px", threshold: 0.1 })
    this.#observer.observe(this.element)
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
    if (this.hasFrameTarget) {
      window.addEventListener("message", this.#onMessage)
      this.#vimeo("ping")
    }
    this.#reflect()
  }

  disconnect() {
    this.#observer?.disconnect()
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
    window.removeEventListener("message", this.#onMessage)
    clearTimeout(this.#timer)
  }

  /**
   * A mouse or pen arrives: show the hover state and play after the delay.
   *
   * @param {PointerEvent} event
   */
  enter(event) {
    if (event.pointerType === "touch") return

    this.#hovering = true
    this.#reflect()
    this.dispatch("hover-start")
    clearTimeout(this.#timer)
    this.#timer = setTimeout(() => this.#play(), Math.max(0, this.delayValue))
  }

  /**
   * The mouse or pen leaves: pause.
   *
   * @param {PointerEvent} event
   */
  leave(event) {
    if (event.pointerType === "touch") return

    this.#hovering = false
    this.dispatch("hover-end")
    this.#pause()
  }

  /**
   * A touch on the picture (not on the controls) shows the controls and
   * plays, and the next one hides them and pauses.
   *
   * @param {PointerEvent} event
   */
  touch(event) {
    if (event.pointerType !== "touch") return
    if (event.target.closest?.('[data-slot="cult-ui-hover-video-player-controls"]')) return

    this.#touched = !this.#touched
    if (this.#touched) {
      this.#reflect()
      this.#play()
    } else {
      this.#pause()
    }
  }

  /** The play button: pause while playing, else play. */
  togglePlay(event) {
    event.preventDefault()
    if (this.#playing) {
      this.#pause()
    } else {
      this.#play()
    }
  }

  /** The mute button. */
  toggleMute(event) {
    event.preventDefault()
    this.#setMuted(!this.#muted)
    if (this.hasVolumeTarget) this.#writeSlider(this.volumeTarget, this.#muted ? 0 : Math.round(this.#volume * 100))
  }

  /** The picture-in-picture button, where the browser has it. */
  async togglePip(event) {
    event.preventDefault()
    if (!document.pictureInPictureEnabled || !this.hasVideoTarget) return

    try {
      if (document.pictureInPictureElement) {
        await document.exitPictureInPicture()
      } else {
        await this.videoTarget.requestPictureInPicture()
      }
    } catch {
      // The browser refused (no metadata yet, or a policy): nothing changes.
    }
  }

  /**
   * A slider moved: the volume slider sets the volume (and unmutes), the
   * progress slider seeks.
   *
   * @param {CustomEvent} event poetry:slider:change
   */
  slid(event) {
    const value = Number(event.detail?.value?.[0])
    if (!Number.isFinite(value)) return

    if (this.hasVolumeTarget && this.volumeTarget.contains(event.target)) {
      this.#volume = Math.min(1, Math.max(0, value / 100))
      if (this.#muted && value > 0) this.#setMuted(false)
      this.#applyVolume()
    } else if (this.hasProgressTarget && this.progressTarget.contains(event.target)) {
      this.#seek(value)
    }
  }

  /** The video began fetching. */
  fetching() {
    this.#fetching = true
    this.#reflect()
  }

  /** The video has data, or stopped fetching for now, or failed. */
  fetched() {
    this.#fetching = false
    this.#reflect()
  }

  /** The video can play: a play that waited for it goes ahead. */
  canPlay() {
    if (!this.#pending) return

    this.#pending = false
    this.#attempt()
  }

  /** The video is playing. */
  playing() {
    this.#fetching = false
    this.#starting = false
    this.#playing = true
    this.#reflect()
  }

  /** The video paused, by the player or the browser. */
  paused() {
    this.#playing = false
    this.#reflect()
  }

  /** The video failed to load. */
  failed() {
    this.#fetching = false
    this.#starting = false
    this.#playing = false
    this.#reflect()
  }

  /** The video moved on: the progress slider follows. */
  progressed() {
    const video = this.videoTarget
    if (!Number.isFinite(video.duration) || video.duration <= 0) return

    this.#showProgress((video.currentTime / video.duration) * 100)
  }

  /** The video's volume changed (by the browser's own controls too). */
  volumeChanged() {
    if (this.videoTarget.muted === this.#muted) return

    this.#muted = this.videoTarget.muted
    this.#reflect()
  }

  /** The video went into or out of picture in picture. */
  pipChanged() {
    this.#pip = document.pictureInPictureElement === this.videoTarget
    this.#reflect()
  }

  /** The Vimeo frame loaded: ask it to say it is ready. */
  framed() {
    this.#vimeoReady = false
    this.#vimeo("ping")
  }

  #observer = null
  #timer = null
  #inView = false
  #hovering = false
  #touched = false
  #playing = false
  #fetching = false
  #starting = false
  #pending = false
  #wanted = false
  #muted = false
  #volume = 1
  #pip = false
  #progress = 0
  #duration = 0
  #seekTo = null
  #vimeoReady = false

  #onMorph = () => {
    if (this.#morphQueued) return

    this.#morphQueued = true
    queueMicrotask(() => {
      this.#morphQueued = false
      this.#reflect()
      if (this.hasVolumeTarget) this.#writeSlider(this.volumeTarget, this.#muted ? 0 : Math.round(this.#volume * 100))
      this.#showProgress(this.#progress, { force: true })
    })
  }

  #morphQueued = false

  #onMessage = (event) => this.#received(event)

  #viewed(entries) {
    const entry = entries[entries.length - 1]
    this.#inView = entry.isIntersecting
    if (this.#inView) {
      this.#load()
    } else {
      this.#pause()
    }
  }

  // The source is set once, when the player first comes near the window.
  #load() {
    if (!this.hasVideoTarget || !this.srcValue) return

    const video = this.videoTarget
    if (video.getAttribute("src") || video.currentSrc) return

    video.muted = this.#muted
    video.src = this.srcValue
  }

  #play() {
    if (!this.#inView) return

    this.#wanted = true
    if (this.hasFrameTarget) {
      this.#starting = true
      this.#reflect()
      if (this.#vimeoReady) this.#vimeo("play")
      return
    }
    if (!this.hasVideoTarget) return

    this.#load()
    this.#starting = true
    this.#reflect()
    if (this.videoTarget.readyState >= 3) {
      this.#attempt()
    } else {
      this.#pending = true
    }
  }

  #attempt() {
    if (!this.#wanted) {
      this.#starting = false
      this.#reflect()
      return
    }

    this.videoTarget.play().catch(() => {
      // Refused (a browser that wants a click first) or cut short by a
      // pause: the thumbnail stays.
      this.#starting = false
      this.#playing = !this.videoTarget.paused
      this.#reflect()
    })
  }

  #pause() {
    clearTimeout(this.#timer)
    this.#wanted = false
    this.#pending = false
    this.#starting = false
    this.#playing = false
    const start = Number.isFinite(this.rangeStartValue) ? this.rangeStartValue : 0
    if (this.hasFrameTarget) {
      this.#vimeo("pause")
      if (this.restartValue) this.#vimeo("setCurrentTime", start)
    } else if (this.hasVideoTarget) {
      this.videoTarget.pause()
      if (this.restartValue && this.videoTarget.readyState >= 1) this.videoTarget.currentTime = start
    }
    this.#reflect()
  }

  #setMuted(muted) {
    this.#muted = muted
    if (this.hasFrameTarget) {
      this.#vimeo("setMuted", muted)
    } else if (this.hasVideoTarget) {
      this.videoTarget.muted = muted
    }
    this.#reflect()
  }

  #applyVolume() {
    if (this.hasFrameTarget) {
      this.#vimeo("setVolume", this.#volume)
    } else if (this.hasVideoTarget) {
      this.videoTarget.volume = this.#volume
    }
  }

  #seek(percent) {
    const progress = Math.min(100, Math.max(0, percent))
    this.#progress = progress
    if (this.hasFrameTarget) {
      if (this.#duration > 0) {
        this.#vimeo("setCurrentTime", (progress / 100) * this.#duration)
      } else {
        this.#seekTo = progress
        this.#vimeo("getDuration")
      }
      return
    }

    const video = this.hasVideoTarget ? this.videoTarget : null
    if (!video || !Number.isFinite(video.duration) || video.duration <= 0) return

    video.currentTime = (progress / 100) * video.duration
  }

  // Moves the progress slider to the playhead, unless a person holds it.
  #showProgress(percent, { force = false } = {}) {
    const progress = Math.round(percent * 10) / 10
    if (!force && progress === this.#progress) return

    this.#progress = progress
    if (this.hasProgressTarget) this.#writeSlider(this.progressTarget, progress)
  }

  #writeSlider(holder, value) {
    const slider = holder.querySelector(`[data-controller~="${SLIDER}"]`)
    if (!slider || slider.hasAttribute("data-dragging")) return

    const attribute = `data-${SLIDER}-value-value`
    const next = JSON.stringify([value])
    if (slider.getAttribute(attribute) !== next) slider.setAttribute(attribute, next)
  }

  #reflect() {
    this.#flag("data-hovering", this.#hovering)
    this.#flag("data-touched", this.#touched)
    this.#flag("data-playing", this.#playing)
    this.#flag("data-loading", this.#fetching || this.#starting)
    this.#flag("data-muted", this.#muted)
    this.#flag("data-pip", this.#pip)
    this.#name(this.toggleTargets, this.#playing ? this.pauseLabelValue : this.playLabelValue)
    this.#name(this.muteTargets, this.#muted ? this.unmuteLabelValue : this.muteLabelValue)
    this.#name(this.pipTargets, this.#pip ? this.exitPipLabelValue : this.enterPipLabelValue)
  }

  #flag(name, on) {
    if (this.element.hasAttribute(name) !== on) this.element.toggleAttribute(name, on)
  }

  #name(elements, text) {
    if (!text) return

    elements.forEach((element) => {
      if (element.getAttribute("aria-label") !== text) element.setAttribute("aria-label", text)
    })
  }

  // --- Vimeo, through its player's postMessage commands ---

  #vimeo(method, value) {
    const frame = this.hasFrameTarget ? this.frameTarget : null
    if (!frame?.contentWindow || !frame.src) return

    const message = value === undefined ? { method } : { method, value }
    frame.contentWindow.postMessage(message, new URL(frame.src).origin)
  }

  #received(event) {
    if (!this.hasFrameTarget || event.source !== this.frameTarget.contentWindow || !VIMEO.test(event.origin)) return

    let message = event.data
    if (typeof message === "string") {
      try {
        message = JSON.parse(message)
      } catch {
        return
      }
    }
    if (!message || typeof message !== "object") return

    // The player says it is ready on load, or answers a ping.
    if (message.event === "ready" || message.method === "ping") {
      if (this.#vimeoReady) return

      this.#vimeoReady = true
      VIMEO_EVENTS.forEach((name) => this.#vimeo("addEventListener", name))
      this.#vimeo("getDuration")
      this.#vimeo("setMuted", this.#muted)
      if (this.#wanted) this.#vimeo("play")
    } else if (message.method === "getDuration") {
      this.#duration = Number(message.value) || 0
      if (this.#seekTo !== null && this.#duration > 0) {
        this.#vimeo("setCurrentTime", (this.#seekTo / 100) * this.#duration)
        this.#seekTo = null
      }
    } else if (message.event === "play") {
      this.playing()
    } else if (message.event === "pause") {
      this.paused()
    } else if (message.event === "error") {
      this.failed()
    } else if (message.event === "timeupdate") {
      const data = message.data || {}
      if (Number(data.duration) > 0) {
        this.#duration = Number(data.duration)
        this.#showProgress((Number(data.seconds) / this.#duration) * 100)
      }
    }
  }
}
