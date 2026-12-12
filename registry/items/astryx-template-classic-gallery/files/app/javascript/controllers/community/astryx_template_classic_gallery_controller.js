// The classic gallery's browser work: a filter tab narrows the grid in
// place. The server renders every tile, those outside the chosen category
// hidden. The tab list moves its own selection and says so with
// community--astryx-component-tab-list:change; this controller then shows
// the tiles of that category, every tile for "all", and hides the rest, so
// the grid closes up round them. A Turbo morph puts back the server's tiles
// with the server's tab selected, so the two still agree after one.
//
// Adapted from Astryx's template-classic-gallery (MIT, Copyright (c) 2026
// Meta Platforms, Inc.), https://github.com/meta/astryx: the template's
// page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

// The tab value that shows every tile.
const ALL = "all"

export default class extends Controller {
  static targets = ["tile"]

  /**
   * community--astryx-component-tab-list:change: shows the chosen
   * category's tiles and hides the others.
   *
   * @param {CustomEvent} event
   */
  filter(event) {
    const value = event.detail?.value
    if (value == null) return

    for (const tile of this.tileTargets) {
      const hidden = value !== ALL && tile.dataset.astryxTemplateClassicGalleryCategory !== value
      if (tile.hidden !== hidden) tile.hidden = hidden
    }
  }
}
