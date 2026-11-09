# frozen_string_literal: true

module Community
  module AssistantUiElementsLoadingState
    # A generation loader: a 3x3 grid of small cells whose lit trio walks
    # around the grid, with a shimmering label under it. The original's
    # tick: counter was bumped by a timer in its host; here the cycle runs
    # in CSS, and tick: only picks the frame the server paints (and the
    # frame reduced motion keeps).
    #
    # Adapted from @assistant-ui/elements-loading-state (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_loading_state(label: "Generating image") %>
    # @example
    #   <%= assistant_ui_elements_loading_state(label: "Rendering chart", variant: "squares", tick: 4) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_loading_state

      VARIANTS = %w[dots squares rounded].freeze
      CELL_COUNT = 9
      CELL_SHAPES = { "dots" => "rounded-full", "squares" => "rounded-[1px]", "rounded" => "rounded-[3px]" }.freeze

      AGENT_RULES = [
        "The cycle runs in CSS; tick: only picks the frame painted on the server (offset = tick / 3).",
        "An unknown variant: falls back to dots."
      ].freeze

      option :label, :string, required: true, doc: "The shimmering label under the grid."
      option :tick, :integer, default: 0, doc: "Picks the frame painted on the server (the lit trio moves one step every 3 ticks)."
      option :variant, :string, default: "dots", doc: "Cell shape: dots, squares or rounded."

      part "assistant-ui-elements-loading-state", "The root", states: { "data-variant" => { condition: "the cell shape", values: VARIANTS } }
      part "assistant-ui-elements-loading-state-grid", "The 3x3 grid"
      part "assistant-ui-elements-loading-state-cell", "One cell", states: { "data-phase" => "0 to 8, its place in the cycle" }

      def root_attributes
        super({ "data-variant" => shape_key })
      end

      private

      def shape_key = VARIANTS.include?(variant.to_s) ? variant.to_s : "dots"

      def pixel_offset = [ tick.to_i, 0 ].max / 3

      def phase(index) = (index * 2 + pixel_offset) % CELL_COUNT

      def cells
        Array.new(CELL_COUNT) do |index|
          p = phase(index)
          element_tag(:span, "", class: cell_class(p < 3),
                                  data: { slot: "assistant-ui-elements-loading-state-cell", phase: p })
        end
      end

      def cell_class(active)
        [ css(:cell), CELL_SHAPES.fetch(shape_key), active ? "opacity-90" : "opacity-15" ].join(" ")
      end
    end
  end
end
