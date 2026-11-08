# frozen_string_literal: true

module Community
  module ToolUiLinkPreview
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(href: "https://developer.mozilla.org", title: "MDN Web Docs",
          description: "Resources for developers, by developers.", domain: "developer.mozilla.org",
          image: "https://interactive-examples.mdn.mozilla.net/media/examples/plumeria.jpg")
      end
    end
  end
end
