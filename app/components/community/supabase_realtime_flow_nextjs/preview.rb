# frozen_string_literal: true

module Community
  module SupabaseRealtimeFlowNextjs
    class Preview < Poetry::Core::Preview::Base
      NODES = [
        { id: "a", type: "input", label: "Start", x: 0, y: 0 },
        { id: "b", label: "Review", x: 0, y: 120 },
        { id: "c", type: "output", label: "Done", x: 0, y: 240 }
      ].freeze
      EDGES = [ { id: "a-b", source: "a", target: "b" }, { id: "b-c", source: "b", target: "c", animated: true } ].freeze

      def default = render_component(nodes: NODES, edges: EDGES)
      def syncing = render_component(nodes: NODES, edges: EDGES, status: :syncing)
      def error = render_component(nodes: NODES, edges: EDGES, status: :error, error_message: "Channel join timed out")
    end
  end
end
