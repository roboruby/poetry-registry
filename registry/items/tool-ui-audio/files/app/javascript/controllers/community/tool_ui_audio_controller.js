// The audio card's player: the round button plays or pauses the hidden
// <audio>, the root's data-playing swaps the icon, the times and the
// seek slider (full) or progress bar (compact) follow playback, and
// dragging the slider seeks. Each play and pause is dispatched
// (community--tool-ui-audio:play, :pause) for analytics.
//
// Adapted from tool-ui's audio (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
// https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

const SLIDER = "poetry--core--slider"

function clock(seconds) {
  if (!Number.isFinite(seconds)) return "0:00"
  const whole = Math.floor(seconds)
  return `${Math.floor(whole / 60)}:${String(whole % 60).padStart(2, "0")}`
}

export default class extends Controller {
  static targets = ["audio", "toggle", "current", "total", "progress", "bar"]
  static values = { playLabel: String, pauseLabel: String }
  static events = ["play", "pause"]

  connect() {
    this.#reflect()
    if (this.hasAudioTarget && this.audioTarget.readyState >= 1) this.measured()
    this.#onMorph = () => { this.#reflect(); if (this.audioTarget.readyState >= 1) this.measured() }
    this.element.addEventListener("turbo:morph-element", this.#onMorph)
  }

  disconnect() {
    this.element.removeEventListener("turbo:morph-element", this.#onMorph)
  }

  toggle(event) {
    event.preventDefault()
    const audio = this.audioTarget
    if (audio.paused) {
      audio.play().catch(() => {})
    } else {
      audio.pause()
    }
  }

  played() {
    this.#reflect()
    this.dispatch("play")
  }

  paused() {
    this.#reflect()
    this.dispatch("pause")
  }

  // The slider moved (drag or keys): seek there.
  seek(event) {
    const value = event.detail?.value?.[0]
    if (!Number.isFinite(value)) return

    this.audioTarget.currentTime = value
    this.#showTime(value)
  }

  tick() {
    const slider = this.#slider()
    if (slider?.hasAttribute("data-dragging")) return

    const time = this.audioTarget.currentTime
    this.#showTime(time)
    if (slider) slider.setAttribute(`data-${SLIDER}-value-value`, JSON.stringify([time]))
  }

  measured() {
    const duration = this.audioTarget.duration
    if (!Number.isFinite(duration) || duration <= 0) return

    if (this.hasTotalTarget) this.totalTarget.textContent = clock(duration)
    if (this.hasProgressTarget) this.progressTarget.hidden = false

    const slider = this.#slider()
    if (slider) {
      slider.setAttribute(`data-${SLIDER}-max-value`, String(duration))
      slider.querySelector('[role="slider"]')?.setAttribute("aria-valuemax", String(duration))
    }
    this.#showTime(this.audioTarget.currentTime)
  }

  #onMorph = null

  #slider() {
    return this.element.querySelector(`[data-controller~="${SLIDER}"]`)
  }

  #showTime(time) {
    if (this.hasCurrentTarget) this.currentTarget.textContent = clock(time)
    if (this.hasBarTarget) {
      const duration = this.audioTarget.duration
      const percent = Number.isFinite(duration) && duration > 0 ? (time / duration) * 100 : 0
      this.barTarget.style.width = `${percent}%`
    }
  }

  #reflect() {
    const playing = this.hasAudioTarget && !this.audioTarget.paused
    this.element.toggleAttribute("data-playing", playing)
    if (this.hasToggleTarget) {
      this.toggleTarget.setAttribute("aria-label", playing ? this.pauseLabelValue : this.playLabelValue)
    }
  }
}
