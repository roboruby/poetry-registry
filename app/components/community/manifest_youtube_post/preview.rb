# frozen_string_literal: true

module Community
  module ManifestYoutubePost
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(channel: "Manifest", avatar: "M", title: "Building Agentic UIs with Manifest", views: "12K",
                         time: "3 days ago", duration: "15:42", verified: true, video_id: "dQw4w9WgXcQ",
                         thumbnail: "https://images.unsplash.com/photo-1677442136019-21780ecad995?w=800")
      end
    end
  end
end
