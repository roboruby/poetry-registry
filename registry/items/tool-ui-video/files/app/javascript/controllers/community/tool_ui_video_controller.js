// The video card's Watch button and media events: Watch plays or pauses
// the video, and each play, pause, mute and unmute is dispatched as an
// event (community--tool-ui-video:play, ...) for analytics.
//
// Adapted from tool-ui's video (MIT, Copyright (c) 2025 AgentbaseAI Inc.),
// https://github.com/assistant-ui/tool-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["video"]
  static events = ["play", "pause", "mute", "unmute"]

  connect() {
    this.muted = this.videoTarget.muted
  }

  toggle(event) {
    event.preventDefault()
    const video = this.videoTarget
    if (video.paused) {
      video.play().catch(() => {})
    } else {
      video.pause()
    }
  }

  played() {
    this.dispatch("play")
  }

  paused() {
    this.dispatch("pause")
  }

  volumeChanged() {
    const muted = this.videoTarget.muted
    if (muted === this.muted) return

    this.muted = muted
    this.dispatch(muted ? "mute" : "unmute")
  }
}
