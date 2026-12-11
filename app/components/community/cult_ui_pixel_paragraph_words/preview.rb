# frozen_string_literal: true

module Community
  module CultUiPixelParagraphWords
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(
          text: "54+ animated components and effects. Free, open source, and built to drop into any shadcn/ui project.",
          pixel_words: [ "animated", "shadcn/ui" ],
          class: "max-w-xl text-lg leading-relaxed text-muted-foreground",
          pixel_word_class: "font-medium text-foreground"
        )
      end

      def circle
        render_component(text: "Pixels for the words that matter.", pixel_words: [ "words" ], font: :circle,
                         class: "text-lg")
      end

      def span
        render_component(text: "A span wrapper, one pixel phrase.", pixel_words: [ "pixel phrase" ], tag: :span,
                         font: :grid, class: "text-lg")
      end
    end
  end
end
