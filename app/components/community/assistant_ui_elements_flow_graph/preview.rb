# frozen_string_literal: true

module Community
  module AssistantUiElementsFlowGraph
    class Preview < Poetry::Core::Preview::Base
      NODES = [
        { id: "plan", label: "plan", column: 0, row: 0, state: "done" },
        { id: "search", label: "search", column: 1, row: 0, state: "done" },
        { id: "fetch", label: "fetch", column: 1, row: 1, state: "active" },
        { id: "draft", label: "draft", column: 2, row: 0, state: "pending" },
        { id: "review", label: "review", column: 3, row: 0, state: "pending" }
      ].freeze
      EDGES = [
        { from: "plan", to: "search" }, { from: "plan", to: "fetch" }, { from: "search", to: "draft" },
        { from: "fetch", to: "draft" }, { from: "draft", to: "review" }
      ].freeze

      def all_shown = render_component(nodes: NODES, edges: EDGES, visible_count: 5)

      def partial = render_component(nodes: NODES, edges: EDGES, visible_count: 3)
    end
  end
end
