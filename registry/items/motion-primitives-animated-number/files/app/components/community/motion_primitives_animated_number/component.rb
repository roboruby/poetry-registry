# frozen_string_literal: true

module Community
  module MotionPrimitivesAnimatedNumber
    # A whole number shown with thousands separators in tabular figures. The
    # server renders the number; give from: and poetry-motion's number
    # ticker springs the visible digits from there to the value once on
    # load, on the spring the original falls back to, stiffness 100,
    # damping 10 and mass 1, which passes the value by about a sixth and
    # settles in a few smaller swings. spring: takes other numbers, as the
    # original's springOptions does. When the value changes on the page, by a
    # Turbo morph or a script, the digits spring from the number they show
    # to the new one, as the original does when its value prop changes.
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

      # The spring the original falls back to when it is given none:
      # stiffness 100 and damping 10 (mass 1).
      SPRING = { stiffness: 100, damping: 10 }.freeze

      AGENT_RULES = [
        "value: is the real number, rendered by the server; from: only decorates it with a count.",
        "Without from: the number renders still, as the original does on mount, and springs when it changes: " \
        "render it again with a Turbo morph."
      ].freeze

      option :value, :float, required: true, doc: "The number shown, rounded to a whole number."
      option :from, :float, doc: "Where the count starts on load; blank shows the number without a count."
      option :as, :symbol, default: :span, doc: "The element the number renders in."
      option :locale, :string, doc: "The locale the number is formatted for; the request's when blank."
      option :spring, ActiveModel::Type::Value.new, default: SPRING,
                      doc: "The count's spring: { stiffness:, damping:, mass: } (mass 1 when left out) or a " \
                           "poetry-motion spring token; the original's 100, 10 and 1 by default."

      validates :as, inclusion: { in: TAGS }

      part "motion-primitives-animated-number", "The number, sprung by poetry-motion's ticker: from from: on load, and to each new value"

      def call
        content_tag(as, **root_attributes) do
          render(Poetry::Motion::NumberTicker::Component.new(
            value: value.round, from: (from || value).round, format: { maximumFractionDigits: 0 },
            locale:, spring:, trigger: :load
          ))
        end
      end
    end
  end
end
