# frozen_string_literal: true

module Community
  module ToolUiLinkedinPost
    class Preview < Poetry::Core::Preview::Base
      POST = {
        author: { name: "Ada Lovelace", avatar_url: "https://i.pravatar.cc/96?img=47", headline: "Engineer at Analytical Engines" },
        text: "Shipped a small thing today. It reads a post from a tool call and draws it as the card you would see on the feed.",
        link_preview: { url: "https://www.ruby-lang.org/en/", title: "Ruby, a programmer's best friend", domain: "ruby-lang.org" },
        stats: { is_liked: false },
        created_at: "2026-11-01T12:00:00Z"
      }.freeze

      def default = render_component(post: POST, now: Time.utc(2026, 11, 8, 12))
    end
  end
end
