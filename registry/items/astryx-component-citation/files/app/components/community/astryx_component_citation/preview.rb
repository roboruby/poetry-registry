# frozen_string_literal: true

module Community
  module AstryxComponentCitation
    class Preview < Poetry::Core::Preview::Base
      def default = render_component(number: 1, source: { title: "React Documentation", url: "https://react.dev" })

      def with_icon
        render_component(number: 2, source: { title: "GitHub", url: "https://github.com", icon: "code" })
      end

      def number = render_component(number: 3, variant: :number, source: { title: "MDN Web Docs", url: "https://developer.mozilla.org" })
    end
  end
end
