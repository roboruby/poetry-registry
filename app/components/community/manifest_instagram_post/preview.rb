# frozen_string_literal: true

module Community
  module ManifestInstagramPost
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(author: "manifest.ui", avatar: "M", verified: true,
                         image: "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800",
                         caption: "Building the future of agentic UIs, one component at a time.",
                         likes: "2,847", time: "2h")
      end
    end
  end
end
