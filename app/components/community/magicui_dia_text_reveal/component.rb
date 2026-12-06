# frozen_string_literal: true

module Community
  module MagicuiDiaTextReveal
    # Text that a band of colour sweeps across from left to right, leaving
    # the glyphs in the text colour behind it, as Dia's wordmark reveals.
    # The server renders the first text in its finished colour. The sweep
    # is a CSS keyframe that moves one registered custom property through
    # a gradient clipped to the glyphs, so it runs without JavaScript and
    # holds the finished state under reduced motion. A controller is wired
    # only when it is needed: to wait until the text scrolls into view, or
    # to replay the sweep and rotate through several texts.
    #
    # Adapted from Magic UI's dia-text-reveal (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original animates the
    # band's position with motion; here the same gradient, band width and
    # ease-in-out-cubic timing run as keyframes.
    #
    # @example A heading that sweeps when it scrolls into view
    #   <h1 class="text-5xl font-semibold">
    #     Meet <%= magicui_dia_text_reveal(text: "Dia") %>
    #   </h1>
    # @example Rotating words
    #   <%= magicui_dia_text_reveal(text: %w[faster smarter calmer], repeat: true) %>
    class Component < Poetry::Core::Component
      helper :magicui_dia_text_reveal

      # Half the band's width, in percent of the text's width.
      BAND_HALF = 17
      # The original's band: Dia's pink, red, orange, lavender and blue.
      DEFAULT_COLORS = %w[#c679c4 #fa3d1d #ffb005 #e1e1fe #0358f7].freeze
      # A colour lands in a style attribute: no declaration breaks, no URLs.
      COLOR = /\A(?!.*url\()[#%(),.\w\s-]+\z/i

      AGENT_RULES = [
        "Short text only: a word or a heading line. It inherits the surrounding type.",
        "Several texts rotate only with repeat: true; the first one is what renders on the server."
      ].freeze

      use_stimulus do
        on :root do
          controller(:"community--magicui-dia-text-reveal", if: :controlled?) do
            register
            value :texts, from: :texts
            value :repeat
            value :repeat_delay
            value :start_on_view
            value :once
            value :fixed_width
          end
        end
      end

      option :text, ActiveModel::Type::Value.new, required: true,
                                                   doc: "The text, or an array of texts to rotate with repeat: true."
      option :colors, ActiveModel::Type::Value.new, doc: "CSS colours across the moving band; the original's five Dia colours by default."
      option :text_color, :string, default: "var(--foreground)", doc: "The CSS colour the text settles on."
      option :duration, :float, default: 1.5, doc: "One sweep, in seconds."
      option :delay, :float, default: 0.0, doc: "Seconds before the sweep starts."
      option :repeat, :boolean, default: false, doc: "Replays the sweep, advancing to the next text each time."
      option :repeat_delay, :float, default: 0.5, doc: "Seconds between sweeps with repeat: true."
      option :start_on_view, :boolean, default: true, doc: "Waits until the text scrolls into view."
      option :once, :boolean, default: true, doc: "Sweeps on the first entry only; false replays on every entry."
      option :fixed_width, :boolean, default: false,
                                     doc: "With several texts, holds the widest one's width instead of animating it."

      validates :duration, :delay, :repeat_delay, numericality: { greater_than_or_equal_to: 0 }
      validates :text_color, format: { with: COLOR }
      validate :colors_are_css

      part "magicui-dia-text-reveal", "The text, its glyphs clipped to the moving gradient",
           states: { "data-hidden" => "while the controller holds a sweep that has not come into view",
                     "data-multi" => "when there are several texts to rotate" },
           vars: { "--magicui-dia-text-reveal-gradient" => "the gradient, built from colors: and text_color:",
                   "--magicui-dia-text-reveal-pos" => "the band's centre, from -17% to 117%",
                   "--magicui-dia-text-reveal-duration" => "one sweep",
                   "--magicui-dia-text-reveal-delay" => "the wait before it" }

      def texts = Array(text).map(&:to_s).reject(&:empty?).presence || [ "" ]

      def controlled? = start_on_view || repeat || texts.size > 1

      def root_attributes
        attributes = super
        attributes["data-multi"] = "" if texts.size > 1
        attributes["style"] = [ motion_style, attributes["style"] ].compact_blank.join("; ")
        attributes
      end

      private

      def motion_style
        [ "--magicui-dia-text-reveal-gradient: #{gradient}",
          "--magicui-dia-text-reveal-duration: #{number(duration)}s",
          "--magicui-dia-text-reveal-delay: #{number(delay)}s"
          ].join("; ")
      end

      # The original's gradient with the band's centre left to a custom
      # property: settled text behind the band, the colours spread across
      # it, nothing ahead of it. Stops a browser finds out of order it
      # pushes forward, which is the original's clamping.
      def gradient
        pos = "var(--magicui-dia-text-reveal-pos)"
        band = band_colors
        stops = [ "#{text_color} 0%", "#{text_color} calc(#{pos} - #{BAND_HALF}%)" ]
        band.each_with_index do |color, index|
          offset = band.size == 1 ? BAND_HALF : (index.to_f / (band.size - 1) * BAND_HALF * 2)
          stops << "#{color} calc(#{pos} - #{BAND_HALF}% + #{number(offset)}%)"
        end
        stops += [ "transparent calc(#{pos} + #{BAND_HALF}%)", "transparent 100%" ]
        "linear-gradient(90deg, #{stops.join(', ')})"
      end

      def band_colors = Array(colors).map(&:to_s).presence || DEFAULT_COLORS

      def colors_are_css
        return if band_colors.all? { |color| color.match?(COLOR) }

        errors.add(:colors, "must be CSS colours")
      end

      def number(value) = format("%g", value.to_f.round(3) + 0.0)
    end
  end
end
