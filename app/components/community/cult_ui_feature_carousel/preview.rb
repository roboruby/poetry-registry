# frozen_string_literal: true

module Community
  module CultUiFeatureCarousel
    class Preview < Poetry::Core::Preview::Base
      IMAGES = (1..5).to_h { [ _1, "https://www.cult-ui.com/feature-#{_1}.png" ] }.freeze

      # Four steps of the original's pictures, on the card's default gradient.
      def default
        render_component(alt: "Feature demonstration", steps: steps)
      end

      # The gradient turned to run to the top right, and the button named.
      def to_the_top_right
        render_component(alt: "Feature demonstration", label: "Show the next feature", steps: steps,
                         class: "[--cult-ui-feature-carousel-direction:to_top_right]")
      end

      private

      def steps
        [
          { title: "Capture", description: "Save anything in a click.", images: [ IMAGES[1], IMAGES[2] ] },
          { title: "Sort", description: "Tags find their own place.", images: [ IMAGES[3], IMAGES[4] ] },
          { title: "Search", description: "Every word, at once.", images: [ IMAGES[2] ] },
          { title: "Share", description: "One link for the whole team.", images: [ IMAGES[5] ] }
        ]
      end
    end
  end
end
