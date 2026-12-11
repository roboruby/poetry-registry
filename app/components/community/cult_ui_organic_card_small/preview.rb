# frozen_string_literal: true

module Community
  module CultUiOrganicCardSmall
    class Preview < Poetry::Core::Preview::Base
      SRC = "https://images.unsplash.com/photo-1677442136019-21780ecad995?w=670&h=208&fit=crop"

      def default
        render_component(image: SRC, image_alt: "AI neural network visualization", category: "Engineering",
                         date: "Apr 2, 2026", title: "Building scalable AI infrastructure for enterprise")
      end

      def cool_surface
        render_component(image: SRC, category: "Design", date: "Jun 12, 2026", title: "A calmer settings page",
                         surface_color: "#e6edf2")
      end
    end
  end
end
