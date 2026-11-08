# frozen_string_literal: true

module Community
  module MotionPrimitivesAnimatedNumber
    # A whole number shown with thousands separators in tabular figures. The
    # server renders the number; give from: and poetry-motion's number
    # ticker springs the visible digits from there to the value once on
    # load. The original springs whenever its value prop changes in React;
    # here a changed value arrives as a new render (or a Turbo morph).
    #
    # Adapted from motion-primitives/animated-number (MIT),
    # https://github.com/ibelick/motion-primitives.
    #
    # @example A static count
    #   <%= motion_primitives_animated_number(value: 12_480) %>
    # @example Counting up from zero as a heading
    #   <%= motion_primitives_animated_number(value: 12_480, from: 0, as: :h2, class: "text-4xl font-semibold") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_animated_number

      TAGS = %i[span div p h1 h2 h3 h4 h5 h6 strong b].freeze

      AGENT_RULES = [
        "value: is the real number, rendered by the server; from: only decorates it with a count.",
        "Without from: the number renders still, as the original does on mount."
      ].freeze

      option :value, :float, required: true, doc: "The number shown, rounded to a whole number."
      option :from, :float, doc: "Where the count starts on load; blank shows the number without a count."
      option :as, :symbol, default: :span, doc: "The element the number renders in."
      option :locale, :string, doc: "The locale the number is formatted for; the request's when blank."

      validates :as, inclusion: { in: TAGS }

      part "motion-primitives-animated-number", "The number, counted by poetry-motion's ticker when from: is given"

      def call
        content_tag(as, **root_attributes) do
          render(Poetry::Motion::NumberTicker::Component.new(
            value: value.round, from: (from || value).round, format: { maximumFractionDigits: 0 },
            locale:, animate: !from.nil?, spring: :gentle, trigger: :load
          ))
        end
      end
    end
  end
end
