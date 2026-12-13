# frozen_string_literal: true

module Community
  module LiquidGlassCard
    # A card made of liquid glass. Your content sits on it; its face frosts
    # and tints whatever lies behind the card, so the text stays readable,
    # and its rim pulls what it frosts towards the centre. The card holds
    # content, so it stays still under the pointer (it is not a button).
    #
    # The server renders the finished card: a translucent fill at the
    # card's tint, a 3 px backdrop blur, a hairline in the dark scheme, a
    # soft drop shadow, and the text in the foreground colour. The core's
    # controller draws the glass into the canvas inside it and, once its
    # first frame is drawn, the stylesheet drops that look for the glass.
    # Without WebGL2 the CSS look stays.
    #
    # The glass is the core's (liquid-glass-liquid-glass), composed through
    # its seam; the card adds its own optics: a radial bend of the rim, a
    # 1.5 times saturated frost, no light and no colour split, and in the
    # dark scheme a dark grey tint with a white line just inside the rim.
    #
    # Adapted from Liquid Glass's GlassCard (MIT, Copyright (c) 2026 Bilal
    # Abdullah Gürşen), https://github.com/bilalgursen/liquid-glass.
    #
    # @example A card with content
    #   <%= liquid_glass_card(class: "w-64 p-5") do %>
    #     <p class="font-semibold">Wednesday</p>
    #     <p class="text-sm opacity-60">Design review · 10:00</p>
    #   <% end %>
    # @example Something moves behind it: repaint what it bends every frame
    #   <%= liquid_glass_card(live: true, class: "size-44 p-4") { "Cloudy" } %>
    # @example Clearer glass, with no frost and less tint
    #   <%= liquid_glass_card(blur: 0, tint: 0.3, class: "w-64 p-5") { "Clearer" } %>
    # @example Tinted glass takes the card's own background
    #   <%= liquid_glass_card(material: :tinted, class: "w-64 bg-primary p-5 text-primary-foreground") { "Tinted" } %>
    class Component < Poetry::Core::Component
      helper :liquid_glass_card

      GLASS = Community::LiquidGlassLiquidGlass::Component
      MATERIALS = %i[clear tinted].freeze
      TINT = 0.85
      DARK_TINT = 0.62
      BLUR = 3.0

      # The card's own glass (CARD_OPTICS in the original): the rim bends the
      # backdrop towards the centre, a frost over the bent picture, no line on
      # light glass (a border_alpha or an outline_alpha of the caller's draws one).
      CARD_OPTICS = {
        bend_mode: "radial", border_color: "#000000", border_alpha: 0, border_width: 0.95,
        outline_color: "#000000", outline_alpha: 0, outline_width: 0.1, frost_mix: 1, frost_edge: 1,
        saturation: 1.5, refraction: 1, bend_depth: 0.7, bend_curve: 12, dispersion: 0, magnify: 0,
        light: 0, cursor_light: false, shadow: 0
      }.freeze

      # Dark glass: a dark grey tint, a white line just inside the rim and a faint black outline on the edge.
      DARK_OPTICS = {
        tint_color: "#282828", border_color: "#ffffff", border_alpha: 0.45, outline_color: "#000000", outline_alpha: 0.17
      }.freeze

      AGENT_RULES = [
        "The block is the card's content; class: sizes it, pads it and gives its corners (rounded-[28px] unless a rounded-* class is passed).",
        "Use it over colour, imagery or motion: on a flat background there is nothing to bend. Pass live: true only when content moves behind it.",
        "It is not for long text or forms, nor for one clickable action (use liquid_glass_button).",
        "Tinted glass takes its colour from the card's own CSS background: pass a bg-* class with material: :tinted."
      ].freeze

      style :material, default: :clear, required: true, variants: MATERIALS,
                       doc: ":clear frosts and bends what is behind; :tinted is painted in the card's own bg-* class."
      option :tint, :float, doc: "Clear glass: how much tint covers the backdrop, 0 to 1 (0.85 of white on a light page, " \
                                 "0.62 of a dark grey on a dark one when unset; given, it applies to both)."
      option :blur, :float, default: BLUR, doc: "Clear glass: how much the backdrop is frosted, in px like CSS blur(); 0 shows it sharp."
      option :live, :boolean, default: false, doc: "Repaint the backdrop every frame, for content that moves behind the card."
      option :optics, ActiveModel::Type::Value.new,
             doc: "Fine tuning of the glass, the original's GlassOptics with snake_case keys (tint_color:, border_alpha:, " \
                  "dark: { tint: } and the rest), merged over the card's own."

      validates :tint, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }, allow_nil: true
      validates :blur, numericality: { greater_than_or_equal_to: 0 }

      part "liquid-glass-card", "The card: the glass's host, with its CSS look until the glass draws",
           states: {
             "data-material" => { condition: "always - material:", values: MATERIALS.map(&:to_s) },
             "data-liquid-glass-ready" => { condition: "once the glass's first frame is drawn" },
             "data-liquid-glass-tone" => { condition: "clear glass, once measured: the colour it ends up",
                                           values: %w[light dark] }
           }
      part "liquid-glass-card-shadow", "The drop shadow, under the glass"

      # The root: the glass's host (the core's controller, values and marker),
      # the card's material, and its tint and blur as the custom properties of
      # its look before the glass draws. Every keyword the caller passed rides along.
      def root_attributes
        super({ "data-material" => material.to_s, data: GLASS.host_data(**glass_options), style: look }.compact)
      end

      private

      # The tint as a percentage for the look before the glass draws, light and dark.
      def look
        return if tint.nil? && blur == BLUR

        amount = ((tint || TINT).clamp(0, 1) * 100).round(2)
        dark = ((tint || DARK_TINT).clamp(0, 1) * 100).round(2)
        "--liquid-glass-card-tint: #{amount}%; --liquid-glass-card-tint-dark: #{dark}%; --liquid-glass-card-blur: #{blur.to_f}px"
      end

      # GlassLayer's props as the card gives them: still under the pointer, its optics merged
      # under the caller's, the dark ones over the caller's colours and opacities.
      def glass_options
        given = (optics || {}).to_h.symbolize_keys
        dark = DARK_OPTICS.merge(tint: tint || DARK_TINT)
        dark = dark.merge(given.slice(:border_color, :border_alpha, :outline_color, :outline_alpha)).merge(given[:dark].to_h.symbolize_keys)
        { material: material, tint: tint || TINT, blur: blur, live: live, swell: false,
          optics: CARD_OPTICS.merge(given.except(:dark)).merge(dark: dark) }
      end
    end
  end
end
