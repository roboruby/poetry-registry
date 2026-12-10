# frozen_string_literal: true

module Community
  module CultUiCosmicButton
    class Preview < Poetry::Core::Preview::Base
      def default = render_component { "Cosmic button goes brrr" }
      def empty = render_component
      def link = render_component(href: "https://example.com", target: "_blank", rel: "noopener noreferrer") { "Visit" }
      def submit = render_component(type: :submit) { "Subscribe" }
    end
  end
end
