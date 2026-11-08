# frozen_string_literal: true

module Community
  module MagicuiMarquee
    # An infinite scrolling row (or column) of whatever it is given: logos,
    # review cards, images. The content is repeated repeat: times and every
    # copy travels its own length plus the gap, so the loop has no seam.
    # reverse: runs it the other way, vertical: turns it into a column, and
    # pause_on_hover: holds it still under the pointer. It is a
    # poetry_marquee (poetry-motion), so the loop is CSS, the copies after
    # the first are hidden from readers and focus, focus inside and the
    # pause control hold it still, and reduced motion stops it.
    #
    # Adapted from Magic UI's marquee (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example Two rows of reviews, the second running the other way
    #   <%= magicui_marquee(pause_on_hover: true, label: "Reviews") do %>
    #     <% reviews.each do |review| %><%= render review %><% end %>
    #   <% end %>
    #   <%= magicui_marquee(reverse: true, pause_on_hover: true, label: "More reviews") do %>
    #     ...
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_marquee

      AGENT_RULES = [
        "The block is the items, side by side; the marquee repeats them, so they carry no ids and no " \
        "controls a reader needs (the copies are aria-hidden and inert).",
        "Give label: so the region has a name; keep the pause control, a loop this long needs one."
      ].freeze

      requires_content "the items that scroll"

      option :reverse, :boolean, default: false, doc: "Runs the loop the other way: right, or down when vertical."
      option :pause_on_hover, :boolean, default: false, doc: "Holds the loop still while the pointer is over it."
      option :vertical, :boolean, default: false, doc: "Scrolls up (or down with reverse:) in a column."
      option :repeat, :integer, default: 4, doc: "How many copies of the items make the loop (2 to 6)."
      option :duration, :integer, default: 40, doc: "Seconds for one copy to travel its length."
      option :label, :string, doc: "The region's accessible name, such as \"Reviews\"."

      part "magicui-marquee", "The padded box around the loop, a poetry_marquee (its marquee parts are inside)",
           states: { "data-pause-on-hover" => "pause_on_hover: true - hovering holds the loop still",
                     "data-vertical" => "vertical: true - the loop is a column" }

      # Enforces the items block.
      # @api private
      def before_render
        ensure_content!
      end

      def call
        element_tag(:div, **root_attributes(root_state)) do
          render(Poetry::Motion::Marquee::Component.new(**marquee_options).with_content(content))
        end
      end

      # The poetry_marquee's options: travel, copies and speed from this
      # component's options.
      # @api private
      def marquee_options
        { direction: direction, repeat: repeat, duration: duration, label: label, class: css(:marquee) }.compact
      end

      private

      # The states this root carries for its stylesheet.
      def root_state
        { "data-pause-on-hover" => ("" if pause_on_hover), "data-vertical" => ("" if vertical) }.compact
      end

      def direction
        if vertical then reverse ? :down : :up
        else reverse ? :right : :left
        end
      end
    end
  end
end
