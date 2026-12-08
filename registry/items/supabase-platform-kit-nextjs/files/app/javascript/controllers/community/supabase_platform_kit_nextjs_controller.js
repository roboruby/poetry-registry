// The Supabase manager's secrets form: a row per secret, as the original's
// field array. Add Secret appends an empty row from the template (its
// ids numbered on) and focuses its name; a row's minus removes it and
// focuses the row that takes its place. The last row stays: its minus is
// disabled. Every row's inputs have labels; CSS shows the first row's.
//
// Adapted from @supabase/platform-kit-nextjs (Apache-2.0, Supabase),
// https://github.com/supabase/supabase.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["rows", "row", "template", "remove"]

  #added = 0

  add() {
    if (!this.hasTemplateTarget || !this.hasRowsTarget) return
    const row = this.templateTarget.content.firstElementChild.cloneNode(true)
    const number = `${Date.now().toString(36)}${++this.#added}`
    row.querySelectorAll("[id], [for]").forEach((element) => {
      if (element.id) element.id = element.id.replace("-ROW-", `-${number}-`)
      if (element.htmlFor) element.htmlFor = element.htmlFor.replace("-ROW-", `-${number}-`)
    })
    this.rowsTarget.append(row)
    this.#reflect()
    row.querySelector("input")?.focus()
  }

  remove(event) {
    const row = event.currentTarget.closest("[data-community--supabase-platform-kit-nextjs-target~='row']")
    if (!row || this.rowTargets.length <= 1) return
    const rows = this.rowTargets
    const next = rows[rows.indexOf(row) + 1] || rows[rows.indexOf(row) - 1]
    row.remove()
    this.#reflect()
    next?.querySelector("input")?.focus()
  }

  #reflect() {
    const alone = this.rowTargets.length <= 1
    this.removeTargets.forEach((button) => { button.disabled = alone })
  }
}
