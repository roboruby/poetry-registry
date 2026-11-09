# frozen_string_literal: true

module Community
  module AssistantUiElementsComputerUse
    # The screen an agent is driving: a window bar with three dots and the
    # address, the screen itself (the block), a cursor at the active step
    # with a trail of up to three dots behind it, and a footer naming the
    # action, its target and the step count. The host sets active_index; a
    # Turbo morph to a new index moves the cursor by a left/top transition.
    #
    # Adapted from @assistant-ui/elements-computer-use (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    # Composes assistant-ui-elements-surfaces (PAPER, FIELD, MONO) and
    # assistant-ui-elements-range (index_in, at).
    #
    # @example
    #   <%= assistant_ui_elements_computer_use(url: "app.example.com", steps: steps, active_index: 2) do %>
    #     ...the page the agent sees...
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_computer_use

      RANGE = Community::AssistantUiElementsRangeHelper unless const_defined?(:RANGE, false)
      DOTS = %w[bg-destructive/50 bg-warning/50 bg-success/50].freeze

      AGENT_RULES = [
        "steps: is an array of {id:, action:, target:, x:, y:} with x and y as percentages of the screen; the block is the screen.",
        "The server sets active_index:; morph the component to move the cursor. An out of range index is clamped."
      ].freeze

      option :url, :string, required: true, doc: "The address shown in the window bar."
      option :steps, ActiveModel::Type::Value.new, default: -> { [] },
                     doc: "The agent's steps: {id:, action:, target:, x:, y:}, x and y in percent."
      option :active_index, :integer, default: 0, doc: "The step the cursor is on; clamped to the steps."

      part "assistant-ui-elements-computer-use", "The window"
      part "assistant-ui-elements-computer-use-bar", "The window bar"
      part "assistant-ui-elements-computer-use-url", "The address pill"
      part "assistant-ui-elements-computer-use-screen", "The screen area holding the block, the trail and the cursor"
      part "assistant-ui-elements-computer-use-trail", "One trail dot"
      part "assistant-ui-elements-computer-use-cursor", "The cursor at the active step"
      part "assistant-ui-elements-computer-use-footer", "The footer for the active step"
      part "assistant-ui-elements-computer-use-count", "The step count"

      # @api private
      def before_render
        content
      end

      private

      def step_list = (@step_list ||= Array(steps))

      def index = (@index ||= RANGE.index_in(step_list, active_index))

      def active = (@active ||= RANGE.at(step_list, index))

      def trail
        step_list.slice([ 0, index - 2 ].max, index + 1 - [ 0, index - 2 ].max) || []
      end

      def value(step, key) = step[key] || step[key.to_s]

      def position(step) = "left: #{value(step, :x)}%; top: #{value(step, :y)}%"

      def trail_style(step, i) = "#{position(step)}; opacity: #{(0.18 * (i + 1)).round(2)}"
    end
  end
end
