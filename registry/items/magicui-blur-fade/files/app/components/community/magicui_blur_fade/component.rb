# frozen_string_literal: true

module Community
  module MagicuiBlurFade
    # A wrapper whose content fades in from a blur and a few pixels of
    # offset: on load by default, or once it scrolls into view with
    # in_view: true. The server renders the content in its finished state;
    # the fade is a CSS animation that starts from the hidden look and ends
    # at the element's own style, and holds still under reduced motion.
    # Only in_view: true wires a controller, which holds a fade that is off
    # screen when it connects and lets it play when it comes within the
    # margin.
    #
    # Adapted from Magic UI's blur-fade (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original animates a
    # motion.div; keyframes do the same here, with the original's timing:
    # the fade and offset wait 40 ms plus the delay, the blur starts at once.
    #
    # @example A staggered grid that reveals on scroll
    #   <% photos.each_with_index do |photo, index| %>
    #     <%= magicui_blur_fade(delay: 0.25 + index * 0.05, in_view: true) do %>
    #       <%= image_tag photo.url, alt: photo.caption %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :magicui_blur_fade

      DIRECTIONS = %i[up down left right].freeze
      # The 40 ms the original adds before every delay.
      LEAD = 0.04
      LENGTH = /\A(0|\d+(\.\d+)?(px|rem|em))\z/
      MARGIN = /\A-?\d+(\.\d+)?(px|%)(\s+-?\d+(\.\d+)?(px|%)){0,3}\z/

      AGENT_RULES = [
        "An entrance for content that is already on the page: it never hides anything for good, and the content reads " \
        "the same without it.",
        "Stagger a list by raising delay: per item (0.05 s steps); keep the total under a second."
      ].freeze

      use_stimulus do
        on :root do
          controller(:"community--magicui-blur-fade", if: :in_view) do
            register
            value :margin, from: :in_view_margin
          end
        end
      end

      option :duration, :float, default: 0.4, doc: "How long the fade takes, in seconds."
      option :delay, :float, default: 0.0, doc: "Seconds to wait before it starts (after the original's 40 ms)."
      option :offset, :float, default: 6.0, doc: "How far the content travels, in pixels."
      option :direction, :symbol, default: :down, doc: "Which way it moves: up, down, left or right."
      option :in_view, :boolean, default: false, doc: "Waits until the content scrolls into view, once."
      option :in_view_margin, :string, default: "-50px",
                                       doc: "The viewport margin for in_view, in px or %; negative waits until it is further in."
      option :blur, :string, default: "6px", doc: "How blurred it starts, a CSS length."

      validates :direction, inclusion: { in: DIRECTIONS }
      validates :duration, :delay, numericality: { greater_than_or_equal_to: 0 }
      validates :blur, format: { with: LENGTH }
      validates :in_view_margin, format: { with: MARGIN }

      part "magicui-blur-fade", "The wrapper that fades in; its content keeps its own layout",
           states: { "data-hidden" => "in_view only, while the controller holds a fade that has not come into view" },
           vars: { "--magicui-blur-fade-duration" => "how long the fade takes",
                   "--magicui-blur-fade-delay" => "the wait before the fade and offset start",
                   "--magicui-blur-fade-x" => "the starting horizontal offset",
                   "--magicui-blur-fade-y" => "the starting vertical offset",
                   "--magicui-blur-fade-blur" => "the starting blur" }

      # The root, with the fade's timing and starting look as custom
      # properties ahead of any style the caller passed.
      def root_attributes
        attributes = super
        attributes["style"] = [ motion_style, attributes["style"] ].compact_blank.join("; ")
        attributes
      end

      private

      def motion_style
        x, y = start_offset
        { duration: seconds(duration), delay: seconds(LEAD + delay), x: pixels(x), y: pixels(y), blur: start_blur }
          .map { |name, value| "--magicui-blur-fade-#{name}: #{value}" }.join("; ")
      end

      # Where the content starts: down and right come from above and the
      # left, up and left from below and the right.
      def start_offset
        distance = %i[down right].include?(direction) ? -offset : offset
        %i[left right].include?(direction) ? [ distance, 0 ] : [ 0, distance ]
      end

      # The blur, only when it is a plain length: it lands in a style attribute.
      def start_blur = blur.to_s.match?(LENGTH) ? blur : "6px"

      def seconds(value) = "#{number(value)}s"
      def pixels(value) = "#{number(value)}px"
      def number(value) = format("%g", value.to_f.round(3) + 0.0)
    end
  end
end
