# frozen_string_literal: true

module Community
  module MotionPrimitivesSpotlight
    # A blurred circle of light, a radial gradient fading to nothing at 80%,
    # that sits absolutely inside its parent element and springs after a fine
    # pointer while the pointer is over that parent, fading in on enter and
    # out on leave. The server renders it hidden, its finished state at rest;
    # touch and reduced motion keep it there. Decoration only.
    #
    # Adapted from Motion-Primitives' spotlight (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example A card with a spotlight
    #   <div class="relative overflow-hidden rounded-xl border bg-card p-6">
    #     <%= motion_primitives_spotlight(size: 240) %>
    #     <div class="relative">...</div>
    #   </div>
    class Component < Poetry::Core::Component
      helper :motion_primitives_spotlight

      SPRINGS = %i[gentle snappy bouncy].freeze

      AGENT_RULES = [
        "Render it inside the element it lights; that element takes relative overflow-hidden and its content relative.",
        "colors: takes three CSS colours (centre, middle, edge); the light is decoration and never carries state."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-spotlight", if: :animate do
            register
            value :spring
          end
        end
      end

      option :size, :integer, default: 200, doc: "The circle's diameter in pixels."
      option :colors, ActiveModel::Type::Value.new,
             doc: "Three CSS colours for the gradient's centre, middle and edge; the theme's foreground by default."
      option :spring, :symbol, default: :gentle, doc: "The spring the light follows: gentle (no bounce), snappy or bouncy."
      option :animate, :boolean, default: true, doc: "Turns the light off; the parent reads the same without it."

      validates :spring, inclusion: { in: SPRINGS }

      part "motion-primitives-spotlight", "The blurred circle of light",
           states: { "data-active" => "a pointer is over the parent; the light shows" },
           vars: {
             "--spotlight-x" => "the pointer's x within the parent, sprung",
             "--spotlight-y" => "the pointer's y within the parent, sprung",
             "--spotlight-size" => "the circle's diameter (size:)",
             "--spotlight-from" => "the gradient's centre colour",
             "--spotlight-via" => "the gradient's middle colour",
             "--spotlight-to" => "the gradient's edge colour"
           }

      def root_attributes
        super("aria-hidden" => "true", "style" => spotlight_style)
      end

      private

      def palette = Array(colors).map(&:to_s).reject(&:empty?)

      def spotlight_style
        vars = [ "--spotlight-size: #{size.to_i}px" ]
        from, via, to = palette
        vars << "--spotlight-from: #{from}" if from
        vars << "--spotlight-via: #{via || from}" if from
        vars << "--spotlight-to: #{to || via || from}" if from
        vars.join("; ")
      end
    end
  end
end
