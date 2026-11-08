// The chart's data-point click: a click on a bar, or on a line's hovered
// point, dispatches community--tool-ui-chart:data-point-click with the
// series, the x and y values, the row index and the row itself.
//
// Adapted from tool-ui's chart (MIT, Copyright (c) 2026 AgentbaseAI Inc.),
// https://github.com/assistant-ui/assistant-ui.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { rows: Array, xKey: String, labels: Object }
  static events = ["data-point-click"]

  pick(event) {
    const mark = event.target.closest('[data-slot="chart-bar"], [data-slot="chart-active-dot"]')
    if (!mark || !this.element.contains(mark)) return

    const index = Number(mark.dataset.index)
    const seriesKey = mark.dataset.key
    const payload = this.rowsValue[index]
    if (!payload || seriesKey == null) return

    this.dispatch("data-point-click", {
      detail: {
        seriesKey,
        seriesLabel: this.labelsValue[seriesKey] ?? seriesKey,
        xValue: payload[this.xKeyValue],
        yValue: payload[seriesKey],
        index,
        payload,
      },
    })
  }
}
