// Single-open disclosure for the MCP server panel: a click on a row closes
// the open server, or closes it and opens the clicked one, writing
// data-expanded, aria-expanded and the panel's hidden attribute at once, and
// dispatches toggle { id, expanded }. A Turbo morph re-applies expanded-id.
//
// Adapted from @assistant-ui/elements-mcp-server-panel (MIT, Copyright (c)
// 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
import { Controller } from "@hotwired/stimulus"

const SERVER = '[data-slot="assistant-ui-elements-mcp-server-panel-server"]'
const ROW = '[data-slot="assistant-ui-elements-mcp-server-panel-row"]'
const PANEL = '[data-slot="assistant-ui-elements-mcp-server-panel-panel"]'

export default class extends Controller {
  static values = { expandedId: String }

  toggle(event) {
    const server = event.currentTarget.closest(SERVER)
    if (!server) return

    const id = server.dataset.serverId
    const open = server.dataset.expanded === "true"
    this.#apply(open ? "" : id)
    this.expandedIdValue = open ? "" : id
    this.dispatch("toggle", { detail: { id, expanded: !open } })
  }

  morphed() {
    this.#apply(this.expandedIdValue)
  }

  #apply(id) {
    this.element.querySelectorAll(SERVER).forEach((server) => {
      const expanded = id !== "" && server.dataset.serverId === id
      if ((server.dataset.expanded === "true") === expanded) return

      server.dataset.expanded = String(expanded)
      server.querySelector(ROW)?.setAttribute("aria-expanded", String(expanded))
      const panel = server.querySelector(PANEL)
      if (panel) panel.hidden = !expanded
    })
  }
}
