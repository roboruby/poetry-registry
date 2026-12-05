# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageBranches
    # The alternative responses to one assistant message, one shown at a time,
    # with previous and next buttons and an "i / n" counter. Every variant
    # renders on the server (the current one shown, the rest hidden); the
    # controller steps through them at once and dispatches change with the
    # new index so a host can keep the branch. Previous is disabled at the
    # first response and next at the last. One response draws no row, and
    # no response draws nothing.
    #
    # Adapted from assistant-ui's elements-message-branches (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example
    #   <%= assistant_ui_elements_message_branches(variants: message.branches.map(&:text), index: 1) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_message_branches

      CONTROLLER = :"community--assistant-ui-elements-message-branches"
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "variants: is an array of strings, the alternative responses; index: picks the one shown first (out of range shows the first).",
        "Switching is browser state: the controller dispatches community--assistant-ui-elements-message-branches:change with {index}.",
        "The buttons stop at the ends (no wrap-around); the row is drawn only for two or more responses, and an empty variants: renders nothing."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :index, from: :current_index
          end
        end
        on :variant do
          controller CONTROLLER do
            target :variant
          end
        end
        on :counter do
          controller CONTROLLER do
            target :counter
          end
        end
        on :previous do
          controller CONTROLLER do
            target :previous
            action :previous, on: :click
          end
        end
        on :next do
          controller CONTROLLER do
            target :next
            action :next, on: :click
          end
        end
      end

      option :variants, ActiveModel::Type::Value.new, default: [], doc: "The alternative responses, an array of strings."
      option :index, :integer, default: 0, doc: "The response shown first; out of range shows the first."

      part "assistant-ui-elements-message-branches", "The root; the controller's element"
      part "assistant-ui-elements-message-branches-variant", "One response; the others are hidden"
      part "assistant-ui-elements-message-branches-nav", "The previous button, counter and next button; drawn for two or more responses"
      part "assistant-ui-elements-message-branches-previous", "The previous button, disabled at the first response"
      part "assistant-ui-elements-message-branches-counter", "The \"i / n\" counter"
      part "assistant-ui-elements-message-branches-next", "The next button, disabled at the last response"

      # Nothing is drawn without a response.
      def render? = list.any?

      private

      def list = Array(variants).map(&:to_s)

      def current_index = RANGE.index_in(list, index)

      def navigable? = list.length > 1

      def counter_text = "#{current_index + 1} / #{list.length}"

      def button_class = class_names(SURFACES::GHOST_BUTTON, "size-6 disabled:pointer-events-none disabled:opacity-50")

      def counter_class = class_names(SURFACES::MONO, "text-muted-foreground tabular-nums")
    end
  end
end
