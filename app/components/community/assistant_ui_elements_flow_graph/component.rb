# frozen_string_literal: true

module Community
  module AssistantUiElementsFlowGraph
    # A small flow of steps drawn as nodes on a grid joined by curved edges.
    # Every node and edge is positioned on the server from its column and
    # row. Only the first visible_count nodes are drawn; an edge whose two
    # ends are both drawn reads firmly, the rest stay faint. Raise
    # visible_count by a Turbo morph and the new nodes scale in while their
    # edges darken over 500 ms. A graph wider than its card scrolls inside it.
    #
    # Adapted from assistant-ui's elements-flow-graph (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Two steps done, one running
    #   <%= assistant_ui_elements_flow_graph(
    #         nodes: [{ id: "a", label: "plan", column: 0, row: 0, state: "done" },
    #                 { id: "b", label: "search", column: 1, row: 0, state: "active" }],
    #         edges: [{ from: "a", to: "b" }], visible_count: 2) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_flow_graph

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      COL_W = 96
      ROW_H = 58
      NODE_W = 78
      NODE_H = 30

      AGENT_RULES = [
        "nodes: is an array of { id:, label:, column:, row:, state: } with state \"done\", \"active\" or \"pending\"; edges: is an array of { from:, to: } by node id.",
        "visible_count: is how many nodes, in order, are drawn so far; re-render with a larger one as the work goes on."
      ].freeze

      option :nodes, ActiveModel::Type::Value.new, default: [].freeze, doc: "Steps: an array of { id:, label:, column:, row:, state: } hashes."
      option :edges, ActiveModel::Type::Value.new, default: [].freeze, doc: "Links: an array of { from:, to: } hashes naming node ids."
      option :visible_count, :integer, default: 0, doc: "How many nodes, from the first, are drawn."

      part "assistant-ui-elements-flow-graph", "The card holding the graph; it scrolls sideways when the graph is wider"
      part "assistant-ui-elements-flow-graph-canvas", "The sized box the nodes and edges are positioned in"
      part "assistant-ui-elements-flow-graph-edges", "The SVG under the nodes"
      part "assistant-ui-elements-flow-graph-edge", "One curve between two nodes",
           states: { "data-live" => { condition: "always", values: %w[true false] } }
      part "assistant-ui-elements-flow-graph-node", "One step",
           states: { "data-state" => { condition: "always", values: %w[done active pending] } }
      part "assistant-ui-elements-flow-graph-label", "A step's label"

      private

      def all_nodes = @all_nodes ||= Array(nodes).map { it.to_h.symbolize_keys }

      def shown = @shown ||= RANGE.take(all_nodes, visible_count)

      def shown_ids = @shown_ids ||= shown.map { it[:id] }

      def columns = all_nodes.map { it[:column].to_i }.push(0).max + 1

      def rows = all_nodes.map { it[:row].to_i }.push(0).max + 1

      def width = ((columns - 1) * COL_W) + NODE_W

      def height = ((rows - 1) * ROW_H) + NODE_H

      def canvas_attributes
        element_attributes(:canvas, { "style" => "width: #{width}px; height: #{height}px; min-width: #{width}px",
                                      "data-slot" => "assistant-ui-elements-flow-graph-canvas" })
      end

      def svg_attributes
        { class: css(:svg), "data-slot" => "assistant-ui-elements-flow-graph-edges", "aria-hidden" => "true",
          width: width, height: height }
      end

      def center(node)
        [ (node[:column].to_i * COL_W) + (NODE_W / 2.0), (node[:row].to_i * ROW_H) + (NODE_H / 2.0) ]
      end

      def num(value) = value == value.to_i ? value.to_i : value

      # [path data, live] for each edge whose two ends exist.
      def edge_paths
        Array(edges).filter_map do |edge|
          edge = edge.to_h.symbolize_keys
          from = all_nodes.find { it[:id] == edge[:from] }
          to = all_nodes.find { it[:id] == edge[:to] }
          next unless from && to

          ax, ay = center(from)
          bx, by = center(to)
          mid = (ax + bx) / 2
          d = "M #{num(ax + (NODE_W / 2.0))} #{num(ay)} C #{num(mid)} #{num(ay)}, #{num(mid)} #{num(by)}, #{num(bx - (NODE_W / 2.0))} #{num(by)}"
          [ d, shown_ids.include?(edge[:from]) && shown_ids.include?(edge[:to]) ]
        end
      end

      def edge_attributes(d, live)
        { d: d, fill: "none", "stroke-width": "1.5", class: class_names(css(:edge), live ? "stroke-foreground/20" : "stroke-foreground/5"),
          "data-slot": "assistant-ui-elements-flow-graph-edge", "data-live": live.to_s }
      end

      def node_attributes(node)
        state = node[:state].to_s
        element_attributes(:node, { "class" => class_names(css(:node), css(:"node_#{state}")),
                                    "style" => "left: #{node[:column].to_i * COL_W}px; top: #{node[:row].to_i * ROW_H}px; width: #{NODE_W}px; height: #{NODE_H}px",
                                    "data-slot" => "assistant-ui-elements-flow-graph-node", "data-node-id" => node[:id].to_s,
                                    "data-state" => state })
      end
    end
  end
end
