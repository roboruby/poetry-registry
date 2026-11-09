# frozen_string_literal: true

module Community
  module AssistantUiElementsOnboarding
    # A paper card showing one onboarding step at a time: "n of total", a
    # title, a body and an example in a field, progress dots, Skip and Next
    # (Start on the last step). next_url: and skip_url: turn the buttons into
    # POST forms carrying the current step; the host re-renders at the next index.
    #
    # Adapted from @assistant-ui/elements-onboarding (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_onboarding(steps: [{ title: "Ask", body: "Type.", example: "Hi" }], index: 0, next_url: "/next") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_onboarding

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "steps: are hashes {title:, body:, example:}; empty steps render nothing.",
        "next_url:/skip_url: absent render the button inert (type=button); present, each is a POST form with a hidden step."
      ].freeze

      option :steps, ActiveModel::Type::Value.new, default: [], doc: "Steps {title:, body:, example:}."
      option :index, ActiveModel::Type::Value.new, default: 0, doc: "Current step, clamped into range."
      option :next_url, :string, default: nil, doc: "POST target for Next/Start; absent leaves the button inert."
      option :skip_url, :string, default: nil, doc: "POST target for Skip; absent leaves the button inert."

      part "assistant-ui-elements-onboarding", "The card root"
      part "assistant-ui-elements-onboarding-step", "The current step"
      part "assistant-ui-elements-onboarding-counter", "The n of total counter"
      part "assistant-ui-elements-onboarding-title", "The step title"
      part "assistant-ui-elements-onboarding-body", "The step body"
      part "assistant-ui-elements-onboarding-example", "The example field"
      part "assistant-ui-elements-onboarding-dots", "The progress dots"
      part "assistant-ui-elements-onboarding-dot", "One progress dot"
      part "assistant-ui-elements-onboarding-skip", "The Skip button"
      part "assistant-ui-elements-onboarding-next", "The Next or Start button"

      def list = @list ||= Array(steps).map { |step| step.to_h.symbolize_keys }
      def current = @current ||= RANGE.index_in(list, index)
      def step = list[current]
      def last? = current >= list.length - 1
      def render? = list.any?
      def next_label = last? ? "Start" : "Next"

      private

      def paper = SURFACES::PAPER
      def field = SURFACES::FIELD
      def mono = SURFACES::MONO
      def ink = SURFACES::INK_BUTTON
    end
  end
end
