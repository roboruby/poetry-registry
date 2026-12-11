# frozen_string_literal: true

module Community
  module CultUiTabsIllustrationVercel
    class Preview < Poetry::Core::Preview::Base
      # The section as the original ships it, on the Text feature.
      def default = render_component

      # The Image feature shown first: the globe over its bar.
      def image = render_component(active: "image")

      # The Video feature shown first: the bars over the clock.
      def video = render_component(active: "video")

      # Words of its own, and two features.
      def own_words
        render_component(title: "Make it with AI", reply: "Here is the answer, a few words at a time.",
                         features: [ { id: "text", title: "Words", description: "Every model, one endpoint." },
                                     { id: "video", title: "Clips", description: "Moving pictures from a prompt.",
                                       badge: "Beta" } ])
      end
    end
  end
end
