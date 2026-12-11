# frozen_string_literal: true

module Community
  module CultUiPixelParagraphWords
    # A paragraph where chosen words or phrases wear a pixel face (square,
    # grid, circle, triangle or line) and the rest stays in the page's own
    # typeface. The text is split on the server: matching is case
    # sensitive, the longest phrase wins, characters such as "+" and "/"
    # match literally, and every occurrence is a pixel word. A plain run is
    # a bare span; a matched run is a span in the pixel_word_class: you
    # give. It needs no JavaScript to render.
    #
    # The faces are the host's fonts: each reads a custom property
    # (--font-pixel-square, --font-pixel-grid, --font-pixel-circle,
    # --font-pixel-triangle, --font-pixel-line); where one is not defined
    # the words show in the paragraph's own font.
    #
    # Adapted from cult-ui's pixel-paragraph-words (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version's as: is tag:, its pixelWords is pixel_words: and its
    # pixelWordClassName is pixel_word_class:. The root is the tag: element itself, so a span
    # sits inline in a sentence.
    #
    # @example A paragraph with two pixel phrases
    #   <%= cult_ui_pixel_paragraph_words(text: "54+ animated components and effects.", pixel_words: ["animated"], class: "max-w-xl text-lg text-muted-foreground", pixel_word_class: "font-medium text-foreground") %>
    # @example Another face in a span
    #   <%= cult_ui_pixel_paragraph_words(text: "Built for Rails.", pixel_words: ["Rails"], font: :circle, tag: :span) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_pixel_paragraph_words

      CONTROLLER = :"community--cult-ui-pixel-paragraph-words"
      # The pixel faces.
      FACES = %w[square grid circle triangle line].freeze
      # The elements the paragraph may render as.
      TAGS = %i[p span div].freeze

      AGENT_RULES = [
        "The faces are the host's fonts, never bundled: define --font-pixel-square, --font-pixel-grid, " \
        "--font-pixel-circle, --font-pixel-triangle and --font-pixel-line (Geist Pixel's five faces in the " \
        "original); where one is missing the words show in the paragraph's own font.",
        "Size and colour the paragraph with class: on the root; style the pixel words with pixel_word_class:.",
        "With an id:, controls on the page tune it at once: data-cult-ui-pixel-paragraph-words-for: the id and " \
        "data-cult-ui-pixel-paragraph-words-option: an option's name (text, pixel_words as comma-separated " \
        "words, font, tag). A button with commandfor: the id and command: \"--font\" (value: a face) sets the face."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :text, from: :text_value
            value :pixel_words, from: :pixel_words_json
            value :font, from: :face
            value :tag, from: :tag_name
            value :pixel_word_class, from: :pixel_word_class
            action :command, on: :command
          end
        end
      end

      option :text, :string, doc: "The paragraph's text; the block's text when not given."
      option :pixel_words, ActiveModel::Type::Value.new, default: [],
                                                         doc: "The words or phrases shown in the pixel face."
      option :font, :symbol, default: :square, doc: "The pixel face: :square, :grid, :circle, :triangle or :line."
      option :tag, :symbol, default: :p, doc: "The element the paragraph renders as: :p, :span or :div."
      option :pixel_word_class, :string, doc: "Classes for each pixel word's span."

      validates :tag, inclusion: { in: TAGS }
      validates :font, inclusion: { in: FACES.map(&:to_sym) }

      part "cult-ui-pixel-paragraph-words", "The root, the p, span or div holding the runs; class: styles it, data-face names the pixel face"
      part "cult-ui-pixel-paragraph-words-word", "One matched run, in the pixel face"

      def call
        element_tag(tag, safe_join(runs), **root_attributes("data-face" => face))
      end

      # The paragraph's words: text:, else the block's text.
      #
      # @return [String]
      def text_value
        @text_value ||= text.nil? ? helpers.strip_tags(content.to_s).then { CGI.unescapeHTML(_1) } : text.to_s
      end

      # The runs of the text: plain spans and pixel-word spans.
      #
      # @return [Array<ActiveSupport::SafeBuffer>]
      def runs
        segments.map do |pixel, run|
          next element_tag(:span, run) unless pixel

          element_tag(:span, run, "data-slot" => "cult-ui-pixel-paragraph-words-word",
                                  "class" => pixel_word_class.presence)
        end
      end

      private

      def face = font.to_s

      def tag_name = tag.to_s

      def words = Array(pixel_words).map(&:to_s).reject(&:empty?)

      def pixel_words_json = words.to_json

      # [pixel?, run] pairs: the longest phrase first, case sensitive,
      # every match, each character literal.
      def segments
        return [ [ false, text_value ] ] if words.empty?

        ordered = words.each_with_index.sort_by { |word, index| [ -word.length, index ] }.map(&:first)
        parts = text_value.split(Regexp.new("(#{Regexp.union(ordered).source})"), -1)
        parts.each_with_index.filter_map { |run, index| [ index.odd?, run ] unless run.empty? }
      end
    end
  end
end
