// The AI video generator block's browser work; generation is the host's.
// The prompt opens once an API key is typed, and Generate once the prompt
// holds more than spaces; the panel asking for a key leaves with the first
// character of one. A submit without both is refused. A submit with them
// shows the pending state at once (Generate's spinner and "Generating
// Video...", every Generate New disabled, the prompt held, the processing
// panel with its sliding bar) until Turbo's submit ends; a run the server
// renders (data-busy on the root) keeps that state for as long as the
// server says. The round button plays or pauses its preview, loading the
// video's source on the first play, and shows Pause while the video plays.
// A video chosen from the list takes the preview. A Turbo morph puts the
// server's markup back, so the fields' states are read again after one.
//
// Adapted from Creative Tim's ai-video-generator-01 (MIT, Copyright (c)
// 2025 Creative Tim), https://github.com/creativetimofficial/ui.
import { Controller } from "@hotwired/stimulus"

// Sets a property or an attribute only when it changes. hidden is the
// attribute, which an SVG icon has no property for.
const put = (element, name, value) => {
  if (name === "hidden") {
    if (element.hasAttribute("hidden") !== value) element.toggleAttribute("hidden", value)
  } else if (name.startsWith("aria-")) {
    if (element.getAttribute(name) !== String(value)) element.setAttribute(name, String(value))
  } else if (element[name] !== value) {
    element[name] = value
  }
}

export default class extends Controller {
  static targets = ["key", "prompt", "generate", "again", "idle", "busy", "panel", "keyPanel", "entry", "preview"]

  connect() {
    this.pending = false
    this.morphQueued = false
    this.#sync()
  }

  // A keystroke in any field.
  sync() {
    this.#sync()
  }

  // The form's own submit: refused without a key and a prompt or while a
  // run is going, else the pending state at once. The prompt is held
  // read-only, not disabled, so it still goes with the post.
  submit(event) {
    if (this.element.hasAttribute("data-busy") || !this.#ready()) {
      event.preventDefault()
      return
    }

    this.pending = true
    this.element.setAttribute("data-busy", "")
    this.#sync()
  }

  // Turbo's submit ended: from here the server's markup says whether a
  // run is going.
  settle() {
    if (!this.pending) return

    this.pending = false
    this.element.removeAttribute("data-busy")
    this.#sync()
  }

  morphed() {
    if (this.morphQueued) return

    this.morphQueued = true
    queueMicrotask(() => {
      this.morphQueued = false
      this.#sync()
    })
  }

  toggle(event) {
    const video = this.#previewOf(event.currentTarget)?.querySelector("video")
    if (!video) return

    if (video.paused) {
      if (!video.getAttribute("src") && video.dataset.src) video.src = video.dataset.src
      video.play()?.catch(() => {})
    } else {
      video.pause()
    }
  }

  played(event) {
    this.#playing(event.currentTarget, true)
  }

  paused(event) {
    this.#playing(event.currentTarget, false)
  }

  choose(event) {
    const id = event.currentTarget.dataset.videoId
    this.entryTargets.forEach((entry) => put(entry, "aria-pressed", entry.dataset.videoId === id))
    this.previewTargets.forEach((preview) => {
      const shown = preview.dataset.videoId === id
      if (!shown) preview.querySelector("video")?.pause()
      put(preview, "hidden", !shown)
    })
  }

  #ready() {
    return this.hasKeyTarget && this.keyTarget.value.length > 0 &&
      this.hasPromptTarget && this.promptTarget.value.trim().length > 0
  }

  #sync() {
    const busy = this.element.hasAttribute("data-busy")
    if (!busy) this.pending = false
    const keyed = this.hasKeyTarget && this.keyTarget.value.length > 0
    // A run the server rendered holds the prompt disabled; the browser's
    // own pending state holds it read-only, so the post still carries it.
    const running = busy && !this.pending

    if (this.hasPromptTarget) {
      put(this.promptTarget, "disabled", !keyed || running)
      put(this.promptTarget, "readOnly", this.pending)
    }
    this.generateTargets.forEach((button) => put(button, "disabled", busy || !this.#ready()))
    this.againTargets.forEach((button) => put(button, "disabled", busy))
    this.idleTargets.forEach((element) => put(element, "hidden", busy))
    this.busyTargets.forEach((element) => put(element, "hidden", !busy))
    this.panelTargets.forEach((element) => put(element, "hidden", !busy))
    this.keyPanelTargets.forEach((element) => put(element, "hidden", keyed))
  }

  #previewOf(element) {
    return this.previewTargets.find((preview) => preview.contains(element))
  }

  #playing(video, playing) {
    const preview = this.#previewOf(video)
    if (!preview) return

    const button = preview.querySelector("[data-video-toggle]")
    if (button) put(button, "aria-label", playing ? "Pause video" : "Play video")
    preview.querySelectorAll("[data-video-icon]").forEach((icon) => {
      put(icon, "hidden", (icon.dataset.videoIcon === "pause") !== playing)
    })
  }
}
