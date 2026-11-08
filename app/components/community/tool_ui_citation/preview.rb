# frozen_string_literal: true

module Community
  module ToolUiCitation
    class Preview < Poetry::Core::Preview::Base
      SOURCES = [
        { href: "https://www.ruby-lang.org/en/news/", title: "Ruby releases and news", snippet: "The latest Ruby releases and security notes.",
          author: "Ruby core", published_at: "2026-10-01T00:00:00Z", type: "article" },
        { href: "https://guides.rubyonrails.org/", title: "Ruby on Rails Guides", type: "document" },
        { href: "https://github.com/rails/rails", title: "rails/rails", type: "code" }
      ].freeze

      def default = render_component(citations: SOURCES)

      def inline = render_component(citations: SOURCES, variant: :inline, max_visible: 2)

      def stacked = render_component(citations: SOURCES, variant: :stacked)
    end
  end
end
