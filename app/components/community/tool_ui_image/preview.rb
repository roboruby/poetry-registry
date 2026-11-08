# frozen_string_literal: true

module Community
  module ToolUiImage
    class Preview < Poetry::Core::Preview::Base
      SAMPLE = "https://upload.wikimedia.org/wikipedia/commons/thumb/4/47/PNG_transparency_demonstration_1.png/640px-PNG_transparency_demonstration_1.png"

      def default
        render_component(src: SAMPLE, alt: "Dice on a checkered background", title: "Dice", href: "https://commons.wikimedia.org",
          source: "commons.wikimedia.org", ratio: "16:9")
      end
    end
  end
end
