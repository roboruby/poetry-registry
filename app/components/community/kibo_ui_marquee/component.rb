# frozen_string_literal: true

module Community
  module KiboUiMarquee
    # A row of items that loops sideways, faded into the page at both ends.
    # It is a poetry_marquee (poetry-motion), so the loop is CSS, the copies
    # after the first are hidden from readers and focus, focus inside and the
    # pause control hold it still, and reduced motion stops it with the first
    # copy showing. Items sit 16px apart; hovering pauses the loop unless
    # pause_on_hover: is false; fade: draws the two 96px edge fades.
    #
    # duration: is the seconds one copy takes to travel its own length. At
    # the original's 50px a second that is the copy's width over 50: ten
    # 128px items with 16px between them are 1440px, so 29.
    #
    # Adapted from Kibo UI's marquee (MIT, Copyright (c) 2023 Present
    # shadcnblocks), https://github.com/shadcnblocks/kibo. The original's
    # Marquee, MarqueeFade, MarqueeContent and MarqueeItem are one component
    # here, the items its slot.
    #
    # @example Ten avatars, faded at both ends
    #   <%= kibo_ui_marquee(label: "Our community") do |marquee| %>
    #     <% 10.times do |index| %>
    #       <% marquee.with_item { image_tag("avatar-#{index}.png", alt: "", class: "size-32 rounded-full") } %>
    #     <% end %>
    #   <% end %>
    # @example Running the other way, with no fade and no pause on hover
    #   <%= kibo_ui_marquee(direction: :right, fade: false, pause_on_hover: false) do |marquee| %>
    #     <% marquee.with_item { "One" } %>
    #     <% marquee.with_item { "Two" } %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_marquee

      AGENT_RULES = [
        "Each with_item is one thing that scrolls (an image, a logo, a word); the marquee repeats the items, so " \
        "they carry no ids and no controls a reader needs (the copies are aria-hidden and inert).",
        "Give label: so the region has a name; keep the pause control, a loop this long needs one.",
        "duration: is seconds per copy: the copy's width in pixels divided by the speed you want in pixels a second."
      ].freeze

      DIRECTIONS = %i[left right].freeze

      renders_many :items, doc: "One thing that scrolls: an image, a logo or text, in order."

      option :fade, :boolean, default: true, doc: "Draws the 96px fades into the page's background at both ends."
      option :pause_on_hover, :boolean, default: true, doc: "Holds the loop still while the pointer is over it."
      option :direction, :symbol, default: :left, doc: "Which way the items travel: left or right."
      option :duration, :integer, default: 29, doc: "Seconds for one copy to travel its own length (1 to 600)."
      option :repeat, :integer, default: 4, doc: "How many copies make the loop (2 to 6)."
      option :label, :string, doc: "The region's accessible name, such as \"Our community\"."
      option :item_class, :string, doc: "Classes added to every item's wrapper (the original's MarqueeItem className)."

      validates :direction, inclusion: { in: DIRECTIONS }

      part "kibo-ui-marquee", "The clipped box around the loop, a poetry_marquee inside (its marquee parts are inside)",
           states: { "data-pause-on-hover" => "pause_on_hover: true - hovering holds the loop still" }
      part "kibo-ui-marquee-fade", "One edge fade, an overlay on the left and right when fade: is true",
           states: { "data-side" => { condition: "always - the edge it covers", values: %w[left right] } }
      part "kibo-ui-marquee-item", "One item's wrapper: 8px each side, never shrinking"

      # Enforces the items.
      # @api private
      def before_render
        raise ArgumentError, "kibo_ui_marquee needs at least one with_item" unless items?
      end

      def call
        element_tag(:div, **root_attributes("data-pause-on-hover" => ("" if pause_on_hover)).compact) do
          safe_join([ *fades, marquee ])
        end
      end

      private

      def marquee
        render(Poetry::Motion::Marquee::Component.new(direction: direction, repeat: repeat, duration: duration,
                                                     label: label, class: css(:marquee)).with_content(entries))
      end

      def entries
        safe_join(items.map { |item| tag.div(item, "data-slot" => "kibo-ui-marquee-item", class: css(:item, class: item_class)) })
      end

      def fades
        return [] unless fade

        %w[left right].map do |side|
          tag.div("data-slot" => "kibo-ui-marquee-fade", "data-side" => side, "aria-hidden" => "true",
                  class: classnames(css(:fade), css(side.to_sym)))
        end
      end
    end
  end
end
