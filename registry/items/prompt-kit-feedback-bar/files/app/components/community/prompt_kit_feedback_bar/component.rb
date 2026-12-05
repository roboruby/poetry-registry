# frozen_string_literal: true

module Community
  module PromptKitFeedbackBar
    # A compact bordered bar that asks whether something helped: a title
    # with an optional leading icon, thumbs up and thumbs down, and a close
    # button behind a divider. Each action posts to its own URL, so the
    # answer reaches a Rails controller with no JavaScript.
    #
    # Adapted from prompt-kit's feedback-bar (MIT, Copyright (c) 2025
    # Julien Thibeaut), https://github.com/ibelick/prompt-kit.
    #
    # @example Under a chat answer
    #   <%= prompt_kit_feedback_bar(title: "Was this answer helpful?",
    #                               helpful_url: feedback_path(answer, value: :up),
    #                               not_helpful_url: feedback_path(answer, value: :down),
    #                               dismiss_url: feedback_path(answer, value: :dismiss)) %>
    class Component < Poetry::Core::Component
      helper :prompt_kit_feedback_bar

      # The actions, in the order they render, with their icon and the
      # button's accessible name (the original's).
      ACTIONS = {
        helpful: [ :"thumbs-up", "Helpful" ],
        not_helpful: [ :"thumbs-down", "Not helpful" ],
        dismiss: [ :x, "Close" ]
      }.freeze

      AGENT_RULES = [
        "Give each action a URL the answer posts to; an action without one renders as a plain button for your own wiring.",
        "title: is the question, short and specific to what is being rated."
      ].freeze

      renders_one :icon, doc: "A leading glyph before the title, such as a poetry_icon."

      option :title, :string, required: true, doc: "The question the bar asks."
      option :helpful_url, :string, doc: "Where the thumbs-up button posts."
      option :not_helpful_url, :string, doc: "Where the thumbs-down button posts."
      option :dismiss_url, :string, doc: "Where the close button posts."

      part "prompt-kit-feedback-bar", "The bordered root"
      part "prompt-kit-feedback-bar-title", "The leading icon and the question"
      part "prompt-kit-feedback-bar-rating", "The thumbs-up and thumbs-down buttons"
      part "prompt-kit-feedback-bar-dismiss", "The close button, behind a divider"

      # Each action with its icon, accessible name and URL.
      # @api private
      def actions
        ACTIONS.map do |action, (icon, name)|
          [ action, icon, t("community.prompt_kit_feedback_bar.#{action}", default: name), public_send(:"#{action}_url") ]
        end
      end

      # The action's glyph: the close glyph is a size larger, as in the
      # original.
      # @api private
      def glyph(action, icon)
        options = { name: icon }
        options[:class] = css(:close_icon) if action == :dismiss
        Poetry::Ui::Icon::Component.new(**options)
      end

      private :actions, :glyph
    end
  end
end
