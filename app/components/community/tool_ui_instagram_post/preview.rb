# frozen_string_literal: true

module Community
  module ToolUiInstagramPost
    class Preview < Poetry::Core::Preview::Base
      PHOTO = "https://interactive-examples.mdn.mozilla.net/media/examples/plumeria.jpg"

      def default
        render_component(id: "preview", author_name: "Plumeria Garden", handle: "plumeria.garden", avatar_url: PHOTO, verified: true,
          media: [ { type: "image", url: PHOTO, alt: "Red plumeria flowers" } ], text: "First blooms of the season.",
          liked: true, created_at: 3.hours.ago)
      end
    end
  end
end
