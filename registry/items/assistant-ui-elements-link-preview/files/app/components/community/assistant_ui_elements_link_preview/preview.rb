# frozen_string_literal: true

module Community
  module AssistantUiElementsLinkPreview
    class Preview < Poetry::Core::Preview::Base
      def default
        render_component(href: "https://www.ruby-lang.org/en/news/2024/12/25/ruby-3-4-0-released/",
                         title: "Ruby 3.4.0 Released",
                         description: "Ruby 3.4 makes Prism the default parser, adds the it block parameter and ships a faster YJIT.",
                         site_name: "ruby-lang.org")
      end

      def compact
        render_component(href: "https://github.com/rails/rails", title: "rails/rails: Ruby on Rails",
                         description: "Rails is a web-application framework.", layout: "compact")
      end
    end
  end
end
