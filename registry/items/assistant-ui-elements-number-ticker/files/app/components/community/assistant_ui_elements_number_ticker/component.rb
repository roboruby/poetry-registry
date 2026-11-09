# frozen_string_literal: true

module Community
  module AssistantUiElementsNumberTicker
    # An odometer: each digit is a window over a column of 0 to 9 that slides
    # to the digit when the server renders a new value (a Turbo morph changes
    # data-digit in place and the CSS transition plays).
    #
    # Adapted from @assistant-ui/elements-number-ticker (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example
    #   <%= assistant_ui_elements_number_ticker(value: 1284, label: "tokens streamed") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_number_ticker

      SURFACES = Community::AssistantUiElementsSurfacesHelper

      AGENT_RULES = [
        "value: is formatted like JavaScript's toLocaleString('en-US'): grouping commas, at most three decimals, trailing zeros dropped."
      ].freeze

      option :value, ActiveModel::Type::Value.new, default: 0, doc: "The number shown."
      option :label, :string, default: "", doc: "Caption under the number."

      part "assistant-ui-elements-number-ticker", "The ticker root"
      part "assistant-ui-elements-number-ticker-number", "The row of digits"
      part "assistant-ui-elements-number-ticker-window", "One digit's window"
      part "assistant-ui-elements-number-ticker-column", "The sliding column of 0 to 9"
      part "assistant-ui-elements-number-ticker-char", "A comma, dot or minus"
      part "assistant-ui-elements-number-ticker-label", "The caption"

      # JavaScript's toLocaleString("en-US"): max 3 fraction digits, half up.
      def formatted
        number = BigDecimal(value.to_s).round(3, BigDecimal::ROUND_HALF_UP)
        text = number.abs.to_s("F")
        text = text.sub(/\.0\z/, "").sub(/(\.\d*?)0+\z/, '\1')
        whole, fraction = text.split(".")
        out = ActiveSupport::NumberHelper.number_to_delimited(whole)
        out += ".#{fraction}" if fraction.present?
        number.negative? ? "-#{out}" : out
      end

      def glyphs
        safe_join(formatted.each_char.map do |char|
          if char.match?(/\d/)
            element_tag(:span, class: css(:window), data: { slot: "assistant-ui-elements-number-ticker-window" }) do
              element_tag(:span, class: css(:column), data: { slot: "assistant-ui-elements-number-ticker-column", digit: char }) do
                safe_join((0..9).map { |i| element_tag(:span, i.to_s, class: css(:cell)) })
              end
            end
          else
            element_tag(:span, char, class: css(:char), data: { slot: "assistant-ui-elements-number-ticker-char" })
          end
        end)
      end

      private

      def mono = SURFACES::MONO
    end
  end
end
