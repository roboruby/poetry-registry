# frozen_string_literal: true

module Community
  module AssistantUiElementsCostMeter
    # Token counts as the elements print them: 950, 48.2k, 912.5M.
    #
    # Adapted from assistant-ui's elements-tokens (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui.
    module Tokens
      UNITS = [ [ 1_000, "k" ], [ 1_000_000, "M" ], [ 1_000_000_000, "B" ], [ 1_000_000_000_000, "T" ] ].freeze

      # The count to one decimal in the first unit that keeps it under a
      # thousand, so 999_950 reads 1M rather than 1000k. A whole value drops
      # its ".0", as JavaScript prints a number.
      def self.format(tokens)
        return tokens.to_s unless tokens.is_a?(Numeric) && tokens >= 1_000

        label = ""
        UNITS.each do |size, suffix|
          value = tenths(tokens.to_f / size)
          label = "#{value == value.to_i ? value.to_i : value}#{suffix}"
          break if value < 1_000
        end
        label
      end

      # Math.round(value * 10) / 10 (halves up, as JavaScript rounds).
      def self.tenths(value) = (value * 10 + 0.5).floor / 10.0
      private_class_method :tenths
    end
  end
end
