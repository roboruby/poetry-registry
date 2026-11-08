// A quick reply click dispatches community--manifest-quick-reply:select
// with { reply: { index, label } } for the page to act on.
//
// Adapted from manifest-ui's quick-reply (MIT, Copyright (c) 2026 MNFST,
// Inc), https://github.com/mnfst/manifest-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static events = ["select"]

  select(event) {
    const pill = event.currentTarget
    this.dispatch("select", { detail: { reply: { index: Number(pill.dataset.index), label: pill.dataset.label ?? "" } } })
  }
}
