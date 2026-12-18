# frozen_string_literal: true

module Community
  module SupabaseRealtimeFlowNextjs
    # A flow diagram editor: the original's canvas (React Flow 12) with its
    # draggable nodes, curved edges, dotted background and zoom, fit and lock
    # controls, mounted as a client island over the diagram the server
    # renders. Given record: and field:, everyone holding a grant for
    # that document edits one diagram, synced through yrby and saved in the
    # host's database; without them it is the same editor, local to the page.
    #
    # Adapted from Supabase UI's realtime-flow-nextjs (Apache-2.0,
    # Copyright 2024 Supabase), https://github.com/supabase/supabase. The
    # original syncs over Supabase Realtime; the port syncs through yrby.
    #
    # @example A shared flow, on a page where the user may edit it
    #   <%= supabase_realtime_flow_nextjs(record: @flow, field: :diagram, nodes: Flow::STARTER_NODES,
    #         edges: Flow::STARTER_EDGES, expires_in: 10.minutes, refresh: grant_flow_path(@flow)) %>
    class Component < Poetry::Core::Component
      helper :supabase_realtime_flow_nextjs

      NODE_WIDTH = 150
      # A one-line node: 10px padding, a 16px line and a 1px border, each side.
      NODE_HEIGHT = 38
      GAP = 20
      FIT_PADDING = 0.1
      MIN_ZOOM = 0.5
      TYPES = %w[default input output].freeze
      # The island's module, and the document's two maps, named as the original names them.
      ISLAND = "community/islands/supabase_realtime_flow_nextjs"
      ROOTS = %w[nodes edges].freeze

      AGENT_RULES = [
        "nodes: are { id:, label:, x:, y: } hashes (type: input has no target handle, output no source handle); " \
        "edges: are { id:, source:, target: } with optional animated: and label:.",
        "record: and field: grant write access to the record's document: render it only on pages where the user may edit the record.",
        "Without record: and field:, or without yrby in the host, it is a local diagram; listen for " \
        "community--supabase-realtime-flow-nextjs:change to save it."
      ].freeze

      option :nodes, ActiveModel::Type::Value.new, default: [].freeze,
                                                   doc: "The nodes: { id:, label:, x:, y: } hashes, with optional type: (default, input or output) and width:. " \
                                                        "With a document, its first seed."
      option :edges, ActiveModel::Type::Value.new, default: [].freeze,
                                                   doc: "The edges: { id:, source:, target: } hashes, with optional animated: and label:. " \
                                                        "With a document, its first seed."
      option :record, ActiveModel::Type::Value.new, doc: "The record whose document this is; its model declares has_collaborative_document."
      option :field, :string, doc: "The record's collaborative document, as has_collaborative_document names it (:diagram)."
      option :expires_in, ActiveModel::Type::Value.new, doc: "How long the grant lasts (10.minutes); yrby's default is a month."
      option :refresh, :string, doc: "A same-origin URL answering { grant: } for this document, fetched when a grant is rejected."
      option :height, ActiveModel::Type::Value.new, default: 550, doc: "The canvas height: pixels, or any CSS length."
      option :label, :string, doc: "The diagram's accessible name; \"Flow diagram\" when blank."

      part "supabase-realtime-flow-nextjs", "The canvas root, at the given height | states: data-collaborative"
      part "supabase-realtime-flow-nextjs-pane", "The shell's dotted background, until the diagram is up"
      part "supabase-realtime-flow-nextjs-viewport", "The shell's layer holding the edges and nodes, fitted to the height"
      part "supabase-realtime-flow-nextjs-edge", "One edge of the shell: its curve | states: data-animated"
      part "supabase-realtime-flow-nextjs-node", "One node of the shell"
      part "supabase-realtime-flow-nextjs-handle", "A node's connection point, top (target) or bottom (source)"
      part "supabase-realtime-flow-nextjs-controls", "The shell's zoom, fit and lock buttons, inert until the diagram is up"
      part "supabase-realtime-flow-nextjs-overlay", "The syncing or error message over a shared diagram's canvas"

      def root_attributes
        super("data-collaborative" => (document ? "" : nil), "role" => "group", "aria-roledescription" => "flow",
              "aria-label" => flow_label, "style" => "height: #{height.is_a?(Numeric) ? "#{height}px" : height}")
      end

      private

      def flow_label = label.presence || t("community.supabase_realtime_flow_nextjs.label", default: "Flow diagram")

      # The record's document, when a record and field are given and the
      # host has yrby; nil otherwise, and then nothing of yrby is touched.
      def document
        return @document if defined?(@document)

        @document = (record.collaborative_document(field) if field.present? && record.respond_to?(:collaborative_document))
      end

      # The diagram as the server has it: the document's, rebuilt from its
      # rows, once it holds one; the given nodes and edges before that.
      def shown
        @shown ||= begin
          state = document && read_document
          state && state.first.any? ? state : [ Array(nodes), Array(edges) ]
        end
      end

      def read_document
        doc = document.y_doc
        ROOTS.map { |root| JSON.parse(doc.read_map(root) || "{}").values.filter_map { |json| JSON.parse(json) rescue nil } }
      end

      # Nodes as { id:, label:, type:, x:, y:, width: }, from flat hashes or
      # the original's { position: { x:, y: }, data: { label: } } shape.
      def normal_nodes(list)
        Array(list).map do |node|
          node = node.to_h.deep_symbolize_keys
          type = node[:type].to_s
          { id: node[:id].to_s, label: (node[:label] || node.dig(:data, :label)).to_s,
            type: TYPES.include?(type) ? type : "default",
            x: (node[:x] || node.dig(:position, :x)).to_f, y: (node[:y] || node.dig(:position, :y)).to_f,
            width: (node[:width] || NODE_WIDTH).to_f }
        end
      end

      def normal_edges(list, by_id)
        Array(list).filter_map do |edge|
          edge = edge.to_h.deep_symbolize_keys
          source = by_id[edge[:source].to_s]
          target = by_id[edge[:target].to_s]
          next unless source && target

          { id: (edge[:id].presence || "xy-edge__#{source[:id]}-#{target[:id]}").to_s, source:, target:,
            animated: edge[:animated] == true, label: edge[:label].presence&.to_s }
        end
      end

      def flow_nodes = @flow_nodes ||= normal_nodes(shown.first)

      def flow_edges = @flow_edges ||= normal_edges(shown.last, flow_nodes.index_by { it[:id] })

      # The island's diagram, in React Flow's shape: the given nodes and
      # edges, which seed an empty document.
      def island_props
        seed_nodes = normal_nodes(nodes)
        seed_edges = normal_edges(edges, seed_nodes.index_by { it[:id] })
        {
          nodes: seed_nodes.map do |node|
            { id: node[:id], type: (node[:type] unless node[:type] == "default"), position: { x: node[:x], y: node[:y] },
              data: { label: node[:label] }, width: (node[:width] unless node[:width] == NODE_WIDTH) }.compact
          end,
          edges: seed_edges.map do |edge|
            { id: edge[:id], source: edge[:source][:id], target: edge[:target][:id], animated: (true if edge[:animated]), label: edge[:label] }.compact
          end,
          label: flow_label,
          classes: { overlay: css(:overlay), overlay_text: css(:overlay_text) },
          document: (document && { grant: document.grant(expires_in:), name: field.to_s, channel: document.channel, refresh: }.compact)
        }.compact
      end

      # The curve from a source's bottom handle to a target's top handle,
      # the original's default bezier, and the point halfway along it.
      def curve(edge)
        source = edge[:source]
        target = edge[:target]
        sx = source[:x] + (source[:width] / 2)
        sy = source[:y] + NODE_HEIGHT
        tx = target[:x] + (target[:width] / 2)
        ty = target[:y]
        distance = ty - sy
        offset = distance >= 0 ? distance / 2 : 0.25 * 25 * Math.sqrt(-distance)
        c1 = sy + offset
        c2 = ty - offset
        mid = [ (sx + tx) / 2, (sy * 0.125) + (c1 * 0.375) + (c2 * 0.375) + (ty * 0.125) ]
        [ "M#{fmt sx},#{fmt sy} C#{fmt sx},#{fmt c1} #{fmt tx},#{fmt c2} #{fmt tx},#{fmt ty}", mid ]
      end

      def fmt(number) = number.round(2).to_s.delete_suffix(".0")

      # The server's view of the flow fitted to the canvas height, centred
      # horizontally; the diagram fits it to the real width once it is up.
      def view
        @view ||= if flow_nodes.empty?
                    { zoom: 1, cx: 0, cy: 0 }
        else
                    left = flow_nodes.map { it[:x] }.min
                    right = flow_nodes.map { it[:x] + it[:width] }.max
                    top = flow_nodes.map { it[:y] }.min
                    bottom = flow_nodes.map { it[:y] + NODE_HEIGHT }.max
                    canvas = height.is_a?(Numeric) ? height.to_f : 550.0
                    zoom = (canvas / ((bottom - top) * (1 + FIT_PADDING))).clamp(MIN_ZOOM, 1)
                    { zoom: zoom.round(3), cx: (left + right) / 2, cy: (top + bottom) / 2 }
        end
      end

      def viewport_style
        "left: 50%; top: 50%; transform: translate(#{fmt(-view[:cx] * view[:zoom])}px, #{fmt(-view[:cy] * view[:zoom])}px) " \
          "scale(#{view[:zoom]})"
      end

      def pane_style
        gap = fmt(GAP * view[:zoom])
        "--flow-gap: #{gap}px; --flow-zoom: #{view[:zoom]}; --flow-x: calc(50% + #{fmt(-view[:cx] * view[:zoom])}px); " \
          "--flow-y: calc(50% + #{fmt(-view[:cy] * view[:zoom])}px)"
      end

      def node_attributes(node)
        element_attributes(:node, { "data-id" => node[:id], "data-type" => node[:type],
                                    "style" => "left: #{fmt node[:x]}px; top: #{fmt node[:y]}px; width: #{fmt node[:width]}px" })
      end

      def edge_attributes(edge)
        element_attributes(:edge, { "data-id" => edge[:id], "data-animated" => edge[:animated] || nil })
      end

      def handle_attributes(kind)
        side = kind == "target" ? css(:handle_top) : css(:handle_bottom)
        element_attributes(:handle, { "data-handle" => kind, "class" => class_names(css(:handle), side) })
      end

      def handles_for(type)
        { "input" => %w[source], "output" => %w[target] }.fetch(type, %w[target source])
      end

      def control_label(key, default) = t("community.supabase_realtime_flow_nextjs.#{key}", default:)
    end
  end
end
