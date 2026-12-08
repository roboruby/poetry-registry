# frozen_string_literal: true

module Community
  module MotionPrimitivesInfiniteSlider
    # Items that glide past in an endless loop, horizontal or vertical, with
    # an optional change of pace while the pointer is over it; the pointer
    # never stops it. The loop is poetry-motion's marquee (CSS, copies
    # aria-hidden and inert, a pause control, held while keyboard focus is
    # on an item, still under reduced motion); this component sets the gap
    # around it, and its controller sets the pace.
    #
    # The pace is speed: in pixels per second, as the original takes it, or
    # duration: in seconds per loop. A server cannot measure the items, so
    # the loop renders at duration: and the controller measures them in the
    # browser and turns speed: into the time one copy and its gap take to
    # pass. A hover pace (speed_on_hover: or hover_duration:) changes the
    # playback rate where the items are, so they never jump.
    #
    # Adapted from motion-primitives' infinite-slider (MIT, Copyright (c)
    # 2024 ibelick), https://github.com/ibelick/motion-primitives.
    #
    # @example
    #   <%= motion_primitives_infinite_slider(speed: 100, speed_on_hover: 20, gap: 24) do %>
    #     <span>One</span><span>Two</span>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_infinite_slider

      requires_content "the items that scroll"

      AGENT_RULES = [
        "Items carry no ids and no controls the reader needs: the loop copies them.",
        "Keep pausable: true; a loop longer than five seconds needs a pause control.",
        "speed: and speed_on_hover: are pixels per second (the original's 100 is a calm pace); duration: is the " \
        "fallback before the browser measures."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--motion-primitives-infinite-slider" do
            register
            value :speed, if: :speed
            value :speed_on_hover, if: :speed_on_hover
            value :duration
            value :hover_duration, if: :hover_duration
            value :gap
            value :vertical, from: :vertical?
          end
        end
      end

      option :gap, :integer, default: 16, doc: "Pixels between items and between copies."
      option :speed, :float, doc: "Pixels per second, measured in the browser; set, it takes over from duration:."
      option :speed_on_hover, :float, doc: "Pixels per second while the pointer is over the items."
      option :duration, :integer, default: 40, doc: "Seconds for one loop, until speed: is measured or without it."
      option :hover_duration, :integer, doc: "Seconds for one loop while the pointer is over it; unset keeps the pace."
      option :direction, :symbol, default: :left, doc: "left, right, up or down."
      option :label, :string, doc: "The region's accessible name."
      option :pausable, :boolean, default: true, doc: "Renders the pause control."

      validates :direction, inclusion: { in: %i[left right up down] }
      validates :speed, :speed_on_hover, numericality: { greater_than: 0 }, allow_nil: true

      part "motion-primitives-infinite-slider", "The wrapper that carries the gap and the pace"

      def before_render
        ensure_content!
      end

      def root_attributes
        super({ "style" => "--slider-gap: #{gap}px" })
      end

      private

      def vertical? = %i[up down].include?(direction)
    end
  end
end
