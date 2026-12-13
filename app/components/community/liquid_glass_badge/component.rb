# frozen_string_literal: true

module Community
  module LiquidGlassBadge
    # A small glass badge with its word flowing through the lens
    # ("New ▪ New ▪ ..."). The word is drawn beneath the glass, so the rim
    # bends the letters as they pass, and what sits behind the badge (a
    # card's corner) shows through, softly blurred. Its colour is its own
    # CSS background and text colour: a bg-* and a text-* class. Hovering
    # the badge's positioned parent speeds the flow up.
    #
    # The server renders the finished badge: a pill in its colour with the
    # word moving through it as a CSS marquee, read once by a screen reader.
    # A Stimulus controller draws the glass with liquid-glass-liquid-glass's
    # engine in a browser with WebGL2, and once its first frame is drawn
    # the pill's fill and the marquee give way to it. Reduced motion (the
    # page's data-motion, else the visitor's setting) holds the word still
    # and centred, glass or not.
    #
    # Adapted from Liquid Glass's GlassBadge (MIT, Copyright (c) 2026 Bilal
    # Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass. The
    # glass is drawn by the engine of liquid-glass-liquid-glass.
    #
    # @example On a card's corner (its parent is positioned)
    #   <div class="relative rounded-3xl border p-6">
    #     <p>Sliders, switches and checkboxes, now in liquid glass.</p>
    #     <%= liquid_glass_badge(class: "absolute -top-2.5 -right-2.5") { "New" } %>
    #   </div>
    # @example A colour of its own, a separator in another, wider for a longer word
    #   <%= liquid_glass_badge(dot_class: "bg-[#c4b5fd]", class: "w-[72px] bg-[oklch(54.1%_0.281_293.009)] text-white") { "Popular" } %>
    # @example Clearer glass, at a slower pace
    #   <%= liquid_glass_badge(tint: 0.35, speed: 0.25, class: "w-24") { "Sold out" } %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_badge

      # How many times the marquee repeats the word: it moves by half its width, two of them.
      COPIES = 4

      AGENT_RULES = [
        "The word is the content block, one short word: liquid_glass_badge { \"New\" }.",
        "Colour it with classes: a bg-* class is the glass, a text-* class the word; dot_class: is the separator's bg-*.",
        "Place it with a position class on a positioned parent (relative): hovering that parent speeds the flow.",
        "One per view: the word moves, so it never carries a count or a status that must be read at a glance."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--liquid-glass-badge" do
            register
            value :speed, from: :speed_amount
            value :tint, from: :tint_amount
          end
        end
        on :canvas do
          controller(:"community--liquid-glass-badge") { target :canvas }
        end
        on :text do
          controller(:"community--liquid-glass-badge") { target :text }
        end
        on :dot do
          controller(:"community--liquid-glass-badge") { target :dot }
        end
      end

      option :dot_class, :string, doc: "The separator's colour, as a bg-* class (the word's colour when unset)."
      option :speed, :float, default: 0.4, doc: "How many times the word passes each second at rest."
      option :tint, :float, default: 0.82,
                            doc: "How much of the badge's colour covers what lies behind it, 0 to 1. At 0.6 or " \
                                 "less the glass counts as clear and its rim mirrors the page around it."

      validates :speed, numericality: { greater_than_or_equal_to: 0 }
      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

      part "liquid-glass-badge", "The badge: its colour and its word's, until the glass draws",
           states: {
             "data-liquid-glass-host" => { condition: "always - marks it as glass for other glass on the page" },
             "data-liquid-glass-ready" => { condition: "once the glass's first frame is drawn" }
           }
      part "liquid-glass-badge-canvas", "The canvas the glass is drawn in, placed and sized by the engine"
      part "liquid-glass-badge-text", "The word, read once by a screen reader"
      part "liquid-glass-badge-flow", "The marquee's window, its edges faded: shown until the glass draws"
      part "liquid-glass-badge-marquee", "The word four times over, moving left"
      part "liquid-glass-badge-copy", "One word and the separator after it"
      part "liquid-glass-badge-word", "The word, in the marquee"
      part "liquid-glass-badge-dot", "The square between two words"
      part "liquid-glass-badge-still", "The word once, still and centred: shown under reduced motion"

      # The word is the content.
      # @api private
      def before_render
        raise ArgumentError, "liquid_glass_badge needs its word as the block: liquid_glass_badge { \"New\" }" unless content?
      end

      # The badge: a glass host, so other glass leaves it out of what it bends.
      def root_attributes
        super({ "data-liquid-glass-host" => "" })
      end

      private

      def speed_amount = speed.to_f

      def tint_amount = tint.to_f

      # The separator: square, in dot_class: or else the word's colour.
      def dot_attributes
        element_attributes(:dot, { "class" => [ css(:dot), dot_class.presence || css(:dot_fill) ].join(" ") })
      end
    end
  end
end
