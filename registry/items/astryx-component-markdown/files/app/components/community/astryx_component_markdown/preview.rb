# frozen_string_literal: true

module Community
  module AstryxComponentMarkdown
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(text: "# Markdown Demo\n\nRenders **markdown** with *design-system-consistent* styling.\n\n" \
                               "## Features\n\n- Headings mapped to the Astryx type scale\n" \
                               "- **Bold**, *italic*, and ~~strikethrough~~ text\n" \
                               "- [Links](https://example.com) with external detection\n\n> Block quote indented text")
      end

      def code_and_tasks
        render_component(text: "Renders `code` too.\n\n```ruby\nputs \"hello\"\n```\n\n- [x] Parser\n- [ ] Stories")
      end

      def table
        render_component(text: "| Feature | Rails | Hanami |\n|:--|:-:|--:|\n| ORM | Active Record | ROM |\n| Views | ERB | Phlex |")
      end

      def cited
        render_component(text: "Tokyo is the capital of Japan[abc1].", density: :compact,
                         sources: { "abc1" => { title: "Tokyo - Wikipedia", url: "https://en.wikipedia.org/wiki/Tokyo" } })
      end

      def inline
        render_component(text: "**Shipped** in `v2`", display: :inline)
      end
    end
  end
end
