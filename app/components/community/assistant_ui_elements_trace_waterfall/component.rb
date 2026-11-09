# frozen_string_literal: true

module Community
  module AssistantUiElementsTraceWaterfall
    # A trace as a waterfall: one row per span, indented by depth, with a bar
    # placed and sized on a shared time axis and the span's duration at the end.
    #
    # Adapted from @assistant-ui/elements-trace-waterfall (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_trace_waterfall(spans: [{ id: "s1", name: "POST /orders", depth: 0, start_ms: 0, duration_ms: 840, status: "completed" }], total_ms: 840, visible_count: 1, id: "trace_1") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_trace_waterfall

      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "spans: are hashes {id:, name:, depth:, start_ms:, duration_ms:, status:}; status is running, completed or failed.",
        "visible_count: shows the first N spans; the host raises it (replacing the root by id:) to reveal more."
      ].freeze

      TONES = {
        "running" => :running,
        "completed" => :completed,
        "failed" => :failed
      }.freeze

      option :spans, ActiveModel::Type::Value.new, default: [], doc: "Spans {id:, name:, depth:, start_ms:, duration_ms:, status:}."
      option :total_ms, :integer, default: 0, doc: "Length of the time axis in milliseconds."
      option :visible_count, :integer, default: 0, doc: "How many spans show."
      option :id, :string, default: nil, doc: "DOM id of the root."

      part "assistant-ui-elements-trace-waterfall", "The trace root"
      part "assistant-ui-elements-trace-waterfall-total", "The total time"
      part "assistant-ui-elements-trace-waterfall-span", "One span row"
      part "assistant-ui-elements-trace-waterfall-name", "A span's name"
      part "assistant-ui-elements-trace-waterfall-track", "A span's track"
      part "assistant-ui-elements-trace-waterfall-bar", "A span's bar"
      part "assistant-ui-elements-trace-waterfall-duration", "A span's duration"

      def rows
        RANGE.take(Array(spans).map { |item| item.to_h.symbolize_keys }, visible_count)
      end

      def axis = total_ms.to_i.zero? ? 1 : total_ms

      def left_of(item) = RANGE.pct(item[:start_ms], axis).round(2)

      def width_of(item) = [ 1.5, RANGE.pct(item[:duration_ms], axis) ].max.round(2)

      def bar_class(item) = class_names(css(:bar), css(TONES.fetch(item[:status].to_s, :completed)))

      def label_for(item) = "#{item[:status]}, starts at #{item[:start_ms]}ms, runs #{item[:duration_ms]}ms"

      def bar_style(item) = "inset-inline-start: #{left_of(item)}%; width: #{width_of(item)}%"

      def name_style(item) = "padding-inline-start: #{item[:depth].to_f * 0.75}rem"

      private

      def mono = Community::AssistantUiElementsSurfacesHelper::MONO
    end
  end
end
