// The documentation design block's browser work, nothing the server owns.
// The three demo actions of each example card stamp their toast from the
// block's templates; a repeat stacks another, as the original's toast
// carries no unique id. The tabs, the outline and the code blocks (Copy
// included, through the code block restyle's own controller) are their own
// components' work.
//
// Adapted from Astryx's template-documentation-design (MIT, Copyright
// (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx: the
// template's page.tsx as @astryxdesign/cli 0.7.23 ships it.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { id: String }

  /** A demo action (its kind is the button's param): its toast. */
  toast(event) {
    const kind = event.params.kind
    if (!kind) return
    window.dispatchEvent(new CustomEvent("poetry:toaster:stamp", { detail: { template: `${this.idValue}-toast-${kind}`, toaster: null } }))
  }
}
