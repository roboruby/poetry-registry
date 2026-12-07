# frozen_string_literal: true

module Community
  module MotionPrimitivesInfiniteSlider
    # Items that glide past in an endless loop, horizontal or vertical, with
    # an optional change of pace while the pointer is over it; the pointer
    # never stops it. The loop is poetry-motion's marquee (CSS, copies
    # aria-hidden and inert, a pause control, held while keyboard focus is
    # on an item, still under reduced motion); this component sets the gap
    # and the hover pace around it.
    #
    # Adapted from motion-primitives' infinite-slider (MIT, Copyright (c)
    # 2024 ibelick), https://github.com/ibelick/motion-primitives. The
    # original measures its content and animates a motion value by speed in
    # pixels per second; a server cannot measure, so the loop is given in
    # seconds.
    #
    # @example
    #   <%= motion_primitives_infinite_slider(duration: 30, gap: 24) do %>
    #     <span>One</span><span>Two</span>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_infinite_slider

      requires_content "the items that scroll"

      AGENT_RULES = [
        "Items carry no ids and no controls the reader needs: the loop copies them.",
        "Keep pausable: true; a loop longer than five seconds needs a pause control."
      ].freeze

      option :gap, :integer, default: 16, doc: "Pixels between items and between copies."
      option :duration, :integer, default: 40, doc: "Seconds for one loop."
      option :hover_duration, :integer, doc: "Seconds for one loop while the pointer is over it; unset keeps the pace."
      option :direction, :symbol, default: :left, doc: "left, right, up or down."
      option :label, :string, doc: "The region's accessible name."
      option :pausable, :boolean, default: true, doc: "Renders the pause control."

      validates :direction, inclusion: { in: %i[left right up down] }

      part "motion-primitives-infinite-slider", "The wrapper that carries the gap and hover pace"

      def before_render
        ensure_content!
      end

      def root_attributes
        style = [ "--slider-gap: #{gap}px" ]
        style << "--slider-hover-duration: #{hover_duration}s" if hover_duration
        attrs = { "style" => style.join("; ") }
        attrs["data-hover-duration"] = "" if hover_duration
        super(attrs)
      end
    end
  end
end
