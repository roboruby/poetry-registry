# frozen_string_literal: true

module Community
  module AssistantUiElementsSources
    class Preview < Poetry::Core::Preview::Base
      SOURCES = [
        { title: "Ruby 3.4 released", url: "https://www.ruby-lang.org/en/news/2024/12/25/ruby-3-4-0-released/",
          snippet: "Ruby 3.4 makes Prism the default parser and adds the it block parameter.",
          author: "NARUSE, Yui", published_at: "2024-12-25" },
        { title: "Rails 8.0: No PaaS Required", url: "https://rubyonrails.org/2024/11/7/rails-8-no-paas-required",
          snippet: "Kamal 2, Thruster and the Solid trifecta ship with every new app.",
          author: "DHH", published_at: "2024-11-07" },
        { domain: "internal wiki", title: "Deploy checklist", snippet: "Run the migrations before switching traffic." }
      ].freeze

      def default
        render_component(sources: SOURCES, open: true)
      end

      def list
        render_component(sources: SOURCES, open: true, layout: "list")
      end

      def closed
        render_component(sources: SOURCES)
      end
    end
  end
end
