// The YouTube post's play button: clicking it replaces the thumbnail with
// the embedded player, which starts playing at once. Without JavaScript the
// card stays a still.
//
// Adapted from manifest's youtube-post (MIT, Copyright (c) 2026 MNFST, Inc),
// https://github.com/mnfst/manifest-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["stage"]

  play(event) {
    event.preventDefault()
    const { embed, title } = event.currentTarget.dataset
    if (!embed || !/^https:\/\/www\.youtube\.com\/embed\//.test(embed)) return

    const frame = document.createElement("iframe")
    frame.className = "size-full"
    frame.src = embed
    frame.title = title || "YouTube video"
    frame.allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
    frame.allowFullscreen = true
    this.stageTarget.replaceChildren(frame)
  }
}
