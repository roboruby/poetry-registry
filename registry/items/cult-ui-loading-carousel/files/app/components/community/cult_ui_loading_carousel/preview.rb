# frozen_string_literal: true

module Community
  module CultUiLoadingCarousel
    class Preview < Poetry::Core::Preview::Base
      PLACEHOLDERS = "https://www.cult-ui.com/placeholders"

      # Three tips, the words under the picture and the bars filling; the
      # last tip has no link.
      def default
        render_component(tips: tips)
      end

      # Words over a wide picture at its top, darkened, with the previous
      # and next buttons and a quicker turn.
      def background_tips
        render_component(tips: tips, aspect_ratio: :wide, text_position: :top, background_tips: true,
                         background_gradient: true, show_navigation: true, autoplay_interval: 3000)
      end

      # A square picture, the bars lit only while current.
      def square_without_progress
        render_component(tips: tips, aspect_ratio: :square, show_progress: false, label: "Loading tips")
      end

      private

      def tips
        [
          { text: "Backend snippets. Shadcn style headless components.. but for your backend.",
            image: "#{PLACEHOLDERS}/cult-snips.png", url: "https://www.newcult.co/backend" },
          { text: "Cult landing page template. Framer motion, shadcn, and tailwind.",
            image: "#{PLACEHOLDERS}/cult-rune.png", url: "https://www.newcult.co/templates/cult-landing-page" },
          { text: "SEO analysis app. Scraping, analysis, insights, and AI recommendations.",
            image: "#{PLACEHOLDERS}/cult-seo.png" }
        ]
      end
    end
  end
end
