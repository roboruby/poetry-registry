# frozen_string_literal: true

module Community
  module SupabaseRealtimeFlowNextjs
    # A flow diagram on a dotted canvas: positioned nodes joined by curved
    # edges, a controls bar (zoom in, zoom out, fit view, lock) at the
    # bottom left, and a "Syncing…" or error overlay while the flow is not
    # in sync. The server renders the finished diagram from nodes: and
    # edges:; the controller drags nodes, pans and zooms the canvas, joins
    # two nodes by dragging from one handle to another, and deletes the
    # selected node or edge with Delete or Backspace. Given a Supabase
    # project url:, publishable_key: and channel:, it shares the diagram
    # with everyone on that Realtime channel through broadcast.
    #
    # Adapted from Supabase UI's realtime-flow-nextjs (Apache-2.0,
    # Copyright Supabase), https://github.com/supabase/supabase. The
    # original renders its canvas with a flow library and merges edits
    # over Supabase broadcast; the port has no flow engine, no merging and
    # no Supabase client: it sends whole-diagram snapshots over Realtime's
    # websocket, the last writer winning.
    #
    # @example A saved flow, shared live
    #   <%= supabase_realtime_flow_nextjs(nodes: @flow.nodes, edges: @flow.edges, channel: "flow-#{@flow.id}",
    #         url: ENV["SUPABASE_URL"], publishable_key: ENV["SUPABASE_PUBLISHABLE_KEY"], status: :syncing) %>
    class Component < Poetry::Core::Component
      helper :supabase_realtime_flow_nextjs

      NODE_WIDTH = 150
      # A one-line node: 10px padding, a 16px line and a 1px border, each side.
      NODE_HEIGHT = 38
      GAP = 20
      FIT_PADDING = 0.1
      MIN_ZOOM = 0.5
      MAX_ZOOM = 2
      TYPES = %w[default input output].freeze
      STATUSES = %i[synced syncing error].freeze

      AGENT_RULES = [
        "nodes: are { id:, label:, x:, y: } hashes (type: input has no target handle, output no source handle); " \
        "edges: are { id:, source:, target: } with optional animated: and label:.",
        "Without url:, publishable_key: and channel: nothing connects; the diagram is still editable in the page.",
        "status: :syncing shows the overlay until the channel joins; the diagram stays the server's until then."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--supabase-realtime-flow-nextjs" do
            register
            value :url, if: :realtime?
            value :key, from: :publishable_key, if: :realtime?
            value :channel, if: :realtime?
            value :status, from: :status_name
            action :keydown, on: :keydown
          end
        end
        on(:pane) { controller(:"community--supabase-realtime-flow-nextjs") { target :pane } }
        on(:viewport) { controller(:"community--supabase-realtime-flow-nextjs") { target :viewport } }
        on(:edges) { controller(:"community--supabase-realtime-flow-nextjs") { target :edges } }
        on(:nodes) { controller(:"community--supabase-realtime-flow-nextjs") { target :nodes } }
        on(:template) { controller(:"community--supabase-realtime-flow-nextjs") { target :template } }
        on(:overlay) { controller(:"community--supabase-realtime-flow-nextjs") { target :overlay } }
        on(:zoom_in) { controller(:"community--supabase-realtime-flow-nextjs") { action :zoom_in, on: :click } }
        on(:zoom_out) { controller(:"community--supabase-realtime-flow-nextjs") { action :zoom_out, on: :click } }
        on(:fit) { controller(:"community--supabase-realtime-flow-nextjs") { action :fit, on: :click } }
        on(:lock) { controller(:"community--supabase-realtime-flow-nextjs") { action :toggle_lock, on: :click } }
      end

      option :nodes, ActiveModel::Type::Value.new, default: [].freeze,
                                                   doc: "The nodes: { id:, label:, x:, y: } hashes, with optional type: (default, input or output) and width:."
      option :edges, ActiveModel::Type::Value.new, default: [].freeze,
                                                   doc: "The edges: { id:, source:, target: } hashes, with optional animated: and label:."
      option :height, ActiveModel::Type::Value.new, default: 550, doc: "The canvas height: pixels, or any CSS length."
      option :channel, :string, doc: "The Realtime channel the diagram is shared on."
      option :url, :string, doc: "The Supabase project URL, for Realtime."
      option :publishable_key, :string, doc: "The project's publishable (anon) key, for Realtime."
      option :status, :symbol, default: :synced, doc: "synced shows the diagram; syncing and error show the overlay over an empty canvas."
      option :error_message, :string, doc: "The error overlay's text; \"Failed to sync flow\" when blank."
      option :label, :string, doc: "The diagram's accessible name; \"Flow diagram\" when blank."

      validates :status, inclusion: { in: STATUSES }

      part "supabase-realtime-flow-nextjs", "The canvas root, at the given height",
           states: { "data-status" => { condition: "always - the sync state", values: %w[synced syncing error] },
                     "data-locked" => { condition: "the lock control is on: nothing drags, connects or selects" } }
      part "supabase-realtime-flow-nextjs-pane", "The dotted background that pans and takes the wheel"
      part "supabase-realtime-flow-nextjs-viewport", "The panned and zoomed layer holding the edges and nodes"
      part "supabase-realtime-flow-nextjs-edge", "One edge: its curve and a wider invisible hit path",
           states: { "data-selected" => { condition: "the edge is selected" }, "data-animated" => { condition: "the edge's dashes run" } }
      part "supabase-realtime-flow-nextjs-node", "One node",
           states: { "data-selected" => { condition: "the node is selected" }, "data-dragging" => { condition: "the node is being dragged" } }
      part "supabase-realtime-flow-nextjs-handle", "A node's connection point, top (target) or bottom (source)"
      part "supabase-realtime-flow-nextjs-controls", "The zoom, fit and lock buttons"
      part "supabase-realtime-flow-nextjs-overlay", "The syncing or error message over the canvas"

      def root_attributes
        super("data-status" => status_name, "role" => "group", "aria-roledescription" => "flow",
              "aria-label" => label.presence || t("community.supabase_realtime_flow_nextjs.label", default: "Flow diagram"),
              "style" => "height: #{height.is_a?(Numeric) ? "#{height}px" : height}")
      end

      private

      def realtime? = url.present? && publishable_key.present? && channel.present?

      def status_name = status.to_s

      def synced? = status == :synced

      def overlay_text
        if status == :error
          error_message.presence || t("community.supabase_realtime_flow_nextjs.error", default: "Failed to sync flow")
        else
          t("community.supabase_realtime_flow_nextjs.syncing", default: "Syncing…")
        end
      end

      # Nodes as { id:, label:, type:, x:, y:, width: }, from flat hashes or
      # the original's { position: { x:, y: }, data: { label: } } shape.
      def flow_nodes
        @flow_nodes ||= Array(nodes).map do |node|
          node = node.to_h.deep_symbolize_keys
          type = node[:type].to_s
          { id: node[:id].to_s, label: (node[:label] || node.dig(:data, :label)).to_s,
            type: TYPES.include?(type) ? type : "default",
            x: (node[:x] || node.dig(:position, :x)).to_f, y: (node[:y] || node.dig(:position, :y)).to_f,
            width: (node[:width] || NODE_WIDTH).to_f }
        end
      end

      def flow_edges
        @flow_edges ||= begin
          by_id = flow_nodes.index_by { it[:id] }
          Array(edges).filter_map do |edge|
            edge = edge.to_h.deep_symbolize_keys
            source = by_id[edge[:source].to_s]
            target = by_id[edge[:target].to_s]
            next unless source && target

            { id: (edge[:id].presence || "xy-edge__#{source[:id]}-#{target[:id]}").to_s, source:, target:,
              animated: edge[:animated] == true, label: edge[:label].presence&.to_s }
          end
        end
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
      # horizontally; the controller fits it to the real width on connect.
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
        element_attributes(:node, { "data-id" => node[:id], "data-type" => node[:type], "data-x" => fmt(node[:x]),
                                    "data-y" => fmt(node[:y]), "tabindex" => 0, "aria-roledescription" => "node",
                                    "style" => "left: #{fmt node[:x]}px; top: #{fmt node[:y]}px; width: #{fmt node[:width]}px" })
      end

      def edge_attributes(edge)
        name = t("community.supabase_realtime_flow_nextjs.edge", from: edge[:source][:label], to: edge[:target][:label],
                                                                 default: "Edge from %{from} to %{to}")
        element_attributes(:edge, { "data-id" => edge[:id], "data-source" => edge[:source][:id], "data-target" => edge[:target][:id],
                                    "data-animated" => edge[:animated] || nil, "tabindex" => 0, "role" => "group",
                                    "aria-roledescription" => "edge", "aria-label" => name })
      end

      def handle_attributes(kind)
        side = kind == "target" ? css(:handle_top) : css(:handle_bottom)
        element_attributes(:handle, { "data-handle" => kind, "class" => class_names(css(:handle), side) })
      end

      def handles_for(type)
        { "input" => %w[source], "output" => %w[target] }.fetch(type, %w[target source])
      end

      def control_label(key, default) = t("community.supabase_realtime_flow_nextjs.#{key}", default:)

      def control_attributes(name, default)
        text = control_label(name, default)
        attrs = { "data-slot" => "supabase-realtime-flow-nextjs-#{name.to_s.tr("_", "-")}", "type" => "button", "class" => css(:control),
                  "title" => text, "aria-label" => text }
        attrs["aria-pressed"] = "false" if name == :lock
        element_attributes(attrs, stimulus: name)
      end
    end
  end
end
