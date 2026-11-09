# frozen_string_literal: true

module Community
  module AssistantUiElementsMathBlock
    # A worked problem shown one step at a time: each step is a rendered
    # expression in a serif italic with an optional mono note under it, on a
    # paper card with an optional mono label. visible_steps: says how many of
    # the steps show; the host raises it (a Turbo Stream re-render or append)
    # as the working arrives, and each newly shown step fades and slides in.
    # Expressions are Strings, safe buffers or Arrays built with
    # Community::AssistantUiElementsMathBlockHelper's frac, sup and sub.
    #
    # Adapted from @assistant-ui/elements-math-block (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <% math = Community::AssistantUiElementsMathBlockHelper %>
    #   <%= assistant_ui_elements_math_block(label: "simplify", visible_steps: 2, steps: [
    #     { expression: ["x", math.sup("2"), " · x", math.sup("3")], note: "start" },
    #     { expression: ["x", math.sup("5")], note: "add the exponents" }
    #   ]) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_math_block

      SURFACES = Community::AssistantUiElementsSurfacesHelper
      RANGE = Community::AssistantUiElementsRangeHelper
      PIECES = Community::AssistantUiElementsMathBlockHelper

      AGENT_RULES = [
        "steps: is a list of hashes {expression:, note:}; expression is a String, a safe buffer or an Array of them.",
        "Build fractions, exponents and indexes with Community::AssistantUiElementsMathBlockHelper.frac(over:, under:), .sup(text) and .sub(text); never html_safe caller text.",
        "visible_steps: is how many steps show (clamped to 0..steps.length)."
      ].freeze

      option :steps, ActiveModel::Type::Value.new, required: true, doc: "The steps, each {expression:, note:}."
      option :visible_steps, ActiveModel::Type::Value.new, required: true, doc: "How many of the steps show."
      option :label, :string, doc: "A mono caption above the steps."

      part "assistant-ui-elements-math-block", "The root, a paper card"
      part "assistant-ui-elements-math-block-label", "The mono label"
      part "assistant-ui-elements-math-block-step", "One shown step, entering with a fade and slide"
      part "assistant-ui-elements-math-block-expression", "The step's expression"
      part "assistant-ui-elements-math-block-note", "The step's mono note"
      part "assistant-ui-elements-math-block-frac", "A fraction built by the helper"
      part "assistant-ui-elements-math-block-frac-over", "A fraction's numerator"
      part "assistant-ui-elements-math-block-frac-under", "A fraction's denominator, under the rule"

      private

      def shown = RANGE.take(Array(steps).map { |step| step.to_h.symbolize_keys }, visible_steps)

      def label_tag
        return if label.blank?

        element_tag(:span, label, class: class_names(SURFACES::MONO, css(:label)),
                    data: { slot: "assistant-ui-elements-math-block-label" })
      end

      def step_id(index)
        root_id = html_attributes[:id].presence
        "#{root_id}_step_#{index}" if root_id
      end

      def step_tag(step, index)
        expression = element_tag(:span, PIECES.join(step[:expression]), class: css(:expression),
                                 data: { slot: "assistant-ui-elements-math-block-expression" })
        note = if step[:note].present?
          element_tag(:span, step[:note].to_s, class: class_names(SURFACES::MONO, css(:note)),
                      data: { slot: "assistant-ui-elements-math-block-note" })
        end
        element_tag(:div, safe_join([ expression, note ].compact), id: step_id(index), class: css(:step),
                    data: { slot: "assistant-ui-elements-math-block-step" })
      end

      def step_tags = safe_join(shown.each_with_index.map { |step, index| step_tag(step, index) })
    end
  end
end
