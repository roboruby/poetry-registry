# frozen_string_literal: true

module Community
  module CultUiIntroDisclosure
    class Preview < Poetry::Core::Preview::Base
      IMAGES = (1..3).to_h { [ _1, "https://www.cult-ui.com/feature-#{_1}.png" ] }.freeze

      # A four-step tour, opened as the page arrives: the dialog from 768 px,
      # the drawer below.
      def default
        render_component(id: "intro-disclosure-preview", feature_id: "intro-preview", open: true, steps: steps)
      end

      # Pinned to the drawer at every width, without the progress bar.
      def drawer
        render_component(id: "intro-disclosure-drawer", feature_id: "intro-preview", force_variant: :mobile,
                         show_progress_bar: false, steps: steps)
      end

      private

      def steps
        [
          { title: "Welcome", short_description: "What is new", full_description: "A quick look at what changed.",
            media: { type: :image, src: IMAGES[3], alt: "The new overview" } },
          { title: "Themes", short_description: "Make it yours", full_description: "Pick colours and type in the settings.",
            media: { type: :image, src: IMAGES[2], alt: "The theme settings" },
            action: { label: "Open the settings", href: "https://www.cult-ui.com/docs/theming" } },
          { title: "Everywhere", short_description: "On every screen", full_description: "It works on a phone too.",
            media: { type: :image, src: IMAGES[1], alt: "The app on a phone" } },
          { title: "Start", short_description: "Your first project", full_description: "You are ready to begin.",
            action: { label: "Start a project" } }
        ]
      end
    end
  end
end
