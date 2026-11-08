// The media player's browser work. Audio: play and pause the hidden audio
// element, swap the two server-rendered icons and the button's label, seek
// with the range, follow timeupdate, read the length from metadata (also at
// connect, when it has already loaded) and show an error when the file
// fails. Video: native controls; only the length label is filled in.
//
// Adapted from assistant-ui's elements-media-player (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const formatDuration = (seconds) => {
  const whole = Math.max(0, Math.floor(seconds))
  return `${Math.floor(whole / 60)}:${String(whole % 60).padStart(2, "0")}`
}

export default class extends Controller {
  static targets = ["media", "toggle", "playIcon", "pauseIcon", "seek", "time", "length", "meta", "error"]
  static values = { durationMs: Number, playLabel: String, pauseLabel: String }

  connect() {
    this.failed = false
    this.onMorph = () => queueMicrotask(() => this.refresh())
    this.element.addEventListener("turbo:morph-element", this.onMorph)
    this.loaded()
    if (this.hasMediaTarget && this.mediaTarget.error) this.failed = true
    this.refresh()
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.onMorph)
  }

  toggle() {
    if (!this.hasMediaTarget || this.failed) return
    const audio = this.mediaTarget
    if (!audio.paused) return audio.pause()
    audio.play().catch(() => {
      if (audio.error) this.failed = true
      this.refresh()
    })
  }

  seek() {
    const next = Number(this.seekTarget.value)
    if (!Number.isFinite(next)) return
    this.mediaTarget.currentTime = Math.min(next, this.totalLength() ?? next)
    this.refresh()
  }

  loaded() {
    if (!this.hasMediaTarget) return
    const media = this.mediaTarget
    if (media.readyState >= 1 && Number.isFinite(media.duration) && media.duration >= 0) {
      this.metadataLength = media.duration
    }
    this.refresh()
  }

  tick() { this.refresh() }
  played() { this.refresh() }
  paused() { this.refresh() }
  errored() {
    this.failed = true
    this.refresh()
  }

  totalLength() {
    if (this.metadataLength !== undefined) return this.metadataLength
    return this.hasDurationMsValue ? Math.max(0, this.durationMsValue / 1000) : undefined
  }

  refresh() {
    const length = this.totalLength()
    const lengthLabel = length === undefined ? "--:--" : formatDuration(length)
    if (this.hasLengthTarget) {
      this.lengthTarget.textContent = length === undefined ? "" : lengthLabel
      this.lengthTarget.hidden = length === undefined
    }
    if (this.hasMetaTarget) {
      this.metaTarget.hidden = length === undefined && !this.metaTarget.querySelector("span:not([hidden])")
    }
    if (!this.hasToggleTarget) return
    const media = this.mediaTarget
    const playing = !media.paused && !media.ended
    const current = media.currentTime || 0
    this.playIconTarget.hidden = playing
    this.pauseIconTarget.hidden = !playing
    this.toggleTarget.setAttribute("aria-label", playing ? this.pauseLabelValue : this.playLabelValue)
    this.toggleTarget.disabled = this.failed
    this.seekTarget.max = length ?? 0
    this.seekTarget.value = Math.min(current, length ?? 0)
    this.seekTarget.disabled = this.failed
    this.seekTarget.setAttribute("aria-valuetext", `${formatDuration(current)} of ${lengthLabel}`)
    this.timeTarget.textContent = `${formatDuration(current)} / ${lengthLabel}`
    this.errorTarget.hidden = !this.failed
  }
}
