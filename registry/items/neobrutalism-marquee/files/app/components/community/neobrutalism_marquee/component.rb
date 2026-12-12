# frozen_string_literal: true

module Community
  module NeobrutalismMarquee
    # A full-width band of text that loops sideways, in the Neobrutalism look:
    # a 2px ink rule above and below, the card's surface behind 36px items.
    # It is a poetry_marquee (poetry-motion), so the loop is CSS, the copies
    # after the first are hidden from readers and focus, the pause control
    # holds it still and reduced motion stops it with the first copy showing.
    #
    # Adapted from Neobrutalism components' marquee (MIT, Copyright (c) 2023
    # Samuel Breznjak), https://github.com/ekmas/neobrutalism-components.
    #
    # @example A band of five words
    #   <%= neobrutalism_marquee(items: %w[Design Build Ship Repeat Rest]) %>
    class Component < Poetry::Core::Component
      helper :neobrutalism_marquee

      AGENT_RULES = [
        "items: is an array of strings. The marquee repeats them for the loop, so the copies after the first are aria-hidden and inert.",
        "Give label: when the band means something; keep the pause control, a loop this long needs one."
      ].freeze

      option :items, ActiveModel::Type::Value.new, required: true, doc: "The strings that scroll, in order."
      option :label, :string, default: "Marquee", doc: "The region's accessible name."
      option :duration, :integer, default: 5, doc: "Seconds for one full loop."
      option :repeat, :integer, default: 4, doc: "How many copies make the loop (2 to 6)."

      part "neobrutalism-marquee", "The marquee, a poetry_marquee inside a box (its marquee parts are inside)"
      part "neobrutalism-marquee-item", "One string of the loop"

      # Enforces a list of items.
      # @api private
      def before_render
        raise ArgumentError, "items: must be an array of strings" unless items.is_a?(Array) && items.any?
      end

      def call
        element_tag(:div, **root_attributes) do
          render(Poetry::Motion::Marquee::Component.new(direction: :left, duration: duration, repeat: repeat,
                                                       label: label).with_content(entries))
        end
      end

      private

      def entries
        safe_join(items.map { |item| tag.span(item, "data-slot" => "neobrutalism-marquee-item", class: css(:item)) })
      end
    end
  end
end
