# frozen_string_literal: true

module Community
  module CultUiPixelParagraphWordsInverse
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          text: "54+ animated components and effects. Free, open source, and built to drop into any shadcn/ui project.",
          plain_words: [ "animated", "shadcn/ui" ],
          class: "max-w-xl text-lg leading-relaxed text-muted-foreground",
          plain_word_class: "font-medium text-foreground"
        )
      end

      def circle
        render_component(text: "Pixels for everything but the words that matter.", plain_words: [ "words" ], pixel_font: :circle, plain_font: :mono,
                         class: "text-lg")
      end

      def span
        render_component(text: "A span wrapper, one plain phrase.", plain_words: [ "plain phrase" ], tag: :span,
                         pixel_font: :grid, class: "text-lg")
      end
    end
  end
end
