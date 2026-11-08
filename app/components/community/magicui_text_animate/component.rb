# frozen_string_literal: true

module Community
  module MagicuiTextAnimate
    # Text that animates in piece by piece: split by word (the default),
    # character, line or not at all, each piece fades, blurs, slides or
    # scales in after the one before it. The server renders the finished
    # text; the motion is two CSS keyframes per piece that start from the
    # preset's hidden look and end at the piece's own style, and hold still
    # under reduced motion. With start_on_view (the default) a controller
    # holds text that is off screen until it scrolls into view, and, unless
    # once: true, plays it again each time it comes back.
    #
    # Adapted from Magic UI's text-animate (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original animates motion
    # variants; the presets keep its values (20 px of travel, a 10 px blur,
    # 0.3 s per piece, the scale presets' spring) and its stagger of
    # duration divided by the number of pieces.
    #
    # @example A headline that blurs in word by word
    #   <%= magicui_text_animate(text: "Blur in by word", animation: :blur_in_up, tag: :h1, class: "text-4xl font-bold") %>
    class Component < Poetry::Core::Component
      helper :magicui_text_animate

      TAGS = %i[article div h1 h2 h3 h4 h5 h6 li p section span].freeze
      SPLITS = %i[text word character line].freeze

      # Each preset's hidden look and timings, from the original's variants.
      # fade and move are the opacity and the travel/blur/scale durations.
      PRESETS = {
        fade_in: { y: 20 },
        blur_in: { blur: 10 },
        blur_in_up: { blur: 10, y: 20, fade: 0.4 },
        blur_in_down: { blur: 10, y: -20, fade: 0.4 },
        slide_up: { y: 20 },
        slide_down: { y: -20 },
        slide_left: { x: 20 },
        slide_right: { x: -20 },
        scale_up: { scale: 0.5, spring: true },
        scale_down: { scale: 1.5, spring: true }
      }.freeze

      # How long the spring the scale presets ride takes to settle, seconds.
      SPRING = 0.6

      AGENT_RULES = [
        "An entrance for text that is already on the page: the finished text renders on the server and reads the same without motion.",
        "Split headlines by word or character; split by line only for text: with newlines in it, one line per piece."
      ].freeze

      use_stimulus do
        on :root do
          controller(:"community--magicui-text-animate", if: :start_on_view) do
            register
            value :once, from: :once
          end
        end
      end

      option :text, :string, doc: "The text to animate, a plain string."
      option :tag, :symbol, default: :p, doc: "The element: article, div, h1 to h6, li, p, section or span."
      option :by, :symbol, default: :word, doc: "How to split it: text, word, character or line."
      option :animation, :symbol, default: :fade_in,
                                  doc: "The preset: fade_in, blur_in, blur_in_up, blur_in_down, slide_up, slide_down, " \
                                       "slide_left, slide_right, scale_up or scale_down."
      option :delay, :float, default: 0.0, doc: "Seconds before the first piece starts."
      option :duration, :float, default: 0.3, doc: "Seconds over which the pieces start, one after another."
      option :start_on_view, :boolean, default: true, doc: "Waits until the text scrolls into view."
      option :once, :boolean, default: false, doc: "With start_on_view, plays only the first time it comes into view."
      option :segment_class, :string, doc: "Classes added to every piece."
      option :accessible, :boolean, default: true,
                                    doc: "Gives assistive technology the whole text once and hides the pieces."

      validates :text, presence: true
      validates :tag, inclusion: { in: TAGS }
      validates :by, inclusion: { in: SPLITS }
      validates :animation, inclusion: { in: PRESETS.keys }
      validates :delay, :duration, numericality: { greater_than_or_equal_to: 0 }

      part "magicui-text-animate", "The text element; class: and other attributes land here",
           states: { "data-hidden" => "start_on_view only, while the text is out of view and waiting to play" },
           vars: { "--magicui-text-animate-x" => "the pieces' starting horizontal offset",
                   "--magicui-text-animate-y" => "the pieces' starting vertical offset",
                   "--magicui-text-animate-scale" => "the pieces' starting scale",
                   "--magicui-text-animate-blur" => "the pieces' starting blur",
                   "--magicui-text-animate-fade" => "how long a piece's fade takes",
                   "--magicui-text-animate-move" => "how long a piece's travel, blur and scale take",
                   "--magicui-text-animate-ease" => "the travel's easing (the spring for the scale presets)" }
      part "magicui-text-animate-segment", "One piece: a word, a space, a character or a line",
           vars: { "--magicui-text-animate-at" => "when this piece starts" }

      # @api private
      def call
        element_tag(tag, safe_join(pieces), **root_attributes("style" => motion_style))
      end

      private

      def segments
        @segments ||= case by
        when :word then text.split(/(\s+)/)
        when :character then text.chars
        when :line then text.split("\n")
        else [ text ]
        end
      end

      def pieces
        stagger = segments.empty? ? 0 : duration / segments.size
        spans = segments.each_with_index.map do |segment, index|
          element_tag(:span, segment, **element_attributes(:segment, {
            "class" => [ css(by == :line ? :line : :segment), segment_class ].compact_blank.join(" "),
            "style" => "--magicui-text-animate-at: #{seconds(delay + index * stagger)}",
            "aria-hidden" => accessible ? "true" : nil
          }.compact))
        end
        accessible ? [ element_tag(:span, text, class: "sr-only"), *spans ] : spans
      end

      def motion_style
        preset = PRESETS.fetch(animation, PRESETS[:fade_in])
        {
          x: "#{preset.fetch(:x, 0)}px", y: "#{preset.fetch(:y, 0)}px", scale: preset.fetch(:scale, 1),
          blur: "#{preset.fetch(:blur, 0)}px", fade: seconds(preset.fetch(:fade, 0.3)),
          move: seconds(preset[:spring] ? SPRING : 0.3),
          ease: preset[:spring] ? "var(--community-magicui-text-animate-spring)" : "ease-in-out"
        }.map { |name, value| "--magicui-text-animate-#{name}: #{value}" }.join("; ")
      end

      def seconds(value) = "#{format('%g', value.to_f.round(3) + 0.0)}s"
    end
  end
end
