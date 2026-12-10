# frozen_string_literal: true

module Community
  module CultUiBorderBeamCard
    # Poetry's card with a beam of coloured light travelling round its
    # border: a 1px stroke, a soft inner glow and a blurred bloom, painted
    # over the card's border box so they take its corners in every theme.
    # sm keeps the glow tight, md fills more of the card and line is a glow
    # that runs to and fro along the bottom edge. The palette's hue sways
    # slowly unless the colours are static. All of it is the item's
    # stylesheet; under reduced motion the beam holds still where it rests.
    # The card is Poetry's own, so its header slots, body and footer, its
    # corners and its spacing are the theme's.
    #
    # Adapted from cult-ui's border-beam-card (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui, and the
    # beam from border-beam 1.4.1 (MIT, Copyright (c) 2026 Jakub Antalik),
    # https://github.com/Jakubantalik/Libraries.dev.
    #
    # @example A card with an ocean beam
    #   <%= cult_ui_border_beam_card(color_variant: :ocean) do |card| %>
    #     <% card.with_title { "Deploys" } %>
    #     <% card.with_description { "Everything that shipped this week." } %>
    #     <p class="text-sm">Twelve deploys, none rolled back.</p>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_border_beam_card

      BEAM_SIZES = %i[sm md line].freeze
      COLOR_VARIANTS = %i[colorful mono ocean sunset].freeze
      THEMES = %i[auto dark light].freeze
      SIZES = %i[default sm].freeze

      AGENT_RULES = [
        "Compose with the slots: with_title, with_description and with_action fill the header, the block is the body, " \
        "with_footer(class:) holds the bottom row.",
        "size: is the card's density (:default or :sm); beam_size: is the beam (:sm, :md or :line).",
        "id:, class: and style: go to the wrapper; card_class: adds classes to the card."
      ].freeze

      renders_one :title, doc: "The heading, balanced over its lines."
      renders_one :description, doc: "The muted paragraph under the title."
      renders_one :action, doc: "The header's corner control."
      renders_one :footer,
                  doc: "The bottom row. class: merges into it; other options ride onto it.",
                  renders: lambda { |**options, &block|
                    @footer_options = options
                    @footer_block = block
                    nil
                  }

      option :size, :symbol, default: :default, doc: "The card's density: :default, or :sm for tighter spacing."
      option :beam_size, :symbol, default: :md,
                                  doc: "The beam: :sm a tight glow, :md a fuller one, :line a glow running along the bottom edge."
      option :color_variant, :symbol, default: :colorful, doc: "The palette: :colorful, :ocean, :sunset or :mono."
      option :theme, :symbol, default: :auto, doc: "The beam's light or dark strength; :auto follows the page's dark class."
      option :static_colors, :boolean, default: false, doc: "Stops the hue sway (mono never sways)."
      option :active, :boolean, default: true, doc: "Renders the beam on; false renders it off."
      option :strength, :float, doc: "Scales the whole beam, from 0 to 1."
      option :duration, :float, doc: "Seconds per turn (sm, md) or per run along the edge (line)."
      option :brightness, :float, doc: "The beam's brightness filter (1.3 when unset)."
      option :saturation, :float, doc: "The beam's saturation filter (the size's own when unset)."
      option :hue_range, :float, doc: "Degrees the hue sways either way (30 when unset; line caps it at 13)."
      option :card_class, :string, doc: "Classes for the card."

      validates :size, inclusion: { in: SIZES }
      validates :beam_size, inclusion: { in: BEAM_SIZES }
      validates :color_variant, inclusion: { in: COLOR_VARIANTS }
      validates :theme, inclusion: { in: THEMES }

      part "cult-ui-border-beam-card", "The wrapper: the beam's state",
           states: {
             "data-beam-size" => { condition: "always - beam_size:", values: BEAM_SIZES.map(&:to_s) },
             "data-color" => { condition: "always - color_variant:", values: COLOR_VARIANTS.map(&:to_s) },
             "data-theme" => { condition: "always - theme:", values: THEMES.map(&:to_s) },
             "data-static" => { condition: "always - static_colors:, or mono", values: %w[true false] },
             "data-active" => { condition: "always - active:", values: %w[true false] }
           }
      part "cult-ui-border-beam-card-beam", "The frame over the card's border box: the inner glow (::before) and the stroke (::after)"
      part "cult-ui-border-beam-card-bloom", "The blurred bloom over the stroke"

      def root_attributes
        attrs = super(
          "data-beam-size" => beam_size.to_s,
          "data-color" => color_variant.to_s,
          "data-theme" => theme.to_s,
          "data-static" => (static_colors || color_variant == :mono).to_s,
          "data-active" => active.to_s
        )
        style = [ knobs, attrs["style"] ].compact_blank.join("; ")
        style.empty? ? attrs : attrs.merge("style" => style)
      end

      private

      attr_reader :footer_block

      # A card with no body keeps the beam in a body cell laid over the
      # card, so it takes no room.
      def card_options(body)
        { class: classnames(css(:card), (css(:card_sm) if size == :sm), card_class),
          content_class: classnames(css(:content), (css(:content_bare) unless body)),
          "data-size" => size.to_s }
      end

      # The footer's options, as the caller gave them.
      def footer_options = @footer_options.to_h

      # The options given, as the custom properties the stylesheet reads.
      def knobs
        {
          "strength" => strength&.clamp(0.0, 1.0),
          "duration" => duration && "#{duration}s",
          "brightness" => brightness,
          "saturation" => saturation,
          "hue-range" => hue_range && "#{hue_range}deg"
        }.compact.map { |name, value| "--cult-ui-border-beam-card-#{name}: #{value}" }.join("; ").presence
      end

      def beam
        element_tag(:span, element_tag(:span, "", **element_attributes(:bloom)),
                    **element_attributes(:beam, { "aria-hidden" => "true" }))
      end
    end
  end
end
