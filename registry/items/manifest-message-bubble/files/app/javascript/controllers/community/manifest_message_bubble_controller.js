// The message bubble's two live variants. Voice: the play button plays or
// pauses the audio, and the progress bar and clock follow it. Reactions:
// a chip toggles your reaction on that emoji, the picker adds one, and
// each change is dispatched as community--manifest-message-bubble:react
// with { emoji, reacted } for the host to persist.
//
// Adapted from Manifest UI's message-bubble (MIT, Copyright (c) 2026
// MNFST, Inc), https://github.com/mnfst/manifest.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["audio", "play", "progress", "clock", "reaction", "picker"]
  static events = ["react"]

  #playing = false
  #duration = null
  #counts = new Map()
  #mine = new Set()
  #queued = false

  connect() {
    if (this.hasClockTarget) this.#duration = this.clockTarget.textContent
    for (const chip of this.reactionTargets) this.#counts.set(chip.dataset.emoji, Number(chip.lastElementChild?.textContent || 0))
  }

  // --- voice ---

  toggle(event) {
    event.preventDefault()
    if (!this.hasAudioTarget) return

    const audio = this.audioTarget
    if (this.#playing) {
      audio.pause()
    } else if (audio.getAttribute("src")) {
      audio.play().catch(() => this.#setPlaying(false))
    }
    this.#setPlaying(!this.#playing)
  }

  timeUpdate() {
    const audio = this.audioTarget
    const total = audio.duration || 1
    this.#paintProgress((audio.currentTime / total) * 100)
    const mins = Math.floor(audio.currentTime / 60)
    const secs = Math.floor(audio.currentTime % 60)
    this.clockTarget.textContent = `${mins}:${String(secs).padStart(2, "0")}`
  }

  ended() {
    this.#setPlaying(false)
    this.#paintProgress(0)
  }

  #setPlaying(playing) {
    this.#playing = playing
    const button = this.playTarget
    button.toggleAttribute("data-playing", playing)
    button.setAttribute("aria-label", playing ? "Pause voice message" : "Play voice message")
    if (!playing) this.clockTarget.textContent = this.#duration ?? "0:00"
    else if (!this.audioTarget.currentTime) this.clockTarget.textContent = "0:00"
  }

  // The original shows a third of the bar until playback moves it.
  #paintProgress(percent) {
    this.progressTarget.style.width = `${percent || 33}%`
  }

  // --- reactions ---

  react(event) {
    this.#toggleReaction(event.currentTarget.dataset.emoji)
  }

  // The picker's poetry:menu:select (bridged home from a portaled menu).
  pick(event) {
    const emoji = event.detail?.item?.dataset?.emoji ?? event.target?.dataset?.emoji
    if (emoji) this.#toggleReaction(emoji)
  }

  #toggleReaction(emoji) {
    const reacted = !this.#mine.has(emoji)
    const count = Math.max(0, (this.#counts.get(emoji) ?? 0) + (reacted ? 1 : -1))
    if (reacted) this.#mine.add(emoji)
    else this.#mine.delete(emoji)
    this.#counts.set(emoji, count)

    const chip = this.#chip(emoji)
    // A chip that appears joins the end of the row, as a new reaction does.
    if (chip && reacted && chip.hidden && this.hasPickerTarget) chip.parentElement.insertBefore(chip, this.pickerTarget)
    this.#paintChips()
    this.dispatch("react", { detail: { emoji, reacted } })
  }

  #chip(emoji) {
    return this.reactionTargets.find((chip) => chip.dataset.emoji === emoji)
  }

  #paintChips() {
    for (const chip of this.reactionTargets) {
      const emoji = chip.dataset.emoji
      const count = this.#counts.get(emoji) ?? 0
      const mine = this.#mine.has(emoji)
      chip.hidden = count === 0
      chip.toggleAttribute("data-reacted", mine)
      chip.setAttribute("aria-pressed", String(mine))
      chip.setAttribute("aria-label", `${mine ? "Remove" : "Add"} ${emoji} reaction, ${count} ${count === 1 ? "reaction" : "reactions"}`)
      if (chip.lastElementChild) chip.lastElementChild.textContent = String(count)
    }
  }

  // A Turbo morph puts the server's counts back; re-apply this viewer's.
  remorph() {
    if (this.#queued) return
    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      if (this.#mine.size) this.#paintChips()
      if (this.hasPlayTarget && this.#playing) this.playTarget.toggleAttribute("data-playing", true)
    })
  }

}
