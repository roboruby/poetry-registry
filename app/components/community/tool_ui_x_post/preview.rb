# frozen_string_literal: true

module Community
  module ToolUiXPost
    class Preview < Poetry::Core::Preview::Base
      PHOTO = "https://interactive-examples.mdn.mozilla.net/media/examples/plumeria.jpg"

      def default
        render_component(id: "preview", author_name: "Plumeria Garden", handle: "plumeria", avatar_url: PHOTO, verified: true,
          text: "First blooms of the season.", likes: 1280, liked: true, created_at: 3.hours.ago)
      end
    end
  end
end
