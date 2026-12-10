// A disabled link or link-styled button stays a tab stop and does nothing:
// a click, whether a pointer's, a screen reader's or the one Enter or Space
// would make, is cancelled and goes no further (the host's own actions on
// the element come after this one and never run), and Enter and Space are
// cancelled before they can make one. Other keys pass. Only a disabled
// link is wired to it.
//
// Adapted from Astryx's Link (MIT, Copyright (c) 2026 Meta Platforms,
// Inc.), https://github.com/meta/astryx: packages/core/src/utils/
// disabledInteraction.ts at v0.7.22.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  /** Cancels the click and stops it here. */
  cancelClick(event) {
    event.preventDefault()
    event.stopImmediatePropagation()
  }

  /** Cancels Enter and Space, so the element makes no click. */
  cancelKey(event) {
    if (event.key === "Enter" || event.key === " ") event.preventDefault()
  }
}
