# frozen_string_literal: true

module Community
  module MagicuiNumberTicker
    # A number that counts up (or down) to its target when it scrolls into
    # view, in tabular figures with a little extra tracking. The server
    # renders the finished number, so the page reads right before any
    # script runs; the count itself is poetry-motion's number ticker, which
    # springs the visible digits and stays still under reduced motion. The
    # spring is the original's (stiffness 100, damping 60, mass 1), so
    # heavily overdamped that the count creeps up to its target and never
    # passes it.
    #
    # Adapted from Magic UI's number-ticker (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A count to one hundred
    #   <%= magicui_number_ticker(value: 100, class: "text-8xl font-medium tracking-tighter") %>
    # @example Counting down to zero, two decimals
    #   <%= magicui_number_ticker(value: 5.67, direction: :down, decimal_places: 2) %>
    class Component < Poetry::Core::Component
      helper :magicui_number_ticker

      DIRECTIONS = %i[up down].freeze

      # The original's spring: stiffness 100, damping 60 (mass 1).
      SPRING = { stiffness: 100, damping: 60 }.freeze

      AGENT_RULES = [
        "value: is the real number; the server renders it and the count only decorates it.",
        "direction: :down counts from value: to start_value:, and start_value: is then the number that stays."
      ].freeze

      option :value, :float, required: true, doc: "The target number (the start of the count when direction is down)."
      option :start_value, :float, default: 0, doc: "The other end of the count: where it starts going up, where it lands going down."
      option :direction, :symbol, default: :up, doc: "up counts start_value to value; down counts value to start_value."
      option :delay, :float, default: 0, doc: "Seconds to wait once in view before the count starts."
      option :decimal_places, :integer, default: 0, doc: "Fraction digits the number always shows."
      option :locale, :string, doc: "The locale the number is formatted for; the request's when blank."
      option :animate, :boolean, default: true, doc: "Turns the count off; the number renders the same."

      validates :direction, inclusion: { in: DIRECTIONS }

      part "magicui-number-ticker", "The number, counted by poetry-motion's ticker"

      def call
        tag.span(**root_attributes) do
          render(Poetry::Motion::NumberTicker::Component.new(
            value: down? ? start_value : value,
            from: down? ? value : start_value,
            delay: (delay.to_f * 1000).round,
            format: { minimumFractionDigits: decimal_places, maximumFractionDigits: decimal_places },
            locale:, animate:, spring: SPRING, trigger: :in_view
          ))
        end
      end

      private

      def down? = direction == :down
    end
  end
end
