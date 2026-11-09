# frozen_string_literal: true

module Community
  module AssistantUiElementsInlineCitation
    class Preview < Poetry::Core::Preview::Base
      SOURCE = {
        title: "Ruby 3.4.0 Released",
        snippet: "Ruby 3.4 switches the default parser from parse.y to Prism and adds it as a block parameter.",
        url: "https://www.ruby-lang.org/en/news/2024/12/25/ruby-3-4-0-released/",
        published_at: "2024-12-25"
      }.freeze

      def default
        render_component { "Ruby 3.4 made Prism the default parser." }
      end

      def citation
        render_component(kind: :citation, index: 0, source: SOURCE)
      end

      def citation_open
        render_component(kind: :citation, index: 0, source: SOURCE, open: true)
      end

      def citation_without_url
        render_component(kind: :citation, index: 2,
                         source: { title: "Internal benchmark notes", snippet: "Median request time fell 14% after the upgrade." })
      end
    end
  end
end
