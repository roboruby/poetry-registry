# frozen_string_literal: true

module Community
  module CultUiPixelParagraphWordsInverse
    # A paragraph set in a pixel face (square, grid, circle, triangle or
    # line) where chosen words or phrases escape into the page's sans or
    # mono font. The text is split on the server: matching is case
    # sensitive, the longest phrase wins, characters such as "+" and "/"
    # match literally, and every occurrence is a plain word. A pixel run is
    # a bare span; a matched run is a span in the plain font plus the
    # plain_word_class: you give. With no plain words the whole text is one
    # pixel run. It needs no JavaScript to render.
    #
    # The faces are the host's fonts: each reads a custom property
    # (--font-pixel-square, --font-pixel-grid, --font-pixel-circle,
    # --font-pixel-triangle, --font-pixel-line); where one is not defined
    # the paragraph shows in its inherited font.
    #
    # Adapted from cult-ui's pixel-paragraph-words-inverse (MIT, Copyright
    # (c) 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # React version's as: is tag:, its plainWords is plain_words:, its
    # pixelFont is pixel_font:, its plainFont is plain_font: and its
    # plainWordClassName is plain_word_class:. The root is the tag: element
    # itself, so a span sits inline in a sentence.
    #
    # @example A paragraph with two plain phrases
    #   <%= cult_ui_pixel_paragraph_words_inverse(text: "54+ animated components and effects.", plain_words: ["animated"], class: "max-w-xl text-lg text-muted-foreground", plain_word_class: "font-medium text-foreground") %>
    # @example Another face, mono words, in a span
    #   <%= cult_ui_pixel_paragraph_words_inverse(text: "Built for Rails.", plain_words: ["Rails"], pixel_font: :circle, plain_font: :mono, tag: :span) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_pixel_paragraph_words_inverse

      CONTROLLER = :"community--cult-ui-pixel-paragraph-words-inverse"
      # The pixel faces.
      FACES = %w[square grid circle triangle line].freeze
      # The plain fonts, as the theme's font utilities.
      PLAIN_FONTS = { sans: "font-sans", mono: "font-mono" }.freeze
      # The elements the paragraph may render as.
      TAGS = %i[p span div].freeze

      AGENT_RULES = [
        "The faces are the host's fonts, never bundled: define --font-pixel-square, --font-pixel-grid, " \
        "--font-pixel-circle, --font-pixel-triangle and --font-pixel-line (Geist Pixel's five faces in the " \
        "original); where one is missing the paragraph shows in its inherited font.",
        "Size and colour the paragraph with class: on the root; style the plain words with plain_word_class:.",
        "With an id:, controls on the page tune it at once: data-cult-ui-pixel-paragraph-words-inverse-for: the id " \
        "and data-cult-ui-pixel-paragraph-words-inverse-option: an option's name (text, plain_words as " \
        "comma-separated words, pixel_font, plain_font, tag). A button with commandfor: the id and command: " \
        "\"--pixel-font\" or \"--plain-font\" (value: a face or sans/mono) sets it."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :text, from: :text_value
            value :plain_words, from: :plain_words_json
            value :pixel_font, from: :face
            value :plain_font, from: :plain_font_name
            value :tag, from: :tag_name
            value :plain_word_class, from: :plain_word_class
            action :command, on: :command
          end
        end
      end

      option :text, :string, doc: "The paragraph's text; the block's text when not given."
      option :plain_words, ActiveModel::Type::Value.new, default: [],
                                                         doc: "The words or phrases shown in the plain font."
      option :pixel_font, :symbol, default: :square,
                                   doc: "The pixel face of the base text: :square, :grid, :circle, :triangle or :line."
      option :plain_font, :symbol, default: :sans, doc: "The font of the plain words: :sans or :mono."
      option :tag, :symbol, default: :p, doc: "The element the paragraph renders as: :p, :span or :div."
      option :plain_word_class, :string, doc: "Classes for each plain word's span."

      validates :tag, inclusion: { in: TAGS }
      validates :pixel_font, inclusion: { in: FACES.map(&:to_sym) }
      validates :plain_font, inclusion: { in: PLAIN_FONTS.keys }

      part "cult-ui-pixel-paragraph-words-inverse", "The root, the p, span or div holding the runs; class: styles it, data-face names the pixel face"
      part "cult-ui-pixel-paragraph-words-inverse-word", "One matched run, in the plain font"

      def call
        element_tag(tag, safe_join(runs), **root_attributes("data-face" => face))
      end

      # The paragraph's words: text:, else the block's text.
      #
      # @return [String]
      def text_value
        @text_value ||= text.nil? ? helpers.strip_tags(content.to_s).then { CGI.unescapeHTML(_1) } : text.to_s
      end

      # The runs of the text: pixel spans and plain-word spans.
      #
      # @return [Array<ActiveSupport::SafeBuffer>]
      def runs
        segments.map do |plain, run|
          next element_tag(:span, run) unless plain

          element_tag(:span, run, "data-slot" => "cult-ui-pixel-paragraph-words-inverse-word",
                                  "class" => [ PLAIN_FONTS.fetch(plain_font), plain_word_class.presence ].compact.join(" "))
        end
      end

      private

      def face = pixel_font.to_s

      def plain_font_name = plain_font.to_s

      def tag_name = tag.to_s

      def words = Array(plain_words).map(&:to_s).reject(&:empty?)

      def plain_words_json = words.to_json

      # [plain?, run] pairs: the longest phrase first, case sensitive,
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
